/**
 * @fileoverview `DealEntityServer` — the rules that need a database, on the one path every write takes.
 *
 * WHAT CHANGED, AND WHY THIS FILE GOT MUCH SMALLER. A deal is not one row, and until MJ v6 this class
 * had to compose the tree itself: transient `Lines` / `PaymentSchedule` arrays, a deletion queue, a
 * re-sequencer, and a `Save()` override that walked header → deletions → children inside an explicit
 * `BeginTransaction` / `CommitTransaction`. All of that is now **Related Record Collections** —
 * declared in metadata, generated onto `mjBizAppsSalesDealEntity`, and executed by MJ's
 * `EntitySavePlan` inside one `EntityTransactionScope`. The framework does header-before-children and
 * deletions-before-inserts because those orderings are inherent to the problem, not to this app.
 *
 * Deleting a hand-rolled implementation in favour of the framework's is only worth it when the
 * framework's is at least as careful. It is: `RelatedRecordCollection.Load()` throws on a failed read
 * AND refuses to load over unsaved children, which is the same "a failed load and an empty collection
 * must never look alike" contract the hand-written `LoadLines` documented — plus a guard against a
 * stray reload discarding work mid-edit, which the hand-written one did not have.
 *
 * WHAT REMAINS HERE IS EXACTLY WHAT NEEDS A DATABASE:
 *   - `DealNumber` — a gap-free counter taken from a locked row, inside the save's transaction.
 *   - The OWNER STAMP — `Deal.OwnerEmployeeID` derived from the `DealTeamMember` carrying the owner
 *     role, resolved from `DealRole.IsOwnerRole` rather than from any role name.
 *   - The STAGE-EVENT APPEND (D-BD2). A stage move, or a close or reopen declared through
 *     {@link DealEntityServer.DeclareTransition}, appends one `DealStageEvent` stamping
 *     `AmountAtTransition` and `ProbabilityAtTransition`, inside the save's transaction — see
 *     {@link DealEntityServer.saveWithinScope}.
 *
 * WHAT THIS FILE MUST NEVER DO. Arithmetic on money. No summing lines into `Amount`, no applying
 * `RequestedDiscountPct`, no checking that the payment schedule adds up. `Amount` is a cached answer
 * from `Orders.PreviewOrder` carrying its own provenance; the signed figures on a line are
 * transcriptions.
 *
 * The form-shaped rules are NOT here — they are on {@link DealEntity} in `sales-entities`, which this
 * class extends, so they run in the browser as well as on the server. Extending `DealEntity` rather
 * than the generated entity is load-bearing: extend the generated one and every rule in that file
 * silently stops applying on the server.
 *
 *   - The CLOSE LOCK (S4). Once the deal's status carries `DealStatusType.LocksDeal = 1`, the header
 *     (except Description / NextStep), its lines, its instalments and its team are immutable, and
 *     reopening goes through `Sales.ReopenDeal`, which records a reason.
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import {
    BaseEntity,
    BaseEntityResult,
    DatabaseProviderBase,
    EntityDeleteOptions,
    EntityPermissionType,
    EntitySaveOptions,
    IMetadataProvider,
    IRunViewProvider,
    LogError,
    type RemoteOpServerContext,
} from '@memberjunction/core';
import { createHash } from 'node:crypto';

import { RegisterClass, UUIDsEqual } from '@memberjunction/global';
import { BusinessTimeZoneEngine, FromCalendarDay, ToCalendarDay } from '@mj-biz-apps/common-entities';
// ORDERS' OWN RULE, imported rather than restated. `CanTransition` is the same function
// `OrderEntityServer.passesStatusTransition()` consults, so a refusal here and a refusal there cannot
// disagree — and the reason string the warning carries is orders' wording, not this app's guess at it.
import {
    CanTransition,
    IsBooked,
    IsEditable,
    type mjBizAppsOrdersOrderHeaderEntity,
    type OrderStatus,
} from '@mj-biz-apps/orders-entities';
import {
    AlreadyWonRefusal,
    CanCorrectDealCloseDate,
    DealCloseStampFields,
    DealFieldsEditableWhileLocked,
    DealFieldLabel,
    DealEntity,
    DEAL_ORDER_PRICED_FIELDS,
    DealOrderPricedEditRefusal,
    JoinLabels,
    SalesEngineBase,
    ValidateCloseDate,
    type mjBizAppsSalesDealStageEventEntity,
} from '@mj-biz-apps/sales-entities';

import { SALES_SCHEMA, getNextDealNumber } from './SequenceService.js';
import { FindUnansweredSubscriptionLines } from './subscription-choice.js';
import { OrdersIsInstalled } from './orders-availability.js';
import { CheckTeamGraphRoleRules } from './team-role-rules.js';
import { VetoReader } from './veto-reader.js';
import { RunWhileDeletingDealOrder } from './deal-delete-scope.js';
import { PipelineDefaultTermMonths, PlanCommercialDefaults } from './deal-commercial-defaults.js';
import {
    DealDeleteRefusal,
    DeleteDealChildRows,
    ReadDealDeleteFacts,
    type DealDeleteSubject,
} from './deal-delete.js';

const DEAL_ENTITY = 'MJ_BizApps_Sales: Deals';

/**
 * A status write that crosses the lock boundary, and therefore is a close or a reopen.
 *
 * `PriorStatusID` is kept so the save can put the field back before persisting the caller's other
 * edits -- see the note at the detection site for why that ordering is the whole design.
 */
interface StatusTransitionPlanFields {
    TargetStatusID: string;
    PriorStatusID: string | null;
    /** Whether the TARGET status is a loss. Carried on the plan because the status row was already
     *  read to decide the plan at all, and the pre-flight refusal below needs it. */
    TargetIsLost: boolean;
}

/**
 * A transition that will actually RUN — the only shape `runStatusTransition` accepts.
 *
 * Split out so the narrowing is the COMPILER'S job rather than a claim made 200 lines away. That
 * method chooses its operation with a ternary on `Kind === 'Close'`, so anything which is not a Close
 * takes the REOPEN branch; an `Unreadable` plan arriving there would reopen a deal on a status nobody
 * could read. It cannot arrive today, because the save refuses it near the top — but nothing at the
 * point of use said so, and a fourth `Kind` added later would have inherited the reopen branch in
 * silence. Now it fails to compile instead.
 */
type ActionableStatusTransition = StatusTransitionPlanFields & { Kind: 'Close' | 'Reopen' };

/**
 * `Unreadable` is not a transition: the target status row could not be read, so no safe answer exists
 * and the save is refused rather than guessed either way.
 */
type UnreadableStatusTransition = StatusTransitionPlanFields & { Kind: 'Unreadable' };

/**
 * `PriorMissing` is not a transition either: the target locks, but the status the deal points at now
 * has no row, so nothing can say whether the deal was already closed. Running a close on it could
 * derive a second contract and order from a deal that has them, so the save is refused.
 */
type PriorMissingStatusTransition = StatusTransitionPlanFields & { Kind: 'PriorMissing' };

type StatusTransitionPlan =
    | ActionableStatusTransition
    | UnreadableStatusTransition
    | PriorMissingStatusTransition;
const PIPELINE_COMPANY_ENTITY = 'MJ_BizApps_Sales: Pipeline Companies';
const DEAL_STATUS_ENTITY = 'MJ_BizApps_Sales: Deal Status Types';
const SALES_ACCOUNT_ENTITY = 'MJ_BizApps_Sales: Sales Accounts';
const SALES_CONTACT_ENTITY = 'MJ_BizApps_Sales: Sales Contacts';
const ORGANIZATION_ENTITY = 'MJ_BizApps_Common: Organizations';
const PERSON_ENTITY = 'MJ_BizApps_Common: People';
const GUID_SHAPE = /^[0-9a-fA-F-]{36}$/;

/** A party this save writes onto the deal, checked for existence before anything is written. */
interface PartyCheck {
    EntityName: string;
    /** The Common entity the sales row extends (IsA): its ID is the party's ID. */
    ParentEntityName: string;
    ID: string;
    Label: 'customer' | 'primary contact' | 'billing contact';
}

/** Why a supplied party was refused: the sales row is missing but its parent exists, or neither does. */
type MissingParty = PartyCheck & { NotSetUp: boolean };

/**
 * Accounting's two currency entities — READ, never written, and never assumed present.
 *
 * `mj-app.json` already declares `mj-bizapps-accounting` as a dependency, so naming them is not a new
 * coupling; the deal workspace reads the same profile entity for the fiscal year start. Every read
 * below is still gated on metadata, because sales is built to run standalone and a host without
 * accounting must create deals exactly as it does today.
 */
const ACCOUNTING_COMPANY_PROFILE_ENTITY = 'MJ_BizApps_Accounting: Accounting Company Profiles';
const CURRENCY_ENTITY = 'MJ_BizApps_Accounting: Currencies';

/**
 * The currency a deal falls back to when its selling company names none.
 *
 * A CODE, NOT AN ID, deliberately. The seeded USD row has a stable GUID in accounting's own metadata,
 * and hardcoding it here would put a second app in charge of another app's primary key — correct until
 * the day someone reseeds that table. A code is the stable fact; the id is looked up like any other.
 */
const FALLBACK_CURRENCY_CODE = 'USD';

/** The one column the accounting-profile lookup selects. `NOT NULL` on the table, so a hit carries one. */
interface AccountingCompanyCurrencyRow {
    FunctionalCurrencyCode: string | null;
}

/** The one column the currency lookup selects. */
interface CurrencyIDRow {
    ID: string;
}

/** The one column the pipeline-company link lookup selects; only whether a row exists matters. */
interface PipelineCompanyLinkRow {
    ID: string;
}

const STAGE_ENTITY = 'MJ_BizApps_Sales: Pipeline Stages';
const PIPELINE_ENTITY = 'MJ_BizApps_Sales: Pipelines';
const ORDER_HEADER_ENTITY = 'MJ_BizApps_Orders: Order Headers';

/** The columns the order lookup selects for the amount cache. */
interface OrderTotalRow {
    TotalGross: number | null;
    /** Orders' recurring totals (golive #485). Absent on a host whose orders release predates them. */
    RecurringMonthlyTotal?: number | null;
    RecurringAnnualTotal?: number | null;
}

/** Orders' recurring totals and the deal columns each is copied to (golive #485). */
const ORDER_RECURRING_COPIES = [
    { Order: 'RecurringMonthlyTotal', Deal: 'MRR' },
    { Order: 'RecurringAnnualTotal', Deal: 'ARR' },
] as const;

/** A finite number from a decimal column, or null. See the note in `refreshAmountFromOrder`. */
function finiteOrNull(raw: unknown): number | null {
    if (raw === null || raw === undefined) return null;
    const n = Number(raw);
    return Number.isFinite(n) ? n : null;
}

/** What the stage lookup selects for the order rule: the status it names, and the stage's own status. */
interface StageOrderStatusRow {
    OrderStatusOnEntry: string | null;
    DealStatusTypeID: string | null;
}

/**
 * What the stage lookup selects to check the stage against the deal's pipeline.
 *
 * `Pipeline` is the stage view's virtual name column, taken in the same read as the id so the refusal
 * can say which pipeline the stage actually belongs to. Naming it costs nothing here and saves the
 * reader a lookup they would otherwise have to do by hand.
 */
interface StagePipelineRow {
    Name: string | null;
    PipelineID: string | null;
    Pipeline: string | null;
}

/**
 * What entering a stage asks of the deal's order — resolved before the transaction, applied inside it.
 *
 * A plan exists ONLY when there is something to do: the stage actually changed, and the new stage names
 * a status. Everything else is `null`, so the ordinary save path is untouched by this feature.
 */
/**
 * What a stage says a deal's forecast fields should become on entry.
 *
 * `null` on either field is a real answer — a stage that states no probability leaves the deal's at null
 * rather than inventing one — so this carries the values rather than a "should apply" flag.
 */
interface StageDefaultsPlan {
    Probability: number | null;
    ForecastCategoryTypeID: string | null;
    /**
     * The status the stage declares. `PipelineStage.DealStatusTypeID` is seeded on every stage — the open
     * ones by `@lookup:…Code=OPEN` — and the pipeline board already reads it as authoritative when it
     * derives `IsClosing`. So the column exists for this, is populated, and has a consumer; this makes the
     * write path agree with the reader.
     */
    DealStatusTypeID: string | null;
}

/** One row's dirty-tracking baseline, captured before `super.Save()`. See `captureSavedState`. */
interface SavedStateSnapshot {
    Row: BaseEntity;
    OldValues: { Name: string; OldValue: unknown }[];
}

interface StageOrderPlan {
    StageID: string;
    Target: OrderStatus;
}

/**
 * What this save's party edits ask of an existing order's bill-to (#319) — resolved before the
 * transaction from the deal's persisted values, applied inside it.
 *
 * `Previous` is what the deal billed before this save: the order is only moved when it still bills
 * that, so a bill-to finance set by hand is left alone. A side whose value did not change is `null`
 * and is never written.
 */
interface OrderBillToPlan {
    Person: { Previous: string | null; Next: string | null } | null;
    Organization: { Previous: string | null; Next: string | null } | null;
}

/**
 * Orders' `KeepPartyOrganization`, which only newer orders-entities builds carry. Those builds clear an
 * unchanged bill-to organization when the person is replaced and it is the previous person's employer;
 * older ones never clear it, so the call is made when the method exists and skipped when it does not.
 */
type PartyOrganizationKeeper = {
    KeepPartyOrganization?: (field: 'BillToOrganizationID' | 'ShipToOrganizationID') => void;
};

/**
 * Keeps the order's bill-to organization through a replacement of its person. Without it, newer orders
 * builds clear an organization that is the previous person's employer — usually the deal's account —
 * and stamp the new person's employer in its place.
 */
function keepBillToOrganization(order: mjBizAppsOrdersOrderHeaderEntity): void {
    const keeper = order as mjBizAppsOrdersOrderHeaderEntity & PartyOrganizationKeeper;
    if (typeof keeper.KeepPartyOrganization === 'function') {
        keeper.KeepPartyOrganization('BillToOrganizationID');
    }
}

/** Names the parties a bill-to warning is about, in the deal's own terms. */
function describeBillToSides(
    person: OrderBillToPlan['Person'],
    organization: OrderBillToPlan['Organization'],
): string {
    if (person && organization) {
        return 'bill-to contact and account';
    }
    return person ? 'bill-to contact' : 'account';
}

/**
 * The persisted state a deal held on the way OUT of a stage — what `DealStageEvent` records.
 *
 * A snapshot rather than a read at write time, because by then `super.Save()` has overwritten the
 * values. See {@link DealEntityServer.planStageEvent}.
 */
/**
 * The kinds of governed transition a remote operation can declare. Both are transactional acts that own
 * their own provenance — `Sales.CloseDeal` and `Sales.ReopenDeal`. An ordinary stage move declares
 * nothing; it is detected, not announced.
 */
export type DealTransitionKind = 'Close' | 'Reopen';

interface DeclaredTransition {
    Kind: DealTransitionKind;
    Note: string | null;
}

interface StageMoveSnapshot {
    StageID: string | null;
    StatusID: string | null;
    Amount: number | null;
    /**
     * Whether {@link Amount} came from the orders engine, as of the moment BEFORE this transition.
     *
     * Read from `OldValue` for the same reason the amount is: the stamp describes what the deal was worth
     * and where that figure came from on the way OUT, not what it acquired by arriving.
     */
    AmountIsComputed: boolean | null;
    Probability: number | null;
}

@RegisterClass(BaseEntity, DEAL_ENTITY)
export class DealEntityServer extends DealEntity {
    /**
     * Async validation always runs on this path. The base class defaults to skipping it; a deal that
     * carries a whole graph of children is exactly the case where you want it, and silently skipping
     * validation on the one code path every write takes would defeat the point of putting rules here.
     */
    public override get DefaultSkipAsyncValidation(): boolean {
        return false;
    }

    /**
     * Prepares the deal, then hands the whole graph to the framework.
     *
     * ── THIS METHOD RUNS EXACTLY ONCE PER SAVE, COMPOSITE OR NOT. ──
     *
     * That is a guarantee of MJ's, not an accident of ours, and it is worth knowing why because it used
     * to be false. When a deal has children, `BaseEntity.Save()` builds a save plan and routes to
     * `saveGraph`, which opens the transaction and executes every node — **the root included** — through
     * the private `BaseEntity.saveAsGraphNode`, which calls `_InnerSave` directly:
     *
     *     SaveSelfOnly: (entity, opts) => entity.saveAsGraphNode(opts)
     *
     * `_InnerSave` is BELOW this override, so the graph never re-enters `Save()`. Preparation therefore
     * happens once by construction, on the only call there is, and a childless deal (which never builds
     * a plan at all) takes the same single path.
     *
     * ── DO NOT RE-ADD A GRAPH-NODE GUARD ──
     *
     * Until MJ `47ff71d68b` the graph executed the root by calling this record's public `Save()` again
     * with `EntitySaveOptions.IsGraphNodeSave` set, so this method DID run twice and needed an early
     * return to stay idempotent. MJ deleted that flag deliberately — *"so application code cannot skip
     * companions by passing a public flag"* — and made the node path private. There is no successor
     * property and none is wanted: the re-entrancy the guard defended against no longer happens.
     *
     * `EntitySaveOptions.SkipRelatedCollections` is NOT that successor. It suppresses the caller's own
     * collections on the way in (orders' `OrderEntityServer` uses it to hold its lines back until the
     * header has a key); it says nothing about who is calling. Reaching for it here would skip the
     * deal's lines and team entirely.
     *
     * ── WHERE THE S4 STAGE-EVENT APPEND HAS TO GO (this changed too) ──
     *
     * `DealStageEvent` is append-only provenance, so a rolled-back save must not leave an event behind
     * claiming a transition that did not happen — the append has to be inside the same transaction as
     * the write. The old answer was "put it in the `IsGraphNodeSave` branch", because that branch ran
     * inside the graph's transaction. **That branch is gone, and code placed here now runs BEFORE the
     * graph opens anything.**
     *
     * The mechanism that still works is the one {@link DealEntityServer.saveWithinScope} uses: open a
     * scope with `BeginEntityTransaction()`, do the work, then call `super.Save(options)` inside it. The
     * graph's own scope JOINS an ambient transaction rather than opening a second one, so the append and
     * every row in the graph commit or roll back together.
     *
     * **That append now exists** (D-BD2) and shares its scope with two other jobs. `saveWithinScope` is
     * where the ordering between them is decided and is the only place this class opens a transaction.
     */
    public override async Save(options?: EntitySaveOptions): Promise<boolean> {
        /**
         * ── A DECLARATION GOVERNS ONE SAVE, AND EVERY EXIT IS A SAVE ENDING ──────────────
         *
         * The clear used to sit near the end of the body, and three guards return BEFORE it: the
         * close-lock refusal, the owner-stamp refusal, and a failure resolving the server-maintained
         * stamps. A caller that declared a transition and was then REFUSED kept the declaration, and
         * the next save of that same object inherited it — stage defaults suppressed, and the previous
         * note stamped onto an unrelated event. `SD40` measured exactly that: the note survived a
         * refusal and landed on the following edit's event.
         *
         * `finally` rather than a fourth clear at each guard, because the bug was a missing clear on a
         * path somebody added later, and a fourth one would only postpone the same mistake to the fifth
         * exit. This shape cannot be got wrong by adding a return.
         *
         * It runs AFTER the body, so the declaration is still standing while `saveWithinScope` consumes
         * it — which is the one ordering constraint here.
         */
        try {
            return await this.saveDeclared(options);
        } finally {
            /**
             * A SAVE THAT DID NOT COMMIT GIVES THE CALLER THEIR STATUS BACK, on every exit.
             *
             * The status was reverted so the close lock and `super.Save()` would not write it. When the
             * save then fails (`super.Save()` returning false, or a throw rolled back in
             * `saveWithinScope`), nothing was written, and a clean status would make the retry skip the
             * close and report success. Here rather than at each `return false`, like the clears below.
             * A transition that fails AFTER the commit keeps today's behaviour: the row moved, so the
             * object is resynced to it rather than re-dirtied.
             */
            if (!this._committed && this._revertedStatusTarget) {
                this.Set('DealStatusTypeID', this._revertedStatusTarget);
            }
            this._declaredTransition = null;
            this._revertedStatusTarget = null;
        }
    }

    private async saveDeclared(options?: EntitySaveOptions): Promise<boolean> {
        // Per-save, so a caller reading them after `Save()` sees this save's warnings and not the last
        // one's. Cleared before the close lock can return early — an abandoned save has no warnings.
        this._orderStatusWarnings.length = 0;
        this._ownerStampWarnings.length = 0;
        this._orderJustProvisioned = false;
        this._lockedAtSave = false;
        this._lastStageEventID = null;
        this._committed = false;

        /**
         * THE STATUS FIELD DRIVES THE CLOSE AND THE REOPEN (bc-aidp-next-golive#205).
         *
         * "The deal entity server should run the existing close and reopen flows when a save moves the
         * status into or out of a locking status."
         *
         * ── IT RUNS BEFORE THE CLOSE LOCK, AND THAT ORDERING IS THE WHOLE THING ─────────────────
         *
         * `close-deal.CD27` measured what happens otherwise. A reopen is a status write on a deal that
         * IS locked, so the lock below sees `DealStatusTypeID` dirty, finds it outside the
         * editable-while-locked set, and refuses — before anything has had the chance to notice the
         * write was a reopen. The close half worked and the reopen half could not, which is precisely
         * the defect golive#205 reported, reintroduced one layer up.
         *
         * ── WHY THE STATUS IS PUT BACK ─────────────────────────────────────────────────────────
         *
         * `Sales.CloseDeal` loads its OWN copy of this deal and saves it. If this save also wrote the
         * status, the two would race over one row and whichever landed second would win. So the field is
         * reverted to what is on disk, the ordinary save below persists every OTHER edit the caller
         * made, and the flow then runs against the committed row. A caller who set the status and three
         * other fields gets all four, in an order that cannot lose any of them.
         *
         * Reverting is also what leaves the close lock doing its real job instead of being bypassed: by
         * the time it runs the status is clean, so a locked deal still refuses every frozen field.
         * DealStatusTypeID stays OUT of `DEAL_FIELDS_EDITABLE_WHILE_LOCKED` for the same reason — the
         * field is reachable through the flow, never by writing it.
         */
        const transition = await this.planStatusTransition();

        /**
         * REFUSED BEFORE THE REVERT, and the order is the whole of why the retry works.
         *
         * The revert below exists so the close lock and `super.Save()` do not write a status the
         * transition is about to move. On this path nothing downstream runs at all, so reverting would
         * serve nothing — and it would cost the one thing this message asks for. A reverted field is
         * CLEAN, so a caller who reads "try again" and re-saves the same object gets
         * `planStatusTransition() === null` on `!field?.Dirty`: no close, the other edits commit, and
         * `Save()` returns true. Leaving it dirty means the retry reads the status again, which is
         * exactly what a transient failure needs.
         */
        if (transition?.Kind === 'Unreadable') {
            return this.refuseSave(
                'The deal status could not be read, so this save cannot tell whether it closes the ' +
                    'deal. Nothing was changed. Try again, and if it persists check that the Deal ' +
                    'Status Types list is readable.',
            );
        }

        if (transition?.Kind === 'PriorMissing') {
            return this.refuseSave(
                `This deal's current status (${transition.PriorStatusID}) no longer exists, so whether ` +
                    'the deal is already closed cannot be told. Nothing was changed. Set the status to ' +
                    'an open one first, then close the deal.',
            );
        }

        if (transition) {
            this._revertedStatusTarget = transition.TargetStatusID;
            this.Set('DealStatusTypeID', transition.PriorStatusID);
        }

        /**
         * A CLOSE THAT CANNOT RUN IS REFUSED BEFORE ANYTHING IS WRITTEN.
         *
         * The transition runs AFTER `super.Save()`, against the committed row, because it loads its own
         * copy of this deal and the two would otherwise race. That ordering has a cost: a caller who
         * sets the status AND three other fields, and whose close then fails, has those three fields on
         * disk and an open deal. The save reports false, so nothing is silent, but it is a partial
         * apply.
         *
         * Closing as lost with no loss reason is the one case worth spending a check to avoid, because
         * it is not an edge: `LossReasonID` is a column on this deal, a form or an importer can set the
         * status without it, and the close then refuses every time — deterministically, for a reason
         * known right here, before a single row moves. Catching it up front turns a partial apply into
         * a clean refusal for the case most likely to hit one.
         *
         * THE PREDICATE IS THE OPERATION'S OWN, and deliberately no wider: `CloseDealOperation.validate`
         * refuses `IsLost` with no `LossReasonID`, and this asks the same question of the same two
         * values. It does NOT duplicate the rest of that validation — whether the chosen reason demands
         * notes needs the loss-reason row, which is a read this path should not be making, and that one
         * stays downstream with the others.
         */
        if (transition?.Kind === 'Close' && transition.TargetIsLost && !this.LossReasonID) {
            return this.refuseSave(
                'A loss reason is required to close a deal as lost. Set LossReasonID alongside the ' +
                'status, or close the deal through Sales.CloseDeal.',
            );
        }

        // Authorized Sales Admin / Finance users may correct `ActualCloseDate` on an already-closed
        // deal without reopening it (golive#515, #571). `ClosedAt` and `ClosedByUserID` stay immutable.
        const closeDateCorrection = await this.planCloseDateCorrection();
        if (closeDateCorrection?.Refusal) {
            return this.refuseSave(closeDateCorrection.Refusal);
        }
        const allowActualCloseDate = closeDateCorrection !== null;

        /**
         * THE CLOSE STAMPS ARE WRITTEN BY THE CLOSE AND THE REOPEN, AND BY NOTHING ELSE (#252).
         *
         * Refused on an OPEN deal too, which the lock below cannot do: it only looks at deals that are
         * already closed. Runs before it so a refused save costs nothing, and so the message names the
         * stamp rather than the lock.
         */
        const stampRefusal = this.closeStampEditRefusal(allowActualCloseDate);
        if (stampRefusal) {
            const wonRefusal = await this.staleWonSaveRefusal();
            return this.refuseSave(wonRefusal ?? stampRefusal);
        }

        // Amount, MRR and ARR are copied from the order once the deal has products (golive #485).
        const pricedRefusal = this.orderPricedEditRefusal();
        if (pricedRefusal) {
            return this.refuseSave(pricedRefusal);
        }

        /**
         * THE CLOSE LOCK (L-17, master plan §7.3) — enforced HERE and nowhere else.
         *
         * Once a deal enters a status where `DealStatusType.LocksDeal = 1` it is the provenance of a
         * contract and an order, and editing it retroactively falsifies both. Putting the check in the
         * entity server rather than the UI is the whole point: an Action, an agent and a raw
         * `BaseEntity.Save()` all hit the same wall.
         *
         * IT RUNS ONCE PER SAVE, and that is now structural rather than something this code arranges:
         * MJ executes graph nodes through a private path that never re-enters this override, so there is
         * exactly one call to be on. A composite deal and a childless one take the same single path.
         *
         * Runs BEFORE any transaction opens: a refused save should cost nothing.
         */
        if (this.IsSaved && !this._reopenInProgress) {
            const refusal = await this.checkCloseLock(transition?.Kind === 'Reopen', allowActualCloseDate);
            if (refusal) {
                return this.refuseSave(refusal);
            }
        }

        /**
         * THE OWNER STAMP IS NOT A FIELD ANYONE MAY SET (S-US1: "cannot be edited directly").
         *
         * Refused here, beside the close lock, and for the same reason it is: the UI already hides the
         * field, and a rule that only the UI enforces is not a rule. Runs before the stamps below so a
         * refused save costs nothing.
         */
        await this.overrideSuppliedOwnerStamp();

        /**
         * Before the stamps, for the reason the owner refusal is: a refused save should cost nothing.
         * This one reads, so it is not free -- but one lookup is still cheaper than a transaction that
         * is going to be rolled back, and cheaper than the wrong forecast numbers it prevents.
         */
        /**
         * FAIL CLOSED, AND SAY WHICH FAILURE IT WAS.
         *
         * The check reads, so it can fail for reasons that have nothing to do with the deal — a
         * dropped connection, a provider error. This REFUSES the save when that happens, rather than
         * letting it through on the grounds that nothing was proven wrong.
         *
         * That is the right way round here because the thing being guarded is not cosmetic: a deal
         * saved with a stage from another pipeline has `applyStageDefaults` take that stage's
         * Probability, ForecastCategoryTypeID and DealStatusTypeID, so the forecast numbers come from
         * a pipeline the deal does not belong to. A save refused in error is retried; a forecast
         * quietly rewritten from the wrong pipeline is found a quarter later, if at all.
         *
         * The cost is bounded by the same early return the check uses: it only runs when the save
         * MOVES the stage or the pipeline, so an ordinary edit to a closed or legacy deal cannot be
         * refused by a lookup that failed. And the message names the lookup rather than the deal, so
         * a transient failure reads as a transient failure instead of as "your stage is wrong".
         */
        let stageRefusal: string | null;
        try {
            stageRefusal = await this.stageBelongsToPipelineRefusal();
        } catch (err) {
            return this.refuseSave(`could not check the stage against the pipeline: ${err}`);
        }
        if (stageRefusal) {
            return this.refuseSave(stageRefusal);
        }

        /**
         * A CUSTOMER OR CONTACT THAT NO LONGER EXISTS IS REFUSED BY NAME, BEFORE THE ORDER IS BUILT.
         *
         * The embedded order is saved first in the graph and takes its bill-to from this deal, so a
         * missing customer otherwise fails on the ORDER's foreign key, with a SQL error naming
         * `FK_OrderHeader_BillToOrganization` rather than the stale selection that caused it.
         */
        const partyRefusal = await this.missingPartyRefusal();
        if (partyRefusal) {
            return this.refuseSave(partyRefusal);
        }

        let teamRoleRefusal: string | null;
        try {
            teamRoleRefusal = await this.teamRoleRulesRefusal();
        } catch (err) {
            return this.refuseSave(`could not check the deal's team against role rules: ${err}`);
        }
        if (teamRoleRefusal) {
            return this.refuseSave(teamRoleRefusal);
        }

        let companyRefusal: string | null;
        try {
            companyRefusal = await this.companyLinkedToPipelineRefusal();
        } catch (err) {
            return this.refuseSave(`could not check the company against the pipeline: ${err}`);
        }
        if (companyRefusal) {
            return this.refuseSave(companyRefusal);
        }

        try {
            await this.stampOwnerFromTeam();
        } catch (err) {
            return this.refuseSave(`could not resolve a server-maintained stamp: ${err}`);
        }

        /**
         * AFTER the company check, because the company is what decides the currency, and OUTSIDE the
         * try above, because this one may not refuse a save. See {@link defaultCurrencyOnCreate}.
         *
         * The term and start date fill the same way (golive #486): only when empty, never on a locked
         * deal, never refusing the save. See `deal-commercial-defaults.ts`.
         */
        await this.defaultCurrencyOnCreate();
        await this.defaultEmptyTermAndStart();
        this.defaultCreationDateOnCreate();

        /**
         * AFTER the company check, deliberately — and NOT AT ALL on a locked deal.
         *
         * The lock check above has already run, so `_lockedAtSave` is trustworthy here. A locked deal
         * that reaches this point is one making a PERMITTED edit (Description, NextStep), and permitted
         * does not mean "and also create an order for it": a closed deal's order is either already there
         * or was never going to be, and minting one now rewrites `Deal.OrderID` on a row whose whole
         * purpose is to be the frozen record of what was agreed.
         *
         * A legacy closed deal therefore keeps its NULL OrderID. That is the honest outcome — SD24 gives
         * it one the moment it is legitimately reopened and saved, which is the path that is allowed to
         * change it.
         */
        if (!this._lockedAtSave && !(await this.isBornClosedWithoutOrder())) {
            this.provisionEmbeddedOrder();
        }

        /**
         * After provisioning, for the same reason as the currency default: it reads the order the deal
         * now has, and it may not refuse a save.
         */
        if (!this._lockedAtSave) {
            await this.moveDraftOrderDateToToday();
        }

        /**
         * WHAT THIS STAGE CHANGE ASKS OF THE ORDER (S-US5) — resolved here, applied inside the
         * transaction.
         *
         * BESIDE `provisionEmbeddedOrder()`, not inside it. Provisioning happens once, on creation;
         * this happens on every stage change for the rest of the deal's life. Folding them together
         * would tie a rule about movement to a rule about birth.
         *
         * The READ happens before any transaction opens, for the same reason the close lock does: it is
         * one lookup, and work that might not be needed should not lengthen a critical section.
         */
        const stageOrder = this._lockedAtSave ? null : await this.planStageOrderStatus();

        /**
         * AND WHAT A CHANGED CONTACT OR ACCOUNT ASKS OF THE ORDER'S BILL-TO (#319).
         *
         * Provisioning stamps the bill-to once, so without this a deal whose billing contact changed
         * after its order existed kept billing the old person. Not on a locked deal: a closed deal's
         * order is the record of what was sold, and the close lock already refuses these fields there.
         */
        const orderBillTo = this.planOrderBillTo();

        /**
         * AND WHAT IT OWES THE APPEND-ONLY LOG — snapshotted here, for the same reason.
         *
         * Two features arrived at this hook within a day of each other: the stage-order writer (D-OS1)
         * and `DealStageEvent` provenance on an ordinary move (D-BD2). They key on the SAME trigger,
         * `PipelineStageID` changing, and each opened its own `BeginEntityTransaction`. Merging them as
         * two sibling scope-openers would have produced a save that took whichever branch was written
         * last and silently skipped the other — the routing line was the merge conflict, and resolving
         * it textually would have shipped exactly that bug.
         *
         * So there is one scope now, and {@link saveWithinScope} owns the ORDERING, which is the part
         * that actually matters and the part neither branch could state alone.
         */
        const stageMove = this.planStageEvent();

        /**
         * AND WHETHER THE AMOUNT CACHE COULD HAVE MOVED — a DIFFERENT trigger from the other three.
         *
         * The other three key on the stage changing. `Deal.Amount` keys on the ORDER changing, because
         * that is what it caches: a rep adding a line does not touch the stage, and an amount that only
         * refreshed on stage moves would be stale for exactly the action that changes it most.
         *
         * Drift caused by someone else — finance editing the order directly, which S-US5 explicitly
         * allows — is deliberately NOT chased here. That is what `AmountSourceHash` is for: a surface
         * holding the order can recompute the fingerprint and say so. Polling the order on
         * every unrelated deal save would be a read per keystroke for a guarantee the hash already gives.
         */
        const order = this.OrderID_Object;
        /**
         * Lined deals (`AmountIsComputed`) re-read TotalGross on every save so a line edit made through
         * the related grid still lands on the header the next time the deal is saved.
         *
         * ── AND THE BOOTSTRAP, WHICH THAT SET COULD NOT REACH ───────────────────────────────────────
         *
         * `AmountIsComputed` is what `refreshAmountFromOrder` STAMPS once it has cached a figure, so a
         * deal that has never had one is false — and the three tests above are then all false for it
         * forever. Adding a product through the line dialog saves the ORDER, not the deal, so by the
         * time anything saves the deal the order is clean and nothing triggers. Measured: an order with
         * `TotalGross` 229 against a deal reading `Amount` NULL, and no save could move it.
         *
         * `Amount === null` is the bootstrap, and it is keyed on the cause — a deal with an order and no
         * cached figure at all — rather than on a comparison that would poll. It costs one read per save
         * for exactly that state and stops the moment a figure is cached, because `AmountIsComputed`
         * then carries it.
         *
         * IT DOES NOT REINTRODUCE POLLING, which the note above rejects for good reason. A header-only
         * deal with a typed amount has `Amount` non-null and is never read; one with no amount yet reads
         * an order whose `TotalGross` is NULL — SUM over no rows — and `refreshAmountFromOrder` returns
         * without touching a column. Drift caused by someone editing the order directly is still not
         * chased here; that is still what `AmountSourceHash` is for.
         */
        /**
         * ── AND THE TESTS SPLIT BY WHAT THEY ACTUALLY NEED ──────────────────────────────────────────
         *
         * `OrderID_Object` is the IN-MEMORY embedded order — `__embeddedOrder.Value` — which is null
         * unless something in this session loaded or ensured it. A plain save arriving from the form
         * has no order object at all, so an `!!order &&` prefix short-circuits the whole guard before
         * any other test is reached.
         *
         * That is why the note above ("lined deals re-read TotalGross on every save") did not hold: it
         * was true only when the order happened to be in memory, which is not most saves. Measured — a
         * deal saved at 00:32:43 against its order updated at 00:33:08, with `Amount` still NULL.
         *
         * `refreshAmountFromOrder` needs only `this.OrderID`; it runs its own view. So the dirtiness
         * tests, which genuinely require the object, stay behind it — and the state tests, which only
         * need the deal's own columns, ask the FK instead.
         */
        /**
         * ── AND NEVER ON A LOCKED DEAL (#351) ───────────────────────────────────────────────────────
         *
         * `refreshAmountFromOrder` writes `Amount` with raw SQL, past the entity and so past the close
         * lock. A closed deal's amount is what was agreed at close, so a permitted edit (Description,
         * NextStep) must not re-copy an order total that moved since. Gated on `_lockedAtSave` like the
         * stage writers below; the close and the reopen both save while the persisted status is open,
         * so they still refresh.
         */
        /**
         * ── AND ON EVERY CLOSE AND REOPEN, TYPED AMOUNT OR NOT (#643) ───────────────────────────────
         *
         * A typed amount (`AmountIsComputed` false, `Amount` non-null) on a deal whose lines were edited
         * from the order form matches none of the tests above, so it closed with the typed figure and
         * the lock then froze it. The close is the last save before that freeze, so it reads the order
         * once. A status write (`transition`) and `Sales.CloseDeal` / `Sales.ReopenDeal`
         * (`_declaredTransition`) are the two ways a save says it closes or reopens. This is one read per
         * close or reopen, not polling: an ordinary save is unaffected. A header-only deal keeps its typed
         * figure, because `refreshAmountFromOrder` leaves the columns alone when the order has no total.
         * The status-write reopen's own save is still locked, so it does not refresh; the
         * `Sales.ReopenDeal` save it runs does.
         */
        const closesOrReopens = transition !== null || this._declaredTransition !== null;
        const amountMayHaveMoved = !this._lockedAtSave && (
            (!!order && (order.Dirty || order.Lines.Dirty))
            || (!!this.OrderID && (this.AmountIsComputed === true || this.Amount === null || closesOrReopens)));

        // The stage's forecast defaults, on the same trigger as the three above. Read here, applied
        // inside the scope, for the same reason the others are: work that might not be needed should not
        // lengthen a critical section.
        /**
         * NEITHER STAGE WRITER RUNS ON A LOCKED DEAL. The stage cannot legitimately move on one — the
         * closing transition itself is the save where the status is still OPEN in the database, so it
         * passes the lock and reaches here with `_lockedAtSave === false`. Anything that gets here WITH
         * the flag set is a permitted edit to a frozen deal, and re-deriving its probability or re-
         * stamping its order from the closing stage would be exactly the corruption the lock exists to
         * stop.
         */
        /**
         * AND NEITHER RUNS ON A DECLARED TRANSITION. See `DeclareTransition`: a close's probability and a
         * reopen's are the caller's considered figures, already stamped onto the event, and re-deriving
         * them from the arriving stage is how a reopen came to disagree with its own provenance row.
         */
        const stageDefaults =
            this._lockedAtSave || this._declaredTransition ? null : await this.planStageDefaults();

        // Nothing to number: an existing deal, or one that already has a number. A number is only ever
        // assigned once — it appears in contracts, orders and people's email, so re-saving a deal must
        // never renumber it.
        /**
         * ── COMPUTED ONCE, BECAUSE SPLITTING IT ACROSS THE ARMS GOT IT WRONG ──────────────────
         *
         * The arms below route on NUMBERING — "has this deal already got a number" — and the status
         * default is a question about CREATION. Those are not the same question, and treating them as
         * one hard-coded the default OFF for the exact case the early-return guard was written to cover.
         *
         * A create that supplies its own `DealNumber` — an importer does precisely this — is not
         * saved, so it still needs a status; but `this.IsSaved || this.DealNumber` is truthy, so it took
         * the first arm and got `needsStatusDefault: false`. The guard term in `saveWithinScope` says in
         * its own comment that it exists so such a create "would not take the fast path and land NULL
         * again", and the caller then guaranteed it landed NULL anyway. The term and its caller
         * contradicted each other, and the importer was the case that lost.
         *
         * `!this.IsSaved` is the whole test: an update never needs a default (it either has a status or
         * the rep cleared it deliberately — SD37), and every create does unless one was supplied.
         */
        const needsStatusDefault = !this.IsSaved && !this.DealStatusTypeID;

        // Staged BEFORE the save so the roster row travels in the same transaction, and so
        // `stampOwnerFromTeam()` derives the stamp from it rather than being told the answer.
        await this.seedOwnerOnCreate();

        const saved = this.IsSaved || this.DealNumber
            ? await this.saveWithinScope(options, {
                  stageOrder, orderBillTo, stageMove, stageDefaults, amountMayHaveMoved, assignNumber: false,
                  needsStatusDefault,
              })
            : await this.saveWithinScope(options, {
                  stageOrder, orderBillTo, stageMove, stageDefaults, amountMayHaveMoved, assignNumber: true,
                  needsStatusDefault,
              });

        // The declaration is cleared by the `finally` in `Save()` above, which covers this exit and the
        // three guards that return before ever reaching here. The clear that used to live on this line
        // covered only this one.

        if (!saved) {
            this.explainOrderProvisioningFailure();
            return false;
        }

        /**
         * Everything else is ON DISK by now; the transition runs against that committed row.
         *
         * SO A TRANSITION THAT FAILS HERE LEAVES THE CALLER'S OTHER EDITS COMMITTED. The save returns
         * false and the operation's own issues say why, but the fields that were not the status have
         * already been written. That is the price of running the close against a committed row instead
         * of racing the operation's own copy of this deal, and the close's own work is still
         * transactional within itself — a half-done close is not among the outcomes.
         *
         * The one case common enough to be worth pre-empting is refused above, before anything is
         * written. What is left here is a close that failed for a reason this path could not have known
         * in advance: a downstream route declining, a loss reason that demands notes, a contract or
         * order write failing.
         */
        /**
         * NO `Kind` CHECK IS NEEDED HERE, and that is the point rather than an omission.
         *
         * `runStatusTransition` accepts only `ActionableStatusTransition`, and the `Unreadable`
         * refusal above is an early `return`, so the compiler has already narrowed `transition` to
         * `Close | Reopen` by this line — adding a guard here is rejected as a comparison with no
         * overlap. The invariant the reader used to have to carry is now held by the type.
         */
        if (transition) {
            return this.runStatusTransition(transition);
        }
        if (closeDateCorrection && !closeDateCorrection.Refusal) {
            try {
                await this.recordCloseDateCorrection(closeDateCorrection);
            } catch (err) {
                const msg = err instanceof Error ? err.message : String(err);
                LogError(`DealEntityServer: close date correction audit failed on deal ${this.ID}: ${msg}`);
                return this.refuseSave(`Close date audit event could not be recorded: ${msg}`);
            }
        }
        return true;
    }

    /**
     * Is this save a status move into or out of a locking status, and therefore a close or a reopen?
     *
     * Null in every ordinary case. The cheap half comes first, so a save that does not touch the status
     * costs no status lookups at all — this runs on every save, and most saves do not touch it.
     *
     * A DECLARED transition returns null: `Sales.CloseDeal` and `Sales.ReopenDeal` announce themselves
     * before saving, and that IS the flow running. Without this term, the operation's own save would
     * re-enter the flow it is already executing.
     *
     * Creation returns null too. A deal born closed has no transition to have run, and the opening
     * default (`needsStatusDefault`) would otherwise read as one.
     */
    private async planStatusTransition(): Promise<StatusTransitionPlan | null> {
        const field = this.GetFieldByName('DealStatusTypeID');
        const target = this.DealStatusTypeID;
        if (!this.IsSaved || this._declaredTransition || !field?.Dirty || !target) {
            return null;
        }
        const priorID = (field.OldValue as string | null) ?? null;
        const targetFlags = await this.readStatusLockFlags(target);

        /**
         * AN UNREADABLE TARGET STATUS REFUSES THE SAVE. It does not close, and it does not proceed.
         *
         * `readStatusLockFlags` fails closed — `LocksDeal: true` — which is right for the lock and
         * exactly wrong here: read as "the target closes the deal", a blip on this one row would run a
         * full close on a save that asked for nothing of the kind. Guessing the other way is no better;
         * a status that really does lock would then be written with no close behind it, which is the
         * defect golive#205 was filed about.
         *
         * So neither guess is taken. This is the same instinct `planStageDefaults` already states for
         * its own read — "Unreadable is treated as do not derive" — and the cost is the same shape: a
         * rep retries one save, instead of a deal closing that nobody asked to close.
         */
        if (!targetFlags.Read) {
            return { Kind: 'Unreadable', TargetStatusID: target, PriorStatusID: priorID, TargetIsLost: false };
        }

        const priorFlags = priorID ? await this.readStatusLockFlags(priorID) : null;

        /**
         * A PRIOR STATUS WITH NO ROW IS NOT A LOCKING ONE HERE, and cannot be closed from.
         *
         * `checkCloseLock` treats that deal as locked, but this reads it as NOT locking on purpose: that
         * is what lets a save move it to an open status as an ordinary write, which is the repair path
         * for an orphaned status. Read as locking, that move would plan a Reopen instead.
         *
         * Moving it to a LOCKING status is refused. Nothing says whether the deal was already closed,
         * and a close run on one that was would derive a second contract and order.
         */
        if (priorFlags?.Absent && targetFlags.LocksDeal) {
            return { Kind: 'PriorMissing', TargetStatusID: target, PriorStatusID: priorID, TargetIsLost: false };
        }
        const priorLocks = priorFlags?.LocksDeal ?? false;

        if (targetFlags.LocksDeal && !priorLocks) {
            return {
                Kind: 'Close', TargetStatusID: target, PriorStatusID: priorID,
                TargetIsLost: targetFlags.IsLost,
            };
        }
        if (priorLocks && !targetFlags.LocksDeal) {
            return {
                Kind: 'Reopen', TargetStatusID: target, PriorStatusID: priorID,
                TargetIsLost: targetFlags.IsLost,
            };
        }
        // Won -> Lost, or Open -> On Hold. Neither crosses the lock boundary, so neither is a close or
        // a reopen, and the ordinary rules above already decided whether it was allowed.
        return null;
    }

    /**
     * Run the close or the reopen that the caller's status write asked for.
     *
     * WHY THE OPERATIONS AND NOT A COPY OF THEIR WORK. A close writes a stage event, creates a contract
     * and two finance tasks for a won B2B deal, and voids the order for a lost one; a reopen undoes the
     * stamps and returns the order. All of it already exists, is transactional, and is pinned by the
     * `close-deal` checks. Reimplementing any of it here would be a second copy of the most
     * consequential code in this app.
     *
     * IMPORTED LAZILY because `CloseDealOperation` imports this class, so a top-level import would be a
     * cycle. The module system caches it, so this costs nothing after the first transition in a process.
     *
     * A LOST CLOSE STILL NEEDS ITS LOSS REASON, and a caller who set the status without one gets the
     * operation's own refusal rather than a second, vaguer one from here. `LossReasonID` and `LossNotes`
     * are columns on this deal, so an importer that sets them alongside the status has supplied
     * everything the close needs -- which is the case #205 is about.
     */
    private async runStatusTransition(plan: ActionableStatusTransition): Promise<boolean> {
        const { CloseDealOperation, ReopenDealOperation } = await import('./CloseDealOperation.js');
        const context: RemoteOpServerContext = {
            provider: this.ProviderToUse as unknown as IMetadataProvider,
            user: this.ContextCurrentUser,
            emitProgress: () => undefined,
        };

        const result =
            plan.Kind === 'Close'
                ? await new CloseDealOperation().ExecuteServer(
                      {
                          DealID: this.ID,
                          DealStatusTypeID: plan.TargetStatusID,
                          LossReasonID: this.LossReasonID ?? null,
                          LossNotes: this.LossNotes ?? null,
                      },
                      context,
                  )
                : await new ReopenDealOperation().ExecuteServer(
                      {
                          DealID: this.ID,
                          // #205: "No reopen reason is required." One is still RECORDED, because 7.3
                          // wants undoing a lock to be explainable and the operation refuses a blank.
                          Reason: 'Reopened by setting the deal status back to an open status.',
                          DealStatusTypeID: plan.TargetStatusID,
                      },
                      context,
                  );

        const output = result.Output as { Success?: boolean; Issues?: { Message: string }[] } | undefined;
        const issues = output?.Issues ?? [];
        if (!result.Success || output?.Success === false) {
            // The other edits ARE committed; only the transition failed. Reloading leaves this object
            // agreeing with the row rather than holding a status the database never accepted.
            await this.Load(this.ID);
            const reasons = issues.length > 0
                ? issues.map((i) => i.Message)
                : result.ErrorMessage
                  ? [result.ErrorMessage]
                  : [];
            // Names BOTH halves. "The save failed" is as wrong as "it worked": the caller's field
            // edits are on disk and only the status did not move, and a caller who cannot tell the
            // difference will either re-send edits that already landed or assume a close that never
            // happened.
            return this.reportPostSaveFailure(
                `Your edits to this deal were saved, but the ${plan.Kind.toLowerCase()} did not ` +
                `complete, so its status is unchanged. Set the status again once this is resolved:`,
                reasons,
            );
        }

        // The operation saved its own copy of this row. Without this, the caller keeps an object whose
        // stamps, stage and status all predate the close it just triggered.
        await this.Load(this.ID);
        return true;
    }

    /* ── STAGE PROVENANCE ─────────────────────────────────────────────────────────────────────────
     *
     * Deliberately its own block, and deliberately not folded into `provisionEmbeddedOrder` or the
     * numbering path. These are three unrelated jobs that happen to share a save, and keeping them
     * separate is what makes the next merge here a merge rather than an archaeology exercise.
     */

    /**
     * The snapshot an ordinary stage move owes the append-only log, or null when the deal did not move.
     *
     * ── THE PERSISTED VALUES, read before the save overwrites them ──
     *
     * `OldValue` is what is on disk, which is the only thing that makes a transition detectable — the
     * same discipline the close lock uses when it asks whether the deal was ALREADY locked rather than
     * whether it is about to be.
     *
     * ── THE STAMPS COME FROM THE PRIOR VALUES, NOT THE NEW ONES ──
     *
     * That is the whole point of the table. A board drag applies the target stage's probability default,
     * so reading the current value here would record the number the deal acquired by ARRIVING rather
     * than the one it held on the way out — and every velocity report built on it would be quietly
     * wrong.
     *
     * A brand-new deal has no prior stage and owes no event: `priorStageID` is null, so it is not a
     * MOVE. It is a birth, and `DealStageEvent` is a log of movement.
     */
    private planStageEvent(): StageMoveSnapshot | null {
        /**
         * A DEAL BEING CREATED OWES NO EVENT, and `OldValue === null` is not a reliable way to ask.
         *
         * The deal workspace's `NewDeal()` preselected a pipeline and its first stage; the rep then
         * picked the stage they actually wanted. That is TWO assignments before the first save, so the
         * first becomes `OldValue` and the guard below saw a "transition" from a stage the deal was never
         * in — and wrote it into an append-only log, where it cannot be corrected afterwards.
         *
         * `IsSaved` is the question that holds however many times the field was touched. `DealStageEvent`
         * is a log of MOVEMENT, and nothing has moved until there is a row to move from.
         */
        if (!this.IsSaved) {
            return null;
        }

        const priorStageID = (this.GetFieldByName('PipelineStageID')?.OldValue as string | null) ?? null;
        /**
         * COMPARED CASE-INSENSITIVELY, like every other id comparison in this class.
         *
         * `planStageOrderStatus` and `planStageDefaults` both lowercase before comparing; this one did
         * not. SQL Server hands back uppercase GUIDs and client code generates lowercase, so a caller
         * that normalised its ids — an importer, an Action, anything round-tripping through JSON — got a
         * SELF-TRANSITION recorded: an append-only row saying the deal moved from a stage to itself.
         * Three writers on one trigger and only two of them agreed on how to compare a key.
         */
        const stageMoved =
            priorStageID !== null &&
            priorStageID.toLowerCase() !== String(this.PipelineStageID ?? '').toLowerCase();

        /**
         * A DECLARED TRANSITION IS OWED AN EVENT WHETHER OR NOT THE STAGE MOVED.
         *
         * `Sales.CloseDeal` without a `ClosingStageID` changes the STATUS only, and that is still the most
         * consequential thing that ever happens to a deal. It owes a row. This is the case that made the
         * close operation hand-write its own event, and writing it here instead is what removes the second
         * row for the case where the stage DID move.
         */
        if (!stageMoved && !this._declaredTransition) {
            return null;
        }
        return {
            StageID: priorStageID,
            StatusID: (this.GetFieldByName('DealStatusTypeID')?.OldValue as string | null) ?? null,
            Amount: (this.GetFieldByName('Amount')?.OldValue as number | null) ?? null,
            AmountIsComputed:
                (this.GetFieldByName('AmountIsComputed')?.OldValue as boolean | null | undefined) ?? null,
            Probability: (this.GetFieldByName('Probability')?.OldValue as number | null) ?? null,
        };
    }

    /**
     * The ONE place a save opens a transaction, and the one place the ordering is decided.
     *
     * Four jobs share this scope, and each has a reason to be where it is:
     *
     * 1. **The deal number**, BEFORE the header is written — `DealNumber` carries a filtered UNIQUE
     *    index, and assigning it afterwards would mean a second write to a row already visible. The
     *    transaction is what keeps the counter gap-free: `spAssignNextDealNumber` increments a locked
     *    row, so a save that then fails must roll the increment back.
     * 2. **The order status**, BEFORE the header is written, because an unsaved order is INSERTED in the
     *    target status rather than created and then moved — one row, one state, no history of a status
     *    it was never really in.
     * 3. **The stage event**, AFTER, because it is provenance for a move that has actually happened.
     *    An event for a save that then failed is worse than no event: it is a claim about history.
     * 4. **The `Deal.Amount` cache**, LAST, because `OrderHeader.TotalGross` is trigger-maintained and
     *    only reflects this save's lines once they are written. Its trigger is the ORDER changing rather
     *    than the stage, which is why the caller decides separately whether it runs.
     *
     * **BOTH-OR-NEITHER, ACROSS ALL THREE.** A moved deal with no event is a hole in an append-only
     * log. A numbered deal that does not exist consumes a number nobody can account for. And a stage
     * change visible while the order it moved is not would be a worse outcome than either alone.
     *
     * `BeginEntityTransaction` JOINS an ambient transaction rather than opening a second, so a caller
     * already in one — `Sales.CloseDeal`, or an integration check — gets a savepoint and everything
     * still settles together.
     *
     * **A save with nothing to do here takes no transaction at all** (see the caller). The overwhelming
     * majority of deal saves are edits to a field nobody is watching, and wrapping those in a scope
     * would be a cost paid on every keystroke for a guarantee they do not need.
     */
    private async saveWithinScope(
        options: EntitySaveOptions | undefined,
        work: {
            stageOrder: StageOrderPlan | null;
            orderBillTo: OrderBillToPlan | null;
            stageMove: StageMoveSnapshot | null;
            stageDefaults: StageDefaultsPlan | null;
            amountMayHaveMoved: boolean;
            assignNumber: boolean;
            needsStatusDefault: boolean;
        },
    ): Promise<boolean> {
        if (
            !work.assignNumber &&
            !work.stageOrder &&
            !work.orderBillTo &&
            !work.stageMove &&
            !work.stageDefaults &&
            !work.amountMayHaveMoved &&
            // Without this term a create that supplied its own DealNumber and touched no stage would take
            // the fast path and land NULL again -- the exact gap this closes, through the one door left open.
            !work.needsStatusDefault
        ) {
            this._committed = await super.Save(options);
            return this._committed;
        }

        const provider = this.ProviderToUse as unknown as DatabaseProviderBase;
        if (!provider?.BeginEntityTransaction) {
            throw new Error(
                'DealEntityServer.Save: the provider cannot open a transaction, so a deal number, an order ' +
                'status and a stage event cannot be written atomically. This class is server-only — it must ' +
                'run against a database provider.',
            );
        }

        const scope = await provider.BeginEntityTransaction();
        let snapshot: SavedStateSnapshot[] = [];
        try {
            if (work.assignNumber) {
                this.DealNumber = await getNextDealNumber(
                    this.ContextCurrentUser,
                    this.ProviderToUse as unknown as IMetadataProvider,
                );
            }
            /**
             * BEFORE the order status and before the save, because these are columns on the DEAL and the
             * save is what persists them. The order-status writer talks to another app's record and the
             * stage event is appended afterwards; this one has to be in place by the time `super.Save`
             * runs or it writes nothing.
             */
            if (work.stageDefaults) {
                this.applyStageDefaults(work.stageDefaults);
            }
            /**
             * AFTER the stage defaults, and the order is load-bearing rather than tidy.
             *
             * `applyStageDefaults` decides whether to take the stage's status by asking
             * `callerSuppliedValue`, and on a CREATE that question is only "is there a value". Setting a
             * fallback first would therefore look exactly like a rep's own choice and suppress the
             * stage's legitimate opening status for good. Running last means this fills only what the
             * stage could not: a deal with no stage, or one whose stage declares a status that locks.
             */
            if (work.needsStatusDefault && !this.DealStatusTypeID) {
                this.DealStatusTypeID = await this.defaultOpeningStatusID();
            }
            await this.applyOrderWork(work.orderBillTo, work.stageOrder);

            snapshot = this.captureSavedState();
            const saved = await super.Save(options);
            if (!saved) {
                await scope.Rollback();
                this.restoreSavedState(snapshot);
                /**
                 * ── THE NUMBER GOES BACK TOO, OR THE DEAL BECOMES UNSAVEABLE ────────────────────────
                 *
                 * `DealNumber` was drawn from the sequence INSIDE this scope. The rollback returns the
                 * counter, but the value stayed on the in-memory record — and `Save()` decides whether to
                 * draw one by asking `this.IsSaved || this.DealNumber`. So the retry took the
                 * `assignNumber: false` branch and re-inserted a number the sequence had already
                 * re-issued to somebody else.
                 *
                 * The deal was then unsaveable for the life of the tab, and the error named a unique index
                 * on DealNumber rather than whatever had actually failed the first time — so the rep saw a
                 * duplicate-key message about a field they had never touched.
                 *
                 * Cleared only when THIS scope drew it: a retry of an already-numbered deal must keep its
                 * number, because that number is in contracts, orders and people's email.
                 */
                if (work.assignNumber) {
                    this.DealNumber = null;
                }
                return false;
            }

            if (work.stageMove) {
                await this.appendStageEvent(work.stageMove);
            }

            // LAST, because it reads a total the trigger only produced a moment ago. See the method.
            if (work.amountMayHaveMoved || work.assignNumber) {
                await this.refreshAmountFromOrder();
            }

            await scope.Commit();
            this._committed = true;
            return true;
        } catch (err) {
            LogError(`DealEntityServer.saveWithinScope failed for deal ${this.ID}: ${err}`);
            let rolledBack = true;
            try {
                await scope.Rollback();
            } catch (rollbackErr) {
                rolledBack = false;
                LogError(`Failed to roll back after a failed deal save: ${rollbackErr}`);
            }
            // `super.Save()` may have marked the deal, its order and their rows clean before the step
            // that threw. The database rolled back; this puts the dirty state back so a retry writes them.
            this.restoreSavedState(snapshot);
            /**
             * ── THE SAME COMPENSATION AS THE `!saved` BRANCH, AND FOR THE SAME REASON ──────────────
             *
             * The branch above documents this exactly and then only half of the exits performed it. A
             * `return false` from the save cleared the number; a THROW did not, and the rollback still
             * returned the counter — so the value stayed on the in-memory record, `Save()` asked
             * `this.IsSaved || this.DealNumber`, found it truthy, took the `assignNumber: false` arm and
             * re-inserted a number the sequence had already re-issued. Duplicate key, deal unsaveable for
             * the life of the tab, and an error naming a field the rep never touched. Precisely the
             * failure the comment above says was fixed.
             *
             * THE THROWING PATHS ARE REAL, not hypothetical. `getNextDealNumber()` runs inside this
             * scope, and at least three later statements throw rather than return false:
             * `defaultOpeningStatusID()`'s RunView, `applyStageOrderStatus()` whose
             * `BeginEntityTransaction` sits outside its own try/catch, and the post-save
             * `appendStageEvent()`. Any of them lands here.
             *
             * Guarded by `work.assignNumber` for the reason the other branch gives: a retry of an
             * ALREADY-numbered deal must keep its number, because that number is in contracts, orders
             * and people's email. Only the scope that drew one may give it back.
             */
            if (work.assignNumber) {
                this.DealNumber = null;
            }
            /**
             * `super.Save()` may already have registered a SUCCESS entry inside this scope, and the
             * rollback does not reach the result history -- so without this the caller reads
             * `Save() === false` beside `LatestResult.Success === true`. Reported last, after the
             * compensation above, so the message describes the state the object is actually left in.
             *
             * The rollback outcome is in the sentence because the two are genuinely different
             * situations for whoever reads it: a clean rollback means retry, a failed one means the
             * row needs looking at before anything else is tried.
             */
            return this.reportPostSaveFailure(
                rolledBack
                    ? `This deal could not be saved, and the change was rolled back: ${err}`
                    : `This deal could not be saved AND the rollback failed, so the row may be ` +
                      `partly written. Check it before retrying: ${err}`,
            );
        }
    }

    /**
     * The dirty-tracking baseline of every row this save may write that is ALREADY on disk: the deal,
     * its team and payment schedule, its order and the order's lines.
     *
     * `super.Save()` leaves each of them clean. When a later step in the same transaction throws, the
     * database rolls back but the objects stay clean, so a retry saves nothing and reports success.
     * Restoring the captured `OldValue`s (`EntityField.RestoreOldValue`, the call MJ's own graph rollback
     * uses) makes the retry see the same changes again.
     *
     * Rows that were NEW before this save are left out: MJ 6.1.5 has no public way to mark a record
     * unsaved again, so a create rolled back here still reads as saved.
     */
    private captureSavedState(): SavedStateSnapshot[] {
        const order = this.OrderID_Object;
        const rows: BaseEntity[] = [
            this,
            ...(this.Team?.Items ?? []),
            ...(this.PaymentSchedule?.Items ?? []),
            ...(order ? [order, ...(order.Lines?.Items ?? [])] : []),
        ];
        return rows
            .filter((row) => row.IsSaved)
            .map((row) => ({ Row: row, OldValues: row.Fields.map((f) => ({ Name: f.Name, OldValue: f.OldValue })) }));
    }

    private restoreSavedState(snapshot: SavedStateSnapshot[]): void {
        for (const { Row, OldValues } of snapshot) {
            for (const { Name, OldValue } of OldValues) {
                Row.GetFieldByName(Name)?.RestoreOldValue(OldValue);
            }
        }
    }

    /**
     * Writes the one `DealStageEvent` a move owes.
     *
     * APPEND-ONLY — never edited, never deleted. Note what is NOT here: no close, no routing, no
     * downstream call. A stage change is a stage change; closing is `Sales.CloseDeal` and stays an
     * explicit act, even when the stage a deal moves into is the one a pipeline calls Signed.
     */
    private async appendStageEvent(prior: StageMoveSnapshot): Promise<void> {
        const provider = this.ProviderToUse as unknown as IMetadataProvider;
        const user = this.ContextCurrentUser;
        const event = await provider.GetEntityObject<mjBizAppsSalesDealStageEventEntity>(
            'MJ_BizApps_Sales: Deal Stage Events',
            user,
        );
        event.NewRecord();
        event.DealID = this.ID;
        event.FromStageID = prior.StageID;
        event.ToStageID = this.PipelineStageID;
        event.FromDealStatusTypeID = prior.StatusID;
        event.ToDealStatusTypeID = this.DealStatusTypeID;
        event.ChangedByUserID = user?.ID ?? null;
        event.ChangedAt = new Date();
        event.AmountAtTransition = prior.Amount;
        /**
         * ── AND WHOSE NUMBER IT WAS, STAMPED BESIDE IT ──────────────────────────────────────────────
         *
         * Finance reads close amounts out of this table and could not classify them. The amount was
         * stamped; its provenance was not — and the flag that carries it, `Deal.AmountIsComputed`, is on a
         * row that keeps changing. So a deal repriced after its close made its own close amount
         * unclassifiable, and there was no way to tell an engine-priced booking from a typed one after the
         * fact.
         *
         * `Set` rather than a typed property: the column is registered as an `EntityField` by an additive
         * migration, and the generated entity subclass does not carry it until CodeGen next runs — which
         * cannot be run against this database (see that migration's header for why). The field exists in
         * metadata, so this writes through the same path every other field does.
         *
         * NOT BACKFILLABLE, which is the whole argument for adding it now: every row already written has
         * NULL here and always will, because the answer for those transitions is genuinely unknown. Its
         * value starts today.
         */
        event.Set('AmountAtTransitionIsComputed', prior.AmountIsComputed);
        event.ProbabilityAtTransition = prior.Probability;
        // A declared transition's reason — the close's routing note, the reopen's justification. An
        // ordinary stage move carries none, which is why this is null far more often than not.
        event.Notes = this._declaredTransition?.Note ?? null;

        if (!(await event.Save())) {
            // THROWN, not returned: the caller's scope must roll the deal move back with it.
            throw new Error(
                `the stage event could not be written: ${event.LatestResult?.CompleteMessage ?? 'unknown error'}`,
            );
        }

        // Read back by `Sales.CloseDeal` / `Sales.ReopenDeal` for their `DealStageEventID` result. They
        // used to have it because they wrote the row; this is what replaces that.
        this._lastStageEventID = event.ID;
    }


    /**
     * Gives a brand-new deal its embedded order, in Draft, on the deal's FIRST save.
     *
     * ── WHY THE ENTITY SERVER AND NOT THE WORKSPACE ──
     *
     * The workspace called `OrderID_EnsureObject()` from `AddLine()`, so a deal only got an order when
     * somebody added a line THROUGH THE UI. An agent, an importer, a remote operation or a plain
     * `BaseEntity.Save()` each produced a deal with no order at all -- and S-US4 puts the order at
     * creation, not at first line. Same reasoning as the close lock below: a rule the UI enforces holds
     * only until something that is not the UI writes.
     *
     * ── WHY FIRST SAVE AND NOT NewRecord() ──
     *
     * `OrderHeader.CompanyID` is NOT NULL, and a deal's company is only known to be valid once
     * `companyLinkedToPipelineRefusal()` has passed it: the rep picks the selling company and it must be
     * linked to the pipeline. Provisioning in `NewRecord()` would mean inventing a company or building an
     * order that cannot be inserted. So it happens here, after the checks and stamps, on the one call
     * where `IsSaved` is still false.
     *
     * ── WHY THE GUARD IS `IsSaved`, AND NOT `IsSaved || OrderID` ──
     *
     * It was the second form, and that was a real bug rather than a stylistic choice. `Ensure()` assigns
     * the new peer's key to `OrderID` immediately, so a caller that reached the order BEFORE saving --
     * the workspace's `AddLine()`, an importer building a deal and its lines for one `Save()`, or any of
     * the line checks in `save-deal` -- arrived here with `OrderID` already populated. The guard then
     * returned early, the stamps below never ran, and the save died inside orders on
     * `CompanyID cannot be null`: a NOT NULL complaint about a column two apps away from the mistake.
     *
     * Idempotent twice over all the same: `Ensure()` returns any existing peer, `IsSaved` means a re-save
     * never re-provisions, and an order that is ALREADY PERSISTED is left untouched (below) so attaching
     * an existing order stays a legitimate thing to do.
     *
     * ── WHAT SALES STATES, AND WHAT IT DOES NOT ──
     *
     * Company, type, and who to bill. NOT a status: orders' own `NewRecord()` defaults it to Draft, and
     * restating that here would be sales asserting an order lifecycle it does not own. NOT an
     * `OrderNumber`: the server subclass in orders mints it, which is what the diagnostic below is about.
     *
     * `BillToOrganizationID` and `BillToPersonID` are BOTH set, and unlike the contract case that is
     * legal -- `OrderHeader` has no XOR across them, checked against `sys.check_constraints`. Do not
     * carry the contract's exactly-one rule across by analogy; it is that table's rule, not a house style.
     * `Deal.AccountID` is a `SalesAccount`, an IsA child of common's `Organization`, so its key IS an
     * organization key; both contact columns are `SalesContact`s, an IsA child of `Person`.
     *
     * The person billed is the Billing Contact, falling back to the Primary Contact when it is empty --
     * empty means "bill the primary contact" (the column's own description). It read only the primary
     * contact before #312, so a different billing contact never reached the order.
     */
    private provisionEmbeddedOrder(): void {
        /**
         * ── THE TEST IS "HAS A REAL ORDER", NOT "IS A NEW DEAL" ──
         *
         * This used to return early on `IsSaved`, which meant provisioning could only ever happen on a
         * deal's FIRST save. Every deal that already existed without an order was therefore unable to
         * acquire one — for good: every SQL-seeded demo deal, and every deal created before S-US4
         * landed. Reaching for `OrderID_EnsureObject()` on one of those built an UNSTAMPED order and the
         * save died inside orders on `CompanyID cannot be null`, two apps away from the cause. Found by
         * `scripts/seed-demo-lines.mjs` failing on four of five deals.
         *
         * Asking about the ORDER instead covers both: a deal with a persisted order is left alone (the
         * S-US5 rule — finance may already have worked on it), and a deal without one gets one whenever
         * it is next saved, however old it is. The check is on `IsSaved` OF THE ORDER and not on
         * `this.OrderID`, because `Ensure()` assigns the new peer's key immediately — which is the DN-7
         * trap, and testing the FK here would walk straight back into it.
         */
        if (this.OrderID_Object?.IsSaved) {
            return;
        }
        if (this.IsSaved && this.GetFieldByName('OrderID')?.Dirty && !this.OrderID) {
            return;
        }
        if (!this.CompanyID) {
            // The pipeline stamp resolved no company, so an order cannot be inserted. Say nothing and
            // let the deal's own validation report the missing pipeline -- failing later inside orders
            // would name a column instead of the actual mistake.
            return;
        }

        const order = this.OrderID_EnsureObject();
        this._orderJustProvisioned = true;
        order.CompanyID = this.CompanyID;
        order.OrderType = 'Sale';
        order.BillToOrganizationID = this.AccountID ?? null;
        order.BillToPersonID = this.BillingContactID || this.PrimaryContactID || null;
    }

    /**
     * Whether this save CREATES a deal already in a locking status, with no order supplied (#152).
     *
     * The close lock keys on the PERSISTED status, so a create has none and passes as unlocked. A deal
     * born Won or Lost — an integration sync bringing in deal history does exactly this — would then get
     * an empty Draft order beside a closed deal, consuming an order number and never moving. That is
     * the same outcome the lock already prevents for a saved closed deal, reached through the one save
     * the lock cannot see.
     *
     * So the INCOMING status is asked here, and only on a create: on an update the persisted status is
     * the lock's question, and the transition into a locking status is handled by the close flow.
     *
     * AN ORDER THE CALLER ALREADY BUILT IS STILL PROVISIONED. `OrderID_Object` is non-null only when
     * something reached for the order before saving — lines added for this one save. That caller asked
     * for an order, and skipping the stamps would fail the insert on `CompanyID`.
     *
     * An unreadable status reports `LocksDeal: true` and so skips the order. On a create that costs
     * nothing: a deal that turns out to be open gets its order on its next save.
     */
    private async isBornClosedWithoutOrder(): Promise<boolean> {
        if (this.IsSaved || !this.DealStatusTypeID || this.OrderID_Object) {
            return false;
        }
        const flags = await this.readStatusLockFlags(this.DealStatusTypeID);
        return flags.LocksDeal;
    }

    /**
     * Turns the one failure this provisioning can cause into a message that names its cause.
     *
     * `OrderNumber` is NOT NULL and is minted by the SERVER subclass in orders. If that class is not
     * registered in the process, `ClassFactory` resolves the generated `OrderHeader` instead, nothing
     * mints a number, and the insert dies on a NOT NULL violation raised inside the save graph. What
     * reaches the caller is `Save failed for OrderID_Object (MJ_BizApps_Orders: Order Headers): Error
     * executing SQL` -- which names the entity, not the reason, and reads like a database fault rather
     * than a missing import.
     *
     * SALES MUST NOT FIX THAT BY DEPENDING ON ORDERS' SERVER PACKAGE. Neither `sales-server` nor
     * `sales-core-entities-server` does, and neither should start: loading another app's server classes
     * from inside this one is how two registrations for one key end up decided by import order. MJAPI
     * owns that -- MJ declares orders' server packages itself, which is why the running app works. A
     * bare node harness has to call `LoadBizAppsOrdersServer()` on its own.
     *
     * So this cannot repair anything. It exists to stop the next person debugging the wrong layer.
     */
    private explainOrderProvisioningFailure(): void {
        const order = this.OrderID_Object;
        if (!order || order.IsSaved || order.OrderNumber) {
            return;   // whatever failed, it was not this
        }
        LogError(
            'DealEntityServer.Save: the embedded order was not written and has no OrderNumber. That ' +
            'column is NOT NULL and is minted by the server subclass in orders, so this is what it looks ' +
            'like when OrderEntityServer is not registered in this process and ClassFactory fell back to ' +
            'the generated OrderHeader. In MJAPI it arrives through the dependencies MJ declares; in a ' +
            'script, call LoadBizAppsOrdersServer() before saving. Not a database or constraint problem.',
        );
    }

    /* ── The stage → order status writer (S-US5 / S-US7 / S-US8, D-OS1) ─────── */

    /**
     * Warnings from the last `Save()` about what did NOT happen to the order, and why.
     *
     * A channel rather than a thrown error, because that is the whole ruling: *"The Deal stage is the
     * salesperson's record of the sales process; it should never be held hostage by order-side rules"*
     * (Andrew, D-OS1). So a refused order update is not a failure of the save — it is a fact about the
     * save, and something has to be able to say it out loud.
     *
     * `Sales.ReopenDeal` and `Sales.CloseDeal` copy these into their `Issues` with
     * `Severity: 'warning'`, which is how a caller sees them. A plain `deal.Save()` from the board's
     * drag leaves them here and in the server log; see `DECISIONS-NEEDED.md` DN-12, because a warning
     * only a server log carries is one a rep never reads.
     */
    private readonly _orderStatusWarnings: string[] = [];

    public get OrderStatusWarnings(): readonly string[] {
        return this._orderStatusWarnings;
    }

    /**
     * Raised when a caller supplied `OwnerEmployeeID` and the roster overrode it.
     *
     * SEPARATE FROM THE ORDER-STATUS WARNINGS because they are about different things and the close
     * operation renders them against different fields. Same shape and same lifetime: cleared per
     * save, read after it.
     */
    private readonly _ownerStampWarnings: string[] = [];

    public get OwnerStampWarnings(): readonly string[] {
        return this._ownerStampWarnings;
    }

    /**
     * Resolves what this save's stage change asks of the order. Reads only; opens nothing.
     *
     * ── WHAT COUNTS AS "CHANGING STAGE" ──
     *
     * `OldValue` versus the current value, the same mechanism {@link checkCloseLock} keys on. A save
     * that does not touch `PipelineStageID` plans nothing, so an ordinary edit — a rename, a nudge to
     * `NextStep` — never reaches the order. That matters more than it looks: an order that got
     * re-Quoted on every save of its deal would be a write amplification nobody asked for, and on a
     * Confirmed order it would be a refusal warning on every single save.
     *
     * A BRAND-NEW deal also counts as entering its first stage. `CanTransition` treats a null `from` as
     * "may be created in any legal state", so a new deal on a stage naming `Quoted` gets an order
     * created Quoted rather than created Draft and then moved — one row, one state, no history of a
     * status it was never really in.
     */
    /**
     * What the stage says this deal's probability and forecast category become — read BEFORE the
     * transaction, like every other plan in this class.
     *
     * ── WHY THIS IS ON THE WRITE PATH AND NOT IN THE WORKSPACE ──────────────────────────────────
     *
     * It was in the workspace: `DealWorkspaceComponent.ApplyStageDefaults`, called from the stage picker.
     * So a stage set by an agent, by the S6 HubSpot importer, by an Action or by any API caller got
     * NEITHER value — the deal landed with whatever probability the caller happened to supply, or null,
     * while the pipeline designer's answer sat unused in the stage row. Exactly the shape of the order
     * provisioning that used to live in the workspace and now lives in `Save()`: a rule the UI enforces
     * is a rule only the UI obeys.
     *
     * ── SAME TRIGGER AS THE OTHER THREE, DELIBERATELY A SEPARATE READ ───────────────────────────
     *
     * Keyed on `PipelineStageID` changing, like the order-status writer and the stage event. It reads the
     * stage row a second time rather than widening `planStageOrderStatus`, and that is a considered
     * trade: one extra read on a stage change — a rare event — against touching a method whose exact
     * behaviour is pinned by `close-won-order.CO3`, `CO5` and three mutants. Cheap insurance beats a
     * clever saving here.
     *
     * ── IT DOES NOT FIRE ON PROVISIONING, unlike the order-status writer ────────────────────────
     *
     * `planStageOrderStatus` also runs when an existing deal acquires an order (`_orderJustProvisioned`,
     * SD25), because an order that has just come into existence has never been told anything. These
     * fields are different: the deal has held them all along, and re-applying a stage default to a deal
     * whose stage did not move would overwrite a number a rep tuned by hand.
     */
    private async planStageDefaults(): Promise<StageDefaultsPlan | null> {
        const stageID = this.PipelineStageID;
        if (!stageID || !GUID_SHAPE.test(stageID)) {
            return null;
        }
        if (this.IsSaved) {
            const previous = this.GetFieldByName('PipelineStageID')?.OldValue as string | null | undefined;
            if (previous && String(previous).toLowerCase() === String(stageID).toLowerCase()) {
                return null;   // the stage did not move; these fields are not this save's business
            }
        }

        let row: {
            Probability: number | null;
            ForecastCategoryTypeID: string | null;
            DealStatusTypeID: string | null;
        } | undefined;
        const metadataProvider = this.ProviderToUse as unknown as IMetadataProvider;
        const engine = SalesEngineBase.Instance;
        if (await engine.EnsurePropertyLoaded('_PipelineStages', this.ContextCurrentUser, metadataProvider)) {
            const cachedStage = engine.PipelineStageById(stageID);
            if (cachedStage) {
                row = {
                    Probability: cachedStage.Probability ?? null,
                    ForecastCategoryTypeID: cachedStage.ForecastCategoryTypeID ?? null,
                    DealStatusTypeID: cachedStage.DealStatusTypeID ?? null,
                };
            }
        } else {
            const view = this.ProviderToUse as unknown as IRunViewProvider;
            const result = await view.RunView<{
                Probability: number | null;
                ForecastCategoryTypeID: string | null;
                DealStatusTypeID: string | null;
            }>(
                {
                    EntityName: STAGE_ENTITY,
                    ExtraFilter: `ID = '${stageID}'`,
                    ResultType: 'simple',
                    Fields: ['Probability', 'ForecastCategoryTypeID', 'DealStatusTypeID'],
                },
                this.ContextCurrentUser,
            );
            if (!result.Success) {
                // Not fatal, for the same reason the order-status read is not: a stage lookup that fails must
                // not stop a rep moving a card. Recorded as a warning like anything else that did not happen.
                this._orderStatusWarnings.push(
                    `Stage defaults were not applied: the stage could not be read ` +
                    `(${result.ErrorMessage ?? 'unknown error'}).`,
                );
                return null;
            }
            row = (result.Results ?? [])[0];
        }
        if (!row) {
            return null;
        }

        /**
         * ── A STAGE MAY NAME THE STATUS A DEAL SITS IN. IT MAY NOT CLOSE ONE ────────────────────────
         *
         * Deriving the status from the stage without this gate broke the rule this app exists to uphold.
         * The seeded pipelines declare a LOCKING status on their winning and losing stages — "Signed" ->
         * Won, "Lost" -> Lost — so an ordinary save that moved a deal into one of those stages CLOSED IT
         * BY SIDE EFFECT: locked, `IsWon` set, no `DealStageEvent` naming a close, no routing evaluated,
         * no contract, no tasks, and `Sales.CloseDeal` never invoked. A board drag would have booked
         * revenue.
         *
         * That is precisely what the master plan forbids: stages carry no `IsWon`/`IsClosed` of their own
         * and point at a status that does, so that "Closed Won" is a LABEL — and closing stays an explicit
         * act even when the stage a deal enters is the one a pipeline calls Signed.
         *
         * Found by `71-lost-and-reopen`, which moves a deal into the losing stage with a plain save before
         * closing it through the panel: the deal arrived at the close already locked, so the close could
         * not stamp its loss reason. A green integration suite did not see it — no check moved a deal into
         * a closing stage, because until now nothing about a stage could close one. `SD35` does now.
         *
         * The gate reads `LocksDeal` off the status row, never a name (§3). A stage whose status locks
         * contributes nothing here; the deal keeps whatever status it had and only `Sales.CloseDeal` can
         * change that.
         */
        const stageStatusID = row.DealStatusTypeID ?? null;
        let derivableStatusID: string | null = null;
        if (stageStatusID && GUID_SHAPE.test(stageStatusID)) {
            let statusReadOk = false;
            let statusLocks = true;
            if (await engine.EnsurePropertyLoaded('_DealStatusTypes', this.ContextCurrentUser, metadataProvider)) {
                const cachedStatus = engine.DealStatusTypeById(stageStatusID);
                if (cachedStatus) {
                    statusReadOk = true;
                    statusLocks = cachedStatus.LocksDeal === true;
                }
            } else {
                const view = this.ProviderToUse as unknown as IRunViewProvider;
                const status = await view.RunView<{ LocksDeal: boolean }>(
                    {
                        EntityName: DEAL_STATUS_ENTITY,
                        ExtraFilter: `ID = '${stageStatusID}'`,
                        ResultType: 'simple',
                        Fields: ['LocksDeal'],
                    },
                    this.ContextCurrentUser,
                );
                const flags = (status.Results ?? [])[0];
                if (status.Success && flags) {
                    statusReadOk = true;
                    statusLocks = flags.LocksDeal === true;
                }
            }
            // Unreadable is treated as "do not derive". Failing closed here costs a rep one dropdown; the
            // other direction closes deals nobody asked to close.
            if (statusReadOk && !statusLocks) {
                derivableStatusID = stageStatusID;
            } else if (!(await this.closesIntoLockingStage())) {
                /**
                 * ── AND AN OPEN DEAL TAKES NONE OF A CLOSING STAGE'S FIGURES ───────────────────────
                 *
                 * Withholding only the status still left the deal Open at the stage's 0% or 100% and in
                 * its "Closed" forecast category, so the forecast counted it as decided. A closing
                 * stage's probability and category describe a decided deal; they belong to the close,
                 * which sets its own. The deal keeps the figures it had.
                 */
                return null;
            }
        }

        return {
            Probability: row.Probability ?? null,
            ForecastCategoryTypeID: row.ForecastCategoryTypeID ?? null,
            DealStatusTypeID: derivableStatusID,
        };
    }

    /**
     * Fills the forecast fields from the stage, WITHOUT overwriting a value this save set deliberately.
     *
     * ── THE RULE IS THE AMOUNT CACHE'S RULE ─────────────────────────────────────────────────────
     *
     * `Deal.Amount` distinguishes a computed figure from a stated one and never overwrites the stated
     * one (SD22). The same distinction applies here and is read the same way: a field the caller TOUCHED
     * in this save is theirs, and a field they did not touch is the stage's to fill.
     *
     * `Dirty` is what expresses that. It is true only when this save changed the value, so:
     *
     *   · A rep dragging a card sets no probability -> not dirty -> the stage's number lands.
     *   · A rep who moves the stage AND types 85 -> dirty -> 85 stands, which is the point of the
     *     workspace comment promising both stay editable.
     *   · THERE IS NO UI COPY ANY MORE. The claim that stood here — that the workspace's own
     *     `ApplyStageDefaults` set both fields before saving, so they arrived dirty and were respected,
     *     so "the UI copy and this one cannot fight" — was WRONG, in the damaging direction. Arriving
     *     dirty is precisely what made this method respect a number the UI had ALREADY overwritten.
     *     Two copies did it, the workspace's and the board's, and BD6 stayed green because it drives the
     *     entity layer and never touches either. Both are deleted; this is the only writer.
     *   · An importer that supplies a historical probability keeps it; one that supplies none inherits
     *     the pipeline's design instead of landing on null.
     */
    /**
     * Did the CALLER put this value here in this save, or is it mine to fill?
     *
     * ── TWO OF MJ'S SEMANTICS BITE ON CREATE, AND THE ANSWER DIFFERS BECAUSE OF THEM ─────────────
     *
     * On an UPDATE, `Dirty` is exactly the question: it is true when this save changed the value.
     *
     * On a CREATE it is useless. A first assignment does not mark a field dirty, and the first write
     * BECOMES the `OldValue` — so `Dirty` is false for a value the caller definitely supplied, and
     * `OldValue` is a value that was never on disk. Asking `Dirty` on a new record therefore says "not
     * theirs" about everything the caller just set.
     *
     * `applyStageDefaults` already knew this and guarded with `creating = !this.IsSaved`. Two other
     * places did not, and both were wrong in the same direction:
     *
     *   · `planStageEvent` inferred a birth from `OldValue === null`. But a new deal whose stage is set
     *     TWICE before the first save — the deal workspace's `NewDeal()` preselected a pipeline and its
     *     first stage, the rep then picked a different one — has a non-null `OldValue` holding a stage the deal was NEVER IN.
     *     It appended a transition event for it, into an append-only log. `BD1` asserts against exactly
     *     that and passes only because it assigns the stage once.
     *   · `ownerStampEditRefusal` asked `Dirty`, so an importer doing `NewRecord()` ->
     *     `OwnerEmployeeID = X` -> `Save()` slipped straight through the refusal and created a deal whose
     *     owner column and owner-role roster name different people — the state SD26 exists to forbid.
     *
     * So the question lives here now, once, and the callers ask it rather than each re-deriving it.
     */
    private callerSuppliedValue(fieldName: string, current: unknown): boolean {
        if (!this.IsSaved) {
            return current !== null && current !== undefined && current !== '';
        }
        return !!this.GetFieldByName(fieldName)?.Dirty;
    }

    private applyStageDefaults(plan: StageDefaultsPlan): void {
        /**
         * ── TWO DIFFERENT TESTS, BECAUSE `Dirty` DOES NOT MEAN THE SAME THING ON A NEW RECORD ───────
         *
         * The first version used `Dirty` for both cases and `board-move.BD2` caught it immediately: a
         * deal CREATED with probability 30 had it silently replaced by its stage's 10, because on a new
         * record a field the caller assigned is not reported dirty. The stage event then stamped 10 as
         * the departure value and BD2 said so — expected 30, got 10. Exactly the check doing its job.
         *
         * So the question is asked the way it actually differs:
         *
         *   CREATING  — respect any value the caller supplied, fill only what they left empty. `Dirty` is
         *               not usable here, and "is it null" is precisely the intent anyway.
         *   MOVING    — respect a value set in THIS save, otherwise take the stage's. This is the case the
         *               feature exists for: dragging a card should move the probability with it, and
         *               `Dirty` is exactly "the caller touched it this time".
         */
        // The create-versus-update distinction now lives in `callerSuppliedValue`. It was written out
        // twice here first, which is how two other places came to get it wrong independently.
        if (!this.callerSuppliedValue('Probability', this.Probability)) {
            this.Probability = plan.Probability;
        }
        if (!this.callerSuppliedValue('ForecastCategoryTypeID', this.ForecastCategoryTypeID)) {
            this.ForecastCategoryTypeID = plan.ForecastCategoryTypeID;
        }

        /**
         * ── THE STATUS COMES FROM THE STAGE, AND A DEAL WITH NO STATUS IS INVISIBLE ──────────────────
         *
         * The deal workspace's `NewDeal()` was `NewRecord()` and nothing else, and `DealStatusTypeID` is
         * nullable with no column default. So a rep who never touched the Status select saved a deal that
         * every `IsOpen`/`IsWon` rollup skipped — and while the roster and summary queries still INNER
         * JOINed that FK, such a deal was invisible to every surface in the app. It was also what made
         * `71-lost-and-reopen` fail on a JOIN rather than on its subject.
         *
         * The answer was already three-quarters built. `PipelineStage.DealStatusTypeID` is seeded on every
         * stage, `StageRow` loads it, and `deal-board.component.ts` derives `IsClosing` from it — reading
         * it as the source of truth. All that was missing was the write path agreeing.
         *
         * ── WHAT THE `callerSuppliedValue` GUARD BUYS, AND ONE THING IT DOES NOT ─────────────────────
         *
         * A status the caller supplied IN THIS SAVE wins: it arrives dirty (or, on a create, simply
         * present), so a rep who picked one keeps it. That is the same rule probability and forecast
         * category follow, and it is why this belongs here rather than in a fourth writer.
         *
         * What it does NOT do is protect a status set in an EARLIER save from a later stage move. `Dirty`
         * is per-save, so dragging a card re-derives the status from the arriving stage exactly as it
         * re-derives the probability. For probability that is the designed behaviour; for status it is
         * worth knowing, and it is reported rather than special-cased — every stage is seeded with an OPEN
         * status today, so the observable effect is nil until somebody seeds two different open statuses
         * across one pipeline's stages.
         *
         * ── AND THE CLOSE IS NOT AFFECTED, STRUCTURALLY RATHER THAN BY LUCK ──────────────────────────
         *
         * `Sales.CloseDeal` sets the closing status and may move the stage with it. It does not race this
         * writer: a DECLARED TRANSITION suppresses stage defaults entirely (see `DeclareTransition`), so
         * `planStageDefaults()` is never even called on a close or reopen. The closing status wins because
         * this code does not run, not because dirty-tracking happened to favour it.
         */
        if (!this.callerSuppliedValue('DealStatusTypeID', this.DealStatusTypeID)) {
            // Only when the stage actually declares one. A stage with no status must not blank a deal's.
            if (plan.DealStatusTypeID) {
                this.DealStatusTypeID = plan.DealStatusTypeID;
            }
        }
    }

    /**
     * The status a BRAND-NEW deal starts in when nothing else supplied one.
     *
     * ── WHY A DEAL WITH NO STATUS IS WORSE THAN A DEAL WITH A WRONG ONE ──────────────────────────────
     *
     * `Deal.DealStatusTypeID` is nullable with no column default, and until now nothing in the write path
     * required it. A deal saved without touching Status landed NULL, and every measure that reads the
     * status through `JOIN DealStatusType` silently did not count it — a tile that under-reports rather
     * than one that errors. It also cost a misdiagnosis: `71-lost-and-reopen` failed with
     * `Cannot read properties of undefined (reading 'IsLost')`, which reads as a bad field and was the
     * JOIN dropping the row.
     *
     * ── NEVER DERIVED FROM THE STAGE, AND THE NUMBERS SAY WHY ────────────────────────────────────
     *
     * The obvious-looking fix — take the stage's status — closes deals by side effect. Measured on this
     * host: `Booked` → Won, `Signed` → Won and `Lost` → Lost all carry `LocksDeal = 1`. A deal created
     * in one of those stages would be born closed and locked, and a board drag would book revenue. That
     * is why {@link planStageDefaults} gates its own stage-derived status on `LocksDeal`, and why this
     * fallback asks the VOCABULARY what an opening status is instead of asking the stage.
     *
     * ── THE THIRD CONDITION IS NOT REDUNDANT ────────────────────────────────────────────────────
     *
     * `IsActive = 1 AND IsOpen = 1 AND LocksDeal = 0`. Today every `IsOpen = 1` row also has
     * `LocksDeal = 0`, so the third term selects nothing extra — but that is a property of the seeded
     * data, not an invariant the schema enforces. Nothing stops a tenant declaring an open status that
     * also locks, and since the entire hazard here is closing a deal by side effect, the guard says so
     * rather than relying on the coincidence holding.
     *
     * `DisplayRank` makes the choice deterministic when a tenant defines several opening statuses.
     *
     * ── AND IT LEAVES NULL RATHER THAN REFUSING ──────────────────────────────────────────────────
     *
     * If no active, open, non-locking status exists the vocabulary is misconfigured — but refusing the
     * save would block ALL deal creation on that tenant, which is a worse failure than the gap being
     * closed. Returning null preserves exactly today's behaviour for that case and nothing more.
     */
    private async defaultOpeningStatusID(): Promise<string | null> {
        const engine = SalesEngineBase.Instance;
        const metadataProvider = this.ProviderToUse as unknown as IMetadataProvider;
        if (await engine.EnsurePropertyLoaded('_DealStatusTypes', this.ContextCurrentUser, metadataProvider)) {
            const match = engine.OpenDealStatusTypes.find((s) => !s.LocksDeal);
            return match ? String(match.ID) : null;
        }
        const view = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await view.RunView<{ ID: string }>(
            {
                EntityName: DEAL_STATUS_ENTITY,
                ExtraFilter: 'IsActive = 1 AND IsOpen = 1 AND LocksDeal = 0',
                OrderBy: 'DisplayRank ASC',
                ResultType: 'simple',
                Fields: ['ID'],
            },
            this.ContextCurrentUser,
        );
        if (!result.Success) {
            // Unreadable vocabulary is treated as "no default", for the same reason the stage gate fails
            // closed: a missing status costs a rollup one row, a guessed one corrupts the pipeline.
            return null;
        }
        return (result.Results ?? [])[0]?.ID ?? null;
    }

    private async planStageOrderStatus(): Promise<StageOrderPlan | null> {
        const stageID = this.PipelineStageID;
        if (!stageID || !GUID_SHAPE.test(stageID)) {
            return null;
        }
        /**
         * A declared close asks even when the stage did not move. A deal already sitting in its closing
         * stage no longer had that stage's order status applied on entry (see below), so the close is the
         * one save left to apply it.
         */
        const closing = this._declaredTransition?.Kind === 'Close';
        if (this.IsSaved && !this._orderJustProvisioned && !closing) {
            const previous = this.GetFieldByName('PipelineStageID')?.OldValue as string | null | undefined;
            if (previous && String(previous).toLowerCase() === String(stageID).toLowerCase()) {
                return null;   // the stage did not move; the order is not this save's business
            }
        }

        /**
         * `_orderJustProvisioned` is what lets a BIRTH ask the question a MOVE asks.
         *
         * An order that has just been created has never been told anything about the deal's stage, so
         * the stage gets to speak once — even though nothing moved. Without this, an existing deal
         * sitting at a stage that declares `Quoted` acquired an order in `Draft` and stayed there until
         * somebody happened to drag the card, which is a state the board displays without complaint.
         *
         * It cannot loop: the flag is set only by `OrderID_EnsureObject()` inside
         * `provisionEmbeddedOrder()`, and cleared at the top of every `Save()`.
         */

        let row: StageOrderStatusRow | undefined;
        const engine = SalesEngineBase.Instance;
        const metadataProvider = this.ProviderToUse as unknown as IMetadataProvider;
        if (await engine.EnsurePropertyLoaded('_PipelineStages', this.ContextCurrentUser, metadataProvider)) {
            const cachedStage = engine.PipelineStageById(stageID);
            if (cachedStage) {
                row = {
                    OrderStatusOnEntry: cachedStage.OrderStatusOnEntry ?? null,
                    DealStatusTypeID: cachedStage.DealStatusTypeID ?? null,
                };
            }
        } else {
            const view = this.ProviderToUse as unknown as IRunViewProvider;
            const result = await view.RunView<StageOrderStatusRow>(
                {
                    EntityName: STAGE_ENTITY,
                    ExtraFilter: `ID = '${stageID}'`,
                    ResultType: 'simple',
                    Fields: ['OrderStatusOnEntry', 'DealStatusTypeID'],
                },
                this.ContextCurrentUser,
            );
            if (!result.Success) {
                // Not fatal, and deliberately so: a stage lookup that fails must not stop a rep moving a
                // card. It is recorded as a warning like any other thing that did not happen.
                this._orderStatusWarnings.push(
                    `The order was not updated: the stage's OrderStatusOnEntry could not be read ` +
                    `(${result.ErrorMessage ?? 'unknown error'}).`,
                );
                return null;
            }
            row = (result.Results ?? [])[0];
        }
        const target = row?.OrderStatusOnEntry;
        if (!target) {
            return null;   // this stage says nothing about the order. The common case.
        }

        /**
         * ── A CLOSING STAGE'S ORDER STATUS IS THE CLOSE'S TO APPLY ────────────────────────────────
         *
         * The losing stage names `Voided` and the winning one `Quoted`. Applied on a plain move, an
         * open deal parked in the losing stage had its order voided while nothing closed it. Only a
         * save that closes the deal into the stage applies it; an unreadable status counts as locking.
         */
        if (row.DealStatusTypeID) {
            const flags = await this.readStatusLockFlags(row.DealStatusTypeID);
            if (flags.LocksDeal && !(await this.closesIntoLockingStage())) {
                return null;
            }
        }
        return { StageID: stageID, Target: target as OrderStatus };
    }

    /**
     * Does this save close the deal into the stage it is entering? A declared close does, and so does a
     * create whose own status locks (an importer bringing a deal that is already closed). Every other
     * save that enters a stage whose status locks leaves the deal open, so it takes none of that stage's
     * figures.
     */
    private async closesIntoLockingStage(): Promise<boolean> {
        if (this._declaredTransition?.Kind === 'Close') {
            return true;
        }
        if (this.IsSaved || !this.DealStatusTypeID) {
            return false;
        }
        const flags = await this.readStatusLockFlags(this.DealStatusTypeID);
        return flags.Read && flags.LocksDeal;
    }


    /**
     * A REOPENED deal must not be left pointing at a VOIDED order (bc-aidp-next-golive#205).
     *
     * ── WHY THIS IS A POST-CHECK AND NOT A FALLBACK INSIDE THE STAGE PLAN ──────────────────────────
     *
     * It was the latter, and that version was unreachable on the reopen that needs it most.
     * `planStageOrderStatus` returns at its stage-did-not-move gate before it ever asks what the stage
     * declares, so a reopen that lands on the stage the deal is ALREADY in never consulted the
     * recovery at all.
     *
     * That is not a hypothetical corner. A plain save or a board drag into the losing
     * stage used to leave the deal OPEN -- `planStageDefaults` refuses to derive a locking status -- while
     * `applyStageOrderStatus` voided the order on entry, and deals parked that way still exist. A plain
     * move no longer voids the order (`planStageOrderStatus`), but closing Lost from there
     * derives that same stage, so nothing moves and the close event records
     * `FromStageID === ToStageID`. The reopen restores the stage the deal is already in, the gate
     * returns null, and the deal comes back OPEN pointing at a `Voided` order with `Issues` empty.
     *
     * Measured on this host before this change: DEAL-9002 moved into the losing stage by a plain save,
     * closed Lost, reopened -- `Success: true`, zero issues, ORD-000293 still `Voided`.
     *
     * TWO MECHANISMS SWALLOWED IT INDEPENDENTLY, which is why simply hoisting the old call above the
     * gate would have fixed only half. Past the gate, the restored stage in that flow IS the losing
     * stage, so the plan's target is `Voided`, and `applyStageOrderStatus` returns at its
     * `from === plan.Target` no-op check without a warning. Running AFTER the plan has been applied is
     * what makes the recovery independent of both.
     *
     * ── KEYED ON THE DECLARED TRANSITION, NOT ON THE LOCK BEING SUSPENDED ──────────────────────────
     *
     * `_reopenInProgress` means "the close lock is suspended", which is broader than "this is a
     * reopen" and will drift further apart the moment anything else legitimately suspends it. The
     * declaration is the statement of intent, and `Sales.ReopenDeal` already makes it.
     *
     * ── AND IT REUSES THE WRITER RATHER THAN REIMPLEMENTING IT ─────────────────────────────────────
     *
     * `applyStageOrderStatus` already asks orders whether the move is legal, runs the write in its own
     * savepoint, and records a refusal as a warning instead of a failure. A second copy of that would
     * be a second thing to keep honest.
     */
    private async recoverOrderOnReopen(stagePlanRefused: boolean): Promise<void> {
        if (this._declaredTransition?.Kind !== 'Reopen') {
            return;
        }
        /**
         * ── A STAGE THAT ASKED AND WAS REFUSED KEEPS ITS ANSWER ────────────────────────────────────
         *
         * This used to look only at the order's status, which is not enough to tell "nobody asked"
         * from "somebody asked and orders said no". Those need opposite handling, and conflating them
         * made the save contradict itself: with a stage declaring `Confirmed` -- legal under
         * `CK_PipelineStage_OrderStatusOnEntry`, and unused only because DN-10 is still open --
         * `CanTransition('Voided', 'Confirmed')` refuses, `applyStageOrderStatus` warns "its order
         * stayed Voided", and this then moved it to `Draft` regardless. The order ended `Draft` while
         * the reopen's own Issues told the user it stayed `Voided`.
         *
         * The recovery exists for the SILENT case -- nothing asked, so nothing reported. When the
         * stage did ask and was refused, the refusal is the honest outcome and is already on screen:
         * substituting `Draft` would discard a deliberate declaration and falsify the warning beside
         * it. D-OS2's prohibition on overriding a refusal is exactly this, and it still stands.
         */
        if (stagePlanRefused) {
            return;
        }
        const status = this.OrderID_Object?.Status;
        if (!status || IsEditable(status) || IsBooked(status)) {
            return;
        }
        await this.applyStageOrderStatus({ StageID: this.PipelineStageID ?? '', Target: 'Draft' });
    }

    /**
     * What this save asks of the deal's order, in the order it has to happen.
     *
     * The bill-to goes BEFORE the stage's order status: a stage that confirms the order books it, and a
     * booked order refuses a bill-to change, so the party has to be in place first or the order books
     * against the person the deal just stopped billing (#319).
     */
    private async applyOrderWork(orderBillTo: OrderBillToPlan | null, stageOrder: StageOrderPlan | null): Promise<void> {
        if (orderBillTo) {
            await this.applyOrderBillTo(orderBillTo);
        }
        /**
         * The delta, not the total: a refusal RECORDED BY THIS SAVE is what tells the recovery to stand
         * down. Comparing against zero would also catch a warning left by an earlier save on the same
         * entity instance.
         */
        const warningsBeforePlan = this.OrderStatusWarnings.length;
        if (stageOrder) {
            await this.applyStageOrderStatus(stageOrder);
        }
        await this.recoverOrderOnReopen(this.OrderStatusWarnings.length > warningsBeforePlan);
    }

    /**
     * Applies the plan to the deal's order, and NEVER lets a refusal reach the caller as a failure.
     *
     * ── WHY THE TRANSITION IS CHECKED BEFORE IT IS ATTEMPTED ──
     *
     * `CanTransition` is orders' own table of legal moves. Asking it first means the ordinary refusal —
     * `Voided → Quoted` on a reopened lost deal, which S-US8 says WILL happen — costs no write and
     * produces orders' own explanation. Attempting the save and reading the failure would also work,
     * but it would leave the in-memory order holding a status the database refused, and that object is
     * a participant in this deal's save graph.
     *
     * ── WHY THE SAVE STILL RUNS IN ITS OWN SCOPE ──
     *
     * A legal transition can still fail for reasons this app does not model — confirming books journal
     * entries and needs a payer. `BeginEntityTransaction` joins the ambient transaction as a savepoint,
     * so rolling this one back undoes the order write and leaves the deal's own transaction intact.
     * Without that, one order-side failure would take the stage change down with it, which is exactly
     * what D-OS1 forbids.
     *
     * ── THE UNSAVED ORDER ──
     *
     * A new deal's order has not been written yet, so there is nothing to transition and nothing to
     * roll back: setting `Status` means it is INSERTED in that state by the graph a moment later. A
     * booking status still waits on {@link holdsConfirmForUnansweredLines} first, as on a saved order.
     */
    private async applyStageOrderStatus(plan: StageOrderPlan): Promise<void> {
        const order = this.OrderID_Object;
        if (!order) {
            // No order to update. Not a refusal and not worth a warning: a deal without one predates
            // the embedded order, and provisioning is what fixes that, not this.
            return;
        }

        if (!order.IsSaved) {
            if (IsBooked(plan.Target) && (await this.holdsConfirmForUnansweredLines(order.Status))) {
                return;
            }
            order.Status = plan.Target;
            this.stampBookingDate(plan.Target);
            return;
        }
        await this.applyStageOrderStatusToSavedOrder(order, plan);
    }

    /**
     * A stage that books the order asks the question Close Won asks (#426).
     *
     * Confirm turns a subscription line whose customer already holds the product into the next term
     * of that subscription unless the line says otherwise, and Close Won refuses a deal with such a
     * line unanswered (`subscription-choice.ts`). A stage whose `OrderStatusOnEntry` books the order
     * reached the same confirm without that check, so it extended subscriptions nobody was asked
     * about. Same rule, same lines: orders' `FindUnansweredHeldLines`.
     *
     * The order is held back with a warning rather than the save refused, as for any other order-side
     * reason (D-OS1). Close Won has already refused or answered these lines by the time it gets here,
     * so on a close this finds none. A read that fails holds the confirm too: an unanswered line cannot
     * be ruled out, and confirming would decide it.
     *
     * @returns true when the confirm was held back and a warning recorded.
     */
    private async holdsConfirmForUnansweredLines(from: string): Promise<boolean> {
        let labels: string[];
        try {
            const user = this.ContextCurrentUser;
            if (!user) throw new Error('no user to read the lines as');
            const view = this.ProviderToUse as unknown as IRunViewProvider;
            const unanswered = await FindUnansweredSubscriptionLines(this, view, user);
            labels = unanswered.map(({ Line }) => `${Line.LineNumber} (${Line.Product?.trim() || 'this product'})`);
        } catch (err) {
            this._orderStatusWarnings.push(
                `The deal moved stage, but its order stayed ${from}: whether any line extends a subscription the ` +
                `customer already holds could not be read (${err instanceof Error ? err.message : String(err)}). ` +
                'The stage change was kept.',
            );
            return true;
        }
        if (labels.length === 0) return false;
        this._orderStatusWarnings.push(
            `The deal moved stage, but its order stayed ${from}: ${labels.length === 1 ? 'line' : 'lines'} ` +
            `${labels.join(', ')} ${labels.length === 1 ? 'is' : 'are'} for a product the customer already holds. ` +
            'Open each one and choose whether it renews that subscription or creates a new one, ' +
            'then confirm the order. The stage change was kept.',
        );
        return true;
    }

    /** The stage's order status on an order already in the database: a transition, in its own scope. */
    private async applyStageOrderStatusToSavedOrder(
        order: NonNullable<DealEntityServer['OrderID_Object']>,
        plan: StageOrderPlan,
    ): Promise<void> {
        const from = order.Status;
        if (from === plan.Target) {
            return;   // already there; a no-op write would only dirty the row
        }

        const verdict = CanTransition(from, plan.Target);
        if (!verdict.Allowed) {
            this._orderStatusWarnings.push(
                `The deal moved stage, but its order stayed ${from}: ${verdict.Reason ?? 'orders refused the move.'} ` +
                `The stage change was kept — a sales stage is not held hostage by an order-side rule.`,
            );
            LogError(
                `DealEntityServer: stage ${plan.StageID} asked for order status '${plan.Target}' on order ` +
                `${order.ID} (currently '${from}') and orders refused it: ${verdict.Reason ?? 'no reason given'}. ` +
                'The deal\'s stage change proceeds (D-OS1).',
            );
            return;
        }
        if (IsBooked(plan.Target) && (await this.holdsConfirmForUnansweredLines(from))) {
            return;
        }

        const provider = this.ProviderToUse as unknown as DatabaseProviderBase;
        const scope = await provider.BeginEntityTransaction();
        const orderDate = order.OrderDate;
        try {
            order.Status = plan.Target;
            this.stampBookingDate(plan.Target);
            if (await order.Save()) {
                await scope.Commit();
                return;
            }
            throw new Error(order.LatestResult?.CompleteMessage ?? 'the order save was refused with no message');
        } catch (err) {
            try {
                await scope.Rollback();
            } catch (rollbackErr) {
                LogError(`DealEntityServer: rolling back the order status update failed: ${rollbackErr}`);
            }
            // Put the in-memory value back, or the deal's save graph will try to write the status the
            // database has just refused and take the whole save down with it.
            order.Status = from;
            order.OrderDate = orderDate;
            this._orderStatusWarnings.push(
                `The deal moved stage, but its order stayed ${from}: the move to ${plan.Target} was legal ` +
                `but did not complete (${err instanceof Error ? err.message : String(err)}). The stage change was kept.`,
            );
            LogError(`DealEntityServer: the order status update to '${plan.Target}' failed: ${err}`);
        }
    }

    /* ── The deal's parties → the order's bill-to (#319) ────────────────────────────────── */

    /**
     * What this save's contact and account edits ask of the order's bill-to. Reads only; opens nothing.
     *
     * The bill-to PERSON is the billing contact, falling back to the primary contact, exactly as
     * provisioning stamps it — so the previous value is worked out the same way from the persisted
     * (`OldValue`) columns, and a primary-contact change on a deal with a billing contact moves nothing.
     * The bill-to ORGANIZATION is the account. Null when neither effective value changed, which is
     * every save that does not touch these three fields.
     *
     * Only an existing deal with an order: a new deal's order is provisioned from the current values.
     * Never on a locked deal: a closed deal's order is the record of what was sold.
     */
    private planOrderBillTo(): OrderBillToPlan | null {
        if (this._lockedAtSave || !this.IsSaved || !this.OrderID) {
            return null;
        }
        const previous = (field: string): string | null =>
            (this.GetFieldByName(field)?.OldValue as string | null | undefined) || null;
        const change = (before: string | null, after: string | null) =>
            UUIDsEqual(before, after) ? null : { Previous: before, Next: after };

        const person = change(
            previous('BillingContactID') || previous('PrimaryContactID'),
            this.BillingContactID || this.PrimaryContactID || null,
        );
        const organization = change(previous('AccountID'), this.AccountID || null);
        return person || organization ? { Person: person, Organization: organization } : null;
    }

    /**
     * Moves the order's bill-to with the deal, and NEVER lets that fail the deal's save.
     *
     * ── ONLY WHAT STILL BILLS THE DEAL'S PREVIOUS PARTY ──
     *
     * Each side is moved only when the order still holds what the deal held before this save. A
     * different value there was put on the order by someone else — finance correcting who is billed —
     * and the deal does not get to overwrite it. Person and organization are judged separately, so a
     * corrected organization survives a contact change and the reverse.
     *
     * ── ONLY WHILE ORDERS SAYS THE ORDER IS EDITABLE ──
     *
     * `IsEditable` is orders' own predicate (Draft and Quoted today). A booked order refuses a bill-to
     * change in its trigger, so asking first costs no write and leaves a warning that says why.
     */
    private async applyOrderBillTo(plan: OrderBillToPlan): Promise<void> {
        try {
            const order = await this.orderForBillTo();
            if (!order) {
                return;
            }
            const person = plan.Person && UUIDsEqual(order.BillToPersonID, plan.Person.Previous) ? plan.Person : null;
            const organization =
                plan.Organization && UUIDsEqual(order.BillToOrganizationID, plan.Organization.Previous)
                    ? plan.Organization
                    : null;
            if (!person && !organization) {
                return;   // the order's bill-to was set by someone else; it stays theirs
            }
            if (!IsEditable(order.Status)) {
                this._orderStatusWarnings.push(
                    `The deal's ${describeBillToSides(person, organization)} changed, but its order is ` +
                    `${order.Status}, so the order still bills the previous one. Change the order's bill-to ` +
                    'through orders if it should follow.',
                );
                return;
            }
            await this.writeOrderBillTo(order, person, organization);
        } catch (err) {
            this._orderStatusWarnings.push(
                `The deal was saved, but its order's bill-to could not be updated ` +
                `(${err instanceof Error ? err.message : String(err)}).`,
            );
            LogError(`DealEntityServer: syncing the order bill-to for deal ${this.ID} failed: ${err}`);
        }
    }

    /**
     * The deal's persisted order, or null when there is none to update.
     *
     * The in-memory embedded order when it is the persisted one, so a stage status written to that same
     * object later in this save books it with the new bill-to. A deal that was loaded holds its order
     * (`LoadEager` runs on load); one hydrated without a load (`LoadFromData`) does not, so the order is
     * loaded by `OrderID`. An embedded order that is not saved yet was provisioned from the current
     * values and needs nothing.
     */
    private async orderForBillTo(): Promise<mjBizAppsOrdersOrderHeaderEntity | null> {
        const embedded = this.OrderID_Object;
        if (embedded && UUIDsEqual(embedded.ID, this.OrderID)) {
            return embedded.IsSaved ? embedded : null;
        }
        if (!this.OrderID) {
            return null;
        }
        const provider = this.ProviderToUse as unknown as IMetadataProvider;
        const order = await provider.GetEntityObject<mjBizAppsOrdersOrderHeaderEntity>(
            ORDER_HEADER_ENTITY,
            this.ContextCurrentUser,
        );
        if (await order.Load(this.OrderID)) {
            return order;
        }
        throw new Error(`order ${this.OrderID} could not be read`);
    }

    /**
     * Writes the bill-to in its own savepoint, as `applyStageOrderStatus` writes the status: a refusal
     * rolls back the order write alone and becomes a warning, and the deal's save carries on.
     *
     * On a refusal every party field goes back to what it held, not only the two written here: orders'
     * own save may have filled the ship-to or an employer on the way, and the embedded order is part
     * of the deal's save graph, which would otherwise write those leftovers a moment later.
     */
    private async writeOrderBillTo(
        order: mjBizAppsOrdersOrderHeaderEntity,
        person: OrderBillToPlan['Person'],
        organization: OrderBillToPlan['Organization'],
    ): Promise<void> {
        const partyFields = ['BillToPersonID', 'BillToOrganizationID', 'ShipToPersonID', 'ShipToOrganizationID'];
        const before = partyFields.map((field) => [field, order.Get(field)] as const);
        const provider = this.ProviderToUse as unknown as DatabaseProviderBase;
        const scope = await provider.BeginEntityTransaction();
        try {
            if (organization) {
                order.BillToOrganizationID = organization.Next;
            }
            if (person) {
                order.BillToPersonID = person.Next;
                keepBillToOrganization(order);
            }
            if (await order.Save()) {
                await scope.Commit();
                return;
            }
            throw new Error(order.LatestResult?.CompleteMessage ?? 'the order save was refused with no message');
        } catch (err) {
            try {
                await scope.Rollback();
            } catch (rollbackErr) {
                LogError(`DealEntityServer: rolling back the order bill-to update failed: ${rollbackErr}`);
            }
            for (const [field, value] of before) {
                order.Set(field, value);
            }
            this._orderStatusWarnings.push(
                `The deal was saved, but its order still bills the previous ` +
                `${describeBillToSides(person, organization)}: orders refused the change ` +
                `(${err instanceof Error ? err.message : String(err)}).`,
            );
            LogError(`DealEntityServer: the order bill-to update for order ${order.ID} failed: ${err}`);
        }
    }


    /**
     * A move that BOOKS the order takes the deal's close date as the order date.
     *
     * Orders reads `OrderDate` as the purchase day for every subscription line without its own start,
     * and freezes the header once the order is booked. The date was the day the deal was created, so a
     * deal won months later booked its subscriptions from that day. `ActualCloseDate` is the business
     * day the close stamped; nothing is written when the deal carries none.
     */
    private stampBookingDate(target: OrderStatus): void {
        const order = this.OrderID_Object;
        if (order && IsBooked(target) && this.ActualCloseDate) {
            order.OrderDate = this.ActualCloseDate;
        }
    }

    /**
     * A DRAFT order's date follows the business day, so new lines default their term start to today,
     * are priced as of today, and a later booking does not start from the day the deal was created.
     *
     * Only Draft: a quoted order's prices are as of the quote day, and moving its date could change
     * prices a customer was already shown. The order is read only when it is not already in memory, and
     * loaded only when its date has to move. A failure leaves the date as it was; it never refuses the
     * save.
     */
    private async moveDraftOrderDateToToday(): Promise<void> {
        if (!this.OrderID || this._orderJustProvisioned) {
            return;
        }
        try {
            await BusinessTimeZoneEngine.Instance.Config(
                false, this.ContextCurrentUser, this.ProviderToUse as unknown as IMetadataProvider,
            );
            const today = BusinessTimeZoneEngine.Instance.Today(this.CompanyID ?? undefined);
            const order = this.OrderID_Object ?? (await this.staleDraftOrder(today));
            // Orders' status is its fixed lifecycle (CK_OrderHeader_Status), not a sales type table.
            if (!order || order.Status !== 'Draft') { // vocabulary-grep-allow: orders' fixed lifecycle
                return;
            }
            const day = ToCalendarDay(order.OrderDate);
            if (day && day < today) {
                order.OrderDate = FromCalendarDay(today);
            }
        } catch (err) {
            LogError(`DealEntityServer: the draft order's date could not be moved to today: ${err}`);
        }
    }

    /** The deal's order, loaded only when the row on disk is a Draft dated before `today`. */
    private async staleDraftOrder(today: string) {
        if (!this.OrderID || !GUID_SHAPE.test(this.OrderID)) {
            return null;
        }
        const view = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await view.RunView<{ Status: string; OrderDate: Date | string | null }>(
            {
                EntityName: ORDER_HEADER_ENTITY,
                ExtraFilter: `ID = '${this.OrderID}'`,
                ResultType: 'simple',
                Fields: ['Status', 'OrderDate'],
            },
            this.ContextCurrentUser,
        );
        const row = result.Success ? (result.Results ?? [])[0] : undefined;
        const day = row ? ToCalendarDay(row.OrderDate) : null;
        if (!row || row.Status !== 'Draft' || !day || day >= today) { // vocabulary-grep-allow: orders' fixed lifecycle
            return null;
        }
        return this.OrderID_LoadObject();
    }

    /**
     * Re-establishes `Deal.Amount` from the order, as a CACHE with honest provenance.
     *
     * ── WHAT BROKE, AND WHY IT WAS INVISIBLE ──
     *
     * `Amount` was a cached `Orders.PreviewOrder` answer and `AmountSourceHash` fingerprinted the
     * `DealLine` set it came from. `DealLine` is retired, so the fingerprint describes a table that does
     * not exist and NOTHING repopulated the number. It did not go blank — it kept whatever it last held,
     * which is the failure mode that survives review: a dashboard and a board reporting a pipeline
     * figure with no relationship to the order underneath it.
     *
     * ── WHY `OrderHeader.TotalGross` AND NOT A SUM HERE ──
     *
     * Rule 1. Orders maintains `TotalGross` with its own rollup trigger (their D41 —
     * trigger-maintained, deliberately not a computed column), so this reads ONE number that orders
     * already stands behind. There is no multiplication, no addition and no rounding in this method, and
     * there must never be: the moment sales sums `LineTotalGross` itself, the quote and the invoice can
     * disagree.
     *
     * ── WHY IT IS CACHED ONTO THE DEAL ──
     *
     * The roster and the board read `Deal.Amount` as a column. Reading through the embedded order per
     * row would turn one roster query into one-plus-N, on the hottest read in the app. Same argument as
     * `OwnerEmployeeID`: a denormalised stamp exists so a list does not need a join.
     *
     * ── WHY IT RUNS LAST, INSIDE THE SCOPE ──
     *
     * `TotalGross` is trigger-maintained, so the value only reflects this save's lines AFTER
     * `super.Save()` has written them. Reading earlier caches the PREVIOUS line set — the exact staleness
     * this method exists to end. It writes with a targeted `UPDATE` rather than a second `Save()`: the
     * row is already written in this transaction, and re-entering `Save()` would re-run the close lock,
     * the stamps and the stage-event planner for a three-column cache refresh.
     *
     * ── THE PROVENANCE RULE ──
     *
     * Same as `OrderHeader.TotalGross`: once the order has a priced total, the deal header IS that
     * number. A human's typed figure is the simple / header-only deal (no priced lines). Lined deals
     * are always a cache of `TotalGross` — leaving a typed figure in place while lines sat underneath
     * is how the board summed a pipeline that disagreed with the order (D-2).
     *
     *   | `TotalGross` | what happens |
     *   |---|---|
     *   | a finite number | `Amount` refreshed, marked computed |
     *   | NULL (no lines) | left alone — a typed figure stays a typed figure |
     *
     * Sales never sums lines itself. It copies the one number orders already stands behind.
     */
    private async refreshAmountFromOrder(): Promise<void> {
        if (!this.OrderID || !GUID_SHAPE.test(this.OrderID)) {
            return;
        }

        const view = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await view.RunView<OrderTotalRow>(
            {
                EntityName: ORDER_HEADER_ENTITY,
                ExtraFilter: `ID = '${this.OrderID}'`,
                ResultType: 'simple',
                Fields: ['TotalGross', ...this.orderRecurringFields()],
            },
            this.ContextCurrentUser,
        );
        if (!result.Success) {
            // Not fatal: a stale amount is worse than a missing refresh, but neither is worth failing a
            // save the rep asked for. Recorded where the order warnings go, because that is what it is.
            this._orderStatusWarnings.push(
                `The deal saved, but its amount could not be refreshed from the order ` +
                `(${result.ErrorMessage ?? 'unknown error'}), so it may be stale.`,
            );
            return;
        }

        /**
         * A FINITE NUMBER OR NOTHING — and the `Number.isFinite` is not defensive padding.
         *
         * `RunView` returns a clean `null` for a NULL decimal when the row is already committed, so a
         * `=== null` test looks sufficient. It is not: reading a row this transaction has only just
         * INSERTED went through a different path and produced a value that was neither `null` nor
         * `undefined` and that `mssql` then bound as NULL — so the cache wrote `Amount = NULL` while
         * stamping `AmountIsComputed = 1` and a source hash. A deal claiming a computed amount of
         * nothing, which is worse than either honest answer. SD23 is the check that found it.
         *
         * So the rule is the one a money cache should have had from the start: cache a finite number, or
         * do not touch the columns.
         */
        const row = (result.Results ?? [])[0];
        const total = finiteOrNull(row?.TotalGross);
        if (total === null) {
            return;   // no usable answer — see the note above; this still guards the mid-transaction read
        }
        const recurring = this.recurringCopies(row);

        /**
         * ── "NO PRICED LINES" IS NOT REACHABLE ON THIS SCHEMA, AND THE COMMENT ABOVE OVERCLAIMED ───────
         *
         * A review flagged that the guard above cannot cover "no priced lines", on the grounds that
         * orders' rollup is `SUM(ISNULL(l.LineTotal, 0))` and so returns 0 rather than NULL. Measured
         * against the live schema, that case cannot arise:
         *
         *   · `OrderLine.UnitPrice` is **NOT NULL**, so a line cannot exist unpriced. Zero rows carry a
         *     null total today, and none can.
         *   · `OrderHeader.TotalGross` is **NULL** for an order with no lines — `SUM` over no rows is
         *     NULL regardless of any inner `ISNULL` — so the `total === null` guard above already fires,
         *     correctly, for the empty-order case.
         *
         * A guard was written here for the 0-with-lines case and then removed rather than shipped: it was
         * dead code for a state the schema forbids, and dead code in a money path is worse than none
         * because the next reader trusts it. If `UnitPrice` ever becomes nullable this becomes reachable,
         * and the guard to add then is "is any line priced", not "are there lines".
         *
         * `save-deal.SD28` pins the empty-order behaviour from a NULL starting amount, which is the case
         * SD23 does not reach.
         */

        /**
         * The fingerprint, so a surface can say the amount no longer describes its order instead of
         * showing an untraceable number. It covers the ORDER and the TOTAL, which is exactly what the cache was derived from —
         * a reader holding the order can recompute this and compare without a second table.
         */
        const hash = createHash('sha256').update(`${this.OrderID}|${total}`).digest('hex');
        const recurringCurrent = recurring.every((c) => {
            const current = this.readRecurringField(c.Deal);
            return current !== null && Number(current) === c.Value;
        });
        if (Number(this.Amount) === Number(total) && this.AmountSourceHash === hash && this.AmountIsComputed && recurringCurrent) {
            return;   // already current; a no-op write would only churn the row
        }

        const now = new Date();
        const sql = this.ProviderToUse as unknown as {
            ExecuteSQL: (
                sql: string,
                params: Record<string, unknown>,
                options: { isMutation: boolean; description: string },
                user: unknown,
            ) => Promise<unknown>;
        };
        // MRR and ARR travel in the same statement, as copies of orders' figures (golive #485).
        const recurringSet = recurring.map((c) => `, ${c.Deal} = @${c.Deal}`).join('');
        const recurringParams = Object.fromEntries(recurring.map((c) => [c.Deal, c.Value]));
        await sql.ExecuteSQL(
            `UPDATE ${SALES_SCHEMA}.Deal
                SET Amount = @amount, AmountIsComputed = 1, AmountComputedAt = @at, AmountSourceHash = @hash${recurringSet}
              WHERE ID = @id`,
            { amount: total, at: now, hash, id: this.ID, ...recurringParams },
            { isMutation: true, description: 'DealEntityServer: refresh Deal.Amount from OrderHeader.TotalGross' },
            this.ContextCurrentUser,
        );

        // The in-memory record follows, so a caller reading the entity back after `Save()` sees the
        // cache it just wrote rather than the value it came in with.
        this.Amount = total;
        this.AmountIsComputed = true;
        this.AmountComputedAt = now;
        this.AmountSourceHash = hash;
        for (const c of recurring) {
            this.writeRecurringField(c.Deal, c.Value);
        }

        /**
         * ── ...AND THE DIRTY FLAGS THOSE FOUR ASSIGNMENTS JUST SET ARE CLEARED ──────────────
         *
         * This method writes the cache with raw SQL and runs AFTER `super.Save()` has returned, so the
         * assignments above set dirty flags that nothing will ever clear. The record was therefore DIRTY
         * immediately after a save that fully succeeded — a lie about state, told to every caller that
         * asks the entity whether it has unsaved work: a Save button's enabled state, a batch job
         * skipping clean records, a guard refusing to discard unsaved edits. `SD39` pins it.
         *
         * The VALUES are correct and stay; only the dirty BASELINE moves, which is exactly what
         * `ResetOldValue()` is for — it sets the tracked old value to the current one. These four are
         * legitimate to reset because the database already holds precisely what is in memory: this
         * method put it there itself, in the statement above.
         */
        for (const name of ['Amount', 'AmountIsComputed', 'AmountComputedAt', 'AmountSourceHash', ...recurring.map((c) => c.Deal)]) {
            this.GetFieldByName(name)?.ResetOldValue();
        }
    }

    /**
     * Orders' recurring-total columns this host has (golive #485).
     *
     * Sales builds against RELEASED orders packages, and a host can run an orders release older than
     * the one that added `RecurringMonthlyTotal` / `RecurringAnnualTotal`. Asking for a column the
     * view lacks fails the whole read, Amount included, so each is requested only when the Order
     * Headers entity's metadata lists it. Until orders ships them, MRR and ARR stay as typed; once it
     * does, they are copied with no change here.
     */
    private orderRecurringFields(): string[] {
        const provider = this.ProviderToUse as unknown as IMetadataProvider;
        const fields = provider.Entities?.find((e) => e.Name === ORDER_HEADER_ENTITY)?.Fields ?? [];
        return ORDER_RECURRING_COPIES.map((c) => c.Order).filter((name) => fields.some((f) => f.Name === name));
    }

    /**
     * The MRR and ARR values to copy from an order row: each recurring total the row carries as a
     * finite number. A copy, never a calculation: ARR is orders' annual figure, not twelve times MRR here.
     */
    private recurringCopies(row: OrderTotalRow | undefined): { Deal: 'MRR' | 'ARR'; Value: number }[] {
        const out: { Deal: 'MRR' | 'ARR'; Value: number }[] = [];
        for (const c of ORDER_RECURRING_COPIES) {
            const value = finiteOrNull(row?.[c.Order]);
            if (value !== null) out.push({ Deal: c.Deal, Value: value });
        }
        return out;
    }

    private readRecurringField(name: 'MRR' | 'ARR'): number | null {
        return name === 'MRR' ? this.MRR : this.ARR;
    }

    private writeRecurringField(name: 'MRR' | 'ARR', value: number): void {
        if (name === 'MRR') this.MRR = value;
        else this.ARR = value;
    }

    /* ── The close lock (L-17, master plan §7.3) ────────────────────────────── */

    /**
     * Set only for the duration of {@link BeginReopen}, which is the ONE audited path through the lock.
     *
     * Deliberately NOT public: a caller that could set this could bypass the lock, which would make the
     * lock advisory. `Sales.ReopenDeal` records a reason; nothing else may get through.
     */
    private _reopenInProgress = false;

    /**
     * True when THIS save built the deal's order, rather than finding one already there.
     *
     * It exists so the stage's `OrderStatusOnEntry` can be applied to an order that has just come into
     * existence. The status writer otherwise keys on `PipelineStageID` CHANGING, which is right for a
     * move and wrong for a birth: a deal that is already at Proposal when its order is provisioned
     * never moved, so nothing asked the stage what the order should be, and the order stayed Draft
     * while its stage plainly declared Quoted. Found by the story audit against seeded data
     * (`DEAL-9003`), and it would have hit every deal the HubSpot import lands past Proposal.
     */
    private _orderJustProvisioned = false;

    /**
     * Whether the PERSISTED status locks this deal — set by {@link checkCloseLock} on every save.
     *
     * The lock used to answer one question ("may this edit proceed?") and nothing else, so the writers
     * further down the save could not tell a frozen deal from a live one. `provisionEmbeddedOrder` in
     * particular ran unconditionally, and Description is deliberately editable while locked — so editing
     * the description of a closed legacy deal INSERTED an empty Draft order, rewrote `Deal.OrderID` on a
     * frozen row, and let the stage writer stamp that order from the CLOSING stage (`Voided`, for a lost
     * deal). Every one of those is a write to provenance that is supposed to be immutable.
     *
     * So the lock now reports what it found. Nothing else may recompute it: two places deciding whether a
     * deal is locked is how they come to disagree.
     */
    /**
     * ── ONE WRITER FOR THE STAGE LOG, AND CALLERS DECLARE INSTEAD OF WRITING ────────────────────────
     *
     * `PipelineStageID` had FOUR writers by the end of the last round — this class's event appender and
     * defaults applier, plus `Sales.CloseDeal` and `Sales.ReopenDeal`, each hand-writing a
     * `DealStageEvent` and then moving the stage. The sequence was never audited whole, and all three
     * consequences were of the same kind:
     *
     *   · **Two rows for one transition.** `stampClose` wrote its event, then set
     *     `deal.PipelineStageID = input.ClosingStageID`, and the save that followed saw a stage change and
     *     appended a SECOND row. `close-deal.CD4` could not see it because it never passes
     *     `ClosingStageID` — the only input that makes the stage move. Reopen had it too, identically.
     *   · **A self-transition.** `planStageEvent` compared stage ids case-sensitively while the two
     *     writers beside it lowercased first, so a caller that normalised its ids got an append-only row
     *     saying the deal moved from a stage to itself.
     *   · **A reopen losing its probability.** `ReopenDeal` passing a `StageID` silently invoked the
     *     DEFAULTS writer, which re-derived `Probability` from the arriving stage — after the reopen
     *     event had already stamped the old one. The stamp said 60 and the deal said 10.
     *
     * The fix is not a fourth special case behind a wider gate. A caller now DECLARES that this save is a
     * governed transition and supplies the note that belongs on it; the entity remains the only thing that
     * writes to `DealStageEvent`, and it reads the declaration to answer the two questions the callers
     * were each answering for themselves:
     *
     *   · **Is an event owed?** Yes if the stage moved — and also yes if a transition is declared, which
     *     is what makes a close that does NOT move the stage still leave provenance. That case was the
     *     reason `stampClose` wrote its own row in the first place.
     *   · **Do the stage's defaults apply?** No. A declared transition's probability is the caller's
     *     considered value — a close's final number, a reopen's hand-tuned one — and re-deriving it from
     *     the pipeline would overwrite the very figure the event just stamped.
     *
     * Declared per save and cleared when it finishes, like every other per-save field here: a declaration
     * that outlived its save would silently suppress the defaults on the next unrelated edit.
     */
    public DeclareTransition(kind: DealTransitionKind, note: string | null): void {
        this._declaredTransition = { Kind: kind, Note: note };
    }

    /** The id of the `DealStageEvent` the last save appended, or null if it owed none. */
    public get LastStageEventID(): string | null {
        return this._lastStageEventID;
    }

    private _declaredTransition: DeclaredTransition | null = null;
    private _lastStageEventID: string | null = null;
    private _lockedAtSave = false;
    /**
     * The status the caller asked for, held while the field is reverted to its persisted value so the
     * close lock can do its real job. `refuseSave` puts it back, and so does `Save()` for any save that
     * did not commit; see the notes there for why.
     */
    private _revertedStatusTarget: string | null = null;
    /** Whether this save reached its commit. `Save()` restores the reverted status when it did not. */
    private _committed = false;

    /**
     * The fields that stay editable on a locked deal — read from the SHARED rule, not redeclared.
     *
     * It lives in `@mj-biz-apps/sales-entities` so the Explorer Deal form and the workspace apply the
     * same list. A second copy here would drift, and the drift would only ever surface as a user typing
     * into a field the server then refuses. See `close-lock.ts`; CD14 pins it to real behaviour.
     *
     * A FUNCTION, not a constant, since golive#206's "Loss Notes (Lost deals only)": the answer depends
     * on the deal's outcome, so the outcome has to reach it. It used to be a flat `ReadonlySet` held in
     * a static, which is precisely how a caller ends up with the list and without the condition.
     */
    private static lockEditableFields(isLost: boolean, accountBlank = false): ReadonlySet<string> {
        return DealFieldsEditableWhileLocked(isLost, accountBlank);
    }

    /**
     * The child collections that stay editable on a locked deal.
     *
     * Named here rather than in `sales-entities` because, unlike the field list, no other surface needs
     * it yet: the grids decide their own New/delete affordances. If a form ever has to render this, it
     * moves next to `DEAL_FIELDS_EDITABLE_WHILE_LOCKED` for the same reason that one moved.
     *
     * ── WHAT THIS DOES AND DOES NOT CATCH TODAY ─────────────────────────────────────────────────
     *
     * The Deal declares exactly TWO child collections (`metadata/entity-relationships`):
     * `PaymentSchedule` and `Team`. Both are named here, so `dirtyCollections` below is currently
     * always empty and this check refuses nothing in practice.
     *
     * That is deliberate and it is not the same as the check being pointless. It is an ALLOW-LIST, so
     * a collection added later is refused without anyone remembering to add it — which is the whole
     * property the previous "freeze every dirty companion" rule existed for. What it means is that
     * the freeze direction has no companion to demonstrate it on right now, and no check can prove
     * it until a third collection exists. Said out loud so nobody reads the guard as tested.
     *
     * ORDER LINES ARE NOT A COMPANION OF THE DEAL and never were — they belong to the ORDER, in the
     * Orders app. An earlier version of this comment listed `Lines` alongside these two, which made
     * this look like the thing freezing them. It is not: that is bizapps-orders#206, which adds a veto
     * seam Sales registers into.
     */
    private static readonly LOCK_EDITABLE_COMPANIONS: ReadonlySet<string> = new Set<string>([
        'Team',
        'PaymentSchedule',
    ]);

    /**
     * Set only for the duration of {@link BeginClose}: the one path that may write the close stamps.
     *
     * Grants nothing else. The close lock still runs, and passes because the deal is still open on
     * disk while it closes; this only answers {@link closeStampEditRefusal}.
     */
    private _closeInProgress = false;

    /**
     * Runs `body` with the close stamps writable, and always restores them.
     *
     * `Sales.CloseDeal` is the only caller. The `finally` is the same guarantee {@link BeginReopen}
     * gives: an exception inside the close must not leave the stamps writable for later saves.
     */
    public async BeginClose<T>(body: () => Promise<T>): Promise<T> {
        this._closeInProgress = true;
        try {
            return await body();
        } finally {
            this._closeInProgress = false;
        }
    }

    /**
     * Why this save is refused for writing a close stamp, or null if it may proceed.
     *
     * ── WHY IT REFUSES RATHER THAN PUTTING THE VALUE BACK ──────────────────────────────────────────
     *
     * The owner stamp is overwritten and reported, because its right value is derivable here. A close
     * stamp's is not: it is the record of a close that did or did not happen. With the form rendering
     * the stamps read-only, the callers left are an import, an agent, an Action, or a page left open
     * while someone else closed or reopened the deal -- and every one of those wants to be told,
     * not to have the save half-apply.
     *
     * `callerSuppliedValue` is the create-versus-update question `ownerStampEditRefusal` once got
     * wrong, so a deal CREATED with a stamp is refused too.
     */
    private closeStampEditRefusal(allowActualCloseDate = false): string | null {
        if (this._closeInProgress || this._reopenInProgress) {
            return null;
        }
        const supplied = DealCloseStampFields().filter((name) =>
            !(allowActualCloseDate && name === 'ActualCloseDate')
            && this.callerSuppliedValue(name, this.GetFieldByName(name)?.Value),
        );
        if (supplied.length === 0) {
            return null;
        }
        return (
            `${JoinLabels(supplied.map(DealFieldLabel))} cannot be edited: closing the deal sets the ` +
            'close stamps and reopening it clears them. To record when the deal is expected to close, ' +
            'use Expected Close Date. If this page was open while the deal was closed or reopened, ' +
            'reload it and try again. Nothing was changed.'
        );
    }

    /**
     * Checks whether this save is an authorized post-close correction of `ActualCloseDate` (golive#515, #571).
     * Returns null when `ActualCloseDate` was not edited or the deal is open (letting `closeStampEditRefusal`
     * enforce the standard rule on open deals).
     */
    private async planCloseDateCorrection(): Promise<{
        Refusal: string | null;
        PriorDay: string | null;
        NewDay: string | null;
        IsWon: boolean;
    } | null> {
        if (!this.IsSaved || this._closeInProgress || this._reopenInProgress) {
            return null;
        }
        if (!Array.isArray(this.Fields) || this.Fields.length === 0) {
            return null;
        }
        const field = this.GetFieldByName('ActualCloseDate');
        if (!field || !this.callerSuppliedValue('ActualCloseDate', field.Value)) {
            return null;
        }
        const persistedStatusID = this.GetFieldByName('DealStatusTypeID')?.OldValue as string | null | undefined;
        if (!persistedStatusID) {
            return null;
        }
        const persisted = await this.readStatusLockFlags(persistedStatusID);
        if (!persisted.LocksDeal) {
            return null;
        }
        if (!CanCorrectDealCloseDate(this.ContextCurrentUser)) {
            return {
                Refusal: 'Only a Sales Admin or Finance user can change Actual Close Date on a closed deal.',
                PriorDay: null,
                NewDay: null,
                IsWon: persisted.IsWon,
            };
        }
        await BusinessTimeZoneEngine.Instance.Config(
            false,
            this.ContextCurrentUser,
            this.ProviderToUse as unknown as IMetadataProvider,
        );
        const today = BusinessTimeZoneEngine.Instance.Today(this.CompanyID ?? undefined);
        const newDay = ToCalendarDay(this.ActualCloseDate);
        const check = ValidateCloseDate(newDay, today, true);
        if (!check.Valid) {
            return {
                Refusal: check.Error ?? 'Close date is invalid.',
                PriorDay: null,
                NewDay: null,
                IsWon: persisted.IsWon,
            };
        }
        return {
            Refusal: null,
            PriorDay: ToCalendarDay(field.OldValue as Date | string | null | undefined),
            NewDay: check.NormalizedDay,
            IsWon: persisted.IsWon,
        };
    }

    /**
     * Optional reason carried by {@link BeginCloseDateCorrection} (`Sales.CorrectCloseDate`) so the
     * append-only `DealStageEvent` records why the booking date was corrected (golive#515, #571).
     */
    private _closeDateCorrectionReason: string | null = null;

    /**
     * Runs `body` with the close-date correction reason attached for the duration of the save,
     * always clearing it in `finally` (same guarantee as {@link BeginReopen}).
     */
    public async BeginCloseDateCorrection<T>(reason: string, body: () => Promise<T>): Promise<T> {
        this._closeDateCorrectionReason = reason;
        try {
            return await body();
        } finally {
            this._closeDateCorrectionReason = null;
        }
    }

    /**
     * Records an append-only stage event auditing a post-close `ActualCloseDate` correction, and
     * moves the linked Draft/Quoted order's `OrderDate` on a won deal (golive#515, #570).
     * Throws when the audit event cannot be saved so the caller's transaction rolls back and no
     * correction lands without an audit trail.
     */
    private async recordCloseDateCorrection(plan: {
        PriorDay: string | null;
        NewDay: string | null;
        IsWon: boolean;
    }): Promise<void> {
        if (!plan.NewDay) return;
        const provider = this.ProviderToUse as unknown as IMetadataProvider;
        const event = await provider.GetEntityObject<mjBizAppsSalesDealStageEventEntity>(
            'MJ_BizApps_Sales: Deal Stage Events',
            this.ContextCurrentUser,
        );
        event.NewRecord();
        event.DealID = this.ID;
        event.FromStageID = this.PipelineStageID;
        event.ToStageID = this.PipelineStageID;
        event.FromDealStatusTypeID = this.DealStatusTypeID;
        event.ToDealStatusTypeID = this.DealStatusTypeID;
        event.ChangedAt = new Date();
        event.ChangedByUserID = this.ContextCurrentUser?.ID ?? null;
        event.AmountAtTransition = this.Amount ?? null;
        event.ProbabilityAtTransition = this.Probability ?? null;
        const reason = this._closeDateCorrectionReason?.trim();
        const summary = `Close date corrected from ${plan.PriorDay ?? '(blank)'} to ${plan.NewDay}.`;
        event.Notes = reason ? `${summary} Reason: ${reason}` : summary;
        if (!(await event.Save())) {
            throw new Error(
                `the stage event could not be written: ${event.LatestResult?.CompleteMessage ?? 'unknown error'}`,
            );
        }
        this._lastStageEventID = event.ID;

        if (!plan.IsWon || !OrdersIsInstalled() || !this.OrderID || !this.ActualCloseDate) {
            return;
        }
        try {
            const order = this.OrderID_Object ?? (await this.OrderID_LoadObject());
            if (!order) return;
            if (IsBooked(order.Status)) {
                this._orderStatusWarnings.push(
                    `Close date updated to ${plan.NewDay}. The linked order is already confirmed, so its order date was not changed.`,
                );
                return;
            }
            if (order.Status === 'Voided') { // vocabulary-grep-allow: orders' fixed lifecycle
                return;
            }
            const currentOrderDay = ToCalendarDay(order.OrderDate);
            if (currentOrderDay !== plan.NewDay) {
                order.OrderDate = this.ActualCloseDate;
                if (!(await order.Save())) {
                    const reason = order.LatestResult?.CompleteMessage?.trim() || 'Orders refused the update.';
                    this._orderStatusWarnings.push(
                        `Close date updated to ${plan.NewDay}, but the linked order date could not be updated: ${reason}`,
                    );
                }
            }
        } catch (err) {
            LogError(`DealEntityServer: could not sync order date after close date correction on deal ${this.ID}: ${err}`);
        }
    }

    /**
     * Refuses a typed Amount, MRR or ARR on a deal whose saved row says its money comes from the order
     * (golive #485). Keyed on the PERSISTED `AmountIsComputed`, the rule the deal form's
     * `FieldEditable` reads, so a header-only deal can take a typed figure and its first products in
     * one save; `refreshAmountFromOrder` then replaces the figure.
     */
    private orderPricedEditRefusal(): string | null {
        const dirty = DEAL_ORDER_PRICED_FIELDS.filter((name) => this.GetFieldByName(name)?.Dirty === true);
        const persisted = this.GetFieldByName('AmountIsComputed')?.OldValue as boolean | null | undefined;
        return DealOrderPricedEditRefusal(this.IsSaved ? persisted : null, dirty, DealFieldLabel);
    }

    /**
     * Runs `body` with the close lock suppressed, and always restores it.
     *
     * The `finally` is the point: an exception inside the reopen must not leave the lock disabled for
     * the rest of this entity's life, which would silently turn every later save into an unguarded one.
     */
    public async BeginReopen<T>(body: () => Promise<T>): Promise<T> {
        this._reopenInProgress = true;
        try {
            return await body();
        } finally {
            this._reopenInProgress = false;
        }
    }

    /**
     * Why this save is refused, or null if it is allowed.
     *
     * KEYED ON THE **PERSISTED** STATUS, via `OldValue` — not on the in-memory one. That is what makes
     * the closing transition itself legal: a deal moving open → closed still has an OPEN status in the
     * database, so it passes, and only saves made once the deal is ALREADY closed are refused. Reading
     * the current value instead would make a deal impossible to close.
     */
    /**
     * Refuse this save, and leave the reason where the CALLER reads it.
     *
     * ── WHY LOGGING WAS NOT ENOUGH ────────────────────────────────────────────────
     *
     * Every refusal in `Save` used to be `LogError(...)` followed by `return false`, so a caller got a
     * bare `false` and the reason went to the server log. golive#207 row 18 is explicit about what that
     * message is for: row 17 is what the FORM shows a person, and row 18 is "what the save returns to
     * whoever asked — the form, an import, an agent or a raw API call". Logged, it returned to nobody.
     * The form looked fine only because `DealFormComponentExtended.Validate()` produces row 17 for
     * itself; every other caller got silence.
     *
     * `RegisterResultHistoryEntry` is what core uses to record a failed write, and it is what puts the
     * text on `LatestResult` — registered rather than assigned, because `LatestResult` returns null
     * when the history is empty while TYPING itself non-null, which is how the same mistake reached
     * production in orders' line delete.
     */
    private refuseSave(message: string): false {
        /**
         * PUT THE CALLER'S STATUS BACK BEFORE REFUSING, or the retry they were just invited to make
         * silently does nothing.
         *
         * The status is reverted to its persisted value above so the close lock sees a clean field.
         * That revert is correct for a save that PROCEEDS. On a refusal it is a trap: the field is now
         * clean, so a caller who reads this message, fixes what it named and saves the SAME object gets
         * `planStatusTransition() === null` on `!field?.Dirty`, no close runs, the other edits commit,
         * and `Save()` returns TRUE. An open deal carrying a loss reason, and a caller told it worked.
         *
         * Restored HERE rather than at each `return false` for the reason the `finally` above exists:
         * the bug is always the exit somebody adds later, and there are four of these already.
         */
        if (this._revertedStatusTarget) {
            this.Set('DealStatusTypeID', this._revertedStatusTarget);
        }
        LogError(`DealEntityServer.Save refused: ${message}`);
        const failed = new BaseEntityResult();
        failed.Success = false;
        failed.Type = this.IsSaved ? 'update' : 'create';
        failed.Message = message;
        failed.StartedAt = new Date();
        failed.EndedAt = new Date();
        failed.OriginalValues = this.Fields.map((f) => ({ FieldName: f.CodeName, Value: f.OldValue }));
        this.RegisterResultHistoryEntry(failed);
        return false;
    }

    /**
     * Report a failure that happened AFTER `super.Save()` already registered a SUCCESS result.
     *
     * ── WHY THIS IS NOT `refuseSave` ──────────────────────────────────────────────────────────────
     *
     * `Save()` returning false was, on these paths, the ONLY signal. `super.Save()` had already
     * registered a success entry and `this.Load(this.ID)` does not clear the history -- core guards
     * its `init()` with `if (!this.IsSaved)` and the deal is saved -- so a caller doing the obvious
     * thing read:
     *
     *     await deal.Save()                 -> false
     *     deal.LatestResult.Success         -> TRUE
     *     deal.LatestResult.CompleteMessage -> undefined  -> "Unknown error"
     *
     * A caller following exactly the pattern `deal-workspace.service.ts` uses was told the save
     * succeeded. Worse than silent: the last thing on the history contradicted the return value.
     *
     * Two things differ from `refuseSave` and both matter:
     *
     * 1. IT DOES NOT PUT THE STATUS BACK ITSELF. `refuseSave` restores the caller's target because
     *    nothing was written and a retry must still carry it. After a failed transition the row has
     *    already moved and `Load()` has resynced this object to it -- re-dirtying a field to a value
     *    the database just rejected would invite the same failure on the next save. When the save was
     *    rolled back instead, nothing reloads, and `Save()`'s `finally` restores the status because the
     *    save never committed.
     * 2. IT CARRIES THE OPERATION'S ISSUES. `CloseDealOperation` returns a structured `Issues` array
     *    which was being joined into a `LogError` and dropped. Those sentences are the only thing
     *    that says WHY the close refused, and they are what the user needs.
     *
     * AND WHY NOT A TRANSACTION, since "both or neither" is the obvious wish: the transition reaches
     * bizapps-contracts and bizapps-orders through seams, so there is no single database to be atomic
     * in; `CloseDealOperation` is a remote operation that owns its own scope and rollback; and it
     * loads its own copy of this deal, which is exactly why it must run after the commit rather than
     * inside it. Atomicity is not available here, so honesty about the partial apply is the fix.
     * Narrowing the window belongs upstream, in the pre-flight that already refuses a lost close with
     * no loss reason before a single row moves.
     */
    private reportPostSaveFailure(message: string, issues: readonly string[] = []): false {
        // Into the MESSAGE, not only into `Errors`: `CompleteMessage` is what the resolver reads, and
        // it builds from `Message`. An issue list that renders nowhere is the defect being fixed.
        const full = issues.length > 0 ? `${message} ${issues.join(' | ')}` : message;
        LogError(`DealEntityServer.Save: ${full}`);
        const failed = new BaseEntityResult();
        failed.Success = false;
        failed.Type = this.IsSaved ? 'update' : 'create';
        failed.Message = full;
        if (issues.length > 0) {
            failed.Errors = issues.map((issue) => ({ Message: issue, Source: 'DealEntityServer' }));
        }
        failed.StartedAt = new Date();
        failed.EndedAt = new Date();
        failed.OriginalValues = this.Fields.map((f) => ({ FieldName: f.CodeName, Value: f.OldValue }));
        this.RegisterResultHistoryEntry(failed);
        return false;
    }

    /**
     * @param reopening this save also sets the status back to an open one (#390). The reopen runs after
     * the save, against the committed row, so a frozen field edited alongside it is still refused; the
     * message then says to save the status change first rather than telling the caller to do what they
     * just did.
     */
    private async checkCloseLock(reopening = false, allowActualCloseDate = false): Promise<string | null> {
        const persistedStatusID = this.GetFieldByName('DealStatusTypeID')?.OldValue as string | null | undefined;
        if (!persistedStatusID) {
            return null;
        }
        const persisted = await this.readStatusLockFlags(persistedStatusID);
        if (!persisted.LocksDeal && !persisted.Absent) {
            return null;
        }

        // FROM HERE THE DEAL IS LOCKED, whatever this particular edit turns out to be. Recorded before
        // the field-by-field verdict below, because the writers downstream care about the LOCK, not about
        // whether this one edit was permitted.
        this._lockedAtSave = true;

        /**
         * The outcome decides one field. golive#206: Loss Notes stays editable on a LOST deal and is
         * frozen on a won one, and the form asks the same function with the same flag — both take it
         * from the status ROW, never from a name.
         *
         * golive#306: A closed deal whose persisted `AccountID` is blank may have its account filled in
         * once without reopening; changing an existing non-blank account or clearing it stays frozen.
         */
        const accountField = this.GetFieldByName('AccountID');
        const accountOld = accountField?.OldValue as string | null | undefined;
        const accountWasBlank = !accountOld || String(accountOld).trim() === '';
        const fillingBlankAccount =
            accountWasBlank && !!this.AccountID && String(this.AccountID).trim() !== '';
        const editable = DealEntityServer.lockEditableFields(persisted.IsLost, fillingBlankAccount);

        /**
         * `OwnerEmployeeID` IS FROZEN, AND IS STILL WRITTEN HERE WHEN THE ROSTER DRIVES IT.
         *
         * It stays out of the editable set on purpose — `SD26` proves a hand-set one is refused, and
         * golive#206 classes Owner as server-written provenance. But golive#206 item 2 also says
         * reassigning a rep on a closed deal is record-keeping and must be allowed, and the stamp has
         * to follow the roster when it does.
         *
         * The form's team panel edits `DealTeamMember` rows, leaving this field clean, so it passed.
         * `DealEntity.SetOwner()` assigns the stamp itself after loading the roster, so it arrived here
         * DIRTY and the lock refused it — which is the deal workspace's owner picker, and it did not
         * work on a closed deal. `CD29` is that case.
         *
         * Asking `RosterDrivesThisSave` is the same question `ownerStampEditRefusal` already asks, which
         * is what stops the two from disagreeing again. It grants nothing a caller could exploit:
         * `stampOwnerFromTeam` re-derives the value from the roster a moment later.
         */
        /**
         * A PERSISTED STATUS WITH NO ROW LOCKS THE DEAL, and its status may still be written.
         *
         * Nothing can prove the deal is open, so it refuses more, never less — the same rule a read
         * FAILURE already follows, with the same editable set (`IsLost` is `false`).
         *
         * `DealStatusTypeID` is exempt so the orphan can be repaired. The exemption only ever sees a move
         * to a NON-locking status: a locking target is planned as `PriorMissing` and refused before this
         * runs, and a target with no row is refused as `Unreadable`.
         */
        const statusRepair = (name: string): boolean => persisted.Absent && name === 'DealStatusTypeID';
        const frozen = (f: { Dirty: boolean; Name: string }): boolean =>
            f.Dirty
            && !editable.has(f.Name)
            && !statusRepair(f.Name)
            && !(allowActualCloseDate && f.Name === 'ActualCloseDate')
            && !(f.Name === 'OwnerEmployeeID' && this.RosterDrivesThisSave);
        const changed = this.Fields.filter(frozen).map((f) => f.Name);

        /**
         * THE CHILD COLLECTIONS COUNT AS CHANGES TOO, and this half did not exist when the lock was
         * written — the collections did not exist either.
         *
         * `PaymentSchedule` and `Team` are COMPANIONS, not fields: they never appear in `this.Fields`,
         * so the header check above cannot see them at all. Without this half, the lock would refuse a
         * renamed deal while a companion edit went straight through.
         *
         * A deal's ORDER LINES are exactly what a contract was derived from, and they are NOT reachable
         * from here — they belong to the order, in the Orders app, and this entity never sees them.
         * Freezing those is bizapps-orders#206.
         *
         * WHICH COLLECTIONS ARE FROZEN IS NOW AN ALLOW-LIST, AND THE DIRECTION MATTERS
         * (bc-aidp-next-golive#206 item 2). Reassigning a rep or correcting a payment schedule after a
         * close is record-keeping, not a change to what was agreed, so `Team` and `PaymentSchedule` are
         * permitted — which today is both of them.
         *
         * This was previously "freeze every dirty companion", enumerated that way deliberately so that a
         * collection added later would be protected without anyone remembering to add it. That property
         * is kept -- which is why this names what is ALLOWED rather than what is frozen. Listing the
         * frozen ones instead would leave the next collection silently editable on a closed deal, and
         * that is the failure the original comment was written against.
         *
         * Guarded by the same already-closed test, so the closing transition may still carry final
         * collection state — a close that writes its last line is legal; editing that line tomorrow is
         * not.
         */
        const dirtyCollections = this.Companions
            .filter((c) => c.Dirty && !DealEntityServer.LOCK_EDITABLE_COMPANIONS.has(c.Name))
            .map((c) => c.Name);

        const all = [...changed, ...dirtyCollections];
        if (all.length === 0) {
            if (fillingBlankAccount && accountField?.Dirty) {
                this._orderStatusWarnings.push(
                    "Account was set on this closed deal; its order's bill-to and any contract were left unchanged.",
                );
            }
            return null;
        }
        if (persisted.LocksDeal && persisted.IsWon && changed.includes('DealStatusTypeID') && !reopening) {
            return await this.alreadyWonRefusal();
        }
        /**
         * golive#207 row 18, verbatim: "This deal is closed. {fields} cannot be changed until the
         * status is set back to Open."
         *
         * The third of the three lock messages, with rows 16 and 17 on this PR. It began on the #205
         * branch, which is where the sentence became TRUE -- until that trigger landed, a status write
         * could not reopen a deal and this refusal had to send the reader to `Sales.ReopenDeal`. It is
         * here instead so that one PR owns one issue, and the sequencing the tester already called out
         * ("the three lock messages assume the close/reopen issue lands") is unchanged: this PR merges
         * with #205's, never before it.
         *
         * NOTHING IS APPENDED FOR INTEGRATORS. An earlier revision added a second sentence naming
         * `Sales.ReopenDeal` and its arguments, on the reasoning that this string reaches an API caller
         * as well as a person. Once setting the status back RUNS the reopen from any path, that is the
         * same instruction spelled longer. A caller who wants the operation directly still finds it
         * named, with its arguments, in the refusal a close that cannot run produces.
         *
         * {fields} IS INTERPOLATED, not spelled out, which the tester asked for in the same breath:
         * the notice "should match whatever #206 settles on". #206 item 3 grows that set from two fields to
         * six -- seven on a Lost deal -- and a hardcoded sentence would have started lying the day
         * it merged.
         *
         * THE SAME LABELS AND THE SAME JOIN AS ROW 16. This sentence used to print raw column names
         * while row 16 printed the on-screen ones, so one refusal said "DealStatusTypeID" and the other
         * said "Deal Status" about the same field. `DealFieldLabel` falls back to the field name, so a
         * frozen field nobody has labelled still reads as its column ─ slightly wrong, rather than
         * taking the notice down.
         */
        const named = JoinLabels(all.map(DealFieldLabel));
        if (persisted.Absent) {
            return (
                `This deal's status (${persistedStatusID}) could not be found, so it is treated as closed. ` +
                `${named} cannot be changed until the status is set to an open one.`
            );
        }
        if (reopening) {
            return DealEntityServer.reopenWithEditsRefusal(named);
        }
        return `This deal is closed. ${named} cannot be changed until the status is set back to Open.`;
    }

    /**
     * The refusal when one save reopens the deal AND changes a frozen field (#390).
     *
     * ── WHY THE EDIT IS REFUSED RATHER THAN APPLIED AFTER THE REOPEN ─────────────────────────────
     *
     * The reopen runs after `super.Save()` because `Sales.ReopenDeal` loads and saves its own copy of
     * this row. Writing the frozen field first would put it on a deal that is still closed, and leave it
     * there if the reopen then failed. Running the reopen first would need this object reloaded and the
     * caller's edits replayed mid-save, with a reopened deal and no edits if the replay failed. Two
     * saves are the honest order, so the message asks for exactly that.
     */
    private static reopenWithEditsRefusal(named: string): string {
        return (
            `This deal is closed, and ${named} cannot be changed in the same save that reopens it. ` +
            'Save the status change on its own first, then make the edit. Nothing was changed.'
        );
    }

    /**
     * The two flags the lock needs off a status row: does it lock the deal, and is it a LOSS.
     *
     * One read for both, because every caller that wants the second also wants the first, and two
     * round trips for two columns of one row is a cost with nothing to show for it.
     *
     * ── THE TWO FAILURE DEFAULTS POINT THE SAME WAY ─────────────────────────────────────────────
     *
     * `LocksDeal` FAILS CLOSED: if the status cannot be read we cannot prove the deal is unlocked, and
     * wrongly allowing an edit to a closed deal is the more expensive mistake. `IsLost` fails to
     * `false` for the same reason read the other way round — `false` means Loss Notes is NOT carved
     * out, so an unreadable status refuses more, never less.
     *
     * ── AND THAT IS WHY `Read` IS REPORTED SEPARATELY ──────────────────────────────────────
     *
     * "Refuses more, never less" holds for the LOCK and inverts for the TRIGGER. `planStatusTransition`
     * reads `LocksDeal` to mean "the target status closes the deal", so the same fail-closed default
     * turns a transient read failure into a REAL CLOSE — stage event, contract, finance tasks, a voided
     * order — on a save that asked for none of it. One default cannot serve both readings, so callers
     * are told whether the row was actually read and decide for themselves.
     *
     * ── `Absent` IS THE READ THAT SUCCEEDED AND FOUND NOTHING ─────────────────────────────────
     *
     * Reported apart from a failure because the two call for different handling of a PRIOR status:
     * a failure fails closed through `LocksDeal`, while an absent row reports `LocksDeal: false` so
     * `planStatusTransition` can let the status be repaired, and `checkCloseLock` locks on `Absent`
     * itself. The flag is read off the row, never assumed: `LocksDeal` and `IsLost` stay `false`.
     */
    private async readStatusLockFlags(
        statusID: string,
    ): Promise<{ LocksDeal: boolean; IsLost: boolean; IsWon: boolean; Read: boolean; Absent: boolean }> {
        if (!GUID_SHAPE.test(statusID)) {
            return { LocksDeal: true, IsLost: false, IsWon: false, Read: false, Absent: false };
        }
        const engine = SalesEngineBase.Instance;
        const metadataProvider = this.ProviderToUse as unknown as IMetadataProvider;
        if (await engine.EnsurePropertyLoaded('_DealStatusTypes', this.ContextCurrentUser, metadataProvider)) {
            const cached = engine.DealStatusTypeById(statusID);
            return {
                LocksDeal: cached?.LocksDeal === true,
                IsLost: cached?.IsLost === true,
                IsWon: cached?.IsWon === true,
                Read: !!cached,
                Absent: !cached,
            };
        }
        const provider = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await provider.RunView(
            {
                EntityName: DEAL_STATUS_ENTITY,
                ExtraFilter: `ID = '${statusID}'`,
                ResultType: 'simple',
                Fields: ['LocksDeal', 'IsLost', 'IsWon'],
            },
            this.ContextCurrentUser,
        );
        if (!result.Success) {
            LogError(
                `DealEntityServer.readStatusLockFlags: could not read status ${statusID}: ${result.ErrorMessage}`,
            );
            return { LocksDeal: true, IsLost: false, IsWon: false, Read: false, Absent: false };
        }
        const row = (result.Results ?? [])[0] as { LocksDeal?: boolean; IsLost?: boolean; IsWon?: boolean } | undefined;
        return {
            LocksDeal: row?.LocksDeal === true,
            IsLost: row?.IsLost === true,
            IsWon: row?.IsWon === true,
            Read: !!row,
            Absent: !row,
        };
    }

    /**
     * When a stale pre-close save hits a deal whose persisted status on disk is already Won, explain
     * that the deal is already Won (and name the contract if one was created) instead of reporting the
     * close-stamp edit refusal (golive#387).
     */
    private async staleWonSaveRefusal(): Promise<string | null> {
        if (!this.IsSaved) return null;
        const persistedStatusID = this.GetFieldByName('DealStatusTypeID')?.OldValue as string | null | undefined;
        if (!persistedStatusID) return null;
        const persisted = await this.readStatusLockFlags(persistedStatusID);
        if (!persisted.LocksDeal || !persisted.IsWon) return null;
        return this.alreadyWonRefusal();
    }

    private async alreadyWonRefusal(): Promise<string> {
        const contractID =
            (this.ContractID ?? (this.GetFieldByName('ContractID')?.OldValue as string | null | undefined)) ?? null;
        let contractNumber: string | null = null;
        if (contractID && GUID_SHAPE.test(String(contractID))) {
            try {
                const provider = this.ProviderToUse as unknown as IRunViewProvider | undefined;
                if (provider?.RunView) {
                    const result = await provider.RunView<{ ContractNumber: string | null }>(
                        {
                            EntityName: 'MJ_BizApps_Contracts: Contracts',
                            ExtraFilter: `ID = '${contractID}'`,
                            ResultType: 'simple',
                            Fields: ['ContractNumber'],
                        },
                        this.ContextCurrentUser,
                    );
                    if (result?.Success) {
                        contractNumber = (result.Results ?? [])[0]?.ContractNumber ?? null;
                    }
                }
            } catch {
                contractNumber = null;
            }
        }
        return AlreadyWonRefusal(this.DealNumber || this.Name, contractNumber);
    }

    /* ── Parties ────────────────────────────────────────────────────────────── */

    /**
     * Refuses a customer, primary contact or billing contact that this save writes and the database no
     * longer holds.
     *
     * Only a value the caller SUPPLIES is checked. One already on disk is guaranteed by
     * `FK_Deal_SalesAccount`, `FK_Deal_PrimaryContact` and `FK_Deal_BillingContact`, so reading it again
     * proves nothing. The billing contact does not reach the embedded order, but a stale one still fails
     * on its own foreign key as a SQL error rather than by name. A
     * supplied value can name a row that does not exist in two measured ways: it was picked from a list
     * read before a data reload re-keyed the customers, or the inline-create slide-in reported an id
     * other than the one it wrote (`DECISIONS-NEEDED.md` DN-19, the "INTERMITTENT" entry).
     *
     * A malformed id is refused without a read, so it never reaches the filter.
     *
     * A read that FAILS does not refuse. The constraints still hold, so the save loses only this
     * clearer message; refusing on a transient read would block every deal edit instead.
     */
    private async missingPartyRefusal(): Promise<string | null> {
        const checks = this.suppliedParties();
        if (!checks.length) {
            return null;
        }

        const malformed = checks.filter((c) => !GUID_SHAPE.test(c.ID));
        if (malformed.length) {
            return this.missingPartyMessage(malformed.map((c) => ({ ...c, NotSetUp: false })));
        }

        const provider = this.ProviderToUse as unknown as IRunViewProvider;
        const results = await provider.RunViews(
            checks.map((c) => ({
                EntityName: c.EntityName,
                ExtraFilter: `ID = '${c.ID}'`,
                ResultType: 'simple' as const,
                Fields: ['ID'],
            })),
            this.ContextCurrentUser,
        );

        const missing = checks.filter((c, i) => {
            const result = results[i];
            if (!result?.Success) {
                LogError(`DealEntityServer.missingPartyRefusal: could not read ${c.Label} ${c.ID}: ${result?.ErrorMessage}`);
                return false;
            }
            return (result.Results ?? []).length === 0;
        });
        if (!missing.length) {
            return null;
        }

        return this.missingPartyMessage(await this.classifyMissingParties(missing));
    }

    /**
     * Tells the two cases apart, because they need different actions from the rep. A Sales Account or
     * Sales Contact shares its Organization's or Person's ID (IsA), so the deal panels on those forms
     * pre-fill the record's own ID; when that record was never set up for sales, there is nothing to
     * pick again. A party whose parent is gone too was a stale pick. Only runs on the refusal path, and
     * a failed read falls back to the stale-pick wording.
     */
    private async classifyMissingParties(missing: PartyCheck[]): Promise<MissingParty[]> {
        const provider = this.ProviderToUse as unknown as IRunViewProvider;
        const parents = await provider.RunViews(
            missing.map((c) => ({
                EntityName: c.ParentEntityName,
                ExtraFilter: `ID = '${c.ID}'`,
                ResultType: 'simple' as const,
                Fields: ['ID'],
            })),
            this.ContextCurrentUser,
        );
        return missing.map((c, i) => {
            const parent = parents[i];
            return { ...c, NotSetUp: !!parent?.Success && (parent.Results ?? []).length > 0 };
        });
    }

    /** The rep-facing refusal. The IDs go to the log only: they mean nothing to a rep. */
    private missingPartyMessage(missing: MissingParty[]): string {
        LogError(
            `DealEntityServer.missingPartyRefusal: ${missing
                .map((c) => `${c.Label} ${c.ID} ${c.NotSetUp ? 'has no sales row' : 'does not exist'}`)
                .join('; ')}`,
        );
        const sentences = missing.map((c) => {
            if (!c.NotSetUp) {
                return `The selected ${c.Label} no longer exists. Pick it again from the list.`;
            }
            return c.Label === 'customer'
                ? 'The selected customer is not set up as a sales customer. Add the organization as a ' +
                      'sales account first, or pick another customer.'
                : `The selected ${c.Label} is not set up as a sales contact. Add the person as a ` +
                      'sales contact first, or pick another contact.';
        });
        return `Nothing was saved. ${sentences.join(' ')}`;
    }

    private suppliedParties(): PartyCheck[] {
        const checks: PartyCheck[] = [];
        if (this.AccountID && this.callerSuppliedValue('AccountID', this.AccountID)) {
            checks.push({
                EntityName: SALES_ACCOUNT_ENTITY,
                ParentEntityName: ORGANIZATION_ENTITY,
                ID: this.AccountID,
                Label: 'customer',
            });
        }
        if (this.PrimaryContactID && this.callerSuppliedValue('PrimaryContactID', this.PrimaryContactID)) {
            checks.push({
                EntityName: SALES_CONTACT_ENTITY,
                ParentEntityName: PERSON_ENTITY,
                ID: this.PrimaryContactID,
                Label: 'primary contact',
            });
        }
        if (this.BillingContactID && this.callerSuppliedValue('BillingContactID', this.BillingContactID)) {
            checks.push({
                EntityName: SALES_CONTACT_ENTITY,
                ParentEntityName: PERSON_ENTITY,
                ID: this.BillingContactID,
                Label: 'billing contact',
            });
        }
        return checks;
    }

    /* ── Selling company ────────────────────────────────────────────────────── */

    /**
     * Refuses a deal whose company is not actively linked to its pipeline through `PipelineCompany`.
     *
     * A pipeline can serve several companies, so the deal's company is the rep's choice and can no
     * longer be copied from the pipeline. What stays checkable is that the choice is one the pipeline
     * offers. A CHECK constraint cannot reach across the link, so it is checked here, on every save, for
     * every caller — the form, the workspace, imports and Actions alike.
     *
     * Keyed on either half moving, like the stage check: an existing deal whose link was later retired
     * (`IsActive = 0`) keeps saving ordinary edits, and is refused only when a save changes its company
     * or its pipeline.
     *
     * A missing pipeline or company is left to `Validate()`, which already names it.
     */
    private async companyLinkedToPipelineRefusal(): Promise<string | null> {
        const pipelineID = this.PipelineID;
        const companyID = this.CompanyID;
        if (!pipelineID || !companyID) {
            return null;
        }

        const companyDirty = this.GetFieldByName('CompanyID')?.Dirty === true;
        const pipelineDirty = this.GetFieldByName('PipelineID')?.Dirty === true;
        if (this.IsSaved && !companyDirty && !pipelineDirty) {
            return null;
        }
        if (!GUID_SHAPE.test(pipelineID)) {
            return 'the pipeline on this deal is not a valid ID.';
        }
        if (!GUID_SHAPE.test(companyID)) {
            return 'the company on this deal is not a valid ID.';
        }

        const engine = SalesEngineBase.Instance;
        const metadataProvider = this.ProviderToUse as unknown as IMetadataProvider;
        if (await engine.EnsurePropertyLoaded('_PipelineCompanies', this.ContextCurrentUser, metadataProvider)) {
            const linked = engine
                .PipelineCompaniesForPipeline(pipelineID, true)
                .some((r) => UUIDsEqual(r.CompanyID, companyID));
            if (!linked) {
                return 'the pipeline on this deal is not available to its company. Pick a pipeline linked to the company, or link the company to the pipeline.';
            }
            return null;
        }
        const viewProvider = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await viewProvider.RunView<PipelineCompanyLinkRow>(
            {
                EntityName: PIPELINE_COMPANY_ENTITY,
                ExtraFilter: `PipelineID = '${pipelineID}' AND CompanyID = '${companyID}' AND IsActive = 1`,
                ResultType: 'simple',
                Fields: ['ID'],
            },
            this.ContextCurrentUser,
        );
        if (!result.Success) {
            throw new Error(`DealEntityServer: could not read the pipeline's companies: ${result.ErrorMessage}`);
        }
        if ((result.Results ?? []).length === 0) {
            return 'the pipeline on this deal is not available to its company. Pick a pipeline linked to the company, or link the company to the pipeline.';
        }
        return null;
    }

    /**
     * Refuses a deal whose stage belongs to a different pipeline (bc-aidp-next-golive#291).
     *
     * ── WHY REFUSE RATHER THAN CORRECT ──────────────────────────────────────────────────────────
     *
     * A wrong stage has no derivable right answer. Moving the deal to the pipeline's first stage
     * would be inventing a position in a sales process nobody chose, and keeping the stage while
     * changing the pipeline would be the same invention from the other end. So this asks the caller
     * instead, as the company check above does.
     *
     * ── IT DID NOT SIT INERT ────────────────────────────────────────────────────────────────────
     *
     * A B2B deal saved with a D2C stage was accepted, and `applyStageDefaults` then took that stage's
     * `Probability`, `ForecastCategoryTypeID` and `DealStatusTypeID`. The mismatch rewrote the deal's
     * forecast numbers from a pipeline it does not belong to, which is why this is a refusal on the
     * write path rather than a lint on the form: the form is one of the callers, and imports and
     * Actions reach the same code without passing through it.
     *
     * A CHECK constraint cannot express this — it cannot reach across the foreign key to compare the
     * stage's pipeline with the deal's — which is the same reason the company check lives here.
     *
     * ── KEYED ON EITHER HALF MOVING ─────────────────────────────────────────────────────────────
     *
     * An existing deal whose stage and pipeline already disagree is left alone unless this save
     * touches one of them, matching how every other rule in this class is keyed. Converted deals sit
     * in legacy pipelines (#257) and some of them may already be inconsistent; refusing a rename or a
     * note on one of those would be a rule nobody asked for, arriving nowhere near the edit that
     * triggered it. A save that MOVES either half is a caller stating the pair, and that is checked.
     */
    private async stageBelongsToPipelineRefusal(): Promise<string | null> {
        const stageID = this.PipelineStageID;
        const pipelineID = this.PipelineID;
        if (!stageID || !pipelineID) {
            // No pipeline is `Validate()`'s complaint, and no stage is a legitimate state — a deal can
            // be created before anyone positions it. Neither is this rule's business.
            return null;
        }

        const stageDirty = this.GetFieldByName('PipelineStageID')?.Dirty === true;
        const pipelineDirty = this.GetFieldByName('PipelineID')?.Dirty === true;
        if (this.IsSaved && !stageDirty && !pipelineDirty) {
            return null;
        }
        if (!GUID_SHAPE.test(stageID)) {
            return 'the stage on this deal is not a valid ID.';
        }
        if (!GUID_SHAPE.test(pipelineID)) {
            return 'the pipeline on this deal is not a valid ID.';
        }

        let stage: StagePipelineRow | undefined;
        const engine = SalesEngineBase.Instance;
        const metadataProvider = this.ProviderToUse as unknown as IMetadataProvider;
        if (await engine.EnsurePropertyLoaded('_PipelineStages', this.ContextCurrentUser, metadataProvider)) {
            const cachedStage = engine.PipelineStageById(stageID);
            if (cachedStage) {
                stage = {
                    Name: cachedStage.Name ?? null,
                    PipelineID: cachedStage.PipelineID ?? null,
                    Pipeline: cachedStage.Pipeline ?? engine.PipelineById(cachedStage.PipelineID)?.Name ?? null,
                };
            }
        } else {
            const viewProvider = this.ProviderToUse as unknown as IRunViewProvider;
            const result = await viewProvider.RunView<StagePipelineRow>(
                {
                    EntityName: STAGE_ENTITY,
                    ExtraFilter: `ID = '${stageID}'`,
                    ResultType: 'simple',
                    Fields: ['Name', 'PipelineID', 'Pipeline'],
                },
                this.ContextCurrentUser,
            );
            if (!result.Success) {
                throw new Error(`DealEntityServer: could not read the stage's pipeline: ${result.ErrorMessage}`);
            }
            stage = (result.Results ?? [])[0];
        }
        if (!stage) {
            return `the stage on this deal could not be read, so it cannot be checked against the pipeline.`;
        }

        /**
         * LOWERCASED BEFORE COMPARING, like every other id comparison in this class -- SQL Server hands
         * back uppercase GUIDs and client code generates lowercase. The stage-event writer carried this
         * bug once and recorded self-transitions because of it; the comment above `stageMoved` tells
         * that story.
         */
        if (String(stage.PipelineID ?? '').toLowerCase() === String(pipelineID).toLowerCase()) {
            return null;
        }

        const stageName = stage.Name ?? stageID;
        const owner = stage.Pipeline ?? 'another pipeline';
        return (
            `the stage "${stageName}" belongs to ${owner}, not to this deal's pipeline. `
            + `Pick a stage from the deal's own pipeline, or change the pipeline first.`
        );
    }

    /* ── Owner stamp (§5.1) ─────────────────────────────────────────────────── */

    /**
     * Maintains `Deal.OwnerEmployeeID` from whichever team member holds the owner role.
     *
     * `SetOwner` — the intent-expressing half — is on {@link DealEntity}, because the workspace's owner
     * picker has to express the same thing. What is server-only is this: keeping the DENORMALIZED stamp
     * true. `DealTeamMember` is the source of truth; the stamp exists only so "my deals" and per-rep
     * boards need no join, and nothing outside this hierarchy may write it.
     *
     * GUARDED ON THE COLLECTION BEING AUTHORITATIVE, which is the whole subtlety. A save that never
     * touched the roster has an empty, never-loaded `Team` — and deriving "no owner" from that would
     * silently CLEAR the stamp on every ordinary header edit. So the stamp is only rewritten when the
     * collection was actually loaded, or actually appended to.
     *
     * Both conditions are needed because `Add()` and `Create()` do not mark a collection loaded: a new
     * deal whose roster was composed in the browser arrives with `IsLoaded === false` and `Count > 0`.
     */
    /**
     * Why a direct write to `OwnerEmployeeID` is refused, or null when this save is not doing that.
     *
     * ── THE HOLE THIS CLOSES, AND WHY IT WAS NOT OBVIOUS ────────────────────────────────────────
     *
     * {@link stampOwnerFromTeam} is guarded on the roster having participated in the save, and that
     * guard is correct — without it, an ordinary header edit would derive "no owner" from an unloaded
     * collection and CLEAR the stamp. But its consequence was two paths and a refusal on neither: a
     * save carrying the roster silently DISCARDED a hand-set stamp, and a header-only save silently
     * KEPT one. The second is the damaging half. It left the app able to hold a deal whose owner column
     * and owner-role team row name different people, reached by a plain `BaseEntity.Save()` with no
     * error and no warning — and the stamp exists precisely so per-rep rollups need no join, so a
     * rollup could disagree with the roster it was meant to shortcut. Proven against the database by
     * `scripts/audit-story-evidence.mjs` (E3) before this existed.
     *
     * ── WHY REFUSE RATHER THAN QUIETLY RE-DERIVE ────────────────────────────────────────────────
     *
     * Because the caller believed they were setting the owner. Correcting them in silence produces the
     * same wrong outcome as before — the owner is not who they said — with no way to notice. The
     * message names the Internal team panel, which is where a person actually changes the owner;
     * `DealEntity.SetOwner` is the same operation in code, and the wording is the tester's (golive#207).
     *
     * ── WHY `SetOwner` IS NOT CAUGHT BY THIS ────────────────────────────────────────────────────
     *
     * It calls `Team.Load()` first, so `IsLoaded` is true by the time it assigns the stamp: the roster
     * IS part of that save, and the server re-derives the same value from it a moment later. The two
     * conditions mirror `stampOwnerFromTeam`'s guard exactly, which is what keeps them from disagreeing.
     */
    /**
     * A caller-supplied `OwnerEmployeeID` loses to the roster, and the override is REPORTED.
     *
     * ── THIS USED TO REFUSE THE WHOLE SAVE, AND THAT COST MORE THAN IT PROTECTED ────────────────
     *
     * `SD26` asserted the refusal and its comment said why a correction was rejected: *"A save that
     * quietly fixed the value would produce the same surprise — the owner is not who the caller said
     * — with nothing to notice."* That objection is right, and it is an argument for NOTICING, not
     * for refusing. Hence the warning below.
     *
     * What refusing cost, found in review of sales#147: a deal page open since before someone used
     * the Internal team grid sends back the owner it LOADED. The server sees a value that differs
     * from the row it just read, reads that as a hand-set owner, and refuses — so an unrelated edit
     * to Next Step is lost, and the message tells the user to do the thing they just did. There is no
     * signal in the payload separating a stale value from a deliberate one, so no narrower rule works.
     *
     * ── IT IS ALSO WHAT THE SIBLING FIELD ALREADY DOES ──────────────────────────────────────────
     *
     * `OwnerEmployeeID` is `serverMaintained` in the form's field list and derived, with exactly one
     * right answer obtainable elsewhere (the owner-role team member), so a supplied value is overwritten
     * rather than argued with. `CompanyID` used to be the same, copied from the pipeline; it is the rep's
     * choice now that a pipeline serves several companies, and is checked instead.
     *
     * Loading the roster is what makes the override happen: `stampOwnerFromTeam()` runs below and is
     * guarded by `RosterDrivesThisSave`, which asks `Team.IsLoaded`. A load failure leaves the roster
     * absent, the derivation declines, and the supplied value stands — so the failure is recorded as a
     * warning too rather than passing silently.
     */
    private async overrideSuppliedOwnerStamp(): Promise<void> {
        if (this.RosterDrivesThisSave) {
            return;   // the roster is already part of this save; the stamp is derived from it below
        }
        if (!this.callerSuppliedValue('OwnerEmployeeID', this.OwnerEmployeeID)) {
            return;   // nobody supplied it. The common case.
        }

        try {
            await this.Team.Load();
        } catch (err) {
            this._ownerStampWarnings.push(
                'The owner is set from the deal team, and the team could not be read to check it, so the '
                + `value supplied was left as it was. ${err instanceof Error ? err.message : String(err)}`,
            );
            return;
        }

        this._ownerStampWarnings.push(
            'The owner is set from the deal team, so the value supplied with this save was replaced by '
            + 'the person in the deal\'s Owner role. Change the Owner role on the Internal team panel to change it.',
        );
    }

    /**
     * Is the ROSTER driving this save, rather than a caller naming an owner out of thin air?
     *
     * Three places need this answer and they must never disagree, which is how a defect got in:
     * `ownerStampEditRefusal` and `stampOwnerFromTeam` each spelled the condition out, `checkCloseLock`
     * did not ask at all, and `DealEntity.SetOwner()` — which loads the roster and then assigns the
     * stamp — was refused on a locked deal for editing a frozen field. golive#206 item 2 says
     * reassigning a rep after close is record-keeping and must be allowed.
     *
     * `Team.Load()` is what makes it true, and `SetOwner` calls it first. A caller who hand-sets
     * `OwnerEmployeeID` without touching the roster gets `false` here and the refusal it deserves.
     * A caller who sets BOTH gets no advantage: `stampOwnerFromTeam` re-derives the stamp from the
     * roster afterwards and overwrites whatever was supplied.
     */
    private get RosterDrivesThisSave(): boolean {
        return this.Team.IsLoaded || this.Team.Count > 0;
    }

    /**
     * Gives a NEW deal an owner: whoever is creating it, otherwise the account's owner.
     *
     * ── WHY THIS EXISTS ─────────────────────────────────────────────────────────────────────────────
     *
     * Nothing populated `DealTeamMember`. Not the deal type, not the pipeline, not the account — a deal
     * was born with an empty roster, `stampOwnerFromTeam()` had nothing to derive from, and the Overview
     * then reported "No owner assigned." on a deal created seconds earlier. Worse, the form's team panel
     * is gated on the deal being saved, so at the moment of creation there was no way to supply one
     * either: every new deal was unowned and stayed that way until somebody noticed.
     *
     * ── WHY IT IS HERE AND NOT ON THE FORM ──────────────────────────────────────────────────────────
     *
     * `DealTeamMember` is the source of truth for who is on a deal and `Deal.OwnerEmployeeID` is a stamp
     * derived from it, so a form that wrote either would be the second authority on membership. Putting
     * it in `Save()` means an Action, an agent and the HubSpot importer all get the same default from
     * the same code, which is the whole reason the owner rules live on the entity.
     *
     * ── THE ORDER OF PREFERENCE, AND WHY ────────────────────────────────────────────────────────────
     *
     * The CREATOR first. The people who enter deals are the people who work them, so a deal that
     * defaulted to the account's owner had to be reassigned by hand on every create — and reassigning
     * is the slow path, through the deal team. The account's owner is the fallback for a creator with
     * no linked Employee (the importer, an agent, `System`), so those deals still land on whoever runs
     * the customer rather than on nobody. A creator who has an Employee never costs an account read.
     *
     * This reverses the first version, which put the account's owner first on the theory that an admin
     * might be typing a deal in on a rep's behalf (bc-aidp-next-golive#415). That case is a
     * reassignment after save; the common case is a rep entering their own deal.
     *
     * ── EVERY WAY THIS DECLINES TO ACT ──────────────────────────────────────────────────────────────
     *
     * It is a DEFAULT, not a rule, so each of these leaves the deal exactly as the caller left it:
     *
     *  - not a create. An update never needs one; re-deriving on every save would silently re-own a
     *    deal whose owner had been deliberately removed.
     *  - the caller already supplied a roster. `RosterDrivesThisSave` is the same guard
     *    `stampOwnerFromTeam` uses, so an importer or an Action that sets its own team is never
     *    second-guessed — and the two cannot disagree about what "the caller is managing this" means.
     *  - nothing resolves. A context user with no linked Employee (`System` and `Anonymous` have none)
     *    on a deal whose account has no owner leaves it unowned, which is exactly what happens today. Refusing the
     *    save because we could not GUESS an owner would turn a working create into a broken one.
     *
     * A failure to READ the account is also not fatal, for the same reason: the deal still saves, just
     * without a default. The one thing this must never do is cost someone a deal they were creating.
     */
    /**
     * Defaults `Deal.CurrencyID` on create, from the SELLING COMPANY'S functional currency.
     *
     * ── WHAT THIS FIXES (bc-aidp-next-golive#259 item 3) ────────────────────────────────────────
     *
     * "On Commercial section, Currency ID is blank. We should default to USD (ideally configurable by
     * company or at least a global default)." Both halves of that are answered, and per-company is the
     * one that actually ships: `AccountingCompanyProfile.FunctionalCurrencyCode` already records what
     * a company sells in, keyed on the same id as `__mj.Company`, which is exactly what `CompanyID`
     * was stamped to a few lines above. Reading it beats inventing a sales-side setting that would
     * immediately be a second answer to a question accounting already answers.
     *
     * ── WHY A DERIVED DEFAULT AND NOT A COLUMN DEFAULT ─────────────────────────────────────────
     *
     * A `DEFAULT 'USD'` on the column, or a DefaultValue in metadata, is a CONSTANT — it cannot ask
     * which company is selling. It would also apply to the importer and to every row a migration
     * writes, which is a different decision from "a rep created a deal and did not pick a currency".
     *
     * ── THE THREE THINGS IT WILL NOT DO ────────────────────────────────────────────────────────
     *
     * 1. NOT ON A LOCKED DEAL. A closed deal is the record of what was agreed. Until golive #486 this
     *    ran only at create; older and migrated deals then kept no currency, so it now fills an empty
     *    currency on every save of an open deal.
     * 2. NOT OVER A CALLER'S CHOICE. A supplied `CurrencyID` is left exactly as it is.
     * 3. NEVER REFUSES THE SAVE. Every failure path returns and leaves the field null, which is the
     *    state this method found. It sits outside the stamp try/catch for that reason: a *stamp* that
     *    cannot be resolved is a broken deal and must refuse, but a DEFAULT that cannot be resolved is
     *    just an unfilled field. A default that breaks creation is worse than no default.
     *
     * Absence of accounting is therefore ordinary, not exceptional: a host without it creates deals
     * with no currency exactly as it did before this existed.
     */
    // Named for where it started; since golive #486 it also fills an empty currency on update.
    private async defaultCurrencyOnCreate(): Promise<void> {
        if (this._lockedAtSave || this.CurrencyID) {
            return;
        }
        if (!this.CompanyID) {
            return; // no selling company resolved, so nothing to ask
        }

        const code = (await this.companyFunctionalCurrencyCode()) ?? FALLBACK_CURRENCY_CODE;
        const currencyID = await this.currencyIDForCode(code);
        if (currencyID) {
            this.CurrencyID = currencyID;
        }
    }

    /**
     * Fills an empty `TermMonths` from the pipeline's Close Won Policy and an empty `StartDate` from
     * `ExpectedCloseDate` (golive #486). Never on a locked deal, never over a value, never refusing the
     * save: a pipeline that cannot be read leaves the term empty.
     */
    private async defaultEmptyTermAndStart(): Promise<void> {
        if (this._lockedAtSave) {
            return;
        }
        const pipelineTerm = this.TermMonths == null ? await this.pipelineDefaultTermMonths() : null;
        const plan = PlanCommercialDefaults(
            { TermMonths: this.TermMonths, StartDate: this.StartDate, ExpectedCloseDate: this.ExpectedCloseDate },
            pipelineTerm,
        );
        if (plan.TermMonths !== undefined) this.TermMonths = plan.TermMonths;
        if (plan.StartDate !== undefined) this.StartDate = plan.StartDate;
    }

    /** The deal's pipeline's Close Won Policy `TermMonths`, or null when there is none to read. */
    private async pipelineDefaultTermMonths(): Promise<number | null> {
        if (!this.PipelineID || !GUID_SHAPE.test(this.PipelineID)) {
            return null;
        }
        const result = await (this.ProviderToUse as unknown as IRunViewProvider).RunView<{ CloseWonPolicy: string | null }>(
            {
                EntityName: PIPELINE_ENTITY,
                ExtraFilter: `ID='${this.PipelineID}'`,
                ResultType: 'simple',
                Fields: ['CloseWonPolicy'],
            },
            this.ContextCurrentUser,
        );
        return result.Success ? PipelineDefaultTermMonths((result.Results ?? [])[0]?.CloseWonPolicy) : null;
    }

    /**
     * Stamps `Deal.CreationDate` from the server's clock on create when the caller did not supply one (#532).
     *
     * `EntityField`'s constructor evaluates `DefaultValue = 'getutcdate()'` during `NewRecord()`, setting
     * `Value = new Date()` at construction time while leaving `NeverSet = true`. Any explicit assignment
     * by a caller (an importer setting a historical creation date, or a check supplying a specific instant)
     * flips `NeverSet` to `false`.
     *
     * READ IT THROUGH THE PUBLIC `NeverSet` ACCESSOR, never the backing field. This used to reach for a
     * private `_NeverSet` through a cast; MJ 6.2.0 renamed the backing field to `_neverSet` and exposed the
     * public getter, so the cast silently read `undefined` and the re-stamp below stopped firing — every new
     * deal kept its `NewRecord()` instant instead of the save clock, and only `save-deal.SD45` noticed.
     *
     * Re-stamping here when `NeverSet` is still `true` (or when a caller cleared `CreationDate` to null
     * before saving) ensures that:
     *   1. A deal created without an explicit `CreationDate` gets the server's save-time clock rather than
     *      the instant `NewRecord()` happened to run (or failing `Validate()` when `CreationDate` was nulled).
     *   2. An importer or API caller that explicitly sets a historical `CreationDate` on a new deal keeps
     *      the date it supplied.
     *   3. Updates (`this.IsSaved`) are never touched, so an open deal's `CreationDate` remains editable.
     */
    private defaultCreationDateOnCreate(): void {
        if (this.IsSaved) {
            return;
        }
        const field = this.GetFieldByName('CreationDate');
        if (!this.CreationDate || field?.NeverSet === true) {
            this.CreationDate = new Date();
        }
    }

    /**
     * The functional currency CODE of the selling company, or null when accounting is absent, has no
     * profile for this company, or the read fails.
     *
     * Returning null rather than throwing is the contract {@link defaultCurrencyOnCreate} depends on.
     */
    private async companyFunctionalCurrencyCode(): Promise<string | null> {
        const provider = this.ProviderToUse as unknown as IMetadataProvider;
        if (!provider.Entities.find((e) => e.Name === ACCOUNTING_COMPANY_PROFILE_ENTITY)) {
            return null; // accounting is not installed on this host
        }
        /**
         * VALIDATED RATHER THAN ESCAPED, AND IT RETURNS RATHER THAN THROWS — the same judgement
         * `accountOwnerEmployeeID` records: this id is our own stamped column, and refusing a deal
         * because it did not look like a GUID would cost the rep their work to protect a query that
         * simply does not need to run.
         */
        if (!/^[0-9a-fA-F-]{36}$/.test(this.CompanyID)) {
            return null;
        }

        const viewProvider = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await viewProvider.RunView<AccountingCompanyCurrencyRow>(
            {
                EntityName: ACCOUNTING_COMPANY_PROFILE_ENTITY,
                ExtraFilter: `ID='${this.CompanyID}'`,
                ResultType: 'simple',
                Fields: ['FunctionalCurrencyCode'],
            },
            this.ContextCurrentUser,
        );
        // RunView does not throw. A failed read means no default, not a failed save.
        if (!result.Success) {
            return null;
        }
        const code = (result.Results ?? [])[0]?.FunctionalCurrencyCode;
        return typeof code === 'string' && code.trim().length > 0 ? code.trim() : null;
    }

    /** The id of the active currency carrying `code`, or null when there is none to point at. */
    private async currencyIDForCode(code: string): Promise<string | null> {
        const provider = this.ProviderToUse as unknown as IMetadataProvider;
        if (!provider.Entities.find((e) => e.Name === CURRENCY_ENTITY)) {
            return null;
        }
        /**
         * THE CODE IS CONSTRAINED, AND IS STILL CHECKED. `Currency.Code` is `CHAR(3)` with a
         * `CK_Currency_Code` uppercase constraint, so a legitimate value cannot carry a quote — but
         * this one arrives from another app's table rather than from this code, and "the constraint
         * makes it safe" is an argument about the schema as it is today, not about the string in hand.
         */
        if (!/^[A-Za-z]{3}$/.test(code)) {
            return null;
        }

        const viewProvider = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await viewProvider.RunView<CurrencyIDRow>(
            {
                EntityName: CURRENCY_ENTITY,
                ExtraFilter: `Code='${code.toUpperCase()}' AND IsActive=1`,
                ResultType: 'simple',
                Fields: ['ID'],
            },
            this.ContextCurrentUser,
        );
        if (!result.Success) {
            return null;
        }
        return (result.Results ?? [])[0]?.ID ?? null;
    }

    private async seedOwnerOnCreate(): Promise<void> {
        if (this.IsSaved) {
            return; // a default belongs to birth, not to every subsequent save
        }
        if (this.RosterDrivesThisSave) {
            return; // the caller is managing the team; do not second-guess it
        }

        const employeeID =
            (await this.renewedDealOwnerEmployeeID()) ??
            this.creatorEmployeeID() ??
            (await this.accountOwnerEmployeeID());
        if (!employeeID) {
            return; // nothing to default to — an unowned deal is the honest outcome
        }

        /**
         * `SetOwner` owns the roster mechanics: unique on (deal, employee, role), so replacing an owner
         * is a remove plus an add with deletions contributing first. Restating that here would be a
         * second implementation of the same intent.
         *
         * WRAPPED BECAUSE `ResolveOwnerRoleID` THROWS. It refuses when no active `DealRole` carries
         * `IsOwnerRole` — correct when someone deliberately assigns an owner, since silently doing
         * nothing would be worse. But this is a DEFAULT nobody asked for, and letting it throw would
         * mean a deployment that had not seeded that role could no longer create deals at all. A
         * default that breaks creation is worse than no default, which is the one thing this must
         * never do.
         *
         * The seeded role is the vocabulary rule, not a code branch: `metadata/deal-roles` ships
         * `OWNER` with `IsOwnerRole = 1`, and a host missing it is misconfigured in a way the deal team
         * panel will report the moment anyone opens it.
         */
        try {
            await this.SetOwner(employeeID);
        } catch (e) {
            LogError(
                `DealEntityServer: could not default the owner on create; the deal is saved without one. ${
                    e instanceof Error ? e.message : String(e)
                }`,
            );
        }
    }

    /**
     * When a new deal renews an existing contract (`RenewsContractID`), look up the owner of the
     * original deal that produced that contract so the renewal starts with the original owner (#598).
     * Fail-open like `accountOwnerEmployeeID`: a malformed ID or failed read falls through cleanly.
     */
    private async renewedDealOwnerEmployeeID(): Promise<string | null> {
        const contractID = this.RenewsContractID;
        if (!contractID || !/^[0-9a-fA-F-]{36}$/.test(contractID)) {
            return null;
        }
        const provider = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await provider.RunView<{ OwnerEmployeeID: string | null }>(
            {
                EntityName: 'MJ_BizApps_Sales: Deals',
                ExtraFilter: `ContractID='${contractID}' AND OwnerEmployeeID IS NOT NULL`,
                OrderBy: 'ActualCloseDate DESC, __mj_CreatedAt DESC',
                MaxRows: 1,
                ResultType: 'simple',
                Fields: ['OwnerEmployeeID'],
            },
            this.ContextCurrentUser,
        );
        if (!result.Success) {
            return null;
        }
        return (result.Results ?? [])[0]?.OwnerEmployeeID ?? null;
    }

    /** The owner of the account this deal is for, or null when there is no account or no owner. */
    private async accountOwnerEmployeeID(): Promise<string | null> {
        if (!this.AccountID) {
            return null;
        }
        /**
         * VALIDATED, NOT ESCAPED, AND IT RETURNS RATHER THAN THROWS.
         *
         * `DealLockOrderLineVeto` has a `SafeID` that throws, which is right there: those ids arrive
         * from Orders and a malformed one is a bug worth stopping on. Here the id is our own field on a
         * deal somebody is creating, and refusing the save because it did not look like a GUID would
         * cost them the deal to protect a query that simply does not need to run. No id, no default.
         */
        if (!/^[0-9a-fA-F-]{36}$/.test(this.AccountID)) {
            return null;
        }

        const provider = this.ProviderToUse as unknown as IRunViewProvider;
        const result = await provider.RunView<{ OwnerEmployeeID: string | null }>(
            {
                EntityName: 'MJ_BizApps_Sales: Sales Accounts',
                ExtraFilter: `ID='${this.AccountID}'`,
                ResultType: 'simple',
                Fields: ['OwnerEmployeeID'],
            },
            this.ContextCurrentUser,
        );
        // RunView does not throw. A failed read means no default, not a failed save.
        if (!result.Success) {
            return null;
        }
        return (result.Results ?? [])[0]?.OwnerEmployeeID ?? null;
    }

    /**
     * The Employee behind the user doing the creating, or null when they have none.
     *
     * READ AS A STRING despite `UserInfo.EmployeeID` being typed `number` in `@memberjunction/core`.
     * The column is a `uniqueidentifier` — verified against the database, where this user's value is a
     * GUID — so the declared type is stale. Trusting it would coerce a GUID through a numeric type and
     * produce `NaN` or a truncated id, which would then be written into a foreign key.
     */
    private creatorEmployeeID(): string | null {
        const user = this.ContextCurrentUser as unknown as { EmployeeID?: string | number | null } | null;
        const id = user?.EmployeeID;
        return typeof id === 'string' && id.trim().length > 0 ? id : null;
    }

    /**
     * Delete an open deal that was never closed, with its child rows and its unconfirmed order, in one
     * transaction (golive#429). Who may delete which deal, and why the child rows go by SQL, is in
     * `deal-delete.ts`.
     *
     * Without this the base delete removed only the deal row, which every saved deal's team row blocks
     * with a foreign key, so the user saw a generic failure. Now a refused delete says why.
     */
    public override async Delete(options?: EntityDeleteOptions): Promise<boolean> {
        if (!this.IsSaved) {
            return super.Delete(options);
        }
        if (!this.CheckPermissions(EntityPermissionType.Delete, false)) {
            return this.refuseDelete(`${this.dealLabel()} was not deleted: your roles do not allow deleting deals.`);
        }
        const provider = this.ProviderToUse as unknown as IMetadataProvider;
        let refusal: string | null;
        try {
            const facts = await ReadDealDeleteFacts(this.dealDeleteSubject(), provider, this.ContextCurrentUser);
            refusal = DealDeleteRefusal(facts, this.Name ?? '');
        } catch (err) {
            return this.refuseDelete(
                `${this.dealLabel()} was not deleted, because it could not be checked: ${err instanceof Error ? err.message : String(err)}`,
            );
        }
        return refusal ? this.refuseDelete(refusal) : this.deleteWithChildrenAndOrder(options);
    }

    /** The persisted values, so an unsaved edit cannot change what the check sees. */
    private dealDeleteSubject(): DealDeleteSubject {
        const old = (field: string) => (this.GetFieldByName(field)?.OldValue as string | null | undefined) ?? null;
        return {
            DealID: this.ID,
            DealName: this.Name ?? '',
            StatusID: old('DealStatusTypeID'),
            OwnerEmployeeID: old('OwnerEmployeeID'),
            OrderID: old('OrderID'),
        };
    }

    /** Child rows, then the deal, then its order (the deal references the order), all or none. */
    private async deleteWithChildrenAndOrder(options?: EntityDeleteOptions): Promise<boolean> {
        const orderID = this.dealDeleteSubject().OrderID;
        const provider = this.ProviderToUse as unknown as DatabaseProviderBase;
        const scope = await provider.BeginEntityTransaction();
        try {
            await DeleteDealChildRows(this.ID, provider as unknown as IMetadataProvider, this.ContextCurrentUser);
            if (!(await super.Delete(options))) {
                await scope.Rollback();
                return false;
            }
            const orderRefusal = orderID ? await this.deleteEmbeddedOrder(orderID) : null;
            if (orderRefusal) {
                await scope.Rollback();
                return this.refuseDelete(`${this.dealLabel()} was not deleted, because its order could not be deleted: ${orderRefusal}`);
            }
            await scope.Commit();
            return true;
        } catch (err) {
            try {
                await scope.Rollback();
            } catch (rollbackErr) {
                LogError(`DealEntityServer.Delete: rollback failed: ${rollbackErr}`);
            }
            return this.refuseDelete(`${this.dealLabel()} was not deleted: ${err instanceof Error ? err.message : String(err)}`);
        }
    }

    /**
     * Delete the order through orders' own entity, which refuses a booked order. Null on success.
     *
     * Loaded as the system user, so orders' delete of the order's lines, charges and schedule runs as
     * that user too. The caller's right to delete this deal was already checked; giving the Sales roles
     * delete on the order entities instead would let them delete rows of a booked order directly.
     *
     * Run inside `RunWhileDeletingDealOrder`, so `DealLockOrderLineVeto` answers this order's line
     * deletes without reading the deal. The deal row is already deleted in this transaction, and on
     * an orders release that passes no provider the veto's read would run on another connection and
     * wait on that row until the request timed out (a 504 in production, and no delete).
     */
    private async deleteEmbeddedOrder(orderID: string): Promise<string | null> {
        const provider = this.ProviderToUse as unknown as IMetadataProvider;
        const order = await provider.GetEntityObject<mjBizAppsOrdersOrderHeaderEntity>(ORDER_HEADER_ENTITY, VetoReader(this.ContextCurrentUser));
        if (!(await order.Load(orderID))) {
            return `order ${orderID} could not be read`;
        }
        if (await RunWhileDeletingDealOrder(orderID, () => order.Delete())) {
            return null;
        }
        return order.LatestResult?.CompleteMessage || order.LatestResult?.Message || 'the order refused the delete';
    }

    private dealLabel(): string {
        return this.Name ? `Deal "${this.Name}"` : 'This deal';
    }

    /** Log it, register a failed delete result, return false — the delete twin of `refuseSave`. */
    private refuseDelete(message: string): false {
        LogError(`DealEntityServer.Delete refused: ${message}`);
        const failed = new BaseEntityResult();
        failed.Success = false;
        failed.Type = 'delete';
        failed.Message = message;
        failed.StartedAt = new Date();
        failed.EndedAt = new Date();
        failed.OriginalValues = this.Fields.map((f) => ({ FieldName: f.CodeName, Value: f.OldValue }));
        this.RegisterResultHistoryEntry(failed);
        return false;
    }

    private async stampOwnerFromTeam(): Promise<void> {
        if (!this.RosterDrivesThisSave) {
            return; // the roster is not part of this save; leave the stamp alone
        }

        const ownerRoleID = await this.ResolveOwnerRoleID();
        const owner = this.Team.Items.find((m) => HoldsOwnerSeat(m, ownerRoleID));
        this.OwnerEmployeeID = owner?.EmployeeID ?? null;
    }

    /**
     * Enforces single-holder (`AllowsMultiplePerDeal = 0`) and employee-only owner (`IsOwnerRole = 1`)
     * rules on team rows saved as part of this deal's graph.
     */
    private async teamRoleRulesRefusal(): Promise<string | null> {
        if (!this.RosterDrivesThisSave || this.Team.Items.length === 0) {
            return null;
        }
        const view = this.ProviderToUse as unknown as IRunViewProvider;
        return CheckTeamGraphRoleRules({
            dealID: this.ID,
            dealIsSaved: this.IsSaved,
            teamIsLoaded: this.Team.IsLoaded,
            items: this.Team.Items,
            view,
            user: this.ContextCurrentUser,
        });
    }

    /**
     * The refusal when taking team row `memberID` out of the owner seat would leave this deal with no
     * owner, or null when another row still holds the seat (sales#568).
     *
     * `after` is what the row will be once the edit lands: null for a delete or a move to another deal,
     * otherwise its new role and active flag. Asked of the deal, and answered with
     * {@link HoldsOwnerSeat}, so this guard and `stampOwnerFromTeam` cannot disagree about who owns it.
     *
     * Only a row edited or deleted ON ITS OWN asks this (`DealTeamMemberEntityServer`). An owner swap
     * through `SetOwner` is a graph save of the deal, which removes and adds in one save; the row's
     * overrides skip the question there (`PartOfGraphSave`). Throws when the owner role or the team
     * cannot be read; the caller refuses on that, because an unread team cannot show that another owner
     * remains.
     */
    public async LastOwnerSeatRefusal(memberID: string, after: OwnerSeatCandidate | null): Promise<string | null> {
        const ownerRoleID = await this.ResolveOwnerRoleID();
        if (after && HoldsOwnerSeat(after, ownerRoleID)) {
            return null;
        }
        await this.Team.Load();
        const leaving = this.Team.Items.find((m) => UUIDsEqual(m.ID, memberID));
        if (!leaving || !HoldsOwnerSeat(leaving, ownerRoleID)) {
            return null;
        }
        const another = this.Team.Items.some((m) => !UUIDsEqual(m.ID, memberID) && HoldsOwnerSeat(m, ownerRoleID));
        if (another) {
            return null;
        }
        return (
            `Deal ${this.DealNumber ?? this.Name ?? this.ID} would have no owner. Choose the new owner in the `
            + 'Owner field instead; that replaces this row in one save.'
        );
    }
}

/** The team-row fields that decide whether a row holds the deal's owner seat. */
export interface OwnerSeatCandidate {
    DealRoleID: string | null;
    IsActive: boolean | null;
}

/**
 * Whether a team row is the deal's owner: an active row in the owner role. The ONE predicate for it,
 * read by `stampOwnerFromTeam` to set `OwnerEmployeeID` and by `LastOwnerSeatRefusal` to refuse
 * removing the last such row, so the stamp and the guard answer the same question.
 *
 * An inactive owner row no longer owns the deal; `IsActive` null (never set) counts as active.
 */
export function HoldsOwnerSeat(member: OwnerSeatCandidate, ownerRoleID: string): boolean {
    return member.IsActive !== false && UUIDsEqual(member.DealRoleID, ownerRoleID);
}
