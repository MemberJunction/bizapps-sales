/**
 * @fileoverview The reference data every sales check reads, plus the transaction discipline that makes
 * the suite re-runnable.
 *
 * ── ISOLATION MODEL ─────────────────────────────────────────────────────────────────────────────
 *
 * Every mutating check runs inside its own provider transaction and **ROLLS BACK**, so deals, lines,
 * instalments and team members never reach disk. Teardown is therefore nothing at all, and a mid-run
 * crash leaves the database exactly as it was. Copied from bizapps-orders, which validated the model —
 * including that the nesting works: `DealEntityServer.Save` opens one for the deal number inside the
 * check's, and the save graph opens one inside that, so a check is up to three savepoints deep.
 *
 * ── IT DISCOVERS ITS FIXTURE RATHER THAN CREATING ONE ───────────────────────────────────────────
 *
 * Orders builds a catalog because it needs products with prices in exact shapes. Sales needs a pipeline
 * with stages, the vocabulary rows and one employee — all of which `scripts/seed-dev-data.sh` and
 * `scripts/seed-demo-data.sh` already create, and which are the same rows a developer clicks through in
 * Explorer. Discovering them has the safest possible teardown (there is none) and means a check failure
 * is about the save path rather than about fixture construction.
 *
 * The cost is a real precondition: the seeds must have been run. {@link ResolveSalesFixture} therefore
 * fails with an instruction rather than a null-reference twelve frames deep.
 *
 * ── THE ONE RULE ────────────────────────────────────────────────────────────────────────────────
 *
 * **Every query goes through the PROVIDER, never `ctx.Pool`.** Two independent reasons, either
 * sufficient — both learned by orders the hard way:
 *   1. The pool is a DIFFERENT connection. Under READ COMMITTED it BLOCKS on the open check
 *      transaction's write locks until the request times out.
 *   2. `ctx.Pool` is only populated when the driver owned the bootstrap. Under `mj test` the CLI
 *      installs its instrumented cache first, so it arrives `undefined`.
 *
 * @module @mj-biz-apps/sales-integration-tests
 */
import { BaseEntity, DatabaseProviderBase, RunView, type IMetadataProvider } from '@memberjunction/core';
import { Assert, type IntegrationCheckContext, type NamedCheck } from '@memberjunction/testing-integration';
import { BusinessTimeZoneEngine, type CalendarDay } from '@mj-biz-apps/common-entities';
import { E_ORDERS_PRODUCT, ProductFilterFor, type DealEntity } from '@mj-biz-apps/sales-entities';

export const SALES_SCHEMA = '__mj_BizAppsSales';

/**
 * A sibling app named in `scripts/expected-check-counts.json` (`probes` and `schemas`), or a feature of
 * one that arrives in a newer release of it (`probes` and `entities`): `contract-order-links` is
 * contracts' `Contract Orders` entity.
 */
export type SiblingApp = 'orders' | 'contracts' | 'tasks' | 'common' | 'contract-order-links';

/**
 * A check that may need an app its bundle does not require.
 *
 * `RequiresApp` is read by `test-harnesses/integration.mjs`: when that app is not present (linked AND its
 * entities registered), the check is left out and listed with the reason instead of failing as if the
 * product were broken. The registry stores the object as given, so the field survives registration.
 *
 * It controls the Sales runner only. Any other driver of the registry ignores it and reaches the check,
 * so a check that sets it must also guard itself (`requireContracts` in `close-won-tasks.checks.ts`).
 * `pnpm run test:integration` is the supported runner.
 */
export type SalesCheck = NamedCheck & { RequiresApp?: SiblingApp };

export const E_DEAL = 'MJ_BizApps_Sales: Deals';
export const E_SCHEDULE = 'MJ_BizApps_Sales: Deal Payment Schedules';
export const E_TEAM = 'MJ_BizApps_Sales: Deal Team Members';
export const E_PIPELINE = 'MJ_BizApps_Sales: Pipelines';
export const E_PIPELINE_COMPANY = 'MJ_BizApps_Sales: Pipeline Companies';
export const E_STAGE = 'MJ_BizApps_Sales: Pipeline Stages';
export const E_DEAL_TYPE = 'MJ_BizApps_Sales: Deal Types';
export const E_STATUS_TYPE = 'MJ_BizApps_Sales: Deal Status Types';
export const E_ACCOUNT = 'MJ_BizApps_Sales: Sales Accounts';
export const E_EMPLOYEE = 'MJ: Employees';
export const E_STAGE_EVENT = 'MJ_BizApps_Sales: Deal Stage Events';
export const E_LOSS_REASON = 'MJ_BizApps_Sales: Loss Reasons';

/** The rows the checks build payloads from. All discovered, none created. */
export interface SalesFixture {
    PipelineID: string;
    /**
     * A company ACTIVELY LINKED to `PipelineID` through `PipelineCompany` — the one {@link linkedCompanyOf}
     * picks. A pipeline serves every company it is linked to, so this is one valid choice for a deal on
     * that pipeline, not "the pipeline's company": a deal saved with it passes the server's link check.
     */
    CompanyID: string;
    StageID: string;
    DealTypeID: string;
    OpenStatusID: string;
    /*
     * RecurringLineTypeID / OneTimeLineTypeID WERE HERE, and their removal is the point rather than
     * tidying. `DealLineType` is retired (docs/DECISIONS.md D-DL1), so `one()` could not find a row --
     * and `one()` THROWS. Because every bundle resolves this ONE SHARED FIXTURE, two lookups nothing
     * needed any more took the whole suite down: all 14 close-deal checks failed on a host where
     * close-deal itself was perfectly fine.
     *
     * Worth remembering when adding a field here. A fixture that throws is not a failing check; it is
     * every check failing for a reason none of them are about.
     */
    AccountID: string;
    EmployeeID: string;

    /* ── The close flow (§7) ─────────────────────────────────────────────────────────────────────
     *
     * Every one of these is resolved by a FLAG or by the pipeline's POLICY, never by a name. That is
     * the vocabulary rule applied to test code: a check that looked up `Name = 'Won'` would keep
     * passing after somebody renamed the row while quietly testing nothing, and a check that looked up
     * `Name = 'B2B'` would be asserting the very coupling the close flow exists to avoid.
     */

    /** The winning status, by `IsWon`. It also locks — that is what makes CD3 possible. */
    WonStatusID: string;
    /** The losing status, by `IsLost`. */
    LostStatusID: string;
    /** A NON-locking, non-open status (`On Hold` as seeded) — used to prove the lock is flag-driven. */
    UnlockedNonOpenStatusID: string | null;

    /** The pipeline whose `CloseWonPolicy` says `CreateContract: true`. B2B, as seeded. */
    ContractPolicyPipelineID: string;
    ContractPolicyStageID: string;
    /** A company linked to the contract pipeline (see {@link linkedCompanyOf}) — products are per-company. */
    ContractPolicyCompanyID: string;
    /** The pipeline whose policy does NOT create a contract. D2C, as seeded. */
    OrderOnlyPolicyPipelineID: string;
    OrderOnlyPolicyStageID: string;
    /**
     * A company linked to the order-only pipeline, picked the same way — which need not be the company
     * picked for the contract pipeline.
     *
     * It has to be carried separately because products are per-company: a deal seeded on the order-only
     * pipeline must pick products from THAT company's catalogue, or the picker's own filter returns
     * nothing and the seed fails for a reason that has nothing to do with the path under test.
     */
    OrderOnlyPolicyCompanyID: string;

    /** A loss reason that does NOT require notes, by `RequiresNotes = 0`. */
    LossReasonPlainID: string;
    /** A loss reason that DOES require notes, by `RequiresNotes = 1`. */
    LossReasonNeedsNotesID: string;
}

let cached: SalesFixture | null = null;

/** Reads one row via the provider, or throws with a message that says what to do about it. */
async function one<T extends Record<string, unknown>>(
    ctx: IntegrationCheckContext,
    entity: string,
    filter: string,
    fields: string[],
    what: string,
    /**
     * Optional, and every caller that takes "the first" of several rows should pass it. Without an
     * ORDER BY, `Results[0]` is whatever the server returned — see `firstStageOf`, where that decided
     * whether a whole assertion was reachable. Callers filtering to exactly one row do not need it.
     */
    orderBy?: string,
): Promise<T> {
    const rv = new RunView();
    const result = await rv.RunView<T>(
        { EntityName: entity, ExtraFilter: filter, ResultType: 'simple', Fields: fields, OrderBy: orderBy },
        ctx.User,
    );
    Assert(result.Success, `fixture: reading ${entity} failed — ${result.ErrorMessage}`);
    const row = (result.Results ?? [])[0];
    Assert(
        !!row,
        `fixture: no ${what} found (${entity} where ${filter}). Run scripts/seed-dev-data.sh and ` +
            `scripts/seed-demo-data.sh first — this suite discovers its fixture rather than creating one.`,
    );
    return row as T;
}

/**
 * Resolves the fixture once per process.
 *
 * NOTE the two line-type lookups filter on `IsRecurring`, not on a code or a name. That is the
 * vocabulary rule applied to test code as well as product code: a suite that looked up
 * `Code = 'RECURRING'` would keep passing after somebody renamed the row and stop testing what it
 * claims to.
 */
export async function ResolveSalesFixture(ctx: IntegrationCheckContext): Promise<SalesFixture> {
    if (cached) {
        return cached;
    }

    const pipeline = await one<{ ID: string }>(
        // ORDERED, per this helper's own rule: "every caller that takes the first of several rows
        // should pass it". It mattered less when checks only needed A pipeline. #32's TS5 and TS6 both
        // need the fixture's company to own a product with a SubscriptionTypeID, and on the seeded host
        // exactly one of the two active pipelines' companies does — so unordered, they pass or fail by
        // luck of plan choice.
        ctx, E_PIPELINE, 'IsActive = 1', ['ID'], 'active pipeline', 'Name ASC',
    );
    const companyID = await linkedCompanyOf(ctx, pipeline.ID);
    const stage = await one<{ ID: string }>(
        // ORDERED AND FILTERED, for a sharper version of the reason the pipeline lookup above is.
        // Unordered, this took the first of the pipeline's active stages, and on the seeded host that
        // set includes `Signed` (OrderStatusOnEntry = Quoted) and `Lost` (Voided). A plan that
        // returned either would have every seeded deal born on a closing stage, quoting or voiding the
        // embedded order before a check touched it — and the failure would read as a bug in whatever
        // check ran first.
        //
        // `OrderStatusOnEntry IS NULL` is the precise property wanted: a stage that does not act on
        // the order on entry. Both active pipelines on the seeded host have two such stages, so the
        // filter narrows rather than empties; DisplayOrder then picks the earliest deterministically.
        ctx,
        E_STAGE,
        `PipelineID = '${pipeline.ID}' AND IsActive = 1 AND OrderStatusOnEntry IS NULL`,
        ['ID'],
        'open stage on that pipeline (one that does not act on the order)',
        'DisplayOrder ASC, Name ASC',
    );
    const dealType = await one<{ ID: string }>(ctx, E_DEAL_TYPE, 'IsActive = 1', ['ID'], 'deal type');
    const openStatus = await one<{ ID: string }>(
        ctx, E_STATUS_TYPE, 'IsOpen = 1 AND IsActive = 1', ['ID'], 'OPEN deal status (by IsOpen flag)',
    );
    const account = await one<{ ID: string }>(ctx, E_ACCOUNT, "Status = 'Active'", ['ID'], 'sales account');
    const employee = await one<{ ID: string }>(ctx, E_EMPLOYEE, 'Active = 1', ['ID'], 'active employee');

    const wonStatus = await one<{ ID: string }>(
        ctx, E_STATUS_TYPE, 'IsWon = 1 AND IsActive = 1', ['ID'], 'WON deal status (by IsWon flag)',
    );
    const lostStatus = await one<{ ID: string }>(
        ctx, E_STATUS_TYPE, 'IsLost = 1 AND IsActive = 1', ['ID'], 'LOST deal status (by IsLost flag)',
    );
    const lossPlain = await one<{ ID: string }>(
        ctx, E_LOSS_REASON, 'RequiresNotes = 0 AND IsActive = 1', ['ID'], 'loss reason not requiring notes',
    );
    const lossNeedsNotes = await one<{ ID: string }>(
        ctx, E_LOSS_REASON, 'RequiresNotes = 1 AND IsActive = 1', ['ID'], 'loss reason REQUIRING notes',
    );

    const { withContract, withoutContract } = await resolvePipelinesByPolicy(ctx);

    cached = {
        PipelineID: pipeline.ID,
        CompanyID: companyID,
        StageID: stage.ID,
        DealTypeID: dealType.ID,
        OpenStatusID: openStatus.ID,
        AccountID: account.ID,
        EmployeeID: employee.ID,

        WonStatusID: wonStatus.ID,
        LostStatusID: lostStatus.ID,
        UnlockedNonOpenStatusID: await optionalStatusID(ctx, 'IsOpen = 0 AND LocksDeal = 0 AND IsActive = 1'),

        ContractPolicyPipelineID: withContract.ID,
        ContractPolicyStageID: withContract.StageID,
        ContractPolicyCompanyID: withContract.CompanyID,
        OrderOnlyPolicyPipelineID: withoutContract.ID,
        OrderOnlyPolicyStageID: withoutContract.StageID,
        OrderOnlyPolicyCompanyID: withoutContract.CompanyID,

        LossReasonPlainID: lossPlain.ID,
        LossReasonNeedsNotesID: lossNeedsNotes.ID,
    };
    return cached;
}

/**
 * The fixture's company for a deal on `pipelineID` — one of the three pipelines the fixture resolved.
 *
 * A deal's company is the rep's choice and the server refuses one not actively linked to the deal's
 * pipeline, so a check that seeds on the contract or order-only pipeline must pass THAT pipeline's
 * company, not `CompanyID`. Before the link table the server overwrote the company from the pipeline,
 * which hid a mismatch here; now it refuses the save.
 */
export function CompanyForPipeline(f: SalesFixture, pipelineID: string): string {
    const id = pipelineID.toLowerCase();
    if (id === f.PipelineID.toLowerCase()) {
        return f.CompanyID;
    }
    if (id === f.ContractPolicyPipelineID.toLowerCase()) {
        return f.ContractPolicyCompanyID;
    }
    if (id === f.OrderOnlyPolicyPipelineID.toLowerCase()) {
        return f.OrderOnlyPolicyCompanyID;
    }
    throw new Error(`fixture: pipeline ${pipelineID} is not one the fixture resolved, so it has no company for it`);
}

/** A status that may legitimately not be seeded. Returns null rather than failing the whole fixture. */
async function optionalStatusID(ctx: IntegrationCheckContext, filter: string): Promise<string | null> {
    const rv = new RunView();
    const r = await rv.RunView<{ ID: string }>(
        { EntityName: E_STATUS_TYPE, ExtraFilter: filter, ResultType: 'simple', Fields: ['ID'] },
        ctx.User,
    );
    return r.Success ? ((r.Results ?? [])[0]?.ID ?? null) : null;
}

/**
 * The two pipelines the routing checks need, chosen by what their POLICY SAYS.
 *
 * This is the part of the fixture most worth reading. The seeded pipelines happen to be called "B2B" and
 * "D2C", and picking them by those names would be the easiest thing to write — and would make the whole
 * routing bundle a lie, because the property under test is precisely that routing follows
 * `CloseWonPolicy` and not the pipeline's name. So the fixture parses the policy and picks the pipeline
 * that CREATES A CONTRACT versus the one that does not. Rename both pipelines to "Left" and "Right" and
 * every routing check still passes, which is the whole point.
 */
async function resolvePipelinesByPolicy(
    ctx: IntegrationCheckContext,
): Promise<{ withContract: PolicyPipeline; withoutContract: PolicyPipeline }> {
    const rv = new RunView();
    const r = await rv.RunView<{ ID: string; CloseWonPolicy: string | null }>(
        {
            EntityName: E_PIPELINE,
            ExtraFilter: 'IsActive = 1',
            ResultType: 'simple',
            Fields: ['ID', 'CloseWonPolicy'],
        },
        ctx.User,
    );
    Assert(r.Success, `fixture: reading pipelines failed — ${r.ErrorMessage}`);

    let withContract: PolicyPipeline | null = null;
    let withoutContract: PolicyPipeline | null = null;

    for (const row of r.Results ?? []) {
        const creates = policyCreatesContract(row.CloseWonPolicy);
        if (creates && !withContract) {
            withContract = await policyPipeline(ctx, row.ID);
        } else if (!creates && !withoutContract) {
            withoutContract = await policyPipeline(ctx, row.ID);
        }
    }

    Assert(
        !!withContract && !!withoutContract,
        'fixture: the close-flow checks need TWO active pipelines — one whose CloseWonPolicy sets ' +
            '"CreateContract": true and one that does not. Run scripts/seed-dev-data.sh, which seeds both.',
    );
    return { withContract: withContract as PolicyPipeline, withoutContract: withoutContract as PolicyPipeline };
}

interface PolicyPipeline {
    ID: string;
    /** A company linked to the pipeline, by {@link linkedCompanyOf}. */
    CompanyID: string;
    StageID: string;
}

async function policyPipeline(ctx: IntegrationCheckContext, pipelineID: string): Promise<PolicyPipeline> {
    return {
        ID: pipelineID,
        CompanyID: await linkedCompanyOf(ctx, pipelineID),
        StageID: await firstStageOf(ctx, pipelineID),
    };
}

/**
 * The company the fixture uses for deals on `pipelineID`: one with an ACTIVE `PipelineCompany` link.
 *
 * A pipeline no longer has one company (`Pipeline.CompanyID` was replaced by the link table), and the
 * server refuses a deal whose company is not actively linked to its pipeline. So any active link is a
 * valid answer; which one is picked must still be deterministic, for the reason {@link one} gives.
 *
 * OLDEST LINK FIRST. The migration that introduced the table gave every existing pipeline one link, to
 * the company it belonged to, and links added later (`LinkDefaultPipelineToCompanies`, an admin) come
 * after it. Taking the oldest keeps the company these checks were written against — which matters
 * because products are per-company, and TS5/TS6 need a company whose catalogue has a subscription
 * product. `CompanyID` breaks a tie, since the backfilled links share one timestamp.
 */
async function linkedCompanyOf(ctx: IntegrationCheckContext, pipelineID: string): Promise<string> {
    const link = await one<{ CompanyID: string }>(
        ctx,
        E_PIPELINE_COMPANY,
        `PipelineID = '${pipelineID}' AND IsActive = 1`,
        ['CompanyID'],
        `company actively linked to pipeline ${pipelineID}`,
        '__mj_CreatedAt ASC, CompanyID ASC',
    );
    return link.CompanyID;
}

/** A pipeline with no policy, or an unparseable one, routes nothing — so it counts as "no contract". */
function policyCreatesContract(raw: string | null): boolean {
    if (!raw) {
        return false;
    }
    try {
        return (JSON.parse(raw) as { CreateContract?: boolean }).CreateContract === true;
    } catch {
        return false;
    }
}

/**
 * The FIRST stage of a pipeline — and "first" now means something.
 *
 * ── IT SELECTED WITH NO ORDER BY AND TOOK Results[0] ───────────────────────────────────────────
 *
 * Which row that is, is whatever the server felt like returning. Every check that starts a deal from
 * `ContractPolicyStageID` or `OrderOnlyPolicyStageID` therefore began somewhere non-deterministic, and
 * a check whose outcome depends on WHICH stage it started in could pass and fail on the same code.
 *
 * That is not hypothetical here: `PipelineStage.OrderStatusOnEntry` is NULL on the low-numbered stages
 * of both seeded pipelines and set on later ones, so an unordered pick decides whether the
 * order-follows-stage behaviour is even reachable. `close-deal.CD18` guards that assertion with
 * `if (restored.OrderStatusOnEntry)` and has consequently never executed it — the same hole the
 * browser twin `80-board-drag` had at its own `if (target.OrderStatusOnEntry)`.
 *
 * ORDERING IS THE FIX HERE; THE GUARD IS NOT MINE TO CHANGE. This makes "first" reproducible so a
 * check that depends on the starting stage behaves the same on every run. Turning CD18's silent skip
 * into an assertion is a change to `close-deal.checks.ts`, which another session holds this round —
 * flagged on the board rather than edited underneath them.
 *
 * `DisplayOrder` is the pipeline's own ordering column, and `ID` breaks a tie so the result is total
 * rather than merely better.
 */
async function firstStageOf(ctx: IntegrationCheckContext, pipelineID: string): Promise<string> {
    const stage = await one<{ ID: string }>(
        ctx,
        E_STAGE,
        `PipelineID = '${pipelineID}' AND IsActive = 1`,
        ['ID'],
        `stage on pipeline ${pipelineID}`,
        'DisplayOrder ASC, ID ASC',
    );
    return stage.ID;
}

/**
 * Runs `body` inside a provider transaction that is ALWAYS rolled back.
 *
 * The rollback is in a `finally`, so it happens on a passing check as well as a failing one — a check
 * that only cleaned up on success would leave rows behind exactly when someone is debugging.
 */
export async function InRolledBackTransaction<T>(
    ctx: IntegrationCheckContext,
    body: () => Promise<T>,
): Promise<T> {
    const db = ctx.Provider as unknown as DatabaseProviderBase;
    await db.BeginTransaction();
    try {
        return await body();
    } finally {
        try {
            await db.RollbackTransaction();
        } catch {
            // A body that already rolled back (or whose own transaction failed) can leave nothing to
            // roll back. Swallowed on purpose: re-throwing here would replace the check's real failure
            // with a cleanup error and hide what actually went wrong.
        }
    }
}

/** One row of raw SQL, through the provider so it sees the open transaction. See the module header. */
export async function TxOne<T extends Record<string, unknown>>(
    ctx: IntegrationCheckContext,
    sql: string,
): Promise<T> {
    const provider = ctx.Provider as unknown as {
        ExecuteSQL: (
            sql: string,
            params: Record<string, unknown>,
            options: { isMutation: boolean; description: string },
            user: unknown,
        ) => Promise<Record<string, unknown>[]>;
    };
    const rows = await provider.ExecuteSQL(sql, {}, { isMutation: false, description: 'sales check read' }, ctx.User);
    Assert(!!rows?.length, `TxOne returned no rows for: ${sql}`);
    return rows[0] as T;
}

/** The provider, typed for the operation call. */
export function ProviderOf(ctx: IntegrationCheckContext): IMetadataProvider {
    return ctx.Provider;
}

/**
 * Today, in the instance's business time zone (bc-aidp-next-golive#168).
 *
 * WHY IT LOADS THE ENGINE EVERY TIME RATHER THAN ONCE IN A SETUP HOOK. `Config(false)` is a no-op
 * after the first call, so the cost is nothing — and a check written six months from now that reaches
 * for "today" gets the zone without having to know a hook exists. A precondition that lives in the
 * function the caller actually calls cannot be forgotten by the next caller, which is the rule this
 * repo's CLAUDE.md states as "make the check happen where the claim is USED".
 *
 * A host with no `BizApps.BusinessTimeZone` row, or a user who cannot read it, resolves to UTC with a
 * warning rather than failing — so a suite run against a bare database behaves as it did before.
 */
export async function businessToday(ctx: IntegrationCheckContext): Promise<CalendarDay> {  // case-violation-ok-legacy-back-compat: Legacy public API (>14d) — preserved for backwards compatibility
    await BusinessTimeZoneEngine.Instance.Config(false, ctx.User, ctx.Provider);
    return BusinessTimeZoneEngine.Instance.Today();
}

/**
 * Builds an unsaved Deal entity populated from the fixture and optional overrides (#383).
 */
export async function NewDeal(
    ctx: IntegrationCheckContext,
    f: SalesFixture,
    shape?: (deal: DealEntity) => void,
): Promise<DealEntity> {
    const deal = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
    deal.NewRecord();
    deal.Name = 'IT deal';
    deal.PipelineID = f.PipelineID;
    deal.PipelineStageID = f.StageID;
    deal.DealTypeID = f.DealTypeID;
    deal.DealStatusTypeID = f.OpenStatusID;
    deal.AccountID = f.AccountID;
    deal.CompanyID = f.CompanyID;
    deal.TermMonths = 12;
    shape?.(deal);
    return deal;
}

/**
 * Saves an entity and asserts success with its `LatestResult.CompleteMessage` (#383).
 */
export async function SaveOk(entity: BaseEntity, what: string): Promise<void> {
    const ok = await entity.Save();
    Assert(ok, `${what} failed: ${entity.LatestResult?.CompleteMessage ?? 'unknown error'}`);
}

/**
 * Picks `count` active, sellable products for `companyID` (#383).
 */
export async function SellableProducts(
    ctx: IntegrationCheckContext,
    companyID: string,
    count: number,
    extraFilter?: string,
): Promise<{ ID: string; Name: string }[]> {
    if (count === 0) {
        return [];
    }
    const rv = new RunView();
    const filter = [
        `CompanyID = '${companyID.replace(/'/g, "''")}'`,
        `(${ProductFilterFor(await businessToday(ctx))})`,
        extraFilter,
    ]
        .filter(Boolean)
        .join(' AND ');
    const r = await rv.RunView<{ ID: string; Name: string }>(
        {
            EntityName: E_ORDERS_PRODUCT,
            ExtraFilter: filter,
            OrderBy: 'Name ASC',
            ResultType: 'simple',
            Fields: ['ID', 'Name'],
        },
        ctx.User,
    );
    Assert(r.Success, `setup: reading orders' catalogue failed — ${r.ErrorMessage}`);
    const products = (r.Results ?? []).slice(0, count);
    Assert(
        products.length >= count,
        `setup: this host needs at least ${count} sellable product(s) for company ${companyID}, found ${products.length}. ` +
            'Run scripts/dev/seed-orders-catalog.sql and scripts/dev/seed-revenue-stack.sql first.',
    );
    return products;
}

/**
 * Picks one active, sellable product for `companyID` (#383).
 */
export async function SellableProduct(
    ctx: IntegrationCheckContext,
    companyID: string,
    extraFilter?: string,
): Promise<{ ID: string; Name: string }> {
    const [p] = await SellableProducts(ctx, companyID, 1, extraFilter);
    return p;
}
