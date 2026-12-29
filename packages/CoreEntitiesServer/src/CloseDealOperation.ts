/**
 * @fileoverview `Sales.CloseDeal` and `Sales.ReopenDeal` — master plan §7.
 *
 * ONE TRANSACTION, ALL-OR-NONE. A partial close — contract created, order missing, lock applied — is
 * the exact failure the transaction exists to prevent (§7.2). Everything below happens inside a single
 * provider transaction, and any throw rolls the whole thing back.
 *
 * ── THE PATH IS RESOLVED FROM FLAGS, NEVER NAMES ────────────────────────────────────────────────
 *
 * The operation is called `CloseDeal`, not `WinDeal`, on purpose. It reads `IsWon` / `IsLost` /
 * `LocksDeal` off the target `DealStatusType` row and branches on those. Nothing here compares a
 * status name, a pipeline name, or the strings "B2B" / "D2C" — a deployment renames those freely and a
 * rename must not change what a close does. Routing comes from `Pipeline.CloseWonPolicy`, which is
 * config-as-data, and from nowhere else. The CI vocabulary grep enforces this.
 *
 * ── SALES STILL COMPUTES NO MONEY ───────────────────────────────────────────────────────────────
 *
 * The close routes lines and passes intent. It does not price them, total them, or apply a discount.
 * Every figure comes back from orders, and while the downstream is stubbed no figure exists at all —
 * which is honest rather than convenient.
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import {
    BaseRemotableOperation,
    DatabaseProviderBase,
    IMetadataProvider,
    IRunViewProvider,
    LogError,
    RunView,
    UserInfo,
} from '@memberjunction/core';
import { RegisterClass } from '@memberjunction/global';

/**
 * ORDERS' OWN PREDICATE, imported rather than restated -- the same reason
 * `DealEntityServer` imports `CanTransition` from this module.
 *
 * Orders documents `IsBooked` as "journal entries exist and the receivable is real". Its body is
 * orders' business: today it is `status === 'Confirmed'`, since orders collapsed its lifecycle to
 * Draft, Quoted, Confirmed and Voided. Writing that comparison here instead would be a vocabulary
 * string-comparison against ANOTHER APP'S words -- exactly what the vocabulary gate exists to catch
 * -- and would go stale the next time orders changes what "booked" means. See the refusal below.
 */
import { IsBooked } from '@mj-biz-apps/orders-entities';
import { BusinessTimeZoneEngine, FromCalendarDay, ToCalendarDay } from '@mj-biz-apps/common-entities';
import {
    E_ACTIVITY,
    AlreadyWonRefusal,
    CanCorrectDealCloseDate,
    SalesCloseDealOperation as SalesCloseDealOperationBase,
    SalesCorrectCloseDateOperation as SalesCorrectCloseDateOperationBase,
    SalesEngineBase,
    SalesReopenDealOperation as SalesReopenDealOperationBase,
    StubDownstreamSeam,
    ValidateCloseDate,
    type ContractsCreateFromDealSeamInput,
    type ContractsRenewTermSeamInput,
    type ContractsSeamResult,
    type IDownstreamSeam,
    type SalesCloseDealInput,
    type SalesCloseDealInputWithDate,
    type SalesCloseDealOutput,
    type SalesCloseIssue,
    type SalesCloseRoutingResult,
    type SalesCloseWonPolicy,
    type SalesCorrectCloseDateInput,
    type SalesCorrectCloseDateOutput,
    type SalesReopenDealInput,
    type SalesReopenDealOutput,
} from '@mj-biz-apps/sales-entities';

import { ActivityWriterService } from './activities/ActivityWriterService.js';
import { DealEntityServer } from './DealEntityServer.js';
import { ReadOrderScheduleProblems } from './deal-order-schedule-check.js';
import { OrdersIsInstalled } from './orders-availability.js';
import { CloseTermMonths } from './deal-commercial-defaults.js';
import { ContractsIsInstalled, LiveContractsSeam } from './LiveContractsSeam.js';
import { CloseWonTaskDueAt, CloseWonTaskService, RaisesOrderReviewTask, ReadCloseWonTaskConfig, WithPipelineAssignee } from './CloseWonTaskService.js';
import {
    AnswerAsNextTerm,
    FindUnansweredSubscriptionLines,
    SubscriptionChoiceIssue,
    type UnansweredSubscriptionLine,
} from './subscription-choice.js';

const DEAL_ENTITY = 'MJ_BizApps_Sales: Deals';
const DEAL_STATUS_ENTITY = 'MJ_BizApps_Sales: Deal Status Types';
const DEAL_TYPE_ENTITY = 'MJ_BizApps_Sales: Deal Types';
const LOSS_REASON_ENTITY = 'MJ_BizApps_Sales: Loss Reasons';
const PIPELINE_ENTITY = 'MJ_BizApps_Sales: Pipelines';
// Read to resolve a closing stage by the FLAG its status carries -- see closingStageForOutcome.
const STAGE_ENTITY = 'MJ_BizApps_Sales: Pipeline Stages';
/**
 * READ, never written. This operation stopped writing to the stage log — it declares the transition and
 * `DealEntityServer` appends the one row it owes (see `DeclareTransition`). It reads the log because the
 * log is where the answer to "what stage was this deal in before it closed" already lives.
 */
const STAGE_EVENT_ENTITY = 'MJ_BizApps_Sales: Deal Stage Events';
const GUID_SHAPE = /^[0-9a-fA-F-]{36}$/;

/** The behaviour flags a close reads off the target status. Never its name. */
interface StatusFlags {
    ID: string;
    IsWon: boolean;
    IsLost: boolean;
    IsClosed: boolean;
    LocksDeal: boolean;
}

/**
 * Where a close lands and the figures it writes, resolved before the stamp (bc-aidp-next-golive#345).
 *
 * `StageID` is null when the caller named no stage and the pipeline has none for this outcome; the deal
 * then stays where it is and `Issues` says so. `Probability` and `ForecastCategoryTypeID` are null when
 * the close has nothing to say about them, and the deal keeps its own.
 */
interface ResolvedClosing {
    StageID: string | null;
    Probability: number | null;
    ForecastCategoryTypeID: string | null;
    Issues: SalesCloseIssue[];
}

/** The parts of a closing stage the close reads: its figures and the outcome its status declares. */
interface ClosingStageRow {
    Probability: number | null;
    ForecastCategoryTypeID: string | null;
    IsWon: boolean;
    IsLost: boolean;
}

/**
 * What validation found, and the one fact it resolved on the way.
 *
 * `validate()` returned a bare issue array until the close event had to name the loss reason. It is the
 * only place that reads the LossReason row, so carrying the name out of it is what makes stamping the
 * event free; returning it separately keeps `Issues.length` from being the thing a caller tests.
 */
interface CloseValidation {
    Issues: SalesCloseIssue[];
    /** The reason's name for the close event's note, or null when this close is not a loss. */
    LossReasonName: string | null;
    /** A renewal deal's unanswered held-product lines, answered `ExtendExisting` inside the close. */
    RenewalNextTerm: UnansweredSubscriptionLine[];
    /** Non-blocking warning when the chosen close date falls in a prior calendar month (golive#571). */
    PriorMonthWarning: string | null;
}

/** Defaults applied when a pipeline's policy is silent on a key. */
const POLICY_DEFAULTS: SalesCloseWonPolicy = {
    CreateContract: false,
    SubscriptionLinesTo: 'None',
    // `OrderState` IS GONE FROM THE POLICY ENTIRELY, and not because it was merely unread.
    //
    // A close-time key could only ever speak at one moment, and only about a won close. The stage is
    // where the answer belongs: `PipelineStage.OrderStatusOnEntry` says what entering ANY stage means
    // for the order -- won, lost, or halfway -- and it is one source of truth rather than a policy key
    // that agreed with the stage table by luck. Ruled by Andrew, `docs/DECISIONS.md` D-OS1. Removed
    // from the published input contract in the same commit, because two spellings of the same idea is
    // the problem being solved.
    //
    // `OneTimeLinesTo` is still DEAD but still here: it steered one-time lines to the Order route,
    // which no longer exists. Narrowing the published contract is its own decision and Andrew has not
    // made it -- see `DECISIONS-NEEDED.md` DN-11. A deployment setting it is configuring nothing.
    OneTimeLinesTo: 'None',
};

/** A stage's figures and the outcome its status declares, or null when it cannot be read. */
async function readStage(
    stageID: string,
    provider: IMetadataProvider,
    user: UserInfo,
): Promise<ClosingStageRow | null> {
    if (!GUID_SHAPE.test(stageID)) {
        return null;
    }
    const engine = SalesEngineBase.Instance;
    const [stagesReady, statusesReady] = await Promise.all([
        engine.EnsurePropertyLoaded('_PipelineStages', user, provider),
        engine.EnsurePropertyLoaded('_DealStatusTypes', user, provider),
    ]);
    if (stagesReady && statusesReady) {
        const cachedStage = engine.PipelineStageById(stageID);
        if (!cachedStage) {
            return null;
        }
        const cachedStatus = cachedStage.DealStatusTypeID
            ? engine.DealStatusTypeById(cachedStage.DealStatusTypeID)
            : undefined;
        return {
            Probability: cachedStage.Probability ?? null,
            ForecastCategoryTypeID: cachedStage.ForecastCategoryTypeID ?? null,
            IsWon: cachedStatus?.IsWon === true,
            IsLost: cachedStatus?.IsLost === true,
        };
    }

    const view = provider as unknown as IRunViewProvider;
    const stages = await view.RunView(
        {
            EntityName: STAGE_ENTITY,
            ExtraFilter: `ID = '${stageID}'`,
            ResultType: 'simple',
            Fields: ['Probability', 'ForecastCategoryTypeID', 'DealStatusTypeID'],
        },
        user,
    );
    const row = (stages.Success ? (stages.Results ?? [])[0] : undefined) as
        | { Probability?: number | null; ForecastCategoryTypeID?: string | null; DealStatusTypeID?: string | null }
        | undefined;
    if (!row) {
        return null;
    }

    let isWon = false;
    let isLost = false;
    if (row.DealStatusTypeID && GUID_SHAPE.test(row.DealStatusTypeID)) {
        const statuses = await view.RunView(
            {
                EntityName: DEAL_STATUS_ENTITY,
                ExtraFilter: `ID = '${row.DealStatusTypeID}'`,
                ResultType: 'simple',
                Fields: ['IsWon', 'IsLost'],
            },
            user,
        );
        const status = (statuses.Success ? (statuses.Results ?? [])[0] : undefined) as
            | { IsWon?: boolean; IsLost?: boolean }
            | undefined;
        isWon = status?.IsWon === true;
        isLost = status?.IsLost === true;
    }

    return {
        Probability: row.Probability ?? null,
        ForecastCategoryTypeID: row.ForecastCategoryTypeID ?? null,
        IsWon: isWon,
        IsLost: isLost,
    };
}

function issue(Section: SalesCloseIssue['Section'], Message: string, Field: string | null = null): SalesCloseIssue {
    return { Section, Field, Severity: 'error', Message };
}

/**
 * A refusal raised inside the close's transaction. Thrown so the transaction rolls back, and reported
 * as a plain error issue rather than as "the deal could not be closed: Error: ...".
 */
class CloseRefusal extends Error {
    public constructor(message: string, public readonly Field: string | null = null) {
        super(message);
        this.name = 'CloseRefusal';
    }
}

/**
 * The deal's order-status warnings, as Issues — the channel D-OS1's rule 3 needs.
 *
 * A stage change that asks the order for a status orders refuses must not fail the operation, so the
 * refusal cannot be an error. It also must not be silent, or the one case S-US8 GUARANTEES will happen —
 * a reopened lost deal whose order is Voided — reads as a clean reopen that quietly did half the job.
 *
 * `Severity: 'warning'` is already in the published union, so this needs no contract change.
 */
/**
 * What a reopen must carry out of the loss fields before it clears them (golive#205).
 *
 * Returns a suffix for the reopen event's note, or '' when the deal was not lost.
 *
 * ── READ FROM THE RECORD, NOT LOOKED UP ────────────────────────────────────────────────────────
 *
 * This ran a `RunView` against `MJ_BizApps_Sales: Loss Reasons` to turn the id into a name, wrapped
 * in a try/catch that degraded to writing a raw GUID into an append-only row. None of that was
 * needed: `vwDeals` projects `LossReason` and `DealEntity` exposes it, so `deal.Load()` has already
 * populated the name by the time the reopen runs, and nothing mutates it before the clear below.
 * CLAUDE.md prefers a denormalized view field over a separate lookup, and this removes the query,
 * the provider cast and the failure mode in one go.
 *
 * The id remains the fallback for the case the name cannot be read at all, because an id in an audit
 * note is still recoverable by hand and losing the only copy is not.
 */
function lossTrailFor(deal: DealEntityServer): string {
    const reasonID = deal.LossReasonID;
    if (!reasonID) {
        return '';
    }
    // The REASON only. `LossNotes` is not cleared, so it needs no rescuing -- carrying it here as well
    // would duplicate onto an append-only row text that is still sitting on the deal.
    return ` (was lost: ${deal.LossReason ?? `reason ${reasonID}`})`;
}

function orderStatusIssues(deal: DealEntityServer): SalesCloseIssue[] {
    return deal.OrderStatusWarnings.map((Message) => ({
        Section: 'deal' as const,
        Field: 'PipelineStageID',
        Severity: 'warning' as const,
        Message,
    }));
}

/**
 * Writes one timeline Activity for a committed close or reopen (#381).
 *
 * Linked to the deal, its primary contact, and its account via `ActivityWriterService`. Runs after the
 * close or reopen transaction commits: a timeline write failure is logged and does not undo the close,
 * because the deal and its stage event are the record of truth.
 */
async function writeTimelineActivity(
    dealID: string,
    title: 'Deal closed' | 'Deal reopened',
    description: string,
    startedAt: Date,
    provider: IMetadataProvider,
    user: UserInfo,
): Promise<void> {
    if (!Array.isArray(provider?.Entities) || !provider.Entities.some((e) => e.Name === E_ACTIVITY)) {
        return;
    }
    try {
        const result = await new ActivityWriterService().LogActivity(
            {
                DealID: dealID,
                TypeCode: 'Note',
                Title: title,
                Description: description,
                StartedAt: startedAt,
                Direction: 'Internal',
                Status: 'Logged',
                Source: 'System',
                IncludeDealParties: true,
            },
            provider,
            user,
        );
        if (!result.Success) {
            LogError(
                `CloseDealOperation: '${title}' activity could not be written for deal ${dealID}: ${result.Issues.join(' | ')}`,
            );
        }
    } catch (err) {
        LogError(`CloseDealOperation: '${title}' activity threw for deal ${dealID}: ${err}`);
    }
}

/**
 * A planned downstream route that did NOT execute, as a warning Issue.
 *
 * ── WHY THIS EXISTS WHEN `Routing` ALREADY CARRIES THE REASON ───────────────────────────────────
 *
 * It carries it for anyone who reads `Routing`. The deal workspace did (it rendered
 * `— not created: {{ r.Reason }}` on a failed row; deleted in #291), so a REP closing a deal there saw
 * the refusal and why. That is not what this is for.
 *
 * The gap is programmatic. An API client, an agent or an importer that checks `Success` and reads
 * `Issues` — the two fields every other failure mode in this operation reports through — sees
 * `Success: true` and an EMPTY `Issues` array on a close whose contract was refused. Measured on this
 * host: `DEAL-9003` is a renewal with no `RenewsContractID`, the seam declined with a clear reason, and
 * the envelope reported unqualified success. Nothing was wrong with the close; everything was wrong
 * with how a non-browser caller would have read it.
 *
 * ── SEVERITY IS `warning`, AND `Success` IS DELIBERATELY UNTOUCHED ──────────────────────────────
 *
 * A refused downstream route must not fail a won deal. The deal IS won: the status is written, the
 * stage event is stamped, the order is intact. Rolling that back because a contract could not be
 * derived would trade a recorded win for an unrecorded one, and the refusals are the expected cases —
 * a renewal with no parent contract, a subscription route waiting on orders' C0.
 *
 * So this is the same shape as {@link orderStatusIssues} one function above, for the same reason: the
 * thing must be loud without being fatal. `close-deal.CD23` pins BOTH halves, because the regression to
 * fear is not the warning disappearing — it is somebody reading a warning as a bug and "fixing" it by
 * failing the close.
 */
function routingIssues(
    routing: readonly SalesCloseRoutingResult[],
    /**
     * PREVIEW CHANGES WHAT "NOT EXECUTED" MEANS, and getting this wrong told every tester their
     * first close had failed.
     *
     * `execute()` does not run until AFTER the preview returns, so in preview `Executed` is false on
     * every route by construction. Filtering on `Planned && !Executed` therefore reported
     * "Contract was planned but not created: no reason given" on EVERY B2B preview — a failure
     * message for something nobody had attempted yet.
     *
     * Suppressing route reporting in preview would be the wrong correction: a preview exists to say
     * what it plans. But that is what `Routing` is for, and it IS returned in preview, in full.
     * `Issues` is the channel for what is WRONG, and its severity union is `'error' | 'warning'` —
     * there is no informational level to demote a plan into, so a plan does not belong here at all.
     *
     * WHAT STILL WARRANTS A WARNING IN PREVIEW is a route that already knows it cannot run, and the
     * distinction was already in the data. A route carrying a `Reason` AT PLAN TIME has a known
     * blocker — the Subscription route names orders' missing `Subscription.BillingMode` — while a
     * route with no reason is simply one nothing has tried yet. Preview reports the first and stays
     * quiet about the second. That is also what makes a real refusal distinguishable from the
     * ordinary case, which it was not before: every route read the same.
     */
    preview: boolean,
): SalesCloseIssue[] {
    return routing
        .filter((r) => r.Planned === true && r.Executed !== true)
        .filter((r) => !preview || r.Reason != null)
        .map((r) => ({
            Section: 'deal' as const,
            Field: null,
            Severity: 'warning' as const,
            // Worded to match what the workspace shows, so a rep reading the screen and an agent
            // reading the envelope are quoting the same sentence back at each other.
            Message: preview
                ? `${r.Target} is planned, but will not be created: ${r.Reason}`
                : `${r.Target} was planned but not created: ${r.Reason ?? 'no reason given'}`,
        }));
}

/**
 * The seam the close flow calls downstream.
 *
 * A module-level default rather than a constructor argument because remote operations are built by the
 * ClassFactory with no arguments. {@link SetDownstreamSeam} is how a test — or a future real
 * implementation — replaces it.
 */
let downstreamSeam: IDownstreamSeam = new StubDownstreamSeam();
/** Set once a caller overrides the seam explicitly, so auto-selection stops second-guessing them. */
let seamWasSetExplicitly = false;

/** Swap the downstream implementation. Returns the previous one so a test can restore it. */
export function SetDownstreamSeam(seam: IDownstreamSeam): IDownstreamSeam {
    const previous = downstreamSeam;
    downstreamSeam = seam;
    seamWasSetExplicitly = true;
    return previous;
}

export function GetDownstreamSeam(): IDownstreamSeam {
    return downstreamSeam;
}

/**
 * Undo {@link SetDownstreamSeam} and return to DEPLOYMENT-BASED selection.
 *
 * Needed because `SetDownstreamSeam` latches: it records that a caller took control, so auto-selection
 * stops second-guessing them. A test that installs a fake and then merely sets the old value back would
 * leave that latch on, and every later check in the process would keep using whatever it restored —
 * silently, and only on hosts where the live seam would otherwise have been chosen.
 */
export function ResetDownstreamSeam(): void {
    downstreamSeam = new StubDownstreamSeam();
    seamWasSetExplicitly = false;
}

/**
 * Choose the seam for THIS execution.
 *
 * Deployment decides, not configuration: if orders' entities are registered, the live handoff is used;
 * if they are not — sales installed standalone, which is supported — the stub records the intent and
 * reports `Executed: false`. An explicit {@link SetDownstreamSeam} always wins, because a test that
 * installed a fake must not have it silently replaced by the real thing.
 *
 * Built per call rather than cached because it closes over the acting user, and a seam that reused the
 * first caller's identity would write orders' records as the wrong person.
 */
function resolveSeam(user: UserInfo, provider: IMetadataProvider): IDownstreamSeam {
    if (seamWasSetExplicitly) {
        return downstreamSeam;
    }

    /**
     * ── THERE IS ONLY ONE LIVE DOWNSTREAM LEFT, SO THERE IS ONLY ONE THING TO RESOLVE ───────────────
     *
     * This used to compose two halves: an orders seam wrapping a contracts seam, plus a stub-orders
     * variant for a contracts-without-orders host. All of that existed because close-won CREATED the
     * order a won deal earned. It does not any more — the order is embedded on the deal from creation —
     * so `LiveOrdersSeam` lost its two real methods and ended as a 128-line pass-through that forwarded
     * the contract calls to the seam it had been handed. Wrapping a seam in a class that only forwards to
     * it is not composition; it is a layer to read past. Both it and `StubOrdersWithContracts` are gone.
     *
     * The independence the old comment defended is preserved and is now simply true by construction:
     * contracts resolves on its own flag and orders is not consulted here at all. A host with contracts
     * and no orders gets the live contracts seam, which is exactly what `StubOrdersWithContracts` was
     * built to arrange.
     *
     * `OrdersIsInstalled()` still matters to the close — it decides whether an orders-dependent route is
     * available — and now lives in `orders-availability.js`, because it answers a question about the HOST
     * rather than about a seam.
     */
    return ContractsIsInstalled() ? new LiveContractsSeam(user, provider) : new StubDownstreamSeam();
}


@RegisterClass(BaseRemotableOperation, 'Sales.CloseDeal')
export class CloseDealOperation extends SalesCloseDealOperationBase {
    protected async InternalExecute(
        input: SalesCloseDealInput,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<SalesCloseDealOutput> {
        const empty: SalesCloseDealOutput = {
            Success: false,
            Issues: [],
            IsWon: false,
            IsLost: false,
            Locked: false,
            Routing: [],
            WasPreview: input?.PreviewOnly === true,
        };

        if (!input?.DealID) {
            return { ...empty, Issues: [issue('deal', 'A deal is required.', 'DealID')] };
        }
        if (!input.DealStatusTypeID) {
            return { ...empty, Issues: [issue('deal', 'A target status is required.', 'DealStatusTypeID')] };
        }

        const db = provider as unknown as DatabaseProviderBase;
        let transactionOpen = false;

        try {
            // ── 1. Load the deal and resolve the target status FLAGS ──────────────
            const deal = await provider.GetEntityObject<DealEntityServer>(DEAL_ENTITY, user);
            if (!(await deal.Load(input.DealID))) {
                return { ...empty, Issues: [issue('deal', `Deal ${input.DealID} was not found.`, 'DealID')] };
            }

            const target = await this.loadStatusFlags(input.DealStatusTypeID, provider, user);
            if (!target) {
                const message = !GUID_SHAPE.test(input.DealStatusTypeID)
                    ? 'Deal status is not a valid ID.'
                    : `Status ${input.DealStatusTypeID} was not found.`;
                return {
                    ...empty,
                    Issues: [issue('deal', message, 'DealStatusTypeID')],
                };
            }

            // Already locked? Refuse before doing anything — reopening is the sanctioned path.
            const current = deal.DealStatusTypeID
                ? await this.loadStatusFlags(deal.DealStatusTypeID, provider, user)
                : null;
            if (current?.LocksDeal) {
                if (current.IsWon) {
                    const contractNumber = await this.readContractNumber(deal.ContractID, provider, user);
                    return {
                        ...empty,
                        Issues: [issue('deal', AlreadyWonRefusal(deal.DealNumber || deal.Name, contractNumber))],
                    };
                }
                return {
                    ...empty,
                    Issues: [
                        issue(
                            'deal',
                            'This deal is already closed and locked. Reopen it through Sales.ReopenDeal first.',
                        ),
                    ],
                };
            }
            /**
             * A CURRENT STATUS THAT CANNOT BE ANSWERED FOR IS NOT AN OPEN ONE.
             *
             * `loadStatusFlags` returns null both when the read fails and when the row is gone, and
             * either way nothing says whether this deal is already closed. Closing it anyway could derive
             * a second contract and order from a deal that has them. `DealEntityServer` locks the same
             * deal and lets its status be set to an open one, which is the way out named here.
             */
            if (deal.DealStatusTypeID && !current) {
                return {
                    ...empty,
                    Issues: [
                        issue(
                            'deal',
                            `This deal's current status (${deal.DealStatusTypeID}) could not be read or no longer ` +
                                'exists, so whether it is already closed cannot be told. Set the status to an ' +
                                'open one first, then close the deal.',
                            'DealStatusTypeID',
                        ),
                    ],
                };
            }

            // Load the business timezone before validation so `ActualCloseDate` can be checked
            // against the company's business day (golive#571, #515), outside the transaction.
            await BusinessTimeZoneEngine.Instance.Config(false, user, provider);

            // ── 2. Validate what this particular close requires ───────────────────
            const validation = await this.validate(deal, input, target, provider, user);
            if (validation.Issues.length) {
                return { ...empty, IsWon: target.IsWon, IsLost: target.IsLost, Issues: validation.Issues };
            }
            const closeDateWarnings: SalesCloseIssue[] = validation.PriorMonthWarning
                ? [{ Section: 'deal', Field: 'ActualCloseDate', Severity: 'warning', Message: validation.PriorMonthWarning }]
                : [];

            // ── 3. Resolve the effective policy, and route ────────────────────────
            // A LOST deal routes nowhere: §7.2 step 2 writes the stage event, locks, and is done.
            const policy = target.IsWon
                ? await this.resolvePolicy(deal, input, provider, user)
                : { ...POLICY_DEFAULTS };

            const routing: SalesCloseRoutingResult[] = target.IsWon
                ? await this.planRouting(deal, policy, provider, user)
                : [];

            /**
             * THE UNROUTABLE-LINE REFUSAL (KI-14) WAS HERE, and it is gone with the table it guarded.
             *
             * It refused a close when a line carried a product NAME with no `ProductID`, because both
             * builders coerced that to `ProductID: ''` and an empty string against a `uniqueidentifier`
             * failed inside the sibling's save — after the status had been written. Deal won, nothing
             * downstream.
             *
             * That shape cannot be constructed any more. `OrderLine.ProductID` is `NOT NULL` with a real
             * FK to the catalogue, so a line without a product does not exist to be refused. Recorded as
             * deliberate in docs/DECISIONS.md D-DL1 rather than left to be noticed missing.
             *
             * The HubSpot half of KI-14 survives as an IMPORT concern: a deal imported with a product
             * name and no catalogue ID now fails when the importer tries to write the order line, which
             * is the right place for it to fail.
             */

            /**
             * The stage this close lands in, and the figures it carries. Resolved BEFORE the stamp
             * because `stampClose` is synchronous and this needs reads, and before the preview so a
             * preview can say when there is nowhere to land. `input.ClosingStageID` wins when supplied.
             */
            const closing = await this.resolveClosing(deal, input, target, provider, user);

            if (input.PreviewOnly) {
                // Nothing written, nothing locked — the caller just wanted to see the consequences.
                // A refusal IS one of those consequences, so the preview reports it too: a caller that
                // previews before closing should not learn about it only after committing.
                return {
                    Success: true,
                    Issues: [...closeDateWarnings, ...closing.Issues, ...routingIssues(routing, true)],
                    IsWon: target.IsWon,
                    IsLost: target.IsLost,
                    Locked: false,
                    EffectivePolicy: policy,
                    Routing: routing,
                    WasPreview: true,
                };
            }

            // ── 4. Execute: one transaction, all-or-none ──────────────────────────
            await db.BeginTransaction();
            transactionOpen = true;

            /**
             * THE ORDER'S PAYMENT SCHEDULE MUST BE ONE IT CAN BILL (bc-aidp-next-golive#507).
             *
             * The installments are the order's own, edited from the deal form, and orders lets a draft
             * or quoted order hold a schedule that does not add up yet. FIRST in the transaction, before
             * any route runs and before the deal's save tells the order about the closing stage: a won
             * stage that books the order would otherwise be refused there, and that refusal is only a
             * warning on the deal (D-OS1). A deal with no installments passes: its order is billed in full.
             */
            if (target.IsWon) await this.requireBillableSchedule(deal.OrderID ? String(deal.OrderID) : null, provider, user);

            // Before the deal's save, which is what confirms the order and applies the answer.
            await AnswerAsNextTerm(validation.RenewalNextTerm);

            const routeIssues: SalesCloseIssue[] = [];
            for (const plan of routing) {
                routeIssues.push(...(await this.execute(plan, deal, policy, provider, user)));
            }

            /**
             * THE FINANCE TASKS A WON DEAL OWES (S-US2 #34, S-US3 #35).
             *
             * INSIDE the transaction, deliberately and on evidence. `TaskOrchestrationService` writes
             * through the global `Metadata.Provider`, which in a server process is the SAME provider this
             * operation opened its transaction on — so the writes join it and a rolled-back close takes
             * the tasks with it. Measured rather than assumed: a probe that created a task inside an
             * ambient transaction and rolled back found the row gone, and the integration suite has
             * created hundreds of task rows inside rolled-back checks without leaving one behind.
             *
             * Its issues are folded in as WARNINGS, not errors. The deal really did close and its
             * provenance is written; an unconfigured task type or a missing finance assignee is a
             * deployment gap to surface, not a reason to refuse a close that has already succeeded.
             * `Section: 'deal'` because the issue vocabulary has no tasks section — worth adding when
             * the surface exists to badge it.
             */
            const taskIssues: SalesCloseIssue[] = [];

            this.stampClose(
                deal,
                input,
                target,
                routing,
                user,
                closing,
                validation.LossReasonName,
            );

            // The close stamps are writable only inside this call (#252); every other save refuses them.
            if (!(await deal.BeginClose(() => deal.Save()))) {
                throw new Error(
                    `the deal could not be saved: ${deal.LatestResult?.CompleteMessage ?? 'unknown error'}`,
                );
            }

            // Winning a deal sets its order's date to the won date even when the closing stage does
            // not confirm the order yet (golive#570, #515). When the stage DID confirm the order,
            // `DealEntityServer.stampBookingDate` already stamped it before confirmation.
            const orderDateIssues: SalesCloseIssue[] = target.IsWon
                ? await this.syncWonOrderDate(deal)
                : [];

            // The save appended the close's `DealStageEvent` — one row, whether or not the stage moved.
            // Read AFTER it for the same reason `OrderID` is: the row does not exist until then.
            const stageEvent = deal.LastStageEventID;

            /**
             * TIE THE ORDER TO THE CONTRACT (contracts#77). Both exist by now: the routing loop stamped
             * `ContractID`, and the order is the deal's own. Contracts copies the contract's renewal terms
             * (annual increase, whether a discount continues) to the subscriptions that order creates, so
             * the renewal pass in Orders prices from the paper rather than from hand-entered values.
             *
             * A warning, not a failure: the deal closed and both records are right. A missing link only
             * means the terms have to be set on the subscriptions by hand. A `Pending` link (contracts
             * too old to have links) is a note: the daily relink adds it after the upgrade.
             */
            const linkIssues: SalesCloseIssue[] = [];
            if (target.IsWon && deal.ContractID && deal.OrderID) {
                const link = await resolveSeam(user, provider).LinkOrderToContract({
                    ContractID: deal.ContractID,
                    OrderID: String(deal.OrderID),
                });
                if (!link.Success) {
                    linkIssues.push({
                        Section: 'deal',
                        Field: null,
                        Severity: link.Pending ? 'info' : 'warning',
                        Message: link.Message ?? 'The order was not linked to the contract.',
                    });
                }
            }

            /**
             * ── THE TASKS RUN **AFTER** THE SAVE, AND THAT IS THE FIX RATHER THAN A TIDY-UP ──────────
             *
             * This block used to sit twenty lines earlier, before `deal.Save()`, and it read
             * `deal.OrderID`. That was correct until provisioning MOVED INTO `Save()` this round. After
             * that move, closing any deal that did not already carry an order — every seeded, legacy and
             * imported deal — read an EMPTY OrderID, so the service reported
             *
             *     "The deal has no order, so no order-review task was created…"
             *
             * as a warning on a SUCCESSFUL close, raised no order-review task, and then `Save()` created
             * the order a moment later. Finance got nothing, and the warning stated the opposite of what
             * had just happened. Two rules that were each right on their own, in the wrong order.
             *
             * Reading after the save is the smaller of the two available fixes: provisioning explicitly
             * beforehand would put a second caller in the business of knowing when an order is due, which
             * is exactly what moving it into `Save()` was for.
             *
             * STILL INSIDE THE TRANSACTION. `CommitTransaction` is below, so the tasks remain
             * all-or-none with the close — `close-won-tasks.WT9` is the check that pins that.
             *
             * ── AND `ContractID` IS PASSED, WHICH IT NEVER WAS ──────────────────────────────────────
             *
             * `executeRoute` sets `deal.ContractID` in the routing loop that runs before this, so the
             * value has been available all along and the input literal simply omitted it. The service's
             * `if (input.ContractID)` branch was therefore UNREACHABLE from production, and its
             * "contracts is not installed" fallback was dead code. Every contract-processing task linked
             * the DEAL instead of the contract it exists to process, and nothing reported it, because the
             * branch that would have reported it is the one that never ran.
             */
            if (target.IsWon) {
                const cfg = ReadCloseWonTaskConfig(policy);
                const taskResult = await new CloseWonTaskService().CreateCloseWonTasks(
                    {
                        DealID: deal.ID,
                        /**
                         * The NAME, so the finance queue reads as deals rather than as hex. The service
                         * used to interpolate the id into the task name; the id is still reachable, because
                         * both tasks now carry a link to the deal itself.
                         *
                         * Falls back to the deal number and then to the id: a task named after nothing is
                         * worse than one named after a key, and `Name` is nullable on the entity.
                         */
                        DealName: deal.Name?.trim() || deal.DealNumber || deal.ID,
                        // Read AFTER the save: provisioning happens inside it. See the note above.
                        OrderID: String(deal.OrderID ?? ''),
                        /**
                         * The EFFECTIVE policy's answer, overrides applied, which is the same one
                         * `planRouting` used to decide the contract (#354). The service used to re-read
                         * the pipeline's raw policy, so an override split the task from the contract.
                         */
                        CreateContract: policy.CreateContract === true,
                        // Set by the routing loop above. Omitting it is what made the contract task link
                        // the deal, and made the service's own fallback message unreachable.
                        ContractID: deal.ContractID ?? undefined,
                        /**
                         * ── A DUE DATE, WHICH THESE TASKS HAVE NEVER HAD ────────────────────────
                         *
                         * `CloseWonTaskService` accepts `DueAt` and passes it straight to tasks'
                         * `CreateTask`; this operation simply never supplied one. So every task the app
                         * has ever raised carried a NULL due date, and everything downstream that reads
                         * one was inert for our tasks: `Task.DueAt`, `IsOverdue`, the Overdue KPI and the
                         * `OnOverdue` hook all already exist in tasks and all had nothing to act on.
                         *
                         * Nothing to build there — only to populate. Dated from the close itself rather
                         * than from `new Date()` so the task's clock and the deal's provenance agree, and
                         * so a close replayed inside a transaction is deterministic. Counted from the
                         * close's BUSINESS day — see closeWonTaskDueAt (golive#168).
                         */
                        DueAt: this.closeWonTaskDueAt(deal, cfg.DueInDays),
                        // No task-type IDs: the service resolves both by Code from rows this repo
                        // seeds. What the policy still carries is the part that varies — the assignee.
                        Assignee: cfg.AssigneeRecordID
                            ? {
                                  EntityName: cfg.AssigneeEntityName ?? 'MJ_BizApps_Common: People',
                                  RecordID: cfg.AssigneeRecordID,
                                  RoleID: cfg.AssigneeRoleID ?? undefined,
                              }
                            : undefined,
                        // Off only where the policy says `false` (golive#320 §5); absent keeps the task.
                        RaiseOrderReviewTask: RaisesOrderReviewTask(cfg),
                    },
                    provider,
                    user,
                );
                for (const message of taskResult.Issues) {
                    taskIssues.push({ Section: 'deal', Field: null, Severity: 'warning', Message: message });
                }
            }

            await db.CommitTransaction();
            transactionOpen = false;

            const outcomeLabel = target.IsWon ? 'Outcome: Won.' : target.IsLost ? 'Outcome: Lost.' : 'Outcome: Closed.';
            const closeBodyParts = [
                outcomeLabel,
                this.routingNote(routing, input.Notes, validation.LossReasonName),
                input.LossNotes?.trim() ? `Loss notes: ${input.LossNotes.trim()}` : null,
            ].filter(Boolean);
            await writeTimelineActivity(
                deal.ID,
                'Deal closed',
                closeBodyParts.join(' '),
                deal.ClosedAt instanceof Date ? deal.ClosedAt : new Date(),
                provider,
                user,
            );

            return {
                Success: true,
                /**
                 * TWO SOURCES OF NON-FATAL WARNINGS, ONE FIELD, AND A STATED ORDER.
                 *
                 * Both arrived independently: the close creates finance's tasks (S-US2/S-US3) and can
                 * also move the deal into a CLOSING stage whose `OrderStatusOnEntry` names an order
                 * status — `Voided` on a lost stage (S-US7). Either can decline without failing the
                 * close: a task type that will not resolve, or orders refusing `Voided -> Quoted` on a
                 * reopened lost deal, which S-US8 says WILL happen.
                 *
                 * Each side of the merge assigned this field alone, so taking either textually would
                 * have SILENTLY DROPPED the other's warnings — a close that quietly did half its
                 * downstream work and reported success. Concatenated deliberately instead, in the order
                 * the work actually happened: the tasks are created above, and the order status is
                 * written inside `deal.Save()` a few lines further down. So a reader of the array reads
                 * the close in sequence, which is the only ordering that means anything here.
                 */
                Issues: [
                    ...closeDateWarnings,
                    ...closing.Issues,
                    ...routeIssues,
                    ...taskIssues,
                    ...linkIssues,
                    ...orderDateIssues,
                    ...orderStatusIssues(deal),
                    ...routingIssues(routing, false),
                ],
                IsWon: target.IsWon,
                IsLost: target.IsLost,
                Locked: target.LocksDeal,
                EffectivePolicy: policy,
                Routing: routing,
                DealStageEventID: stageEvent,
                ClosedAt: deal.ClosedAt ? String(deal.ClosedAt) : null,
                WasPreview: false,
            };
        } catch (err) {
            if (transactionOpen) {
                try {
                    await (provider as unknown as DatabaseProviderBase).RollbackTransaction();
                } catch (rollbackErr) {
                    LogError(`Sales.CloseDeal: rollback failed: ${rollbackErr}`);
                }
            }
            if (err instanceof CloseRefusal) {
                return { ...empty, Issues: [issue('deal', err.message, err.Field)] };
            }
            LogError(`Sales.CloseDeal failed: ${err}`);
            return { ...empty, Issues: [issue('deal', `The deal could not be closed: ${err}`)] };
        }
    }

    /**
     * Refuse a Close Won whose order carries a schedule it cannot bill, in orders' own words.
     * A schedule that cannot be read refuses too: nothing was checked.
     */
    private async requireBillableSchedule(orderID: string | null, provider: IMetadataProvider, user: UserInfo): Promise<void> {
        let problems: string[];
        try {
            problems = await ReadOrderScheduleProblems(orderID, provider, user);
        } catch (err) {
            throw new CloseRefusal(`Deal not closed: the order's payment schedule could not be checked. ${err instanceof Error ? err.message : String(err)}`);
        }
        if (problems.length) {
            throw new CloseRefusal(`Deal not closed: the payment schedule does not match the order. ${problems.join(' ')} Update the payment schedule, then close the deal.`);
        }
    }

    /* ── Validation (§7.2 step 1–2) ─────────────────────────────────────────── */

    /**
     * What this close requires before it may proceed.
     *
     * The loss-reason rule is the app's ONLY mandatory field and the friction is deliberate: loss
     * reasons are the highest-value and most consistently-skipped data in any CRM (§7.2).
     */
    private async validate(
        deal: DealEntityServer,
        input: SalesCloseDealInput,
        target: StatusFlags,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<CloseValidation> {
        const issues: SalesCloseIssue[] = [];
        let lossReasonName: string | null = null;

        if (input.ClosingStageID && !GUID_SHAPE.test(input.ClosingStageID)) {
            issues.push(issue('deal', 'Closing stage is not a valid ID.', 'ClosingStageID'));
        }

        const today = BusinessTimeZoneEngine.Instance.Today(deal.CompanyID);
        const closeDateCheck = ValidateCloseDate((input as SalesCloseDealInputWithDate).ActualCloseDate, today, false);
        if (!closeDateCheck.Valid && closeDateCheck.Error) {
            issues.push(issue('deal', closeDateCheck.Error, 'ActualCloseDate'));
        }

        if (target.IsLost) {
            /**
             * THE CALLER'S REASON, NEVER THE ONE THE ROW HAPPENS TO CARRY (#400).
             *
             * `LossReasonID` and `LossNotes` are ordinary fields on an OPEN deal, so a reason typed
             * weeks ago, or left from an earlier close, used to satisfy this check for a caller who
             * chose nothing. The close runs only from an open status (a locked one is refused above),
             * so the row's values never describe THIS loss. A caller that means the stored values
             * passes them, as the status-field trigger in `DealEntityServer` does.
             */
            const lossReasonID = input.LossReasonID ?? null;
            if (!lossReasonID) {
                issues.push(issue('deal', 'A loss reason is required to close a deal as lost.', 'LossReasonID'));
            } else if (!GUID_SHAPE.test(lossReasonID)) {
                issues.push(issue('deal', 'Loss reason is not a valid ID.', 'LossReasonID'));
            } else {
                /**
                 * `RequiresNotes` decides; `Name` is carried out for the close event's note and decides
                 * nothing. The rule stays what it was -- the FLAG says which reasons demand an
                 * explanation, never the reason's name -- and reading one more column of a row this
                 * method already fetches is what keeps `stampClose` from needing a lookup of its own.
                 *
                 * It is read HERE rather than from `deal.LossReason` because the id being closed with is
                 * the caller's: the denormalized name describes whatever reason the deal used to carry,
                 * not this one.
                 */
                const view = provider as unknown as IRunViewProvider;
                const r = await view.RunView(
                    {
                        EntityName: LOSS_REASON_ENTITY,
                        ExtraFilter: `ID = '${lossReasonID}'`,
                        ResultType: 'simple',
                        Fields: ['RequiresNotes', 'Name'],
                    },
                    user,
                );
                const row = (r.Results ?? [])[0] as { RequiresNotes?: boolean; Name?: string } | undefined;
                if (!r.Success) {
                    issues.push(issue('deal', 'Loss reason could not be read.', 'LossReasonID'));
                } else if (!row) {
                    issues.push(issue('deal', `Loss reason ${lossReasonID} was not found.`, 'LossReasonID'));
                } else {
                    const notes = input.LossNotes ?? null;
                    if (row.RequiresNotes === true && !notes?.trim()) {
                        issues.push(issue('deal', 'This loss reason requires notes explaining the loss.', 'LossNotes'));
                    }
                    // The id is the fallback: an id in an audit note is recoverable by hand, a blank is not.
                    lossReasonName = row.Name?.trim() || `reason ${lossReasonID}`;
                }
            }
        }

        if (target.IsWon && !deal.AccountID) {
            issues.push(issue('party', 'A won deal must be attached to a customer.', 'AccountID'));
        }

        const choice = target.IsWon
            ? await this.subscriptionChoice(deal, provider, user)
            : { Issues: [], RenewalNextTerm: [] };
        issues.push(...choice.Issues);

        return {
            Issues: issues,
            LossReasonName: lossReasonName,
            RenewalNextTerm: choice.RenewalNextTerm,
            PriorMonthWarning: closeDateCheck.PriorMonthWarning,
        };
    }

    /**
     * Lines for a product the customer already holds that have not said whether they extend it
     * (golive #318). Refused on an ordinary deal; on a renewal deal they are the next term by
     * definition, so they are answered that way inside the close instead. See `subscription-choice.ts`
     * for why this cannot be left to orders' confirm.
     */
    private async subscriptionChoice(
        deal: DealEntityServer,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<{ Issues: SalesCloseIssue[]; RenewalNextTerm: UnansweredSubscriptionLine[] }> {
        if (!OrdersIsInstalled()) {
            return { Issues: [], RenewalNextTerm: [] };
        }
        const unanswered = await FindUnansweredSubscriptionLines(deal, provider as unknown as IRunViewProvider, user);
        if (unanswered.length === 0) {
            return { Issues: [], RenewalNextTerm: [] };
        }
        try {
            if (await this.dealTypeRequiresRenewalSource(deal.DealTypeID, provider, user)) {
                return { Issues: [], RenewalNextTerm: unanswered };
            }
        } catch (err) {
            if (err instanceof CloseRefusal) {
                return { Issues: [issue('deal', err.message, err.Field)], RenewalNextTerm: [] };
            }
            throw err;
        }
        return { Issues: unanswered.map(SubscriptionChoiceIssue), RenewalNextTerm: [] };
    }

    /* ── Policy (§7.1) ──────────────────────────────────────────────────────── */

    /**
     * Pipeline default, with the caller's overrides merged over it (§7.1, D-CF6).
     *
     * A malformed policy is a WARNING-shaped failure that falls back to defaults rather than throwing:
     * a pipeline with unparseable JSON should not make its deals uncloseable, and the effective policy
     * is returned to the caller so the fallback is visible rather than silent.
     */
    private async resolvePolicy(
        deal: DealEntityServer,
        input: SalesCloseDealInput,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<SalesCloseWonPolicy> {
        let fromPipeline: SalesCloseWonPolicy = {};

        if (deal.PipelineID) {
            if (!GUID_SHAPE.test(deal.PipelineID)) {
                throw new CloseRefusal('Pipeline is not a valid ID.', 'PipelineID');
            }
            const engine = SalesEngineBase.Instance;
            if (await engine.EnsurePropertyLoaded('_Pipelines', user, provider)) {
                const cached = engine.PipelineById(deal.PipelineID);
                const raw = cached?.CloseWonPolicy;
                if (raw) {
                    try {
                        fromPipeline = JSON.parse(raw) as SalesCloseWonPolicy;
                    } catch {
                        LogError(`Sales.CloseDeal: pipeline ${deal.PipelineID} has unparseable CloseWonPolicy; using defaults`);
                    }
                }
                fromPipeline = WithPipelineAssignee(
                    fromPipeline,
                    cached?.CloseWonAssigneePersonID,
                    cached?.CloseWonAssigneeRoleID,
                );
            } else {
                const view = provider as unknown as IRunViewProvider;
                const r = await view.RunView(
                    {
                        EntityName: PIPELINE_ENTITY,
                        ExtraFilter: `ID = '${deal.PipelineID}'`,
                        ResultType: 'simple',
                        Fields: ['CloseWonPolicy', 'CloseWonAssigneePersonID', 'CloseWonAssigneeRoleID'],
                    },
                    user,
                );
                const row = (r.Results ?? [])[0] as
                    | { CloseWonPolicy?: string | null; CloseWonAssigneePersonID?: string | null; CloseWonAssigneeRoleID?: string | null }
                    | undefined;
                const raw = row?.CloseWonPolicy;
                if (r.Success && raw) {
                    try {
                        fromPipeline = JSON.parse(raw) as SalesCloseWonPolicy;
                    } catch {
                        LogError(`Sales.CloseDeal: pipeline ${deal.PipelineID} has unparseable CloseWonPolicy; using defaults`);
                    }
                }
                // The pipeline's assignee columns outrank the assignee in its JSON; see WithPipelineAssignee.
                fromPipeline = r.Success
                    ? WithPipelineAssignee(fromPipeline, row?.CloseWonAssigneePersonID, row?.CloseWonAssigneeRoleID)
                    : fromPipeline;
            }
        }

        return { ...POLICY_DEFAULTS, ...fromPipeline, ...(input.PolicyOverrides ?? {}) };
    }

    /* ── Routing (§7.2 steps 4–5) ───────────────────────────────────────────── */

    /**
     * What the policy says should happen, before anything is attempted.
     *
     * ── THERE IS NO LONGER AN ORDER ROUTE, AND THAT IS THE POINT ──
     *
     * Close-won used to create the order. It no longer does: the order is an EMBEDDED RECORD created
     * with the deal and carrying its lines from the start (S-US4), so by the time a deal closes the
     * order already exists. S-US5 is explicit that Closed Won leaves its status ALONE and editable, so
     * finance can review and correct before the Confirm that locks it and triggers invoicing.
     *
     * So close-won no longer counts lines at all — there are none on the deal to count. What it plans
     * is the CONTRACT (B2B only), and the still-unbuilt Subscription materialization.
     */
    private async planRouting(
        deal: DealEntityServer,
        policy: SalesCloseWonPolicy,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<SalesCloseRoutingResult[]> {
        const plans: SalesCloseRoutingResult[] = [];

        if (policy.CreateContract === true) {
            // LineCount 0, and not a placeholder: S-US2's contract is a header — customer, company,
            // contact, type defaults, template, number, the linked pair and TemplateModified. It has no
            // line items, which is the same consolidation that retired DealLine.
            plans.push({ Target: 'Contract', Planned: true, Executed: false, LineCount: 0 });
        }
        if (policy.SubscriptionLinesTo === 'Subscription') {
            plans.push({
                Target: 'Subscription',
                Planned: true,
                Executed: false,
                LineCount: 0,
                Reason:
                    'Subscription materialization needs orders\' Subscription.BillingMode (C0), which does ' +
                    'not exist yet.',
            });
        }
        return plans;
    }

    /**
     * Attempt one planned route through the seam, recording honestly whether it executed.
     *
     * @returns notes and warnings the route raised beyond its own `Routing` entry.
     */
    private async execute(
        plan: SalesCloseRoutingResult,
        deal: DealEntityServer,
        policy: SalesCloseWonPolicy,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<SalesCloseIssue[]> {
        const seam = resolveSeam(user, provider);

        if (plan.Target === 'Contract') {
            // A deal that already names a contract reuses it, before either door below (#278).
            if (deal.ContractID) {
                return this.reuseContract(plan, deal, policy, provider, user, seam);
            }
            // A renewal takes a different door: RenewTerm against the contract being renewed, not a
            // new agreement. Decided by DealType.RequiresRenewalSource — a flag, not a type name.
            const isRenewal = await this.dealTypeRequiresRenewalSource(deal.DealTypeID, provider, user);
            const result = isRenewal
                ? await seam.RenewContractTerm({
                      ContractID: deal.RenewsContractID ?? '',
                      DealID: deal.ID,
                      // The deal's own term beats the pipeline's (golive #486).
                      TermMonths: CloseTermMonths(deal.TermMonths, policy.TermMonths),
                  })
                : await seam.CreateContractFromDeal(await this.buildContractInput(deal, policy, provider, user));

            plan.Executed = result.Success === true;
            plan.RecordID = result.ContractID ?? null;
            plan.Reason = result.Success ? null : result.Message ?? 'not executed';
            if (result.Success && result.ContractID) {
                // §7.2 step 4: stamp the agreement onto the deal.
                deal.ContractID = result.ContractID;
            }
            return [];
        }


        // Subscription materialization has no seam at all yet; the plan already carries its reason.
        plan.Executed = false;
        return [];
    }

    /**
     * The contract route for a deal that already names a contract: closed Won, reopened, closed Won
     * again (#278).
     *
     * Creating a second contract here is what orphaned the first: the deal's `ContractID` was
     * overwritten and nothing pointed back at the original. So the deal's own contract is reused, and
     * `ContractID` never changes. The seam refreshes it from the deal while it is unsigned and leaves it
     * alone once signed; a signed contract comes back as a warning that the deal and the paper may
     * differ.
     *
     * A contract the deal names but nobody can read REFUSES the close, the same way an unreadable
     * current status does above: creating a new one would orphan it, and stamping it as reused would
     * claim a record nobody has seen. The refusal is thrown so the transaction rolls back; the catch in
     * `InternalExecute` turns it into an ordinary error issue.
     */
    private async reuseContract(
        plan: SalesCloseRoutingResult,
        deal: DealEntityServer,
        policy: SalesCloseWonPolicy,
        provider: IMetadataProvider,
        user: UserInfo,
        seam: IDownstreamSeam,
    ): Promise<SalesCloseIssue[]> {
        const contractID = String(deal.ContractID);
        const result = await seam.UpdateContractFromDeal({
            ...(await this.buildContractInput(deal, policy, provider, user)),
            ContractID: contractID,
        });
        if (result.Unreadable) {
            throw new CloseRefusal(result.Message ?? `Contract ${contractID} could not be read.`, 'ContractID');
        }

        plan.Executed = result.Success === true;
        plan.RecordID = result.Success ? contractID : null;
        plan.Reason = result.Success ? null : result.Message ?? 'not executed';
        if (!result.Success) {
            return [];   // reported through `routingIssues`, like any route that did not execute
        }

        const number = result.ContractNumber || contractID;
        const issues: SalesCloseIssue[] = [
            { Section: 'deal', Field: 'ContractID', Severity: 'info', Message: `Reused contract ${number}.` },
        ];
        if (result.Signed) {
            issues.push({
                Section: 'deal',
                Field: 'ContractID',
                Severity: 'warning',
                Message: result.Message ?? `Contract ${number} is signed and was not changed; the deal may differ from it.`,
            });
        }
        return issues;
    }

    /**
     * The stage a close should land in, when the caller did not name one.
     *
     * ── THE MIRROR OF `closeEventBeingUndone`, AND THE OTHER HALF OF DN-18 ───────────────────────
     *
     * `CD18` proves a reopen restores the stage the deal came from. It could not help a deal closed
     * through the browser, because the deal workspace's `ConfirmClose()` sent no `ClosingStageID` — so
     * no browser-driven close ever moved the stage, every close event recorded
     * `FromStageID === ToStageID`, and the reopen correctly derived the stage the deal was already in.
     * The mechanism was right and the UI could not reach it. `71-lost-and-reopen` is the spec that names
     * this.
     *
     * Fixed in the OPERATION rather than in `ConfirmClose`, for the fourth time and the same reason: an
     * agent, an importer and an API caller all close deals too, and a rule the app owns belongs on the
     * write path. `input.ClosingStageID` stays an override.
     *
     * ── CHOSEN BY FLAG, WHICH IS THE ONLY WAY THIS CAN WORK ────────────────────────────────────────
     *
     * The stage on the deal's OWN pipeline whose declared `DealStatusType` matches the outcome being
     * recorded — `IsWon` for a won close, `IsLost` for a lost one. Never a name: a pipeline is free to
     * call its winning stage "Signed", "Booked" or anything else, and §3 is what makes that a label.
     *
     * Returns null rather than guessing when the pipeline declares no such stage. A deal on a pipeline
     * with no losing stage closes as lost without moving, exactly as it did before this existed — the
     * close is never blocked by the absence of somewhere to put it.
     *
     * ── AND IT LEANS ON TWO GUARDS THAT ARE NOW LOAD-BEARING ───────────────────────────────────────
     *
     * Moving into a stage that declares a LOCKING status is only safe because `applyStageDefaults` refuses
     * to derive a locking status (`SD35`), so the stage cannot close the deal a second time; and the
     * closing status stays authoritative because a declared transition suppresses stage defaults entirely
     * (`CD17`). Both are mutant-proven. Without them this change would double-close every deal it touched.
     */
    private async closingStageForOutcome(
        pipelineID: string | null,
        target: StatusFlags,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<string | null> {
        if (!pipelineID || !GUID_SHAPE.test(pipelineID) || (!target.IsWon && !target.IsLost)) {
            return null;   // an outcome that is neither won nor lost names no stage
        }
        const engine = SalesEngineBase.Instance;
        const [statusesReady, stagesReady] = await Promise.all([
            engine.EnsurePropertyLoaded('_DealStatusTypes', user, provider),
            engine.EnsurePropertyLoaded('_PipelineStages', user, provider),
        ]);
        if (statusesReady && stagesReady) {
            const matchingStatusIds = new Set(
                (target.IsWon ? engine.WonDealStatusTypes : engine.LostDealStatusTypes).map((s) => String(s.ID).toLowerCase()),
            );
            const match = engine.StagesForPipeline(pipelineID, true).find(
                (stageRow) => stageRow.DealStatusTypeID && matchingStatusIds.has(String(stageRow.DealStatusTypeID).toLowerCase()),
            );
            return match?.ID ? String(match.ID) : null;
        }

        const view = provider as unknown as IRunViewProvider;
        const statuses = await view.RunView(
            {
                EntityName: DEAL_STATUS_ENTITY,
                ExtraFilter: target.IsWon ? 'IsWon = 1' : 'IsLost = 1',
                ResultType: 'simple',
                Fields: ['ID'],
            },
            user,
        );
        if (!statuses.Success) {
            return null;
        }
        const ids = (statuses.Results ?? []).map((r) => String((r as { ID: string }).ID)).filter(Boolean);
        if (ids.length === 0) {
            return null;
        }

        const quoted = ids.map((id) => `'${id}'`).join(', ');
        const stages = await view.RunView(
            {
                EntityName: STAGE_ENTITY,
                ExtraFilter:
                    `PipelineID = '${pipelineID}' AND IsActive = 1 AND DealStatusTypeID IN (${quoted})`,
                OrderBy: 'DisplayOrder ASC',
                ResultType: 'simple',
                Fields: ['ID'],
            },
            user,
        );
        if (!stages.Success) {
            return null;
        }
        const row = (stages.Results ?? [])[0] as { ID?: string } | undefined;
        return row?.ID ? String(row.ID) : null;
    }

    /**
     * The stage a close lands in, the probability and forecast category it writes, and the warning when
     * there is nowhere to land (bc-aidp-next-golive#345).
     *
     * ── WHY THE CLOSE WRITES THESE ITSELF ──────────────────────────────────────────────────────────
     *
     * A close declares its transition, and a declared transition switches the stage defaults off (`CD17`
     * depends on it: the closing status must win over whatever the stage declares). That left nothing
     * writing the probability, so a won deal kept the 50 it had in Proposal. The figures still come from
     * the data, never from a constant chosen here:
     *
     *   · the landing stage's own `Probability` and `ForecastCategoryTypeID`, when that stage's status
     *     declares the SAME outcome as the close — a Won close into a stage whose status is won;
     *   · otherwise the outcome's flag: 100 for won, 0 for lost. A won deal has no other probability, and
     *     this is the only answer for a status-only close on a pipeline with no stage for the outcome.
     *     The forecast category is left as it is in that case: no type-table flag names a closed one.
     *
     * The stage's figures are not used when its status contradicts the close (`CD17`'s Lost-into-a-won-
     * stage pairing), because then they describe the other outcome.
     *
     * ── THE WARNING ────────────────────────────────────────────────────────────────────────────────
     *
     * A pipeline with no active stage for the outcome still closes (see `closingStageForOutcome`), but the
     * deal stays in an open stage. That used to be silent. It is now a warning, so the person closing it
     * and anyone reading `Issues` learn the pipeline is missing a stage.
     */
    private async resolveClosing(
        deal: DealEntityServer,
        input: SalesCloseDealInput,
        target: StatusFlags,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<ResolvedClosing> {
        const stageID = input.ClosingStageID
            ?? (await this.closingStageForOutcome(deal.PipelineID, target, provider, user));
        const stage = stageID ? await readStage(stageID, provider, user) : null;

        const stageAgrees = !!stage && stage.IsWon === target.IsWon && stage.IsLost === target.IsLost;
        const flagProbability = target.IsWon ? 100 : target.IsLost ? 0 : null;
        const probability = stageAgrees && stage.Probability !== null ? stage.Probability : flagProbability;
        const forecastCategory = stageAgrees ? stage.ForecastCategoryTypeID : null;

        const issues: SalesCloseIssue[] = [];
        if (!stageID && (target.IsWon || target.IsLost)) {
            const outcome = target.IsWon ? 'won' : 'lost';
            issues.push({
                Section: 'deal',
                Field: 'PipelineStageID',
                Severity: 'warning',
                Message:
                    `Closed as ${outcome}, but the ${deal.Pipeline ?? 'deal\'s'} pipeline has no active ${outcome} ` +
                    `stage, so the deal stayed in ${deal.PipelineStage ?? 'its current stage'}. Add a ${outcome} ` +
                    'stage to the pipeline so closed deals land in it.',
            });
        }

        return {
            StageID: stageID,
            Probability: probability,
            ForecastCategoryTypeID: forecastCategory,
            Issues: issues,
        };
    }

    /* ── The close stamp (§7.2 step 6) ──────────────────────────────────────── */

    /**
     * When a close-won task falls due: `DueInDays` after the BUSINESS day the deal closed on
     * (bc-aidp-next-golive#168).
     *
     * Read from `ActualCloseDate`, which `stampClose` has already set to that day, so the task and the
     * deal name the same close day. It used to be counted from `ClosedAt`'s UTC day, which is the next
     * day for any close in the Central evening — the task fell due one day after the close date plus
     * `DueInDays`. `ToCalendarDay` takes the column's UTC parts whether the saved entity holds a `Date`
     * or a string. The fallback is only for a deal the stamp somehow left without a close day, and asks
     * the same question the stamp does.
     */
    private closeWonTaskDueAt(
        deal: { ActualCloseDate: Date | string | null; CompanyID: string },
        dueInDays: number | null | undefined,
    ): Date {
        const closeDay =
            ToCalendarDay(deal.ActualCloseDate) ?? BusinessTimeZoneEngine.Instance.Today(deal.CompanyID);
        return CloseWonTaskDueAt(FromCalendarDay(closeDay), dueInDays);
    }

    /**
     * Append the provenance row and stamp the deal.
     *
     * `DealStageEvent` is APPEND-ONLY and stamps `AmountAtTransition` / `ProbabilityAtTransition`,
     * because "what did we think this was worth when we closed it" is unanswerable later once amounts
     * change. The routing outcome goes into `Notes` — which is what preserves the intent of a close
     * whose downstream was stubbed (D-CF1). The timeline `Activity` is written after commit by
     * `writeTimelineActivity` (`docs/DECISIONS.md` D-CF5).
     */
    private stampClose(
        deal: DealEntityServer,
        input: SalesCloseDealInput,
        target: StatusFlags,
        routing: SalesCloseRoutingResult[],
        user: UserInfo,
        closing: ResolvedClosing,
        lossReasonName: string | null,
    ): void {
        /**
         * ── DECLARED, NOT WRITTEN. THIS METHOD USED TO APPEND THE ROW ITSELF ────────────────────────
         *
         * It built a `DealStageEvent` here and then set `deal.PipelineStageID` below — so `Save()` saw a
         * stage change and appended a SECOND row for the same close. Every close that passed a
         * `ClosingStageID` doubled its own provenance, and `CD4` was blind to it because it never passes
         * one.
         *
         * `DeclareTransition` hands the entity the one thing it could not derive — the routing note — and
         * leaves the writing to the single writer, which also suppresses the stage defaults: the close
         * writes its own probability and forecast category below, from `resolveClosing`. The `From`/`To` stamps come out the
         * same, because the entity reads them from `OldValue`, which is what this method read too.
         *
         * The event id is no longer available here: it exists only once the save has appended the row.
         * The caller reads `deal.LastStageEventID` afterwards.
         */
        deal.DeclareTransition('Close', this.routingNote(routing, input.Notes, lossReasonName));

        // `ClosedAt` is an instant and is stored as one. `ActualCloseDate` below is a calendar day.
        const now = new Date();
        deal.DealStatusTypeID = target.ID;
        // Derived when the caller named no stage -- see closingStageForOutcome. This is what gives a
        // browser-driven close a stage to move into, and therefore gives the reopen something to restore.
        if (closing.StageID) {
            deal.PipelineStageID = closing.StageID;
        }
        /**
         * The close's own probability and forecast category (bc-aidp-next-golive#345). The declared
         * transition switches the stage defaults off, so nothing else writes them: before this, every
         * closed deal kept the figures it had while open. The event above still stamps the pre-close
         * probability, because the entity reads it from `OldValue`. See `resolveClosing`.
         */
        if (closing.Probability !== null) {
            deal.Probability = closing.Probability;
        }
        if (closing.ForecastCategoryTypeID) {
            deal.ForecastCategoryTypeID = closing.ForecastCategoryTypeID;
        }
        if (input.LossReasonID) {
            deal.LossReasonID = input.LossReasonID;
        }
        if (input.LossNotes) {
            deal.LossNotes = input.LossNotes;
        }
        deal.ClosedAt = now;
        deal.ClosedByUserID = user.ID;
        /**
         * ActualCloseDate is a DATE: the BUSINESS day the deal closed on, for the deal's company
         * (bc-aidp-next-golive#168).
         *
         * It used to be the UTC day of `now`, which is a different day for every close in the
         * evening Central (from 18:00, 19:00 in daylight time). A deal won on the evening of 30
         * September was stamped 1 October, so the win counted in October's bookings and win rate
         * rather than September's. `ClosedAt` above is the instant
         * and stays one; this is the calendar day, so "what day is it" is the business zone's question.
         *
         * `FromCalendarDay` hands the day back as UTC midnight, which is the shape a `DATE` column
         * round-trips as and the shape every reader of it (UTC parts) expects. The engine was loaded
         * before the transaction opened; unconfigured, it fails open to UTC — the old behaviour.
         */
        const chosenCloseDay =
            (input as SalesCloseDealInputWithDate).ActualCloseDate?.trim() ||
            BusinessTimeZoneEngine.Instance.Today(deal.CompanyID);
        deal.ActualCloseDate = FromCalendarDay(chosenCloseDay);
    }

    /**
     * Moves a Draft or Quoted order's `OrderDate` to the won deal's `ActualCloseDate` (golive#570, #515).
     *
     * When the closing stage already confirmed the order, `DealEntityServer.stampBookingDate` wrote the
     * date before booking and `IsBooked(order.Status)` is true, so this is a no-op. Voided orders are
     * left alone too. A refusal from Orders is reported as a warning rather than rolling back the win.
     */
    private async syncWonOrderDate(deal: DealEntityServer): Promise<SalesCloseIssue[]> {
        if (!deal.OrderID || !deal.ActualCloseDate) {
            return [];
        }
        try {
            if (!OrdersIsInstalled()) {
                return [];
            }
            const order = deal.OrderID_Object ?? (await deal.OrderID_LoadObject());
            if (!order) return [];
            if (IsBooked(order.Status) || order.Status === 'Voided') { // vocabulary-grep-allow: orders' fixed lifecycle
                return [];
            }
            const targetDay = ToCalendarDay(deal.ActualCloseDate);
            const currentDay = ToCalendarDay(order.OrderDate);
            if (!targetDay || currentDay === targetDay) {
                return [];
            }
            order.OrderDate = deal.ActualCloseDate;
            if (!(await order.Save())) {
                const reason = order.LatestResult?.CompleteMessage?.trim() || 'Orders refused the update.';
                return [{
                    Section: 'deal',
                    Field: null,
                    Severity: 'warning',
                    Message: `The deal was marked Won, but its order date could not be moved to ${targetDay}: ${reason}`,
                }];
            }
            return [];
        } catch (err) {
            LogError(`Sales.CloseDeal: could not sync won order date for order ${deal.OrderID}: ${err}`);
            return [{
                Section: 'deal',
                Field: null,
                Severity: 'warning',
                Message: `The deal was marked Won, but its order date could not be updated: ${err instanceof Error ? err.message : String(err)}`,
            }];
        }
    }

    /**
     * A human-readable record of what the policy routed, and what actually happened.
     *
     * ── AND, ON A LOST CLOSE, WHICH REASON WAS CHOSEN ──────────────────────────────────────────────
     *
     * `close-lock.ts` freezes `LossReasonID` on every deal on the stated grounds that "the close event
     * records which reason was chosen". It did not: this note carried the caller's text and the routing
     * outcomes and nothing else, so the reason existed only on the deal header -- one mutable field, with
     * no record of what it held at the moment of the loss. The rationale for the freeze was true of
     * nothing.
     *
     * It belongs on the CLOSE row specifically, not the reopen row. golive#205 clears the header on
     * reopen, which would otherwise mean a reopened deal loses the fact entirely; but the deal that
     * matters most here is the one that STAYS lost and is never reopened, and that deal has no reopen
     * event to carry it. The row that describes the loss is the one that should name it.
     *
     * `lossTrailFor` still puts it on the reopen event as well, and that is deliberate rather than
     * overlooked: the reopen row records the CLEARING, and a reader asking why the header is empty
     * should not have to find the close row to learn what was removed. Each row stays self-describing.
     */
    private routingNote(
        routing: SalesCloseRoutingResult[],
        callerNote?: string | null,
        lossReasonName?: string | null,
    ): string {
        const parts: string[] = [];
        if (callerNote?.trim()) {
            parts.push(callerNote.trim());
        }
        if (lossReasonName) {
            parts.push(`Lost: ${lossReasonName}.`);
        }
        if (routing.length === 0) {
            parts.push('Closed. Policy routed nothing downstream.');
        } else {
            for (const r of routing) {
                parts.push(
                    r.Executed
                        ? `${r.Target}: created ${r.RecordID ?? '(no id)'} (${r.LineCount} line(s)).`
                        : `${r.Target}: PLANNED but not executed (${r.LineCount} line(s)) — ${r.Reason ?? 'no reason given'}`,
                );
            }
        }
        return parts.join(' ');
    }

    /* ── Helpers ────────────────────────────────────────────────────────────── */

    private async loadStatusFlags(
        statusID: string,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<StatusFlags | null> {
        if (!GUID_SHAPE.test(statusID)) {
            return null;
        }
        const engine = SalesEngineBase.Instance;
        if (await engine.EnsurePropertyLoaded('_DealStatusTypes', user, provider)) {
            const cached = engine.DealStatusTypeById(statusID);
            if (!cached) {
                return null;
            }
            return {
                ID: String(cached.ID),
                IsWon: cached.IsWon === true,
                IsLost: cached.IsLost === true,
                IsClosed: cached.IsClosed === true,
                LocksDeal: cached.LocksDeal === true,
            };
        }
        const view = provider as unknown as IRunViewProvider;
        const r = await view.RunView(
            {
                EntityName: DEAL_STATUS_ENTITY,
                ExtraFilter: `ID = '${statusID}'`,
                ResultType: 'simple',
                Fields: ['ID', 'IsWon', 'IsLost', 'IsClosed', 'LocksDeal'],
            },
            user,
        );
        if (!r.Success) {
            return null;
        }
        const row = (r.Results ?? [])[0] as Record<string, unknown> | undefined;
        if (!row) {
            return null;
        }
        return {
            ID: String(row.ID),
            IsWon: row.IsWon === true,
            IsLost: row.IsLost === true,
            IsClosed: row.IsClosed === true,
            LocksDeal: row.LocksDeal === true,
        };
    }

    /** Split by the type's `IsRecurring` FLAG. A join, so one read rather than one per line. */
    private async dealTypeRequiresRenewalSource(
        dealTypeID: string | null,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<boolean> {
        if (!dealTypeID) {
            return false;
        }
        if (!GUID_SHAPE.test(dealTypeID)) {
            throw new CloseRefusal('Deal type is not a valid ID.', 'DealTypeID');
        }
        const engine = SalesEngineBase.Instance;
        if (await engine.EnsurePropertyLoaded('_DealTypes', user, provider)) {
            const cached = engine.DealTypeById(dealTypeID);
            if (!cached) {
                throw new CloseRefusal('Deal type could not be read.', 'DealTypeID');
            }
            return cached.RequiresRenewalSource === true;
        }
        const view = provider as unknown as IRunViewProvider;
        const r = await view.RunView(
            {
                EntityName: DEAL_TYPE_ENTITY,
                ExtraFilter: `ID = '${dealTypeID}'`,
                ResultType: 'simple',
                Fields: ['RequiresRenewalSource'],
            },
            user,
        );
        const row = (r.Results ?? [])[0] as { RequiresRenewalSource?: boolean } | undefined;
        if (!r.Success || !row) {
            throw new CloseRefusal('Deal type could not be read.', 'DealTypeID');
        }
        return row.RequiresRenewalSource === true;
    }

    private async buildContractInput(
        deal: DealEntityServer,
        policy: SalesCloseWonPolicy,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<ContractsCreateFromDealSeamInput> {
        return {
            DealID: deal.ID,
            CompanyID: deal.CompanyID,
            ContractTypeCode: policy.ContractTypeCode ?? null,
            // The deal's own term beats the pipeline's (golive #486).
            TermMonths: CloseTermMonths(deal.TermMonths, policy.TermMonths),
            // The AD's red-lines travel with the agreement — a contract that silently dropped them
            // would send a human reviewer in blind.
            ContractVariances: deal.ContractVariances,
            // And the flag that says whether there ARE any, which is the thing finance's review keys
            // on. Reported even when the variances field is blank: the two answer different questions.
            StandardAgreementModified: deal.StandardAgreementModified,
            AutoRenew: deal.AutoRenew,
            AnnualIncreasePctOverride: deal.AnnualIncreasePctOverride,
            CancellationNoticeDaysOverride: deal.CancellationNoticeDaysOverride,
            /**
             * STATED, BUT NOT STAMPED ONTO THE CONTRACT — and the split is deliberate.
             *
             * These are facts about the DEAL, so this method reports them faithfully. What the seam
             * does with them is the seam's business, and today it does nothing: v2 derives a
             * contract's lifecycle from its dates, so an `EffectiveDate` on a contract nobody has
             * approved yet would make it read as live and in force. `LiveContractsSeam` records the
             * reasoning in full; the point here is that a reader of this method should not conclude
             * these land on the agreement.
             */
            /**
             * `YYYY-MM-DD`, read from the `DATE` column's UTC parts. `String(date)` produced the
             * server's local rendering of UTC midnight ("Tue Sep 29 2026 19:00:00 GMT-0500 ..."). That
             * is not `YYYY-MM-DD`, and on a server west of Greenwich its leading text names the PREVIOUS
             * day — "Tue Sep 29" for 30 September in Chicago — though `Date.parse` would still recover
             * the instant.
             */
            ExecutionDate: ToCalendarDay(deal.ExecutionDate),
            StartDate: ToCalendarDay(deal.StartDate),
            // The buying party, so contracts can stamp the customer without looking back at the deal.
            AccountID: deal.AccountID,
            PrimaryContactID: deal.PrimaryContactID,
            /**
             * NO `BillingFrequency`, NO `CommittedAmount`, NO `Lines` — all three now have nowhere to
             * go rather than merely being unset.
             *
             * The 2026-08-18 contracts rebuild deleted `ContractTerm` and `ContractLine` outright: v2's
             * contract IS the header. Billing frequency and the committed amount were TERM columns and
             * line items were the redundancy the rework removed, so the earlier note here — that the
             * seam would apply its own billing-frequency default and that contracts' line retirement
             * was "the other half of it, on their side" — describes a schema that no longer exists.
             * Their half landed; this is ours.
             */
        };
    }

    private async readContractNumber(
        contractID: string | null | undefined,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<string | null> {
        if (!contractID || !GUID_SHAPE.test(String(contractID))) {
            return null;
        }
        try {
            const rv = provider as unknown as IRunViewProvider | undefined;
            if (!rv?.RunView) return null;
            const result = await rv.RunView<{ ContractNumber: string | null }>(
                {
                    EntityName: 'MJ_BizApps_Contracts: Contracts',
                    ExtraFilter: `ID = '${contractID}'`,
                    ResultType: 'simple',
                    Fields: ['ContractNumber'],
                },
                user,
            );
            if (!result?.Success) return null;
            return (result.Results ?? [])[0]?.ContractNumber ?? null;
        } catch {
            return null;
        }
    }
}

/**
 * `Sales.ReopenDeal` — the only sanctioned exit from the close lock (§7.3).
 *
 * Writes its own `DealStageEvent` first, so the fact that a close HAPPENED survives the close being
 * undone. Provenance is append-only: reopening adds to the record rather than erasing it.
 */
@RegisterClass(BaseRemotableOperation, 'Sales.ReopenDeal')
export class ReopenDealOperation extends SalesReopenDealOperationBase {
    protected async InternalExecute(
        input: SalesReopenDealInput,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<SalesReopenDealOutput> {
        const empty: SalesReopenDealOutput = { Success: false, Issues: [], Unlocked: false };

        if (!input?.DealID) {
            return { ...empty, Issues: [issue('deal', 'A deal is required.', 'DealID')] };
        }
        // §7.3 makes this mandatory: undoing a lock has to be explainable.
        if (!input.Reason?.trim()) {
            return { ...empty, Issues: [issue('deal', 'A reason is required to reopen a closed deal.', 'Reason')] };
        }
        if (input.StageID && !GUID_SHAPE.test(input.StageID)) {
            return { ...empty, Issues: [issue('deal', 'Stage is not a valid ID.', 'StageID')] };
        }
        if (input.DealStatusTypeID && !GUID_SHAPE.test(input.DealStatusTypeID)) {
            return { ...empty, Issues: [issue('deal', 'Deal status is not a valid ID.', 'DealStatusTypeID')] };
        }

        const db = provider as unknown as DatabaseProviderBase;
        let transactionOpen = false;

        try {
            const deal = await provider.GetEntityObject<DealEntityServer>(DEAL_ENTITY, user);
            if (!(await deal.Load(input.DealID))) {
                return { ...empty, Issues: [issue('deal', `Deal ${input.DealID} was not found.`, 'DealID')] };
            }

            const target = input.DealStatusTypeID
                ? await this.resolveTarget(input.DealStatusTypeID, provider, user)
                : await this.firstOpenStatus(provider, user);

            if (!target) {
                return {
                    ...empty,
                    Issues: [
                        issue(
                            'deal',
                            'No open status is available to reopen into. Seed a DealStatusType with IsOpen = 1.',
                            'DealStatusTypeID',
                        ),
                    ],
                };
            }
            if (target.LocksDeal) {
                return {
                    ...empty,
                    Issues: [issue('deal', 'Cannot reopen into a status that locks the deal.', 'DealStatusTypeID')],
                };
            }

            /**
             * ── DN-20: A BOOKED ORDER REFUSES THE REOPEN OUTRIGHT ───────────────────────────────
             *
             * Raised by Finance. Until now a reopen succeeded whatever state the order was in: it
             * restored the prior stage and reported what the order refused. That is not enough once the
             * order has BOOKED, because the ledger has moved -- the correct instrument is then an
             * order-side one, and editing the deal behind a live receivable is not it.
             *
             * ── WHY `IsBooked` AND NOT THE TWO OBVIOUS TESTS ────────────────────────────────────
             *
             *   `Status === 'Confirmed'` gives the same answer today, because orders' `IsBooked` is
             *   exactly that comparison. Written here it is a string comparison against orders'
             *   vocabulary, which is the shape rule two forbids, and it would not follow orders the
             *   next time its lifecycle changes (it once ran on to `Posted` and `Fulfilled`).
             *
             *   `ConfirmedAt IS NOT NULL` OVER-blocks. That column is a timestamp, and an order that was
             *   confirmed and later VOIDED keeps it forever. Refusing there would block the one case
             *   where the ledger has been SETTLED: orders records a reversal as its own record (D53), so
             *   a voided order is not a live receivable and the deal behind it is safe to reopen.
             *
             * `IsBooked` is orders' own answer to "does the ledger currently stand", and it gives the
             * confirmed-then-voided case the right answer for free -- `IsBooked('Voided')` is false.
             * `close-deal.CD24` pins both halves: a booked order refuses the reopen, and a
             * confirmed-then-voided one does not.
             *
             * ── WHAT IT SAYS, AND WHAT IT DELIBERATELY DOES NOT ─────────────────────────────────
             *
             * The message states only what sales owns: that it refuses, which order, orders' own verdict,
             * and an explicit handoff. It names NO remedy. The right instrument differs by status -- a
             * `Fulfilled` order is a void plus a return order, a `Confirmed` one is not -- and sales
             * narrating another app's workflow would be worse than an honest handoff. If a named remedy
             * is wanted later, orders exports it and sales quotes it, the way it quotes
             * `CanTransition`'s `Reason` today.
             *
             * A deal with NO order has no peer here and is not refused, which is the correct reading:
             * there is no ledger to have moved.
             */
            /**
             * ── AN UNREADABLE PEER IS REFUSED, NOT WAVED THROUGH ────────────────────────
             *
             * `OrderID_Object` returns silently UNEXPOSED when the peer did not load —
             * `EmbeddedRecord.LoadEager` gates `Value` behind a private flag and does not throw. So
             * `order` was undefined, `orderStatus` was null, and the refusal was SKIPPED for exactly the
             * state it should refuse hardest: a deal that points at an order nobody can read. The
             * booked-order guard silently became "no order, carry on".
             *
             * `deal.OrderID` is the discriminator and it is on the deal's own row, so it is readable even
             * when the peer is not. FK set + peer unresolved is not "no order" — it is "unknown
             * order", and an unknown ledger state cannot be certified safe to reopen.
             *
             * THE SAME VERDICT THE DEAL WORKSPACE'S LOADER REACHED (deleted in #291): it treated this
             * state as a hard failure and refused to render, on the reasoning that a deal with an
             * unreadable order must not be shown as a deal with no lines.
             */
            if (deal.OrderID && !deal.OrderID_Object) {
                return {
                    ...empty,
                    Issues: [
                        issue(
                            'deal',
                            `This deal cannot be reopened: it points at order ${deal.OrderID}, which could `
                                + `not be read, so whether that order has booked is unknown. Reopening on an `
                                + `unknown ledger state is the one thing this refusal exists to prevent. `
                                + `Try again, and if it persists the order is the thing to look at.`,
                            'DealID',
                        ),
                    ],
                };
            }

            const order = deal.OrderID_Object;
            const orderStatus = order?.Status ?? null;
            if (orderStatus && IsBooked(orderStatus)) {
                return {
                    ...empty,
                    Issues: [
                        issue(
                            'deal',
                            `This deal cannot be reopened: order ${order?.OrderNumber ?? '(unnumbered)'} has `
                                + `booked, so the ledger has already moved. Reopening would edit a deal whose `
                                + `order can no longer be edited. What to do about the order is an orders `
                                + `decision — resolve it there first, then reopen this deal.`,
                            'DealID',
                        ),
                    ],
                };
            }

            await db.BeginTransaction();
            transactionOpen = true;

            /**
             * ── SAME MECHANISM AS THE CLOSE, AND FOR A THIRD REASON BESIDES THE DUPLICATE ROW ────────
             *
             * This hand-wrote its event and then moved the stage, so a reopen that named a `StageID` got
             * two rows exactly as the close did. It also invoked the stage-DEFAULTS writer without meaning
             * to: the save re-derived `Probability` from the arriving stage, AFTER the event above had
             * stamped the value being left behind. The reopen's own provenance row disagreed with the deal
             * it described, and nothing was comparing the two.
             *
             * A declared transition answers both — one row, and the defaults writer stands down because
             * the probability on a reopened deal is a human's judgement, not the pipeline's default.
             */
            // The loss trail is read BEFORE the fields are cleared below, and folded into the one
            // event that survives the reopen. See the clearing block for why it is cleared at all.
            const lossTrail = lossTrailFor(deal);
            deal.DeclareTransition('Reopen', `REOPENED: ${input.Reason.trim()}${lossTrail}`);

            deal.DealStatusTypeID = target.ID;

            /**
             * THE PRIOR STAGE, DERIVED WHEN THE CALLER DID NOT NAME ONE — DN-18.
             *
             * `input.StageID` stays an override: a caller who knows where the deal should land says so.
             * Absent that, the close event says where it came from, and restoring it is what makes
             * `OrderStatusOnEntry` fire so the order is asked to come back. A status-only close left the
             * stage where it was, so this resolves to the stage the deal is already in and nothing fires.
             */
            const undone = await this.closeEventBeingUndone(deal.ID, provider, user);
            const landing = this.reopenLanding(input.StageID ?? null, undone, deal.PipelineStageID ?? null);
            const landingStage = landing.StageID;
            const stageMoves = landing.StageMoves;
            if (landingStage) {
                deal.PipelineStageID = landingStage;
            } else if (landing.ClearsStage) {
                deal.PipelineStageID = null;
                // The stageless deal took the closing stage's category at the close, and the event keeps
                // no prior one. "Closed" on an open deal is wrong in every case, so it is cleared.
                deal.ForecastCategoryTypeID = null;
            }

            /**
             * THE FIGURES THE CLOSE OVERWROTE (bc-aidp-next-golive#345). The close writes 100 or 0 and,
             * when it lands in a closing stage, that stage's forecast category. The declared transition
             * keeps the stage defaults off here too, so the reopen puts them back itself: the probability
             * from the close event's stamp, and the forecast category from the stage the deal returns to.
             * The category is only taken when the stage actually moves; a deal that stays where it is
             * keeps the category it has.
             */
            deal.Probability = this.reopenProbability(undone, deal.Probability ?? null);
            if (stageMoves && landingStage) {
                const landingRow = await readStage(landingStage, provider, user);
                if (landingRow?.ForecastCategoryTypeID) {
                    deal.ForecastCategoryTypeID = landingRow.ForecastCategoryTypeID;
                }
            }
            // The close stamps describe a close that is no longer in effect; clearing them keeps every
            // rollup that tests `ClosedAt IS NOT NULL` honest. The event above preserves the history
            // (docs/DECISIONS.md D-CF8).
            deal.ClosedAt = null;
            deal.ClosedByUserID = null;
            deal.ActualCloseDate = null;
            // `ContractID` stays on the deal on purpose: the next close reuses that contract and decides
            // whether to refresh it (#278).

            /**
             * THE LOSS REASON IS A CLOSE STAMP TOO, and leaving it behind was not harmless
             * (bc-aidp-next-golive#205).
             *
             * It stayed set on a REOPENED deal, which is wrong twice over. The form shows "LOSS REASON"
             * on a deal that is Open -- a deal that has not been lost does not have a reason for being
             * lost. And `validateClose` then read `input.LossReasonID ?? deal.LossReasonID`, so the stale
             * value SATISFIED the next close: measured on this host, a deal closed Lost with a reason,
             * reopened, then closed Lost again supplying NO reason succeeded silently and re-used
             * `Price`. golive#205 asks that "Lost should require a loss reason" and `close-deal.CD8`
             * asserts the refusal -- both were quietly bypassed for the whole life of the deal after
             * its first loss.
             *
             * ── WHY THE TRAIL IS WRITTEN BEFORE CLEARING ───────────────────────────────────────────
             *
             * `DealStageEvent` has no loss columns and record-change tracking captured nothing for
             * this field on this host, so clearing it alone would destroy the reason outright rather
             * than move it. The reopen event is where this app already keeps close context -- the
             * close writes its routing outcome there the same way -- so the reason goes into that one
             * append-only row first, and only then leaves the header.
             *
             * ── AND `LossNotes` DELIBERATELY STAYS ─────────────────────────────────────────────────
             *
             * The symmetry is tempting and wrong. `close-lock.ts` keeps `LossNotes` -- and only
             * `LossNotes` -- editable on a locked lost deal, and says what it is for: *"Notes are the
             * channel for corrections."* Clearing it would destroy the one thing this app explicitly
             * invites a rep to write after a close.
             *
             * With golive#224 merged that turns actively perverse: the workspace reopen saves an
             * in-progress note first, precisely because losing typed work is the bug that fixes, and
             * this would then null it -- leaving the text only in an event the rep never sees. Two
             * correct changes combining into the silent loss both were written against.
             *
             * The bypass argument does not rescue it either. `validate()` reads the caller's
             * `LossNotes` only (#400), so a stale note on the row cannot satisfy a `RequiresNotes`
             * reason; clearing here would cost a rep their text and buy nothing.
             *
             * The reason earned its clearing on evidence -- a measured, silent validation bypass on a
             * field a rep cannot correct by hand because it is frozen. Free text they can overwrite is
             * not the same case.
             */
            deal.LossReasonID = null;

            // The save has to write the very row the lock protects, so it runs with the lock suspended
            // — scoped to this call and self-restoring.
            const saved = await deal.BeginReopen(() => deal.Save());
            if (!saved) {
                throw new Error(`the deal could not be saved: ${deal.LatestResult?.CompleteMessage ?? 'unknown error'}`);
            }

            await db.CommitTransaction();
            transactionOpen = false;

            await writeTimelineActivity(
                deal.ID,
                'Deal reopened',
                `Reason: ${input.Reason.trim()}${lossTrail}`,
                new Date(),
                provider,
                user,
            );

            // The reopen SUCCEEDS even when the order could not come back with it, and says what did
            // not happen rather than failing (D-OS1).
            //
            // THE ORIGINAL REASON GIVEN HERE WAS WRONG, and it is worth recording why. This said the
            // order "sits at `Voided`, which orders treats as terminal", so a reopen into a stage
            // asking for `Quoted` was expected to be refused and warn. Orders says otherwise, by its
            // own API: `TRANSITIONS.Voided` is `['Draft', 'Quoted']`, so `IsTerminal('Voided')` is
            // FALSE and both moves are allowed -- `Confirmed` is the terminal one. Measured against
            // the built package, not inferred.
            //
            // So the refusal this comment predicted never happens, and the case it described is not
            // the case that bites. What bit was the opposite: a stage that declares NOTHING asks the
            // order for nothing, so a voided order stayed voided in silence. `recoverOrderOnReopen`
            // in `DealEntityServer` now returns it to `Draft`, and these Issues remain the channel for
            // anything that still cannot move.
            return {
                Success: true,
                Issues: orderStatusIssues(deal),
                Unlocked: true,
                // Appended by the save under the declaration above, so read from the deal afterwards.
                DealStageEventID: deal.LastStageEventID,
            };
        } catch (err) {
            if (transactionOpen) {
                try {
                    await (provider as unknown as DatabaseProviderBase).RollbackTransaction();
                } catch (rollbackErr) {
                    LogError(`Sales.ReopenDeal: rollback failed: ${rollbackErr}`);
                }
            }
            LogError(`Sales.ReopenDeal failed: ${err}`);
            return { ...empty, Issues: [issue('deal', `The deal could not be reopened: ${err}`)] };
        }
    }

    private async resolveTarget(
        statusID: string,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<{ ID: string; LocksDeal: boolean } | null> {
        if (!GUID_SHAPE.test(statusID)) {
            return null;
        }
        const engine = SalesEngineBase.Instance;
        if (await engine.EnsurePropertyLoaded('_DealStatusTypes', user, provider)) {
            const cached = engine.DealStatusTypeById(statusID);
            return cached ? { ID: String(cached.ID), LocksDeal: cached.LocksDeal === true } : null;
        }
        const view = provider as unknown as IRunViewProvider;
        const r = await view.RunView(
            {
                EntityName: DEAL_STATUS_ENTITY,
                ExtraFilter: `ID = '${statusID}'`,
                ResultType: 'simple',
                Fields: ['ID', 'LocksDeal'],
            },
            user,
        );
        const row = (r.Results ?? [])[0] as { ID: string; LocksDeal?: boolean } | undefined;
        return r.Success && row ? { ID: String(row.ID), LocksDeal: row.LocksDeal === true } : null;
    }

    /**
     * The stage a deal was in before it was closed, from the append-only log.
     *
     * ── WHY THE OPERATION DERIVES THIS AND THE WORKSPACE DOES NOT SUPPLY IT ─────────────────────────
     *
     * DN-18. The story says a reopened deal returns to its prior stage; `DealStageEvent.FromStageID`
     * records exactly that, and `input.StageID` already existed. The only missing piece was that nobody
     * sent it — so nothing ever re-entered a stage, `OrderStatusOnEntry` never fired, and a reopened deal
     * sat pointing at a `Voided` order with nothing on screen saying so.
     *
     * Deriving it HERE rather than in the workspace keeps `input.StageID` an override instead of a
     * requirement, and means an agent, an importer and an API caller get the same restoration a rep does.
     * That is the same write-path principle as the deal number, the company stamp, the owner stamp and the
     * embedded order: if the rule is the app's, the server owns it.
     *
     * ── WHICH EVENT, AND BY FLAG RATHER THAN BY NAME ────────────────────────────────────────────────
     *
     * The most recent event whose `ToDealStatusTypeID` carries `LocksDeal` — the closing transition. Read
     * as a set of status ids first because `RunView` cannot join, and selected by the flag so a pipeline
     * calling its winning stage "Signed" and its status "Booked" is unaffected (§3).
     *
     * A deal closed more than once has several such events; `ChangedAt DESC` takes the last one, which is
     * the close being undone.
     *
     * ── THE TWO CASES THAT MAKE THIS CORRECT RATHER THAN CONVENIENT ─────────────────────────────────
     *
     *   · **A stage-moving close** stamped `FromStageID` = the stage before the close and `ToStageID` = the
     *     closing stage. Restoring `FromStageID` moves the stage back, so the order-status writer fires
     *     through the existing mechanism and the order follows — or refuses, and says so.
     *   · **A status-only close** (no `ClosingStageID`) never moved the stage, so the event holds
     *     `FromStageID === ToStageID`. Restoring it assigns the stage the deal is already in, the writer's
     *     own comparison finds no move, and NOTHING fires. There is nothing to restore and nothing
     *     happens — which is the behaviour that has to hold for this to be safe, and it holds without a
     *     special case.
     *
     * Returns null when there is no close event to read — a deal closed by SQL, an import that wrote no
     * provenance, or a log that was never written. The reopen then leaves the stage alone rather than
     * guessing, which is the same answer as "the caller sent no StageID" and needs no extra branch.
     *
     * ── AND THE PROBABILITY THE CLOSE LEFT BEHIND (bc-aidp-next-golive#345) ───────────────────────────
     *
     * The close now writes 100 or 0, so a reopen that kept the deal's probability would leave a reopened
     * deal at 100. The same event stamped the pre-close value in `ProbabilityAtTransition`; the reopen
     * restores it, which is what "the reopen keeps the probability a human set" (`CD16`) means once the
     * close no longer leaves it in place.
     */
    private async closeEventBeingUndone(
        dealID: string,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<{ FromStageID: string | null; ProbabilityAtTransition: number | null } | null> {
        if (!dealID || !GUID_SHAPE.test(dealID)) {
            return null;
        }
        const view = provider as unknown as IRunViewProvider;
        const engine = SalesEngineBase.Instance;
        let ids: string[];
        if (await engine.EnsurePropertyLoaded('_DealStatusTypes', user, provider)) {
            ids = engine.LockingDealStatusTypes.map((s) => String(s.ID)).filter(Boolean);
        } else {
            const locking = await view.RunView(
                {
                    EntityName: DEAL_STATUS_ENTITY,
                    ExtraFilter: 'LocksDeal = 1',
                    ResultType: 'simple',
                    Fields: ['ID'],
                },
                user,
            );
            if (!locking.Success) {
                return null;
            }
            ids = (locking.Results ?? [])
                .map((r) => String((r as { ID: string }).ID))
                .filter(Boolean);
        }
        if (ids.length === 0) {
            return null;   // nothing in this host's vocabulary locks a deal, so nothing closed it
        }

        const quoted = ids.map((id) => `'${id}'`).join(', ');
        const events = await view.RunView(
            {
                EntityName: STAGE_EVENT_ENTITY,
                ExtraFilter: `DealID = '${dealID}' AND ToDealStatusTypeID IN (${quoted})`,
                OrderBy: 'ChangedAt DESC',
                ResultType: 'simple',
                Fields: ['FromStageID', 'ProbabilityAtTransition', 'ChangedAt'],
            },
            user,
        );
        if (!events.Success) {
            return null;
        }
        const row = (events.Results ?? [])[0] as
            | { FromStageID?: string | null; ProbabilityAtTransition?: number | null }
            | undefined;
        if (!row) {
            return null;
        }
        return {
            FromStageID: row.FromStageID ? String(row.FromStageID) : null,
            ProbabilityAtTransition: row.ProbabilityAtTransition ?? null,
        };
    }

    /**
     * Where a reopened deal lands: the stage the caller named, else the stage the close event left.
     *
     * A close event whose `FromStageID` is NULL records a deal that had NO stage before the close; the
     * close moved it into the outcome's stage. That is told apart from "no close event found" (`undone`
     * null), and the reopen clears the stage so the deal goes back to "No stage set" rather than staying
     * open in the closing stage.
     */
    private reopenLanding(
        requestedStageID: string | null,
        undone: { FromStageID: string | null } | null,
        currentStageID: string | null,
    ): { StageID: string | null; StageMoves: boolean; ClearsStage: boolean } {
        const stageID = requestedStageID ?? undone?.FromStageID ?? null;
        if (stageID) {
            return {
                StageID: stageID,
                StageMoves: stageID.toLowerCase() !== (currentStageID ?? '').toLowerCase(),
                ClearsStage: false,
            };
        }
        const clears = !!undone && !!currentStageID;
        return { StageID: null, StageMoves: clears, ClearsStage: clears };
    }

    /**
     * The probability a reopened deal takes: the close event's pre-close stamp, NULL included, so a deal
     * that had no probability before the close goes back to none rather than keeping the close's 100 or
     * 0 (#275). With no close event found there is nothing to restore, and the deal keeps what it has.
     */
    private reopenProbability(
        undone: { ProbabilityAtTransition: number | null } | null,
        currentProbability: number | null,
    ): number | null {
        return undone ? undone.ProbabilityAtTransition : currentProbability;
    }

    /** The default landing status — chosen by the `IsOpen` FLAG, never by a status name. */
    private async firstOpenStatus(
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<{ ID: string; LocksDeal: boolean } | null> {
        const engine = SalesEngineBase.Instance;
        if (await engine.EnsurePropertyLoaded('_DealStatusTypes', user, provider)) {
            const first = engine.OpenDealStatusTypes[0];
            return first ? { ID: String(first.ID), LocksDeal: first.LocksDeal === true } : null;
        }
        const view = provider as unknown as IRunViewProvider;
        const r = await view.RunView(
            {
                EntityName: DEAL_STATUS_ENTITY,
                ExtraFilter: 'IsOpen = 1 AND IsActive = 1',
                OrderBy: 'DisplayRank ASC',
                ResultType: 'simple',
                Fields: ['ID', 'LocksDeal'],
            },
            user,
        );
        const row = (r.Results ?? [])[0] as { ID: string; LocksDeal?: boolean } | undefined;
        return r.Success && row ? { ID: String(row.ID), LocksDeal: row.LocksDeal === true } : null;
    }
}

/**
 * `Sales.CorrectCloseDate` — audited, transactional post-close correction of `ActualCloseDate`
 * (and optional `ExecutionDate`) without reopening the deal (golive#515, #571).
 *
 * Runs the deal update and the append-only `DealStageEvent` (carrying the required `Reason`) inside
 * one transaction so a failed audit row rolls back the date change.
 */
@RegisterClass(BaseRemotableOperation, 'Sales.CorrectCloseDate')
export class CorrectCloseDateOperation extends SalesCorrectCloseDateOperationBase {
    protected async InternalExecute(
        input: SalesCorrectCloseDateInput,
        contextUser?: UserInfo,
        provider?: IMetadataProvider,
    ): Promise<SalesCorrectCloseDateOutput> {
        const empty: SalesCorrectCloseDateOutput = {
            Success: false,
            Issues: [],
            DealStageEventID: null,
        };
        const user = contextUser;
        if (!user) {
            return { ...empty, Issues: [issue('deal', 'A signed-in user is required to correct a close date.')] };
        }
        if (!provider) {
            return { ...empty, Issues: [issue('deal', 'No metadata provider available.')] };
        }
        if (!input?.DealID || !GUID_SHAPE.test(input.DealID)) {
            return { ...empty, Issues: [issue('deal', 'A valid DealID is required.')] };
        }
        const reason = input.Reason?.trim() ?? '';
        if (!reason) {
            return { ...empty, Issues: [issue('deal', 'A reason is required to correct a close date.')] };
        }
        if (!CanCorrectDealCloseDate(user)) {
            return {
                ...empty,
                Issues: [issue('deal', 'Only a Sales Admin or Finance user can change Actual Close Date on a closed deal.')],
            };
        }

        const deal = await provider.GetEntityObject<DealEntityServer>(DEAL_ENTITY, user);
        if (!(await deal.Load(input.DealID))) {
            return { ...empty, Issues: [issue('deal', `Deal ${input.DealID} was not found.`)] };
        }

        await BusinessTimeZoneEngine.Instance.Config(false, user, provider);
        const today = BusinessTimeZoneEngine.Instance.Today(deal.CompanyID ?? undefined);
        const check = ValidateCloseDate(input.ActualCloseDate, today, true);
        if (!check.Valid || !check.NormalizedDay) {
            return { ...empty, Issues: [issue('deal', check.Error ?? 'Close date is invalid.')] };
        }

        const db = provider as unknown as DatabaseProviderBase;
        let transactionOpen = false;
        try {
            await db.BeginTransaction();
            transactionOpen = true;

            deal.ActualCloseDate = FromCalendarDay(check.NormalizedDay);
            if (input.ExecutionDate !== undefined) {
                const execTrimmed = input.ExecutionDate?.trim() ?? '';
                deal.ExecutionDate = execTrimmed ? FromCalendarDay(execTrimmed) : null;
            }

            const saved = await deal.BeginCloseDateCorrection(reason, () => deal.Save());
            if (!saved) {
                throw new Error(deal.LatestResult?.CompleteMessage?.trim() || 'the deal could not be saved.');
            }

            await db.CommitTransaction();
            transactionOpen = false;

            const issues: SalesCloseIssue[] = [...orderStatusIssues(deal)];
            if (check.PriorMonthWarning) {
                issues.push(issue('deal', check.PriorMonthWarning, 'warning'));
            }
            return {
                Success: true,
                Issues: issues,
                DealStageEventID: deal.LastStageEventID,
            };
        } catch (err) {
            if (transactionOpen) {
                try {
                    await db.RollbackTransaction();
                } catch (rollbackErr) {
                    LogError(`Sales.CorrectCloseDate: rollback failed: ${rollbackErr}`);
                }
            }
            const msg = err instanceof Error ? err.message : String(err);
            LogError(`Sales.CorrectCloseDate failed: ${msg}`);
            return { ...empty, Issues: [issue('deal', `The close date could not be updated: ${msg}`)] };
        }
    }
}
