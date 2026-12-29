/**
 * @fileoverview `close-deal` — CD1–CD12. `Sales.CloseDeal`, `Sales.ReopenDeal` and the close lock
 * against a live database, nothing mocked.
 *
 * WHY THIS BUNDLE EXISTS. Two of these checks are the ones `index.ts` has been carrying as "specified,
 * not yet built" since S1 — CD5 is the §7.3 / L-17 promise that a closed deal is immutable at the
 * ENTITY-SERVER level, proven by a raw `BaseEntity.Save()` that gets refused. Asserting that through the
 * UI would prove nothing: the whole point of the lock is that an Action, an agent and a hand-written
 * save all hit the same wall, and only a direct save can demonstrate it.
 *
 * THE ROUTING CHECKS ARE THE INTERESTING ONES. CD1 and CD2 close the SAME deal shape into the SAME won
 * status down two different pipelines, and get two different routes. Nothing about the deal changed —
 * only the policy did. That is the property the app sells, and it is why the fixture picks its pipelines
 * by parsing `CloseWonPolicy` rather than by the names "B2B" and "D2C" (see `resolvePipelinesByPolicy`).
 * Rename both pipelines and this bundle still passes.
 *
 * ⚠️ **`RUN_MUTATION_TESTS=1` IS MANDATORY.** Every check below is `RequiresMutation`, so without that
 * variable the bundle runs ZERO checks and reports success — the vacuous pass `assert-check-count.mjs`
 * exists to catch. A green run that says "0 checks" is a failure wearing a pass.
 *
 * ── WHAT THESE CHECKS DELIBERATELY DO NOT ASSERT ────────────────────────────────────────────────
 *
 * That a contract or an order actually EXISTS downstream. Neither sibling is reachable from this repo
 * yet, so `StubDownstreamSeam` stands in. CD7 therefore asserts the honest thing — that a stubbed route
 * reports `Executed: false` WITH a reason and leaves no fabricated ID on the deal. When orders links,
 * CD7 is the check that should start failing, and that failure is the signal to write the real one.
 *
 * Each check rolls its transaction back, so the suite is safe to run repeatedly and leaves no rows.
 *
 * @module @mj-biz-apps/sales-integration-tests
 */
import { Metadata, RunView } from '@memberjunction/core';
import {
    Assert,
    AssertEqual,
    IntegrationCheckRegistry,
    type NamedCheck,
} from '@memberjunction/testing-integration';
import { UUIDsEqual } from '@memberjunction/global';
import {
    CanTransition,
    HostOrderLineEditVeto,
    IsEditable,
    OrdersEngine,
    type mjBizAppsOrdersOrderLineEntity,
} from '@mj-biz-apps/orders-entities';
import {
    DealFieldsEditableWhileLocked,
    E_ORDERS_PRODUCT,
    ProductFilterFor,
    StubDownstreamSeam,
    SalesCloseDealOperation,
    SalesReopenDealOperation,
    type SalesCloseDealInput,
    type SalesCloseDealOutput,
    type SalesCloseRoutingResult,
    type SalesReopenDealInput,
    type SalesReopenDealOutput,
    type DealEntity,
    type mjBizAppsSalesDealEntity,
    type mjBizAppsSalesPipelineStageEntity,
} from '@mj-biz-apps/sales-entities';
import {
    DealLockRefusal,
    DEFAULT_DUE_IN_DAYS,
    OrdersIsInstalled,
    ResetDownstreamSeam,
    SetDownstreamSeam,
} from '@mj-biz-apps/sales-core-entities-server';

import {
    CompanyForPipeline,
    E_DEAL,
    E_EMPLOYEE,
    E_SCHEDULE,
    E_STAGE_EVENT,
    InRolledBackTransaction,
    ProviderOf,
    ResolveSalesFixture,
    SALES_SCHEMA,
    TxOne,
    businessToday,
    type SalesFixture,
} from '../fixture.js';
import { SeedDealOnPipeline } from './close-won-order.fixture.js';

type Ctx = Parameters<NamedCheck['Fn']>[0];

/**
 * A CHILD ROW as the fixture builder wants it, before it becomes a real child entity.
 *
 * These are payment-schedule INSTALMENTS now, not lines. The deal holds no lines (S-US4), and the
 * checks that need a deal WITH children need them for the close lock -- CD13 proves the lock reaches a
 * child collection, and any of the deal's own collections demonstrates that equally well.
 *
 * Instalments are the better choice for a second reason: they need no catalogue. The old seed reached
 * into orders for a real ProductID, which made a DEFAULT-GATE bundle depend on orders being installed.
 * This bundle must stay green on a sales-only host, and now it can without a conditional.
 */
interface SeedInstalment {
    Amount: number;
    Description: string;
}

/**
 * Creates a deal to close, on the pipeline the caller names.
 *
 * Every close check needs a saved OPEN deal first, and building it through the REAL SAVE PATH rather
 * than by hand is deliberate: these checks then exercise the same rows a user would produce, including
 * the server-maintained stamps, instead of a hand-assembled shape that happens to satisfy them.
 *
 * That path used to be `Sales.SaveDeal`. The operation was retired when `Deal` gained Related Record
 * Collections, so the same intent is now expressed directly on the entity graph — one `deal.Save()`
 * carrying whatever children the caller asked for, which is what the workspace does.
 */
async function openDeal(
    ctx: Ctx,
    f: SalesFixture,
    pipelineID: string,
    stageID: string | null,
    name: string,
    instalments: SeedInstalment[] = [],
): Promise<string> {
    const deal = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
    deal.NewRecord();
    deal.Name = name;
    deal.PipelineID = pipelineID;
    deal.PipelineStageID = stageID;
    deal.DealTypeID = f.DealTypeID;
    deal.DealStatusTypeID = f.OpenStatusID;
    deal.AccountID = f.AccountID;
    // The named pipeline's own company: the server refuses one not linked to the pipeline.
    deal.CompanyID = CompanyForPipeline(f, pipelineID);
    deal.TermMonths = 12;

    for (const seed of instalments) {
        const row = await deal.PaymentSchedule.Create();
        row.Amount = seed.Amount;
        row.Description = seed.Description;
    }
    Assert(
        await deal.Save(),
        `setup: the deal could not be saved — ${deal.LatestResult?.CompleteMessage ?? 'unknown error'}`,
    );
    return deal.ID;
}


/**
 * Two instalments, so a deal has a child collection for the lock to reach.
 *
 * It used to be one recurring and one one-time LINE, because the policy routed the two kinds
 * differently. Nothing routes by line kind any more -- DealLineType is retired and close-won does not
 * touch the order -- so what these checks actually need from children is simply that some exist.
 */
function twoInstalments(): SeedInstalment[] {
    // No DisplayOrder: the collection sequences from array position.
    return [
        { Amount: 40000, Description: 'On execution' },
        { Amount: 20000, Description: 'On acceptance' },
    ];
}

/** Runs the close the way a resolver does, on the check's own connection. */
async function close(ctx: Ctx, input: SalesCloseDealInput): Promise<SalesCloseDealOutput> {
    const op = new SalesCloseDealOperation();
    const result = await op.Execute(input, { provider: ctx.Provider, user: ctx.User });
    const output = (result as { Output?: SalesCloseDealOutput })?.Output;
    Assert(!!output, `Sales.CloseDeal returned no Output envelope: ${JSON.stringify(result).slice(0, 300)}`);
    return output as SalesCloseDealOutput;
}

async function reopen(ctx: Ctx, input: SalesReopenDealInput): Promise<SalesReopenDealOutput> {
    const op = new SalesReopenDealOperation();
    const result = await op.Execute(input, { provider: ctx.Provider, user: ctx.User });
    const output = (result as { Output?: SalesReopenDealOutput })?.Output;
    Assert(!!output, `Sales.ReopenDeal returned no Output envelope: ${JSON.stringify(result).slice(0, 300)}`);
    return output as SalesReopenDealOutput;
}

/** Tasks' schema, named here because sales holds no compile-time dependency on it. */
const TASKS_SCHEMA = '__mj_BizAppsTasks';

/**
 * EVERY row of raw SQL, through the provider so it sees the check's open transaction.
 *
 * `TxOne` is the fixture's single-row reader and asserts a row exists; this is the same call without that
 * assertion, because "how many tasks did the close raise" is a question whose answer can legitimately be
 * more than one and must not be truncated to the first.
 */
async function TxAll<T extends Record<string, unknown>>(ctx: Ctx, sql: string): Promise<T[]> {
    const provider = ctx.Provider as unknown as {
        ExecuteSQL: (
            sql: string,
            params: Record<string, unknown>,
            options: { isMutation: boolean; description: string },
            user: unknown,
        ) => Promise<Record<string, unknown>[]>;
    };
    const rows = await provider.ExecuteSQL(
        sql, {}, { isMutation: false, description: 'sales check read (multi-row)' }, ctx.User,
    );
    return (rows ?? []) as T[];
}

    /**
     * The same call with `isMutation: true`, for the one check that has to MOVE an order's status.
     *
     * CD24 needs an order that is Confirmed, and then the same order Voided with its `ConfirmedAt` still
     * standing. Neither state is reachable by driving sales -- sales never confirms an order, which is
     * the whole point of the boundary -- so the row is moved directly, inside the check's own
     * transaction, and rolled back with everything else.
     */
async function TxExec(ctx: Ctx, sql: string, description: string): Promise<void> {
    const provider = ctx.Provider as unknown as {
        ExecuteSQL: (
            sql: string,
            params: Record<string, unknown>,
            options: { isMutation: boolean; description: string },
            user: unknown,
        ) => Promise<unknown>;
    };
    await provider.ExecuteSQL(sql, {}, { isMutation: true, description }, ctx.User);
}

/**
 * Orders' schema, named here rather than imported: sales holds no compile-time dependency on orders, and
 * the sibling bundles spell it out the same way.
 */
const ORDERS_SCHEMA = '__mj_BizAppsOrders';

const routeTo = (out: SalesCloseDealOutput, target: string): SalesCloseRoutingResult | undefined =>
    out.Routing.find((r) => r.Target === target);

/** The stage events on a deal, newest last. Append-only, so the count only ever grows. */
async function stageEvents(ctx: Ctx, dealID: string): Promise<Record<string, unknown>[]> {
    const rv = new RunView();
    const r = await rv.RunView(
        {
            EntityName: E_STAGE_EVENT,
            ExtraFilter: `DealID = '${dealID}'`,
            OrderBy: 'ChangedAt ASC',
            ResultType: 'simple',
            Fields: [
                'ID',
                // FromStageID/ToStageID are read because CD15 needs to tell one row from another. Without
                // them a duplicated transition and a single one look identical in this projection.
                'FromStageID',
                'ToStageID',
                'ToDealStatusTypeID',
                'AmountAtTransition',
                'ProbabilityAtTransition',
                'Notes',
            ],
        },
        ctx.User,
    );
    Assert(r.Success, `reading stage events failed — ${r.ErrorMessage}`);
    return (r.Results ?? []) as Record<string, unknown>[];
}

/**
 * Another stage on the same pipeline, and its probability.
 *
 * `ClosingStageID` is the input that makes a close move the stage, and no fixture field carries a second
 * stage — which is exactly why CD1–CD14 never passed one, and why the close spent a round writing two
 * provenance rows for every close that did. Resolved by DisplayOrder rather than by name: a stage called
 * "Signed" is a label (§3), and this must keep working on a pipeline that calls it anything else.
 */
async function otherStage(
    ctx: Ctx,
    pipelineID: string,
    notStageID: string,
): Promise<{ ID: string; Probability: number | null }> {
    const rv = new RunView();
    const r = await rv.RunView(
        {
            EntityName: 'MJ_BizApps_Sales: Pipeline Stages',
            ExtraFilter: `PipelineID = '${pipelineID}' AND ID <> '${notStageID}'`,
            OrderBy: 'DisplayOrder DESC',
            ResultType: 'simple',
            Fields: ['ID', 'Probability'],
        },
        ctx.User,
    );
    Assert(r.Success, `reading the pipeline's stages failed — ${r.ErrorMessage}`);
    const row = (r.Results ?? [])[0] as { ID?: string; Probability?: number | null } | undefined;
    Assert(!!row?.ID, 'setup: the pipeline needs a second stage for a close to move INTO');
    return { ID: String(row?.ID), Probability: row?.Probability ?? null };
}

/**
 * The first stage on a pipeline whose declared `DealStatusType` satisfies a FLAG predicate.
 *
 * Flags, never names: the caller passes `IsWon = 1` or `IsLost = 1` and gets whatever that pipeline calls
 * the stage. Used to build the deliberately-contradictory pairing CD17 needs.
 */
async function stageDeclaring(
    ctx: Ctx,
    pipelineID: string,
    statusFlagPredicate: string,
): Promise<{ ID: string } | null> {
    const row = await TxOne<{ ID: string }>(
        ctx,
        `SELECT TOP 1 s.ID
           FROM ${SALES_SCHEMA}.PipelineStage s
           JOIN ${SALES_SCHEMA}.DealStatusType t ON t.ID = s.DealStatusTypeID
          WHERE s.PipelineID = '${pipelineID}' AND s.IsActive = 1 AND ${statusFlagPredicate}
          ORDER BY s.DisplayOrder`,
    );
    return row?.ID ? { ID: String(row.ID) } : null;
}

/** The deal's INSTALMENT rows, read through the provider so the check's open transaction is visible. */
async function instalments(ctx: Ctx, dealID: string): Promise<Record<string, unknown>[]> {
    const rv = new RunView();
    const r = await rv.RunView(
        {
            EntityName: E_SCHEDULE,
            ExtraFilter: `DealID = '${dealID}'`,
            OrderBy: 'DisplayOrder ASC',
            ResultType: 'simple',
            Fields: ['ID', 'Amount', 'Description', 'DisplayOrder'],
        },
        ctx.User,
    );
    Assert(r.Success, `reading the deal's instalments failed — ${r.ErrorMessage}`);
    return (r.Results ?? []) as Record<string, unknown>[];
}

export const CloseDealChecks: NamedCheck[] = [
    {
        Id: 'close-deal.CD1',
        Name: 'CD1: a contract-creating POLICY routes to a Contract',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, f.ContractPolicyStageID, 'CD1 contract policy',
                    twoInstalments(),
                );

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });

                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.IsWon, 'the target status carries IsWon, so the close must report it');
                Assert(!!routeTo(out, 'Contract'), 'a policy with CreateContract:true must plan a Contract route');
                AssertEqual(out.EffectivePolicy?.CreateContract, true, 'the effective policy came from the pipeline');
            }),
    },
    {
        Id: 'close-deal.CD2',
        Name: 'CD2: the SAME won status down a non-contract policy routes NO contract — policy decides, not the status',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                // Identical deal shape, identical target status. The ONLY difference from CD1 is which
                // pipeline it sits on — so any difference in routing is attributable to the policy alone.
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD2 order-only policy',
                    twoInstalments(),
                );

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });

                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.IsWon, 'same won status as CD1');
                Assert(
                    !routeTo(out, 'Contract'),
                    'a policy with CreateContract:false must NOT plan a Contract, even for a won deal — ' +
                        'if this fails, something is branching on the status or the pipeline name',
                );
                /**
                 * AND NO ORDER EITHER, which is the assertion that changed. This line used to read
                 * `Assert(!!routeTo(out, 'Order'))` -- the policy's whole point was that it sent one-time
                 * lines to a new Order instead of a contract. The Order route is GONE: the deal now carries
                 * its order from creation (S-US4) and a won close leaves it alone (S-US5), so there is
                 * nothing left for the close to create.
                 *
                 * Inverting it rather than deleting it keeps CD2 doing its real job. The check is about
                 * POLICY deciding routing rather than the status -- CD1 and CD2 close the identical deal
                 * shape to the identical won status and differ only in pipeline. What that comparison
                 * proves now is that one plans a contract and the other plans NOTHING.
                 */
                Assert(
                    !routeTo(out, 'Order'),
                    'no Order is planned any more — the deal already has one. close-won-order.CO4 is the ' +
                        'check that owns this behaviour; this asserts the policy path agrees with it.',
                );
            }),
    },
    {
        Id: 'close-deal.CD3',
        Name: 'CD3: a caller override beats the pipeline default, without touching the pipeline',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, f.ContractPolicyStageID, 'CD3 override',
                    twoInstalments(),
                );

                const out = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.WonStatusID,
                    PolicyOverrides: { CreateContract: false },
                });

                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);
                AssertEqual(out.EffectivePolicy?.CreateContract, false, 'the override wins over the pipeline default');
                Assert(!routeTo(out, 'Contract'), 'and the routing follows the EFFECTIVE policy, not the stored one');
            }),
    },
    {
        Id: 'close-deal.CD4',
        Name: 'CD4: the close stamps an append-only DealStageEvent with the amount and probability AT transition',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD4 provenance',
                );

                /**
                 * THE DEAL IS GIVEN REAL FIGURES FIRST, and that is the whole difference between this
                 * check and the one it replaces.
                 *
                 * The previous version asserted `'AmountAtTransition' in last`. That is true of every row
                 * `stageEvents()` returns, because the column is named in the RunView's `Fields` — so it
                 * held whether the close stamped the value, stamped a null, or stamped nothing at all. A
                 * mutation that replaced `event.AmountAtTransition = deal.Amount` with `= null` left the
                 * whole suite green: measured, which is how this was found rather than reasoned about.
                 *
                 * A seeded deal carries no amount, so null-versus-null was indistinguishable. Setting the
                 * figures here is what makes the comparison mean something.
                 */
                const priced = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await priced.Load(dealID), 'the open deal loads so it can be given figures');
                priced.Amount = 123456.78;
                priced.Probability = 42;
                Assert(
                    await priced.Save(),
                    `an OPEN deal must accept an amount — ${priced.LatestResult?.CompleteMessage ?? ''}`,
                );

                const before = (await stageEvents(ctx, dealID)).length;
                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);

                const after = await stageEvents(ctx, dealID);
                AssertEqual(after.length, before + 1, 'exactly one event was appended');

                const last = after[after.length - 1];
                AssertEqual(
                    String(last.ToDealStatusTypeID).toLowerCase(),
                    f.WonStatusID.toLowerCase(),
                    'the event records the status it moved INTO',
                );
                // Without the stamps, "what did we think this was worth when we closed it" is unanswerable
                // once amounts change. So the VALUES are compared, not the presence of the keys.
                AssertEqual(
                    Number(last.AmountAtTransition),
                    123456.78,
                    'the event stamps the amount the deal carried AT the transition',
                );
                AssertEqual(
                    Number(last.ProbabilityAtTransition),
                    42,
                    'and the probability it carried at the transition',
                );
                Assert(
                    typeof last.Notes === 'string' && (last.Notes as string).length > 0,
                    'the routing outcome is recorded in Notes — that is what preserves the INTENT of a ' +
                        'close whose downstream was stubbed',
                );
            }),
    },
    {
        Id: 'close-deal.CD5',
        Name: 'CD5: a closed deal is immutable — a raw BaseEntity.Save() is REFUSED at the entity server',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD5 lock',
                );

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.Locked, 'the won status carries LocksDeal, so the close must report Locked');

                // THE POINT OF THE WHOLE BUNDLE. Not through an operation, not through the UI — a plain
                // entity load and save, exactly what an Action or an agent would do.
                const md = new Metadata();
                const deal = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await deal.Load(dealID), 'the closed deal loads');
                deal.Name = 'CD5 renamed after close';
                const saved = await deal.Save();

                Assert(saved === false, 'a locked deal must refuse a direct save — the lock is not a UI concern');

                const row = await TxOne<{ Name: string }>(
                    ctx, `SELECT Name FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(row.Name !== 'CD5 renamed after close', 'and the refusal actually kept the row unchanged');
            }),
    },
    {
        Id: 'close-deal.CD6',
        Name: 'CD6: Description stays editable on a locked deal — the lock is field-by-field, not a wall',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD6 carve-out',
                );
                Assert((await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success, 'the close ran');

                // §7.3 carves these two out on purpose: a closed deal still gets commentary, and forcing
                // a reopen to add a note would corrupt the reopen record with administrative noise.
                const md = new Metadata();
                const deal = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await deal.Load(dealID), 'the closed deal loads');
                deal.Description = 'Signed at the eleventh hour.';

                Assert(await deal.Save(), 'Description is editable after close');
            }),
    },
    {
        Id: 'close-deal.CD14',
        Name: 'CD14: the SHARED editable-while-locked set is exactly what the server enforces',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * PINS THE CONSTANT THE EXPLORER FORM READS.
                 *
                 * `DealFieldsEditableWhileLocked` lives in `sales-entities` so the Deal form can
                 * grey out exactly what `DealEntityServer.Save()` refuses. That sharing is only worth
                 * anything if the constant still describes real behaviour — a list that drifts from the
                 * server turns into a form that offers a field the server rejects, or greys out one it
                 * would have accepted. Neither shows up until a user hits it.
                 *
                 * CD6 proves the carve-out exists for `Description`. This proves the WHOLE set, in both
                 * directions, so adding a field to the constant without teaching the server is a failure
                 * here rather than a surprise in the UI.
                 */
                const f = await ResolveSalesFixture(ctx);
                const md = new Metadata();

                /**
                 * A TYPE-APPROPRIATE VALUE PER FIELD, and this used to be one string for all of them.
                 *
                 * That held while the set was Description and NextStep. #206 item 3 added a date and
                 * three ids, and `Set(field, 'CD14 touched ...')` on a datetime or a uniqueidentifier
                 * fails for reasons that have nothing to do with the lock — which would read as "the
                 * server refused an editable field" and send the next person hunting the wrong bug.
                 *
                 * The two ids that carry a foreign key are filled from the real table, so the save is
                 * refused by the LOCK or not at all, never by referential integrity.
                 */
                /**
                 * THE SUBQUERY IS WHAT MAKES THE ASSERTION REACHABLE.
                 *
                 * `SELECT TOP 1 ID FROM X` returns NO ROW on an empty table, and `TxOne` asserts on that
                 * itself ─ so a check added after it could never execute, and would read as covering the
                 * empty-fixture case while testing nothing. Selecting the subquery always returns exactly
                 * one row, with a NULL id when the table is empty, which is a value this check can see.
                 */
                const leadSource = await TxOne<{ ID: string | null }>(
                    ctx, `SELECT (SELECT TOP 1 ID FROM ${SALES_SCHEMA}.LeadSourceType ORDER BY ID) AS ID`,
                );
                Assert(
                    !!leadSource.ID,
                    'CD14 needs at least one LeadSourceType row, to set LeadSourceTypeID to a value ' +
                        'the foreign key accepts. The fixture has none, so re-seed before reading ' +
                        'anything into this failure: it is not the lock.',
                );
                const contact = await TxOne<{ ID: string | null }>(
                    ctx, `SELECT (SELECT TOP 1 ID FROM ${SALES_SCHEMA}.SalesContact ORDER BY ID) AS ID`,
                );
                Assert(
                    !!contact.ID,
                    'CD14 needs at least one SalesContact row, to set BillingContactID to a value the ' +
                        'foreign key accepts. The fixture has none, so re-seed before reading anything ' +
                        'into this failure: it is not the lock.',
                );
                const valueFor = (field: string): unknown => {
                    switch (field) {
                        case 'NextStepDate':
                            return new Date('2026-01-15T00:00:00.000Z');
                        case 'LeadSourceTypeID':
                            return leadSource.ID;
                        case 'BillingContactID':
                            return contact.ID;
                        case 'CampaignID':
                            // No FK constraint on this column, so any id is referentially fine.
                            return '11111111-2222-4333-8444-555555555555';
                        default:
                            return `CD14 touched ${field}`;
                    }
                };

                // The WON set: everything editable on any locked deal. Loss Notes is not in it, and
                // gets its own both-directions check below.
                for (const field of DealFieldsEditableWhileLocked(false)) {
                    const dealID = await openDeal(
                        ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, `CD14 ${field}`,
                    );
                    Assert(
                        (await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success,
                        `the close ran for ${field}`,
                    );

                    const deal = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                    Assert(await deal.Load(dealID), `the closed deal loads for ${field}`);
                    deal.Set(field, valueFor(field));
                    // Without this, a value that happened to match what was already stored would leave
                    // the record clean, the save would succeed having written nothing, and the field
                    // would look carved-out when nothing had been tested.
                    Assert(
                        deal.GetFieldByName(field)?.Dirty === true,
                        `CD14 did not actually change '${field}', so saving proves nothing about it`,
                    );
                    Assert(
                        await deal.Save(),
                        `'${field}' is in DealFieldsEditableWhileLocked(false) but the server REFUSED it — ` +
                            'the shared rule no longer matches the lock',
                    );
                }

                /**
                 * LOSS NOTES IS THE ONE CONDITIONAL MEMBER, and both directions are asserted because
                 * only one of them fails loudly if it regresses.
                 *
                 * golive#206's field table says "Loss Notes (Lost deals only)" and item 3 asks that the
                 * server's list "match this list exactly". An earlier version of the rule had it in the
                 * flat set, editable on a WON deal too. That direction is the silent one: nobody files a
                 * bug because a field they did not need was accepted, so nothing but this check would
                 * ever notice it come back.
                 *
                 * Both halves also assert the SET first. Without that, a rule that dropped LossNotes
                 * entirely would satisfy the won half and fail the lost half for a reason the message
                 * would misdescribe.
                 */
                const lossReason = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT TOP 1 ID FROM ${SALES_SCHEMA}.LossReason WHERE IsActive = 1 AND RequiresNotes = 0
                     ORDER BY ID`,
                );
                Assert(!!lossReason?.ID, 'CD14 needs a loss reason that does not require notes');

                const wonID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD14 LossNotes on won',
                );
                Assert(
                    (await close(ctx, { DealID: wonID, DealStatusTypeID: f.WonStatusID })).Success,
                    'the won close ran for the LossNotes case',
                );
                Assert(
                    !DealFieldsEditableWhileLocked(false).has('LossNotes'),
                    'the WON set must NOT carry LossNotes, or the refusal below proves nothing',
                );
                const won = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await won.Load(wonID), 'the won deal loads');
                won.Set('LossNotes', 'CD14 loss notes on a WON deal');
                Assert(
                    won.GetFieldByName('LossNotes')?.Dirty === true,
                    'CD14 did not actually change LossNotes on the won deal, so saving proves nothing',
                );
                Assert(
                    !(await won.Save()),
                    'LossNotes must be REFUSED on a WON deal — golive#206 carves it out for LOST deals only',
                );

                const lostID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD14 LossNotes on lost',
                );
                Assert(
                    (await close(ctx, {
                        DealID: lostID,
                        DealStatusTypeID: f.LostStatusID,
                        LossReasonID: String(lossReason!.ID),
                    })).Success,
                    'the lost close ran for the LossNotes case',
                );
                Assert(
                    DealFieldsEditableWhileLocked(true).has('LossNotes'),
                    'the LOST set must carry LossNotes, or the acceptance below proves nothing',
                );
                const lost = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await lost.Load(lostID), 'the lost deal loads');
                lost.Set('LossNotes', 'CD14 loss notes on a LOST deal');
                Assert(
                    lost.GetFieldByName('LossNotes')?.Dirty === true,
                    'CD14 did not actually change LossNotes on the lost deal, so saving proves nothing',
                );
                Assert(
                    await lost.Save(),
                    'LossNotes must be ACCEPTED on a LOST deal — the whole point of the carve-out',
                );

                // And the other direction: a field OUTSIDE the set must still be refused, or the set is
                // describing a lock that is not actually holding anything.
                const lockedID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD14 negative',
                );
                Assert(
                    (await close(ctx, { DealID: lockedID, DealStatusTypeID: f.WonStatusID })).Success,
                    'the close ran for the negative case',
                );
                const locked = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await locked.Load(lockedID), 'the locked deal loads');
                Assert(
                    !DealFieldsEditableWhileLocked(true).has('Name'),
                    'this check assumes Name is NOT carved out; update it if that ever changes',
                );
                locked.Name = 'CD14 should not be allowed to rename a closed deal';
                Assert(
                    !(await locked.Save()),
                    'a field outside the shared set must still be refused — otherwise the lock is advisory',
                );

                /**
                 * AND `CreationDate` BY NAME (#532), which the `Name` probe above does not cover.
                 *
                 * `Name` proves the lock holds SOMETHING. This proves it holds the one field most
                 * likely to be carved out later, because the column exists IN ORDER to be editable —
                 * it is the business creation date a rep corrects when an import got it wrong — and on
                 * a closed deal only the lock stops that. Adding it to the editable set would leave
                 * every assertion above still passing while the deal's aging basis became rewritable
                 * after close, which is the kind of green nobody investigates.
                 *
                 * A FRESH ENTITY, because `locked` is still dirty from the refused rename: reusing it
                 * would let the rename produce the refusal and this probe would prove nothing.
                 */
                const lockedDate = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await lockedDate.Load(lockedID), 'the locked deal reloads for the CreationDate probe');
                Assert(
                    !DealFieldsEditableWhileLocked(true).has('CreationDate'),
                    'CreationDate must NOT be carved out of the lock: a closed deal keeps the creation date it closed with (#532)',
                );
                lockedDate.CreationDate = new Date('2020-01-01T00:00:00.000Z');
                Assert(
                    !(await lockedDate.Save()),
                    'CreationDate must be refused on a locked deal (#532)',
                );
            }),
    },
    {
        Id: 'close-deal.CD23',
        Name: 'CD23: a refused downstream route reports a WARNING in Issues, and does NOT fail the close',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * THE GAP THIS CLOSES IS PROGRAMMATIC, NOT VISUAL.
                 *
                 * `Routing[].Reason` already carried the refusal, and the deal workspace (since deleted,
                 * #291) rendered it as `not created: {{ r.Reason }}` on a failed row, so a rep saw it. What did not carry it was `Issues`, the field every OTHER failure mode in
                 * this operation reports through. An API client, an agent or an importer that checks
                 * `Success` and reads `Issues` saw `Success: true` and an empty array on a close whose
                 * contract had been declined.
                 *
                 * Measured before the fix: `DEAL-9003` is a renewal with no `RenewsContractID`, the seam
                 * declined with exactly that reason, and the envelope reported unqualified success.
                 *
                 * ── BOTH HALVES ARE ASSERTED, AND THE SECOND IS THE POINT ────────────────────────────
                 *
                 * The obvious regression is the warning going missing. The DANGEROUS one is the opposite:
                 * somebody reads a warning-severity Issue as a defect and "fixes" it by failing the close.
                 * That would trade a recorded win for an unrecorded one over a contract that legitimately
                 * could not be derived — a renewal with no parent, or a subscription route still waiting on
                 * orders' C0. So `Success` staying true is asserted as loudly as the warning appearing, and
                 * the same for the deal actually being won in the database.
                 *
                 * Uses the stub seam for the same reason CD7 does: on a host where the siblings ARE
                 * reachable the route would execute, and a check about refusals would have nothing to
                 * observe.
                 */
                const previousSeam = SetDownstreamSeam(new StubDownstreamSeam());
                try {
                    const f = await ResolveSalesFixture(ctx);
                    const dealID = await openDeal(
                        ctx, f, f.ContractPolicyPipelineID, f.ContractPolicyStageID,
                        'CD23 refusal is a warning', twoInstalments(),
                    );

                    const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });

                    const refused = out.Routing.filter((r) => r.Planned === true && r.Executed !== true);
                    Assert(
                        refused.length > 0,
                        'setup: the stub seam must refuse at least one planned route, or this check has '
                            + 'nothing to assert about',
                    );

                    // ── half one: the warning is there, and it carries the reason ──────────────────
                    const warnings = (out.Issues ?? []).filter((i) => i.Severity === 'warning');
                    Assert(
                        warnings.length >= refused.length,
                        `each refused route owes one warning Issue — ${refused.length} refused, `
                            + `${warnings.length} warning(s) in Issues: ${JSON.stringify(out.Issues)}`,
                    );
                    for (const r of refused) {
                        /**
                         * ANCHORED AT THE START, not `includes` (bc-aidp-next-golive#326).
                         *
                         * A route Issue is built as `${Target} was planned but not created: ...`, so it
                         * LEADS with the target. Every other warning on a close names itself first ("The
                         * ContractProcessing task was created but NOT routed: ...") -- and that one
                         * contains the substring "Contract", so a loose match picked the TASK's Issue for
                         * the Contract route and then compared it against the route's reason. The check
                         * read as a drift between the two channels when the channels agreed fine; it was
                         * the matcher that was wrong. Invisible until a close could raise both at once.
                         */
                        const carried = warnings.find((w) => w.Message.startsWith(r.Target));
                        Assert(
                            !!carried,
                            `${r.Target} was refused and no Issue names it — a caller reading Issues alone `
                                + 'still cannot tell',
                        );
                        Assert(
                            typeof r.Reason === 'string' && carried!.Message.includes(r.Reason as string),
                            `the Issue for ${r.Target} must carry the SAME reason Routing gives, or the two `
                                + `channels can drift: Routing said "${r.Reason}", Issues said `
                                + `"${carried!.Message}"`,
                        );
                    }

                    // ── half two: none of that failed the close ────────────────────────────────────
                    Assert(
                        out.Success,
                        'A REFUSED DOWNSTREAM ROUTE MUST NOT FAIL A WON DEAL. If this line is red because '
                            + 'somebody made refusals fatal, that is the regression this check exists for — '
                            + 'the deal is won, the status is written and the order is intact; rolling that '
                            + 'back over a contract that could not be derived is the wrong trade.',
                    );
                    AssertEqual(
                        (out.Issues ?? []).filter((i) => i.Severity === 'error').length, 0,
                        'and a refusal is a warning, never an error',
                    );
                    Assert(out.IsWon, 'the outcome is still a win');

                    const row = await TxOne<{ DealStatusTypeID: string | null; ActualCloseDate: string | null }>(
                        ctx, `SELECT DealStatusTypeID, ActualCloseDate FROM ${SALES_SCHEMA}.Deal `
                            + `WHERE ID = '${dealID}'`,
                    );
                    AssertEqual(
                        String(row.DealStatusTypeID).toLowerCase(), String(f.WonStatusID).toLowerCase(),
                        'and the DATABASE agrees the deal is won — the warning did not roll anything back',
                    );
                    Assert(!!row.ActualCloseDate, 'the close date was written');
                } finally {
                    SetDownstreamSeam(previousSeam);
                }
            }),
    },
    {
        Id: 'close-deal.CD7',
        Name: 'CD7: a stubbed downstream reports Executed:false WITH a reason, and fabricates no ID',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * PINS THE STUB, rather than assuming one.
                 *
                 * This check is about STUB HONESTY — that an unreachable downstream reports
                 * `Executed: false` with a reason and fabricates no ID. On a host where orders is
                 * installed the seam selects the LIVE implementation and the order really is created,
                 * so the check would fail while both the seam and the close were behaving correctly.
                 * Installing the stub for the duration keeps the check testing what it names.
                 */
                const previousSeam = SetDownstreamSeam(new StubDownstreamSeam());
                try {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, f.ContractPolicyStageID, 'CD7 stub honesty',
                    twoInstalments(),
                );

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, 'a close COMMITS even when the downstream is stubbed — see D-CF1');

                for (const r of out.Routing) {
                    AssertEqual(r.Executed, false, `${r.Target} cannot have executed: neither sibling is reachable`);
                    Assert(
                        typeof r.Reason === 'string' && (r.Reason as string).length > 0,
                        `${r.Target} must say WHY it did not execute — a silent false is indistinguishable ` +
                            'from a bug',
                    );
                    Assert(!r.RecordID, `${r.Target} must not invent a record ID`);
                }

                const row = await TxOne<{ ContractID: string | null }>(
                    ctx, `SELECT ContractID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(!row.ContractID, 'and no fabricated contract was stamped onto the deal');
                } finally {
                    // Back to DEPLOYMENT-based selection. Restoring `previousSeam` alone would leave
                    // `SetDownstreamSeam`'s latch on and pin every later check in this process to it.
                    void previousSeam;
                    ResetDownstreamSeam();
                }
            }),
    },
    {
        Id: 'close-deal.CD8',
        Name: 'CD8: closing as LOST without a loss reason is refused',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD8 no reason',
                );

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.LostStatusID });

                Assert(!out.Success, 'the app\'s one mandatory field — the friction is deliberate');
                Assert(
                    out.Issues.some((i) => i.Field === 'LossReasonID'),
                    `the refusal must name the field: ${JSON.stringify(out.Issues)}`,
                );
            }),
    },
    {
        Id: 'close-deal.CD9',
        Name: 'CD9: a loss reason flagged RequiresNotes is refused without notes, and accepted with them',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD9 notes',
                );

                const refused = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.LostStatusID,
                    LossReasonID: f.LossReasonNeedsNotesID,
                });
                Assert(!refused.Success, 'RequiresNotes is a FLAG on the reason, and the close reads it');
                Assert(
                    refused.Issues.some((i) => i.Field === 'LossNotes'),
                    `the refusal must name LossNotes: ${JSON.stringify(refused.Issues)}`,
                );

                const accepted = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.LostStatusID,
                    LossReasonID: f.LossReasonNeedsNotesID,
                    LossNotes: 'Lost the security review on SSO scoping.',
                });
                Assert(accepted.Success, `with notes it must close: ${JSON.stringify(accepted.Issues)}`);
                Assert(accepted.IsLost, 'and report the lost path');
                AssertEqual(accepted.Routing.length, 0, 'a lost deal routes nothing downstream');
            }),
    },
    {
        Id: 'close-deal.CD10',
        Name: 'CD10: reopen without a reason is refused',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD10 no reason',
                );
                Assert((await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success, 'closed');

                const out = await reopen(ctx, { DealID: dealID, Reason: '   ' });

                Assert(!out.Success, 'undoing a lock has to be explainable — whitespace is not a reason');
                Assert(out.Issues.some((i) => i.Field === 'Reason'), `must name Reason: ${JSON.stringify(out.Issues)}`);
            }),
    },
    {
        Id: 'close-deal.CD11',
        Name: 'CD11: reopen unlocks the deal, clears the close stamps, and PRESERVES the close event',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD11 reopen',
                );
                Assert((await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success, 'closed');
                const afterClose = (await stageEvents(ctx, dealID)).length;

                const out = await reopen(ctx, { DealID: dealID, Reason: 'Signature bounced; back to legal.' });
                Assert(out.Success, `the reopen failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.Unlocked, 'and reports the unlock');

                // Provenance is append-only: reopening ADDS to the record rather than erasing it, so the
                // fact that a close happened survives the close being undone.
                AssertEqual((await stageEvents(ctx, dealID)).length, afterClose + 1, 'the close event survives');

                const row = await TxOne<{ ClosedAt: unknown; ClosedByUserID: unknown; ActualCloseDate: unknown }>(
                    ctx, `SELECT ClosedAt, ClosedByUserID, ActualCloseDate FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(!row.ClosedAt, 'ClosedAt is cleared — it describes a close no longer in effect');
                Assert(!row.ClosedByUserID, 'ClosedByUserID is cleared');
                Assert(!row.ActualCloseDate, 'ActualCloseDate is cleared, so period rollups stay honest');

                // And the lock is genuinely gone, by the only test that matters.
                const md = new Metadata();
                const deal = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await deal.Load(dealID), 'the reopened deal loads');
                deal.Name = 'CD11 renamed after reopen';
                Assert(await deal.Save(), 'a reopened deal accepts an ordinary save again');
            }),
    },
    {
        Id: 'close-deal.CD12',
        Name: 'CD12: PreviewOnly shows the consequences and writes NOTHING',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, f.ContractPolicyStageID, 'CD12 preview',
                    twoInstalments(),
                );
                const before = (await stageEvents(ctx, dealID)).length;

                const out = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.WonStatusID,
                    PreviewOnly: true,
                });

                Assert(out.Success, `the preview failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.WasPreview, 'and says it was a preview');
                Assert(out.Routing.length > 0, 'a preview still shows what WOULD be routed');
                Assert(!out.Locked, 'a preview locks nothing');

                AssertEqual((await stageEvents(ctx, dealID)).length, before, 'no event was appended');
                const row = await TxOne<{ ClosedAt: unknown }>(
                    ctx, `SELECT ClosedAt FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(!row.ClosedAt, 'and the deal was not stamped closed');

                // Still open afterwards, which is what makes a preview safe to run from a button.
                const md = new Metadata();
                const deal = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await deal.Load(dealID), 'the deal loads');
                deal.Name = 'CD12 still editable';
                Assert(await deal.Save(), 'and is still editable — no lock was applied');
            }),
    },
    {
        Id: 'close-deal.CD13',
        Name: 'CD13: bookkeeping collections stay editable on a closed deal, and the header does not',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);

                /**
                 * THE GAP CD5 CANNOT SEE, and it opened when the deal gained Related Record Collections.
                 *
                 * CD5 proves a locked deal refuses a HEADER edit. But `Lines`, `PaymentSchedule` and
                 * `Team` are COMPANIONS, not fields — they never appear in `this.Fields`, so a lock built
                 * only on dirty fields would refuse a renamed deal and happily accept a DELETED LINE. A
                 * deal's lines are exactly what the contract and the order were derived from, so that is
                 * the more damaging edit of the two.
                 *
                 * This check pins both halves of the rule, because they pull in opposite directions and
                 * getting either wrong is silent.
                 */
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD13 collection lock',
                    twoInstalments(),
                );

                // ── HALF ONE: the CLOSING transition may carry final collection state ──────────────
                // The deal is still OPEN in the database at this point, so the lock must not fire. If it
                // did, a rep could never make a last correction as part of closing — and the lock would
                // be unusable rather than merely strict.
                const closing = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await closing.Load(dealID), 'the open deal loads');
                await closing.LoadRelatedRecords('PaymentSchedule');
                const lastEdit = closing.PaymentSchedule.Items[0];
                lastEdit.Amount = 41000;
                Assert(
                    await closing.Save(),
                    `an OPEN deal must accept a collection edit — ${closing.LatestResult?.CompleteMessage ?? ''}`,
                );

                const afterEdit = await TxOne<{ Amount: number }>(
                    ctx, `SELECT Amount FROM ${SALES_SCHEMA}.DealPaymentSchedule WHERE ID = '${lastEdit.ID}'`,
                );
                AssertEqual(Number(afterEdit.Amount), 41000, 'and the edit actually landed');

                // ── now close it ──────────────────────────────────────────────────────────────────
                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.Locked, 'the won status carries LocksDeal, so the close must report Locked');

                /**
                 * ── HALF TWO: THE PAYMENT SCHEDULE IS NOW EDITABLE ON A CLOSED DEAL ──────────────
                 *
                 * This half asserted the opposite until bc-aidp-next-golive#206 item 2, and the reversal
                 * is deliberate rather than a relaxation of the lock. Correcting a schedule or
                 * reassigning a rep after a close is BOOKKEEPING; it does not change what was agreed,
                 * which is what the lock protects. The lines are a different matter and stay frozen —
                 * they are what the contract and the order were derived from.
                 *
                 * The allow-list in `DealEntityServer` names what is PERMITTED, not what is frozen, so a
                 * collection added later is still refused by default. That is the property the original
                 * "freeze every companion" rule was written for, and losing it was the real risk in this
                 * change.
                 */
                const locked = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await locked.Load(dealID), 'the closed deal loads');
                await locked.LoadRelatedRecords('PaymentSchedule');
                AssertEqual(locked.PaymentSchedule.Count, 2, 'both instalments came back');

                const target = locked.PaymentSchedule.Items[0];
                target.Amount = 99900;
                Assert(
                    await locked.Save(),
                    `the payment schedule must stay editable on a closed deal — ${locked.LatestResult?.CompleteMessage ?? ''}`,
                );

                const finalRow = await TxOne<{ Amount: number }>(
                    ctx, `SELECT Amount FROM ${SALES_SCHEMA}.DealPaymentSchedule WHERE ID = '${target.ID}'`,
                );
                AssertEqual(Number(finalRow.Amount), 99900, 'and the edit actually landed');

                // ── HALF THREE: the HEADER is still frozen, so this is a carve-out and not a hole ──
                // Without this, a version that simply stopped checking collections at all would pass
                // everything above.
                const header = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await header.Load(dealID), 'the closed deal loads again');
                header.Name = 'CD13 should not be allowed to rename a closed deal';
                AssertEqual(
                    await header.Save(),
                    false,
                    'the header lock must still hold — permitting a collection is not permitting the deal',
                );

                /**
                 * NOT COVERED HERE: that the order's lines are still refused. This deal's order carries
                 * no lines, so there is nothing to change or remove. CD40 seeds a deal WITH a line and
                 * proves the order-line lock on its own (#328).
                 */
            }),
    },
    {
        Id: 'close-deal.CD15',
        Name: 'CD15: a close that MOVES the stage writes ONE event, not two',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── THE BLIND SPOT CD4 LEFT, AND THE DEFECT THAT LIVED IN IT ────────────────────────
                 *
                 * CD4 already asserts "exactly one event was appended". It stayed green through a round in
                 * which every close that moved a stage appended TWO, because no check in this bundle ever
                 * passed `ClosingStageID` — the only input that makes the stage move. `stampClose` wrote
                 * its row and then set `deal.PipelineStageID`, and the save that followed saw a stage
                 * change and wrote a second row for the same transition, into an append-only log.
                 *
                 * So this is CD4's assertion under the input CD4 never supplied. The row that survives
                 * must also be the RIGHT one: `From` the stage the deal was in, `To` the closing stage,
                 * and carrying the routing note — the entity's own appender had no note to write, so a
                 * null `Notes` here would mean the wrong writer won.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD15 one row',
                );
                const closing = await otherStage(ctx, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID);

                const before = (await stageEvents(ctx, dealID)).length;
                const out = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.WonStatusID,
                    ClosingStageID: closing.ID,
                });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);

                const after = await stageEvents(ctx, dealID);
                AssertEqual(
                    after.length,
                    before + 1,
                    'ONE event for one transition — two means the operation and the entity both wrote it',
                );

                const last = after[after.length - 1];
                AssertEqual(
                    String(last.FromStageID).toLowerCase(),
                    f.OrderOnlyPolicyStageID.toLowerCase(),
                    'the surviving row records the stage the deal moved OUT of',
                );
                AssertEqual(
                    String(last.ToStageID).toLowerCase(),
                    closing.ID.toLowerCase(),
                    'and the closing stage it moved INTO',
                );
                Assert(
                    typeof last.Notes === 'string' && (last.Notes as string).length > 0,
                    'and it carries the routing note, so the row that survived is the CLOSE\'s row',
                );

                // The stage really did move. Otherwise the count above could be satisfied by a close that
                // silently ignored ClosingStageID.
                const row = await TxOne<{ PipelineStageID: string }>(
                    ctx, `SELECT PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(row.PipelineStageID).toLowerCase(),
                    closing.ID.toLowerCase(),
                    'and the deal is left in the closing stage',
                );

                // And the DealStageEventID the operation reports is a row that exists — it used to come
                // from the hand-written event, and now comes back from the save.
                Assert(
                    !!out.DealStageEventID &&
                        after.some((e) => String(e.ID).toLowerCase() === String(out.DealStageEventID).toLowerCase()),
                    'the reported DealStageEventID names one of the deal\'s actual events',
                );
            }),
    },
    {
        Id: 'close-deal.CD16',
        Name: 'CD16: a reopen INTO a stage writes one event and keeps the probability a human set',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── THE THIRD CONSEQUENCE OF FOUR WRITERS ON ONE TRIGGER ────────────────────────────
                 *
                 * `ReopenDeal` passing a `StageID` did three things nobody had audited together: it wrote
                 * its event, moved the stage — which made the save write a SECOND event — and, because the
                 * stage moved, silently invoked the stage-DEFAULTS writer, which re-derived `Probability`
                 * from the arriving stage AFTER the event had stamped the old one. The provenance row and
                 * the deal it described disagreed, and CD11 could not see any of it because it reopens
                 * without a stage.
                 *
                 * The probability assertion is the sharp one: it must be the figure the human set, and it
                 * must NOT be the arriving stage's default. Asserted as inequality too, because if the two
                 * happened to be equal the check would pass while proving nothing.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD16 reopen into a stage',
                );
                const landing = await otherStage(ctx, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID);

                // A deliberately odd figure, and one the stage cannot be carrying.
                const HAND_SET = 37;
                Assert(
                    Number(landing.Probability ?? -1) !== HAND_SET,
                    `setup: the landing stage's own probability must differ from ${HAND_SET}, or this check ` +
                        'cannot tell the two apart',
                );

                const priced = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await priced.Load(dealID), 'the open deal loads');
                priced.Probability = HAND_SET;
                Assert(await priced.Save(), `an open deal accepts a probability — ${priced.LatestResult?.CompleteMessage ?? ''}`);

                Assert((await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success, 'closed');
                const afterClose = (await stageEvents(ctx, dealID)).length;

                const out = await reopen(ctx, {
                    DealID: dealID,
                    Reason: 'Signature bounced; back to legal.',
                    StageID: landing.ID,
                });
                Assert(out.Success, `the reopen failed: ${JSON.stringify(out.Issues)}`);

                const after = await stageEvents(ctx, dealID);
                AssertEqual(after.length, afterClose + 1, 'the reopen appends ONE event, not two');
                Assert(
                    typeof after[after.length - 1].Notes === 'string' &&
                        (after[after.length - 1].Notes as string).startsWith('REOPENED:'),
                    'and the surviving row is the REOPEN\'s, carrying its reason',
                );

                const row = await TxOne<{ Probability: number | null; PipelineStageID: string }>(
                    ctx,
                    `SELECT Probability, PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(row.PipelineStageID).toLowerCase(),
                    landing.ID.toLowerCase(),
                    'the deal lands in the stage the reopen named',
                );
                AssertEqual(
                    Number(row.Probability),
                    HAND_SET,
                    'and KEEPS the probability a human set — the arriving stage does not re-derive it on a ' +
                        'declared transition',
                );
            }),
    },
    {
        Id: 'close-deal.CD17',
        Name: 'CD17: the CLOSING status wins over the status the closing stage declares',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── THE THIRD CASE OF "THE STATUS COMES FROM THE STAGE" ─────────────────────────────
                 *
                 * A stage now declares the deal's status (SD33/SD34), and a close both sets a status AND
                 * may move the stage. If the two writers raced, a close would land whatever the closing
                 * stage happens to declare instead of the outcome the caller asked for — silently, and on
                 * the one transition that is the provenance of a contract.
                 *
                 * They cannot race, and the reason is structural rather than lucky: a DECLARED TRANSITION
                 * suppresses stage defaults entirely, so `planStageDefaults()` is never called on a close.
                 *
                 * THE PAIRING HERE IS DELIBERATELY CONTRADICTORY — closing as LOST into a stage that
                 * declares a WON status. Nobody would do this on purpose, and that is the point: it is the
                 * only shape in which the two writers can be told apart, because on every sane pairing
                 * they agree and the check would pass while proving nothing.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD17 status source',
                );

                const wonStage = await stageDeclaring(ctx, f.OrderOnlyPolicyPipelineID, 'IsWon = 1');
                Assert(
                    !!wonStage,
                    'the pipeline needs a stage declaring a WON status for this contradiction to be built',
                );

                const reason = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT TOP 1 ID FROM ${SALES_SCHEMA}.LossReason WHERE IsActive = 1 AND RequiresNotes = 0
                      ORDER BY DisplayRank`,
                );
                Assert(!!reason?.ID, 'a loss reason that demands no notes is needed');

                const out = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.LostStatusID,
                    ClosingStageID: wonStage!.ID,
                    LossReasonID: String(reason!.ID),
                });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);

                const row = await TxOne<{ DealStatusTypeID: string; PipelineStageID: string }>(
                    ctx,
                    `SELECT DealStatusTypeID, PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(row.DealStatusTypeID).toLowerCase(),
                    f.LostStatusID.toLowerCase(),
                    'the deal lands in the status the CLOSE asked for, not the one its stage declares',
                );
                AssertEqual(
                    String(row.PipelineStageID).toLowerCase(),
                    wonStage!.ID.toLowerCase(),
                    'and it really is in that stage, so the stage writer was reachable and stood down',
                );
            }),
    },
    {
        Id: 'close-deal.CD18',
        Name: 'CD18: a reopen with NO StageID restores the stage the deal was in before the close',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── DN-18. THE LOG ALREADY HELD THE ANSWER ──────────────────────────────────────────
                 *
                 * The story says a reopened deal returns to its prior stage. `DealStageEvent.FromStageID`
                 * records exactly that and `input.StageID` already existed — the workspace simply never
                 * sent one, so no stage was ever re-entered, `OrderStatusOnEntry` never fired, and a
                 * reopened deal sat pointing at a voided order with nothing on screen saying so.
                 *
                 * Derived in the OPERATION, so an agent, an importer and an API caller get the same
                 * restoration a rep does, and `input.StageID` stays an override rather than a requirement.
                 *
                 * The order assertion is an either/or on purpose, and it is D-OS1: the restored stage's
                 * `OrderStatusOnEntry` is either applied, or the operation SAYS it could not. What must
                 * never happen is silence — a reopened deal whose order neither followed nor complained.
                 */
                const f = await ResolveSalesFixture(ctx);
                const startStage = f.OrderOnlyPolicyStageID;
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, startStage, 'CD18 restore the stage',
                );

                const closing = await otherStage(ctx, f.OrderOnlyPolicyPipelineID, startStage);
                Assert(
                    (await close(ctx, {
                        DealID: dealID,
                        DealStatusTypeID: f.WonStatusID,
                        ClosingStageID: closing.ID,
                    })).Success,
                    'the stage-moving close must succeed',
                );

                const closed = await TxOne<{ PipelineStageID: string }>(
                    ctx, `SELECT PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(closed.PipelineStageID).toLowerCase(),
                    closing.ID.toLowerCase(),
                    'setup: the close moved the stage, which is what gives the reopen something to restore',
                );

                // NO StageID — the whole point. The operation reads it out of the close event.
                const out = await reopen(ctx, { DealID: dealID, Reason: 'CD18: restoring the prior stage.' });
                Assert(out.Success, `the reopen failed: ${JSON.stringify(out.Issues)}`);

                const after = await TxOne<{ PipelineStageID: string }>(
                    ctx, `SELECT PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(after.PipelineStageID).toLowerCase(),
                    startStage.toLowerCase(),
                    'the reopen restores the stage the deal was in BEFORE the close — from FromStageID',
                );

                /**
                 * AND THE ORDER EITHER FOLLOWED OR SAID WHY NOT (D-OS1). Read the restored stage's
                 * declaration and compare; if it does not match, an issue must name it.
                 */
                const restored = await TxOne<{ OrderStatusOnEntry: string | null }>(
                    ctx,
                    `SELECT OrderStatusOnEntry FROM ${SALES_SCHEMA}.PipelineStage WHERE ID = '${startStage}'`,
                );
                const order = await TxOne<{ Status: string }>(
                    ctx,
                    `SELECT o.Status FROM ${ORDERS_SCHEMA}.OrderHeader o
                      JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${dealID}'`,
                );
                if (restored.OrderStatusOnEntry) {
                    const followed =
                        String(order.Status).toLowerCase() === String(restored.OrderStatusOnEntry).toLowerCase();
                    Assert(
                        followed || out.Issues.length > 0,
                        `the restored stage declares '${restored.OrderStatusOnEntry}' and the order is ` +
                            `'${order.Status}' — so the reopen owed a warning and reported none. Silence is ` +
                            'the one outcome D-OS1 forbids',
                    );
                } else {
                    /**
                     * THE BRANCH THAT USED TO NOT EXIST, and its absence is why golive#205's last item
                     * shipped broken.
                     *
                     * This assertion lived inside `if (restored.OrderStatusOnEntry)`. A restored stage
                     * that declares NOTHING therefore asserted nothing at all -- and that is precisely
                     * the case where a LOST close had put the order somewhere it should not stay. The
                     * check reported green over the one outcome D-OS1 forbids.
                     *
                     * WHAT IT ASSERTS IS EDITABILITY, not a particular status, and the distinction
                     * matters: this setup closes WON into a stage declaring `Quoted`, and an order left
                     * at `Quoted` is entirely healthy -- a reopened deal can carry straight on with it.
                     * An earlier draft of this branch demanded the order differ from whatever the close
                     * imposed and failed on exactly that case, which would have been a false alarm.
                     * `IsEditable` is orders' own predicate over its own vocabulary (§3), and it draws
                     * the line where the deal actually cares: can this order be worked on again.
                     */
                    Assert(
                        IsEditable(String(order.Status)) || out.Issues.length > 0,
                        `the restored stage declares nothing, so nothing asked the order to come back, ` +
                            `and it is '${order.Status}' — a state the deal cannot be worked from. A ` +
                            `reopened deal left pointing at the order its close put away, in silence, ` +
                            `is the D-OS1 violation golive#205 asks to be fixed`,
                    );
                }
            }),
    },
    {
        Id: 'close-deal.CD19',
        Name: 'CD19: after a STATUS-ONLY close there is nothing to restore, and nothing fires',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * THE OTHER DIRECTION, and it is what makes CD18 safe rather than merely convenient.
                 *
                 * A close with no `ClosingStageID` never moved the stage, so its event holds
                 * `FromStageID === ToStageID`. The reopen therefore derives the stage the deal is ALREADY
                 * in, the order-status writer's own comparison finds no move, and nothing happens. No
                 * special case is needed for this — but if the derivation ever started returning something
                 * else, a reopen would silently relocate a deal that never went anywhere.
                 */
                /**
                 * ── HOW THIS CASE IS REACHED CHANGED, AND THE PROPERTY DID NOT ──────────────────────
                 *
                 * This used to omit `ClosingStageID` and rely on the close leaving the stage alone. That
                 * stopped being true the moment `closingStageForOutcome` landed: a close with no stage now
                 * DERIVES one, which is the entire point of that fix. The check was asserting the absence
                 * of a feature.
                 *
                 * The status-only transition is still perfectly reachable — put the deal IN the stage the
                 * outcome names FIRST, so the derivation resolves to the stage it is already in. Then
                 * `FromStageID === ToStageID`, nothing moved, and nothing may fire. Same property, reached
                 * deliberately instead of by omission, and it stays the direction `M-RO2` cannot fell.
                 *
                 * Moving into that stage with a PLAIN SAVE is only safe because of `SD35`: the stage
                 * declares a locking status, and the defaults writer refuses to derive one. If that guard
                 * regresses, this check's setup closes the deal early and the assertions below say so.
                 */
                const f = await ResolveSalesFixture(ctx);
                const winningStage = await stageDeclaring(ctx, f.OrderOnlyPolicyPipelineID, 'IsWon = 1');
                Assert(!!winningStage, 'the pipeline needs a stage declaring a WON status');
                const startStage = String(winningStage!.ID);

                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD19 nothing to restore',
                );

                const parked = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await parked.Load(dealID), 'the deal loads so it can be parked in the winning stage');
                parked.PipelineStageID = startStage;
                Assert(
                    await parked.Save(),
                    `setup: the plain move must succeed — ${parked.LatestResult?.CompleteMessage ?? ''}`,
                );
                const stillOpen = await TxOne<{ IsOpen: boolean }>(
                    ctx,
                    `SELECT t.IsOpen FROM ${SALES_SCHEMA}.Deal d
                       JOIN ${SALES_SCHEMA}.DealStatusType t ON t.ID = d.DealStatusTypeID
                      WHERE d.ID = '${dealID}'`,
                );
                Assert(
                    stillOpen.IsOpen === true,
                    'setup: a plain move into a closing stage must NOT have closed the deal (SD35)',
                );

                // No ClosingStageID: the derivation resolves to the stage the deal is already in.
                Assert(
                    (await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success,
                    'the status-only close must succeed',
                );
                // Read AFTER the close: the close applies its stage's order status even without a move,
                // because the plain move into that stage no longer does. The reopen is what must not move it.
                const orderBefore = await TxOne<{ Status: string }>(
                    ctx,
                    `SELECT o.Status FROM ${ORDERS_SCHEMA}.OrderHeader o
                      JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${dealID}'`,
                );
                const closed = await TxOne<{ PipelineStageID: string }>(
                    ctx, `SELECT PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(closed.PipelineStageID).toLowerCase(),
                    startStage.toLowerCase(),
                    'setup: the derived stage is the one the deal is already in, so nothing moved',
                );

                const out = await reopen(ctx, { DealID: dealID, Reason: 'CD19: no stage to restore.' });
                Assert(out.Success, `the reopen failed: ${JSON.stringify(out.Issues)}`);

                const after = await TxOne<{ PipelineStageID: string }>(
                    ctx, `SELECT PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(after.PipelineStageID).toLowerCase(),
                    startStage.toLowerCase(),
                    'the deal is where it always was — a derivation that moved it here would be a bug',
                );

                const orderAfter = await TxOne<{ Status: string }>(
                    ctx,
                    `SELECT o.Status FROM ${ORDERS_SCHEMA}.OrderHeader o
                      JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${dealID}'`,
                );
                AssertEqual(
                    String(orderAfter.Status),
                    String(orderBefore.Status),
                    'and the reopen never asked the order to move, because no stage was entered',
                );
            }),
    },
    {
        Id: 'close-deal.CD20',
        Name: 'CD20: the stage event stamps WHOSE number the amount was, and a later reprice cannot rewrite it',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── THE PROVENANCE OF A CLOSE AMOUNT, WHICH FINANCE COULD NOT RECOVER ───────────────
                 *
                 * `AmountAtTransition` was stamped and its provenance was not. The flag that carries it
                 * lives on `Deal.AmountIsComputed` — a mutable row — so the moment a closed deal was
                 * repriced, the question "was this booking priced by the engine or typed by a person"
                 * became unanswerable for that close. Every historical close was unclassifiable.
                 *
                 * The second half of this check is the part that matters and the part a column on `Deal`
                 * can never satisfy: after the event is written, the deal's own flag is FLIPPED, and the
                 * stamp must not move. That is the difference between a stamp and a join.
                 *
                 * Read through `Get` because the column is registered by an additive migration and the
                 * generated subclass does not carry a typed property for it yet — CodeGen cannot be run
                 * against this database (see the migration header).
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD20 amount provenance',
                );

                // A STATED amount: typed, not priced. That is the interesting case, because it is the one
                // a reader would otherwise trust.
                const stated = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await stated.Load(dealID), 'the open deal loads');
                stated.Amount = 40404;
                stated.AmountIsComputed = false;
                Assert(await stated.Save(), `a stated amount must save — ${stated.LatestResult?.CompleteMessage ?? ''}`);

                Assert(
                    (await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success,
                    'the close must succeed',
                );

                const event = await TxOne<{ AmountAtTransition: number; Provenance: boolean | null }>(
                    ctx,
                    `SELECT TOP 1 AmountAtTransition, AmountAtTransitionIsComputed AS Provenance
                       FROM ${SALES_SCHEMA}.DealStageEvent
                      WHERE DealID = '${dealID}' ORDER BY ChangedAt DESC`,
                );
                AssertEqual(Number(event.AmountAtTransition), 40404, 'the amount is stamped');
                AssertEqual(
                    event.Provenance === true,
                    false,
                    'and it is stamped as NOT engine-priced — a stated figure recorded as stated',
                );
                Assert(
                    event.Provenance !== null,
                    'and NOT null: null means "written before this was tracked", which a close made now ' +
                        'is not',
                );

                /**
                 * NOW REPRICE THE DEAL, which is what made this unrecoverable before. The deal is closed
                 * and locked, so this goes through the sanctioned reopen rather than around the lock.
                 */
                Assert(
                    (await reopen(ctx, { DealID: dealID, Reason: 'CD20: reprice after the close.' })).Success,
                    'the reopen must succeed',
                );
                const repriced = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await repriced.Load(dealID), 'the reopened deal loads');
                repriced.AmountIsComputed = true;
                repriced.Amount = 99999;
                Assert(await repriced.Save(), `the reprice must save — ${repriced.LatestResult?.CompleteMessage ?? ''}`);

                const after = await TxOne<{ AmountAtTransition: number; Provenance: boolean | null }>(
                    ctx,
                    `SELECT TOP 1 AmountAtTransition, AmountAtTransitionIsComputed AS Provenance
                       FROM ${SALES_SCHEMA}.DealStageEvent
                      WHERE DealID = '${dealID}' AND ToDealStatusTypeID = '${f.WonStatusID}'
                      ORDER BY ChangedAt DESC`,
                );
                AssertEqual(
                    Number(after.AmountAtTransition),
                    40404,
                    'the CLOSE event still holds the amount as it was — provenance is pen, not pencil',
                );
                AssertEqual(
                    after.Provenance === true,
                    false,
                    'and still says a person stated it, though the deal now says otherwise. This is the ' +
                        'whole reason the flag cannot live on Deal',
                );
            }),
    },
    {
        Id: 'close-deal.CD21',
        Name: 'CD21: close-won tasks carry a DUE DATE, computed from the close',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * Every task this app has ever raised had a NULL due date, because `CloseWonTaskService`
                 * accepts `DueAt` and the operation never supplied one. Tasks already ships `Task.DueAt`,
                 * `IsOverdue`, an Overdue KPI and an `OnOverdue` hook — all of it inert for our rows.
                 *
                 * Asserted as a REAL DATE at the expected offset rather than merely non-null, because
                 * "non-null" is what orders' own overdue worklist had when it reported one month overdue
                 * as 46,264 days. A due-date feature that has never seen a real date is untested by
                 * construction.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID ?? f.OrderOnlyPolicyPipelineID,
                    f.ContractPolicyStageID ?? f.OrderOnlyPolicyStageID, 'CD21 task due dates',
                );

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);

                const tasks = await TxAll<{ Name: string; DueAt: string | null; ActualCloseDate: string }>(
                    ctx,
                    `SELECT t.Name, CONVERT(varchar(33), t.DueAt, 126) AS DueAt,
                            CONVERT(varchar(10), d.ActualCloseDate, 23) AS ActualCloseDate
                       FROM ${TASKS_SCHEMA}.Task t
                       JOIN ${TASKS_SCHEMA}.TaskLink tl ON tl.TaskID = t.ID
                       JOIN ${SALES_SCHEMA}.Deal d ON d.ID = '${dealID}'
                      WHERE tl.RecordID IN ('${dealID}', CAST(ISNULL(
                                (SELECT CAST(OrderID AS NVARCHAR(50)) FROM ${SALES_SCHEMA}.Deal
                                  WHERE ID = '${dealID}'), '${dealID}') AS NVARCHAR(50)))`,
                );
                Assert(tasks.length > 0, 'the close must raise at least one task for this to say anything');

                for (const t of tasks) {
                    Assert(
                        !!t.DueAt,
                        `"${t.Name}" has a NULL due date — every downstream due-date feature is inert for it`,
                    );
                    const due = new Date(String(t.DueAt));
                    /**
                     * ── AN EXACT OFFSET, NOT A PLAUSIBLE RANGE. THE RANGE WAS THE BUG ───────────────
                     *
                     * This first asserted `days >= 0 && days <= 60`, and mutant `M-DA2` — which replaces
                     * the date arithmetic with `closedAt.getTime() + days`, adding the offset as
                     * MILLISECONDS — sailed straight through it: five milliseconds after the close rounds
                     * to 0 days, and 0 satisfies `>= 0`. The check was written to guard exactly that class
                     * of error (orders' overdue worklist reporting one month as 46,264 days) and would not
                     * have caught it.
                     *
                     * The offset is compared to `DEFAULT_DUE_IN_DAYS` because this fixture configures no
                     * `DueInDays`, so the default is the contract. A range cannot distinguish a wrong unit
                     * from a right one; an equality can.
                     */
                    /**
                     * BOTH SIDES AT UTC MIDNIGHT BEFORE DIFFERENCING, and the first version of this line
                     * was wrong in the way the fix's own comment warns about: `DueAt` is a midnight DATE
                     * while `ClosedAt` is a full timestamp, so subtracting them lost the afternoon and a
                     * five-day offset measured as four. The check had the day-arithmetic bug it was
                     * written to catch.
                     *
                     * MEASURED FROM `ActualCloseDate`, NOT FROM `ClosedAt`'s UTC DAY (golive#168). The
                     * due date counts from the BUSINESS day of the close, which is what `ActualCloseDate`
                     * stores. From the evening on in Central (6 PM, 7 PM in daylight time) `ClosedAt`'s UTC
                     * day is the next day, so a check keyed on it would read a correct five-day offset as
                     * four whenever this suite runs in the evening.
                     */
                    const closeDay = Date.parse(`${t.ActualCloseDate}T00:00:00Z`);
                    Assert(Number.isFinite(closeDay), `the deal has no ActualCloseDate (${t.ActualCloseDate})`);
                    const days = Math.round((due.getTime() - closeDay) / 86_400_000);
                    AssertEqual(
                        days,
                        DEFAULT_DUE_IN_DAYS,
                        `"${t.Name}" is due ${days} days after the close, not ${DEFAULT_DUE_IN_DAYS} — ` +
                            'either the offset changed or the arithmetic is in the wrong unit',
                    );
                    // And the date is a real UTC midnight, like Deal.ActualCloseDate. A time component
                    // makes "due today" depend on the reader's timezone.
                    AssertEqual(
                        due.getUTCHours() + due.getUTCMinutes() + due.getUTCSeconds(),
                        0,
                        `"${t.Name}" carries a time of day, so "due today" is timezone-dependent`,
                    );
                }
            }),
    },
    {
        Id: 'close-deal.CD22',
        Name: 'CD22: a close with NO ClosingStageID still moves into the stage its outcome names',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── THE OTHER HALF OF DN-18, AND WHAT MAKES CD18 REACHABLE FROM A BROWSER ───────────
                 *
                 * `ConfirmClose()` sends no `ClosingStageID`, so before this every browser-driven close
                 * left the stage where it was, every close event recorded `FromStageID === ToStageID`, and
                 * the reopen had nothing to restore. `CD18` proved a mechanism the UI could not reach.
                 *
                 * The stage is resolved by the FLAG its status carries, so this passes on a pipeline that
                 * calls its winning stage anything at all — which is why the expectation below is computed
                 * the same way rather than hardcoded.
                 */
                const f = await ResolveSalesFixture(ctx);
                const start = f.OrderOnlyPolicyStageID;
                const expected = await stageDeclaring(ctx, f.OrderOnlyPolicyPipelineID, 'IsWon = 1');
                Assert(!!expected, 'the pipeline needs a stage declaring a WON status');
                Assert(
                    String(expected!.ID).toLowerCase() !== start.toLowerCase(),
                    'setup: the deal must not already be in the winning stage, or nothing is proven',
                );

                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, start, 'CD22 derived closing stage',
                );
                Assert(
                    (await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success,
                    'the close must succeed',
                );

                const row = await TxOne<{ PipelineStageID: string }>(
                    ctx, `SELECT PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(row.PipelineStageID).toLowerCase(),
                    String(expected!.ID).toLowerCase(),
                    'the close lands in the stage its OUTCOME names, with no ClosingStageID supplied',
                );

                // And the event records a real move, which is what gives the reopen something to restore.
                const ev = await TxOne<{ FromStageID: string; ToStageID: string }>(
                    ctx,
                    `SELECT TOP 1 FromStageID, ToStageID FROM ${SALES_SCHEMA}.DealStageEvent
                      WHERE DealID = '${dealID}' ORDER BY ChangedAt DESC`,
                );
                AssertEqual(
                    String(ev.FromStageID).toLowerCase(), start.toLowerCase(),
                    'the event records the stage it came FROM — this is what CD18 reads',
                );
                Assert(
                    String(ev.ToStageID).toLowerCase() !== String(ev.FromStageID).toLowerCase(),
                    'and From differs from To, so this was a real transition rather than a self-move',
                );
            }),
    },
    {
        Id: 'close-deal.CD24',
        Name: 'CD24: a BOOKED order refuses the reopen; a confirmed-then-VOIDED one does not (DN-20)',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── DN-20, AND BOTH DIRECTIONS ARE THE POINT ────────────────────────────────────
                 *
                 * Finance asked for a reopen to be refused outright once the order has booked, because
                 * the ledger has moved and editing the deal behind a live receivable is not the
                 * instrument. The refusal reads orders' own `IsBooked` -- `Confirmed | Posted |
                 * Fulfilled` -- rather than either obvious alternative, and this check exists because
                 * BOTH alternatives fail one half of it:
                 *
                 *   `Status === 'Confirmed'` passes half A and FAILS half B only by luck; it also
                 *   under-blocks `Posted`/`Fulfilled`, which this check's half A would still catch if
                 *   the fixture advanced further. It is a vocabulary string-compare besides.
                 *
                 *   `ConfirmedAt IS NOT NULL` passes half A and FAILS HALF B OUTRIGHT. That is the
                 *   assertion below that earns its keep: the voided order still carries `ConfirmedAt`,
                 *   so a timestamp test refuses a reopen that must be allowed.
                 *
                 * A later "simplification" to either one goes red here rather than in production.
                 */
                const f = await ResolveSalesFixture(ctx);
                const startStage = f.OrderOnlyPolicyStageID;

                /* ── HALF A: booked refuses ──────────────────────────────────────────────────── */
                const bookedDeal = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, startStage, 'CD24 booked order refuses',
                );
                Assert(
                    (await close(ctx, { DealID: bookedDeal, DealStatusTypeID: f.WonStatusID })).Success,
                    'setup: the close must succeed, or there is nothing to reopen',
                );

                const bookedOrder = await TxOne<{ ID: string; OrderNumber: string }>(
                    ctx,
                    `SELECT o.ID, o.OrderNumber FROM ${ORDERS_SCHEMA}.OrderHeader o
                      JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${bookedDeal}'`,
                );
                await TxExec(
                    ctx,
                    `UPDATE ${ORDERS_SCHEMA}.OrderHeader
                        SET Status = 'Confirmed', ConfirmedAt = SYSDATETIMEOFFSET()
                      WHERE ID = '${bookedOrder.ID}'`,
                    'CD24: book the order',
                );

                const refused = await reopen(
                    ctx, { DealID: bookedDeal, Reason: 'CD24: attempting a reopen behind a booked order.' },
                );
                Assert(refused.Success === false, 'a reopen behind a BOOKED order must be refused');
                Assert(refused.Unlocked === false, 'and the deal must stay locked');
                Assert(
                    refused.Issues.some((i) => /booked/i.test(i.Message ?? '')),
                    `the refusal must say the order has booked — got ${JSON.stringify(refused.Issues)}`,
                );
                /**
                 * The order NUMBER, not its id. A rep cannot act on a UUID, and naming the order is the
                 * whole of the handoff this message is allowed to make.
                 */
                Assert(
                    refused.Issues.some((i) => (i.Message ?? '').includes(bookedOrder.OrderNumber)),
                    `the refusal must name the order — got ${JSON.stringify(refused.Issues)}`,
                );
                /**
                 * AND IT MUST NOT PRESCRIBE AN INSTRUMENT. The remedy differs by status and belongs to
                 * orders; sales narrating another app's workflow is worse than an honest handoff.
                 */
                Assert(
                    !refused.Issues.some((i) => /\b(void|reversing|credit note|change order)\b/i.test(i.Message ?? '')),
                    `the refusal must not name an orders instrument — got ${JSON.stringify(refused.Issues)}`,
                );
                const stillClosed = await TxOne<{ n: number }>(
                    ctx,
                    `SELECT COUNT(*) AS n FROM ${SALES_SCHEMA}.Deal d
                       JOIN ${SALES_SCHEMA}.DealStatusType st ON st.ID = d.DealStatusTypeID
                      WHERE d.ID = '${bookedDeal}' AND st.IsOpen = 1`,
                );
                AssertEqual(Number(stillClosed.n), 0, 'and the deal was not reopened behind the refusal');

                /**
                 * ── THE `Posted` STEP THAT USED TO BE HERE IS GONE, AND ITS ABSENCE IS NOW ASSERTED ──
                 *
                 * This used to advance the same order to `Posted` and demand the refusal again, killing the
                 * "just simplify IsBooked to status === 'Confirmed'" shortcut. Orders has since COLLAPSED the
                 * lifecycle: `CK_OrderHeader_Status` permits only Draft | Quoted | Confirmed | Voided,
                 * fulfillment moved to its own `FulfillmentStatus` column, and orders' `IsBooked` on `next` is
                 * now literally `status === 'Confirmed'`. The shortcut became the design. See KI-27.
                 *
                 * Writing 'Posted' here now violates the CHECK constraint outright, which is how this surfaced —
                 * as a bare "Error executing SQL" on a fresh all-`next` install.
                 *
                 * Rather than delete the intent, it is INVERTED: pin the collapse. If orders ever re-expands the
                 * lifecycle this fails and names the assertion to restore — the only way a check removed because
                 * of a design change survives that design change being undone.
                 */
                const statusRule = await TxOne<{ definition: string }>(
                    ctx,
                    `SELECT cc.definition FROM sys.check_constraints cc
                       JOIN sys.tables t  ON t.object_id = cc.parent_object_id
                       JOIN sys.schemas s ON s.schema_id = t.schema_id
                      WHERE s.name = '${ORDERS_SCHEMA}' AND t.name = 'OrderHeader'
                        AND cc.definition LIKE '%[[]Status]%'`,
                );
                Assert(
                    /Confirmed/.test(statusRule?.definition ?? ''),
                    'CD24: could not read the OrderHeader Status rule, so the pin below would pass vacuously — '
                        + `got ${JSON.stringify(statusRule)}`,
                );
                Assert(
                    !/Posted|Fulfilled/.test(statusRule.definition),
                    'orders has RE-EXPANDED OrderHeader.Status past Confirmed '
                        + `(${statusRule.definition}). Restore the "advance past Confirmed" assertion removed `
                        + 'here — with more than one booked status, IsBooked can be narrowed to an equality '
                        + 'test again and nothing else in this check would catch it.',
                );

                /* ── HALF B: confirmed-then-voided does NOT refuse ───────────────────────────── */
                const voidedDeal = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, startStage, 'CD24 voided order allows',
                );
                Assert(
                    (await close(ctx, { DealID: voidedDeal, DealStatusTypeID: f.WonStatusID })).Success,
                    'setup: the second close must succeed too',
                );

                const voidedOrder = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT o.ID FROM ${ORDERS_SCHEMA}.OrderHeader o
                      JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${voidedDeal}'`,
                );
                /**
                 * CONFIRMED FIRST, THEN VOIDED -- and `ConfirmedAt` is left standing, because that is
                 * exactly what a real confirm-then-void leaves behind. It is what makes this half a
                 * test of `IsBooked` rather than of the timestamp.
                 */
                await TxExec(
                    ctx,
                    `UPDATE ${ORDERS_SCHEMA}.OrderHeader
                        SET Status = 'Voided', ConfirmedAt = SYSDATETIMEOFFSET()
                      WHERE ID = '${voidedOrder.ID}'`,
                    'CD24: confirm then void the order',
                );
                const carried = await TxOne<{ ConfirmedAt: string | null; Status: string }>(
                    ctx,
                    `SELECT ConfirmedAt, Status FROM ${ORDERS_SCHEMA}.OrderHeader WHERE ID = '${voidedOrder.ID}'`,
                );
                Assert(
                    !!carried.ConfirmedAt,
                    'setup: the voided order must still carry ConfirmedAt, or half B proves nothing',
                );
                AssertEqual(String(carried.Status), 'Voided', 'setup: and it must be Voided');

                const allowed = await reopen(
                    ctx, { DealID: voidedDeal, Reason: 'CD24: reopening behind a voided order.' },
                );
                Assert(
                    allowed.Success,
                    'a reopen behind a CONFIRMED-THEN-VOIDED order must be ALLOWED — the reversal is its '
                        + `own record, so that ledger is settled. Got ${JSON.stringify(allowed.Issues)}`,
                );
                const reopened = await TxOne<{ n: number }>(
                    ctx,
                    `SELECT COUNT(*) AS n FROM ${SALES_SCHEMA}.Deal d
                       JOIN ${SALES_SCHEMA}.DealStatusType st ON st.ID = d.DealStatusTypeID
                      WHERE d.ID = '${voidedDeal}' AND st.IsOpen = 1`,
                );
                AssertEqual(Number(reopened.n), 1, 'and the deal really is open again');
            }),
    },
    {
        Id: 'close-deal.CD25',
        Name: 'CD25: a PREVIEW does not report a failure for a route nothing has attempted',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── THE FIRST THING A TESTER SAW WAS A FAILURE THAT HAD NOT HAPPENED ──────────
                 *
                 * `execute()` does not run until AFTER the preview returns, so in preview `Executed` is
                 * false on every route BY CONSTRUCTION. The issue builder filtered on
                 * `Planned && !Executed`, so every B2B preview reported
                 * "Contract was planned but not created: no reason given" — a failure message for
                 * something nobody had attempted, on the first click of manual testing.
                 *
                 * The fix is not to go quiet in preview. A preview must still say what it plans, and it
                 * does: `Routing` carries the plan and is asserted here alongside the absence of the
                 * false failure. `Issues` is the channel for what is WRONG, and its severity union is
                 * `'error' | 'warning'` with no informational level, so a plan does not belong in it.
                 *
                 * BOTH HALVES MATTER. Asserting only "no issues" would pass a version that had simply
                 * stopped reporting routes at all, which is the other way to be wrong here.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, f.ContractPolicyStageID, 'CD25 preview no false failure',
                    twoInstalments(),
                );

                const out = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.WonStatusID,
                    PreviewOnly: true,
                });

                Assert(out.Success, `the preview failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.WasPreview, 'and says it was a preview');

                // THE PLAN IS STILL REPORTED  — this is what stops the fix being "suppress everything".
                const contractRoute = out.Routing.find((r) => r.Target === 'Contract');
                Assert(
                    !!contractRoute && contractRoute.Planned === true,
                    `a contract-creating policy must still PLAN a Contract route in preview — ${JSON.stringify(out.Routing)}`,
                );
                Assert(
                    contractRoute!.Executed !== true,
                    'and must not claim it executed, because a preview executes nothing',
                );

                // AND NO FAILURE IS CLAIMED for it.
                const falseFailures = out.Issues.filter(
                    (i) => i.Message.includes('was planned but not created'),
                );
                AssertEqual(
                    falseFailures.length,
                    0,
                    'a preview must not report a route as FAILED when nothing has been attempted yet — '
                        + `saw ${JSON.stringify(falseFailures.map((i) => i.Message))}`,
                );

                // Belt and braces: nothing at all should mention the contract as not created.
                Assert(
                    !out.Issues.some((i) => i.Message.includes('no reason given')),
                    `"no reason given" is the tell of a route reported before it was tried — ${JSON.stringify(out.Issues)}`,
                );
            }),
    },
    {
        Id: 'close-deal.CD26',
        Name: 'CD26: a status write the close CANNOT satisfy is refused, and commits NOTHING',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * golive#205's SAFETY NET, and the half that survives the status field driving the close.
                 *
                 * This check used to assert that a bare status write to Won was REFUSED. #205 asks for
                 * the opposite -- "the deal entity server should run the existing close and reopen flows
                 * when a save moves the status into or out of a locking status" -- and `close-deal.CD27`
                 * now measures exactly that. Keeping both would have been two checks asserting opposite
                 * outcomes for the same action.
                 *
                 * What is left, and what #205's second sentence is actually for: "A bare status write
                 * into a locking status THAT DOES NOT RUN THE CLOSE FLOW must be refused on every path."
                 * A Lost close needs a loss reason. A caller who sets the status without one has asked
                 * for a close that cannot run, and the save must refuse rather than lock the deal with
                 * none of the close having happened -- which is the original defect.
                 *
                 * TWO REFUSALS CAN PRODUCE THIS OUTCOME, AND THE COMPANION EDIT IS WHAT TELLS THEM
                 * APART. `CloseDealOperation` declines for want of a loss reason no matter what, so the
                 * save returns false and the status stays put either way — measured: disabling the
                 * pre-flight guard alone left this check green on every assertion above. But that
                 * refusal arrives AFTER `super.Save()`, with the caller's other fields already on disk.
                 *
                 * So this sets Description alongside the status and requires it NOT to land. That is
                 * the whole of what refusing early buys, it is the only assertion here that can tell
                 * the two paths apart, and `M-CD26` turns on it.
                 *
                 * WHY THIS ONE STILL NEEDS A DATABASE. Every claim above is about what reached the row.
                 * A save that returned false having already written some of it is exactly the defect,
                 * and only the row can say.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD26 unsatisfiable close',
                );

                // Lost, with no loss reason supplied. The close cannot run.
                const md = new Metadata();
                const bare = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await bare.Load(dealID), 'the open deal loads');
                bare.DealStatusTypeID = f.LostStatusID;
                // The companion edit. An ordinary field, set in the same save, the way a form or an
                // importer would send one.
                const COMPANION = 'CD26 companion edit, which must not survive the refusal';
                bare.Description = COMPANION;
                Assert(
                    (await bare.Save()) === false,
                    'a status write asking for a close that cannot run must be refused',
                );

                const row = await TxOne<{
                    DealStatusTypeID: string | null; ClosedAt: Date | null; Description: string | null;
                }>(
                    ctx,
                    `SELECT DealStatusTypeID, ClosedAt, Description FROM ${SALES_SCHEMA}.Deal ` +
                        `WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(row.DealStatusTypeID ?? '').toLowerCase(),
                    String(f.OpenStatusID).toLowerCase(),
                    'the deal must still be open after the refused write',
                );
                Assert(row.ClosedAt === null, 'and nothing may have stamped a close');
                Assert(
                    row.Description !== COMPANION,
                    'the refusal must have come BEFORE the save: a committed companion edit means the ' +
                        'caller got a partial apply out of a save that reported false',
                );
            }),
    },
    {
        Id: 'close-deal.CD28',
        Name: 'CD28: the team roster stays editable on a locked deal, and the owner stamp FOLLOWS it',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * golive#206 item 2, the half of the sentence nothing measured.
                 *
                 * The requirement is two claims joined by an "and": "The server should allow these child
                 * saves on a locked deal, AND the owner stamp should still follow a change to the Owner
                 * role." `CD13` proves the first for PaymentSchedule. Nothing proved it for Team, and
                 * nothing at all proved the second — `SD3` covers the stamp on an OPEN deal, which is a
                 * different question, because on an open deal the lock is not in the way.
                 *
                 * ── WHY THE STAMP IS THE INTERESTING HALF ──────────────────────────────
                 *
                 * `OwnerEmployeeID` is a FROZEN field — it is in the provenance group, and `SD26` proves a
                 * hand-set one is refused. Yet this save must write it, because the roster moved and the
                 * stamp is derived from the roster. Both are true only because of an ORDERING nobody had
                 * pinned: `checkCloseLock` runs first and sees the field clean, and `stampOwnerFromTeam`
                 * makes it dirty afterwards.
                 *
                 * Move the stamp above the lock check and this deal stops being editable by its own
                 * team panel; drop the Team allow-list entry and the same. Neither would fail any other
                 * check, which is exactly why this one exists.
                 *
                 * ── THE ROSTER IS EDITED DIRECTLY, AND NOT VIA `SetOwner()` ─────────────────
                 *
                 * That is the path the form takes — the Internal team panel is a grid over
                 * `DealTeamMember` — and it is what golive#206 item 2 means by "these child saves".
                 *
                 * `SetOwner()` is a DIFFERENT path and it is refused here, measured: it assigns
                 * `this.OwnerEmployeeID` on the client before saving, so `checkCloseLock` sees a dirty
                 * frozen field and returns false. The deal workspace's owner picker called it (the
                 * workspace is deleted, #291), so reassigning an owner there did not work on a closed
                 * deal even though item 2 says it should. Deliberately NOT asserted here: a check
                 * that pinned the refusal would enshrine the defect. Raised separately instead.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD28 owner under lock',
                );

                // A second employee to move the role TO. Read rather than seeded: the stamp following
                // means nothing if it follows to the person it already named.
                const others = await new RunView().RunView<{ ID: string }>(
                    {
                        EntityName: E_EMPLOYEE,
                        ExtraFilter: `Active = 1 AND ID <> '${f.EmployeeID}'`,
                        ResultType: 'simple',
                        Fields: ['ID'],
                    },
                    ctx.User,
                );
                Assert(others.Success, `reading employees failed — ${others.ErrorMessage}`);
                const successorID = (others.Results ?? [])[0]?.ID;
                Assert(
                    !!successorID,
                    'CD28 needs a SECOND active employee to move the owner role to; this host has one. ' +
                        'Re-seed before reading anything into this failure: it is not the lock.',
                );

                // The deal starts owned, then closes. Owning it first is the point -- the check is about
                // REASSIGNMENT after the close, not about acquiring an owner while locked.
                const opening = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await opening.Load(dealID), 'the open deal loads');
                await opening.SetOwner(f.EmployeeID);
                Assert(
                    await opening.Save(),
                    `setup: the owner could not be set — ${opening.LatestResult?.CompleteMessage ?? ''}`,
                );

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.Locked, 'the won status carries LocksDeal, so the close must report Locked');

                // ── THE CLAIM ───────────────────────────────────────────────────────────────────
                const roleRow = await TxOne<{ ID: string }>(
                    ctx, `SELECT TOP 1 ID FROM ${SALES_SCHEMA}.DealRole WHERE IsOwnerRole = 1 AND IsActive = 1`,
                );
                const locked = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await locked.Load(dealID), 'the closed deal loads');
                await locked.Team.Load();
                const holder = locked.Team.Items.find((m) => m.DealRoleID === roleRow.ID);
                Assert(!!holder, 'setup: the deal has an owner-role member to reassign');
                holder!.EmployeeID = successorID;
                Assert(
                    await locked.Save(),
                    'a roster change on a CLOSED deal must be allowed -- reassigning a rep is ' +
                        `record-keeping, not a change to what was agreed: ${locked.LatestResult?.CompleteMessage ?? ''}`,
                );

                const stored = await TxOne<{ OwnerEmployeeID: string | null }>(
                    ctx, `SELECT OwnerEmployeeID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(stored.OwnerEmployeeID ?? '').toLowerCase(),
                    String(successorID).toLowerCase(),
                    'the stamp must have FOLLOWED the roster onto the new owner, on a locked deal',
                );

                const team = await TxOne<{ Holders: number }>(
                    ctx,
                    `SELECT COUNT(*) AS Holders FROM ${SALES_SCHEMA}.DealTeamMember tm ` +
                        `JOIN ${SALES_SCHEMA}.DealRole r ON r.ID = tm.DealRoleID ` +
                        `WHERE tm.DealID = '${dealID}' AND r.IsOwnerRole = 1 ` +
                        `AND tm.EmployeeID = '${successorID}'`,
                );
                AssertEqual(
                    Number(team.Holders), 1,
                    'and the roster itself names the successor once -- the stamp is derived from this row, ' +
                        'so a stamp that agreed with nothing would be the defect SD3 exists to catch',
                );

                // ── THE CONTROL: the lock is genuinely on. ─────────────────────────────────────
                // Without this, every assertion above would also pass on a deal that was never locked.
                const header = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await header.Load(dealID), 'the closed deal loads again');
                header.Name = 'CD28 must not be allowed to rename a closed deal';
                Assert(
                    (await header.Save()) === false,
                    'the deal must still be LOCKED -- if a header edit passes, the roster save above ' +
                        'proved nothing about the lock allowing it',
                );
            }),
    },
    {
        Id: 'close-deal.CD29',
        Name: 'CD29: SetOwner() reassigns the owner on a LOCKED deal, the way the workspace picker does',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * THE PATH `CD28` DELIBERATELY DOES NOT TAKE, and it was broken.
                 *
                 * CD28 edits `DealTeamMember` rows directly, which is what the deal FORM's Internal team
                 * panel does. The deal WORKSPACE has an owner picker, and it calls
                 * `DealEntity.SetOwner()` — which loads the roster and then assigns `OwnerEmployeeID`
                 * itself. That made the field dirty before the save, `checkCloseLock` counted it as an
                 * edit to a frozen field, and the save was refused.
                 *
                 * So golive#206 item 2 — "reassigning a rep after close is record-keeping" — held on one
                 * surface and not the other, and no check could tell, because the only owner-stamp check
                 * that existed (`SD3`) runs on an OPEN deal where the lock is not in the way.
                 *
                 * `SD26` still holds and is the reason this is narrow: a caller who hand-sets
                 * `OwnerEmployeeID` WITHOUT the roster is still refused. The carve-out asks the same
                 * question `ownerStampEditRefusal` asks, and grants nothing — `stampOwnerFromTeam`
                 * re-derives the stamp from the roster afterwards regardless.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD29 SetOwner under lock',
                );

                const others = await new RunView().RunView<{ ID: string }>(
                    {
                        EntityName: E_EMPLOYEE,
                        ExtraFilter: `Active = 1 AND ID <> '${f.EmployeeID}'`,
                        ResultType: 'simple',
                        Fields: ['ID'],
                    },
                    ctx.User,
                );
                Assert(others.Success, `reading employees failed — ${others.ErrorMessage}`);
                const successorID = (others.Results ?? [])[0]?.ID;
                Assert(
                    !!successorID,
                    'CD29 needs a SECOND active employee to move the owner role to. Re-seed before ' +
                        'reading anything into this failure: it is not the lock.',
                );

                const opening = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await opening.Load(dealID), 'the open deal loads');
                await opening.SetOwner(f.EmployeeID);
                Assert(await opening.Save(), 'setup: the first owner was set');

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.Locked, 'the won status carries LocksDeal, so the close must report Locked');

                const locked = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await locked.Load(dealID), 'the closed deal loads');
                await locked.SetOwner(successorID);
                Assert(
                    await locked.Save(),
                    'SetOwner must work on a closed deal -- it is the workspace picker, and item 2 ' +
                        `allows it: ${locked.LatestResult?.Message ?? '(no message)'}`,
                );

                const stored = await TxOne<{ OwnerEmployeeID: string | null }>(
                    ctx, `SELECT OwnerEmployeeID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(stored.OwnerEmployeeID ?? '').toLowerCase(),
                    String(successorID).toLowerCase(),
                    'and the stamp landed on the successor',
                );

                // SD26'S RULE IS NOT WEAKENED. A hand-set stamp with no roster in the save is still
                // refused -- without this, the carve-out above could have been a hole and nothing here
                // would have noticed.
                const handSet = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await handSet.Load(dealID), 'the closed deal loads again');
                handSet.OwnerEmployeeID = f.EmployeeID;
                Assert(
                    (await handSet.Save()) === false,
                    'a hand-set owner with no roster in the save must STILL be refused on a locked deal',
                );
            }),
    },
    {
        Id: 'close-deal.CD30',
        Name: 'CD30: a refused save leaves its reason where the CALLER can read it, not only in the log',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * golive#207 row 18 is explicit about who the message is for: row 17 is what the FORM
                 * shows a person, row 18 is "what the save returns to whoever asked — the form, an
                 * import, an agent or a raw API call".
                 *
                 * It was built, and then `LogError`'d. The caller got a bare `false` and the sentence went
                 * to the server log. The form looked correct only because
                 * `DealFormComponentExtended.Validate()` produces row 17 on its own; an importer got
                 * silence, which is the thing row 18 exists to end.
                 *
                 * A SOURCE-LEVEL TEST COULD NOT HAVE CAUGHT THIS. `deal-lock-server-refusal-copy.test.ts`
                 * proves the sentence is in the file, and it was — every word of it, correct and
                 * unreachable. Only a real save can say whether anybody receives it.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD30 readable refusal',
                );
                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);

                const locked = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await locked.Load(dealID), 'the closed deal loads');
                locked.Name = 'CD30 renames a frozen field';
                Assert((await locked.Save()) === false, 'the save must be refused');

                Assert(
                    locked.LatestResult !== null && locked.LatestResult !== undefined,
                    'a refused save must REGISTER a result -- assigning onto LatestResult is what threw ' +
                        'in orders, because the getter returns null on an empty history while typed non-null',
                );
                Assert(locked.LatestResult?.Success === false, 'and that result must say it failed');

                const message = String(locked.LatestResult?.Message ?? '');
                Assert(
                    message.length > 0,
                    'the refusal must carry a message; a caller that gets `false` and nothing else ' +
                        'cannot tell a frozen field from a database outage',
                );
                Assert(
                    message.includes('This deal is closed.'),
                    `and it must be row 18's sentence, not a generic one: ${message}`,
                );
                Assert(
                    message.includes('Name'),
                    `naming the field that was refused, which is the whole of {fields}: ${message}`,
                );
            }),
    },
    {
        Id: 'close-deal.CD27',
        Name: 'CD27: a status write to Won RUNS the close, and one back to Open runs the reopen',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * golive#205, the half a refusal cannot satisfy: "the deal entity server should run the
                 * existing close and reopen flows when a save moves the status into or out of a locking
                 * status."
                 *
                 * WHY IT NEEDS A DATABASE. The trigger's whole job is to hand off to `Sales.CloseDeal`
                 * and then agree with what that wrote. Every interesting way it can be wrong is a
                 * persistence question -- the stage event, the stamps, the status itself, and whether
                 * the in-memory object still disagrees with the row afterwards.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD27 status drives close',
                );

                // ── THE CLOSE: load, set the status, save. No operation call. ──────────────────
                const md = new Metadata();
                const deal = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await deal.Load(dealID), 'the open deal loads');
                deal.DealStatusTypeID = f.WonStatusID;
                Assert(
                    await deal.Save(),
                    `a status write to a locking status must RUN the close: ${deal.LatestResult?.CompleteMessage ?? ''}`,
                );

                const closed = await TxOne<{ DealStatusTypeID: string | null; ClosedAt: Date | null }>(
                    ctx,
                    `SELECT DealStatusTypeID, ClosedAt FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(closed.DealStatusTypeID ?? '').toLowerCase(),
                    String(f.WonStatusID).toLowerCase(),
                    'the status the caller asked for is what landed',
                );
                Assert(closed.ClosedAt !== null, 'and the close actually stamped, rather than only the status moving');

                // The stage event is the thing a bare write never produced -- it is why #205 was filed.
                const events = await TxOne<{ N: number }>(
                    ctx,
                    `SELECT COUNT(*) AS N FROM ${SALES_SCHEMA}.DealStageEvent WHERE DealID = '${dealID}'`,
                );
                Assert(Number(events.N) > 0, 'the close wrote its stage event');

                /**
                 * THE IN-MEMORY OBJECT MUST AGREE WITH THE ROW. The operation saves its OWN copy, so
                 * without the reload at the end of the trigger the caller is left holding a deal whose
                 * stamps predate the close it just ran -- and the next save off that object would write
                 * them back.
                 */
                Assert(!!deal.ClosedAt, 'the saved object reflects the close, not the state before it');

                // ── THE REOPEN: the same move, the other way. ──────────────────────────────────
                const back = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await back.Load(dealID), 'the closed deal loads');
                back.DealStatusTypeID = f.OpenStatusID;
                Assert(
                    await back.Save(),
                    `a status write out of a locking status must RUN the reopen: ${back.LatestResult?.CompleteMessage ?? ''}`,
                );

                const reopened = await TxOne<{ DealStatusTypeID: string | null; ClosedAt: Date | null }>(
                    ctx,
                    `SELECT DealStatusTypeID, ClosedAt FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(reopened.DealStatusTypeID ?? '').toLowerCase(),
                    String(f.OpenStatusID).toLowerCase(),
                    'the deal is open again',
                );
                Assert(
                    reopened.ClosedAt === null,
                    'and the reopen CLEARED the stamps -- a status change that left them would be the ' +
                        'mirror of the defect #205 reported',
                );

                // No reason was supplied by the caller and none was demanded (#205). One is still
                // recorded, which is what keeps the audit trail honest.
                const reopenEvent = await TxOne<{ Notes: string | null }>(
                    ctx,
                    `SELECT TOP 1 Notes FROM ${SALES_SCHEMA}.DealStageEvent WHERE DealID = '${dealID}' ` +
                        `ORDER BY __mj_CreatedAt DESC`,
                );
                Assert(
                    String(reopenEvent.Notes ?? '').length > 0,
                    'the reopen recorded a reason even though the caller gave none',
                );
            }),
    },
    {
        Id: 'close-deal.CD31',
        Name: 'CD31: reopening a LOST deal into a stage that declares nothing still returns the order',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * golive#205's LAST item: "return the order to Quoted or Draft".
                 *
                 * ── WHY CD18 DOES NOT ALREADY COVER THIS ───────────────────────────────────────────
                 *
                 * CD18 closes WON, so its order is never voided and its reopen has nothing to recover.
                 * The failing shape needs all three of: a LOST close (which voids), a CLOSING stage
                 * that declares the void, and a RESTORED stage that declares nothing -- and it is the
                 * third that makes it silent, because a stage saying nothing asks the order for
                 * nothing. Measured before the fix: DEAL-9002, lost from Qualification, reopened Open
                 * with ORD-000293 still `Voided` and not one Issue raised.
                 *
                 * ── THE STAGES ARE RESOLVED BY DECLARATION, NEVER BY NAME (§3) ─────────────────────
                 *
                 * The start stage is any stage in the pipeline whose `OrderStatusOnEntry` is NULL; the
                 * closing stage is the one the LOST status names. A deployment that renames Discovery,
                 * or seeds a fourth early stage, changes nothing here.
                 */
                const f = await ResolveSalesFixture(ctx);

                const startStage = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT TOP 1 ID FROM ${SALES_SCHEMA}.PipelineStage
                      WHERE PipelineID = '${f.ContractPolicyPipelineID}' AND OrderStatusOnEntry IS NULL
                        AND IsActive = 1 ORDER BY DisplayOrder ASC`,
                );
                Assert(
                    !!startStage?.ID,
                    'setup: this check needs a stage that declares NOTHING about the order — without ' +
                        'one there is no silent case to test and passing here would mean nothing',
                );

                const lostStage = await TxOne<{ ID: string; OrderStatusOnEntry: string | null }>(
                    ctx,
                    `SELECT TOP 1 ID, OrderStatusOnEntry FROM ${SALES_SCHEMA}.PipelineStage
                      WHERE PipelineID = '${f.ContractPolicyPipelineID}'
                        AND DealStatusTypeID = '${f.LostStatusID}' AND IsActive = 1`,
                );
                Assert(
                    !!lostStage?.OrderStatusOnEntry && !IsEditable(String(lostStage.OrderStatusOnEntry)),
                    'setup: the losing stage must declare a NON-editable order status, or the close ' +
                        'never puts the order anywhere the reopen has to bring it back from',
                );

                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, startStage.ID, 'CD31 lost from an early stage',
                );

                const closed = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.LostStatusID,
                    ClosingStageID: lostStage.ID,
                    LossReasonID: f.LossReasonPlainID,
                });
                Assert(closed.Success, `setup: the lost close failed — ${JSON.stringify(closed.Issues)}`);

                const afterClose = await TxOne<{ Status: string }>(
                    ctx,
                    `SELECT o.Status FROM ${ORDERS_SCHEMA}.OrderHeader o
                      JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${dealID}'`,
                );
                Assert(
                    !IsEditable(String(afterClose.Status)),
                    'setup: the LOST close must have put the order into a non-editable state, or this ' +
                        'check would pass without the recovery it exists to prove',
                );

                // No StageID: the operation derives the prior stage, which declares nothing.
                const out = await reopen(ctx, { DealID: dealID, Reason: 'CD31: reopening a lost deal.' });
                Assert(out.Success, `the reopen failed — ${JSON.stringify(out.Issues)}`);

                const after = await TxOne<{ PipelineStageID: string }>(
                    ctx, `SELECT PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(after.PipelineStageID).toLowerCase(),
                    startStage.ID.toLowerCase(),
                    'the reopen restored the early stage — the one that declares nothing',
                );

                const order = await TxOne<{ Status: string }>(
                    ctx,
                    `SELECT o.Status FROM ${ORDERS_SCHEMA}.OrderHeader o
                      JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${dealID}'`,
                );
                Assert(
                    IsEditable(String(order.Status)),
                    `the deal reopened but its order is still '${order.Status}'. golive#205 asks for it ` +
                        `to come back to Quoted or Draft, and the restored stage declares nothing, so ` +
                        `only the reopen itself can do it`,
                );
            }),
    },
    {
        Id: 'close-deal.CD32',
        Name: 'CD32: a reopen clears the loss reason, into the event — so the NEXT close must ask again',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * golive#205: reopening "clears the close stamps", and "Lost should require a loss
                 * reason". Those two met in a hole.
                 *
                 * `LossReasonID` was not cleared, so a reopened deal still displayed a loss reason
                 * while Open -- and `validateClose` reads `input.LossReasonID ?? deal.LossReasonID`,
                 * so the stale value SATISFIED the next close. Measured before the fix: closed Lost
                 * with a reason, reopened, closed Lost again supplying NO reason -> Success, zero
                 * Issues, reason silently re-used. CD8's refusal was bypassed for the rest of the
                 * deal's life, which is why CD8 alone never caught it: it opens a fresh deal that has
                 * never been lost.
                 *
                 * THE TRAIL IS ASSERTED TOO. `DealStageEvent` has no loss columns and record-change
                 * tracking captured nothing for these fields, so a fix that only cleared them would
                 * destroy the reason rather than move it. Clearing is only correct if the reopen event
                 * carries it out first, and a check that did not say so would pass over the data loss.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD32 loss reason is a stamp',
                );

                const LOSS_NOTES = 'CD32: the correction channel, which must outlive the reopen.';
                const reason = await TxOne<{ ID: string; Name: string }>(
                    ctx,
                    `SELECT ID, Name FROM ${SALES_SCHEMA}.LossReason WHERE ID = '${f.LossReasonPlainID}'`,
                );

                Assert(
                    (await close(ctx, {
                        DealID: dealID,
                        DealStatusTypeID: f.LostStatusID,
                        LossReasonID: reason.ID,
                        LossNotes: LOSS_NOTES,
                    })).Success,
                    'setup: the first lost close must succeed',
                );

                const out = await reopen(ctx, { DealID: dealID, Reason: 'CD32: reopening.' });
                Assert(out.Success, `the reopen failed — ${JSON.stringify(out.Issues)}`);

                const after = await TxOne<{ LossReasonID: string | null; LossNotes: string | null }>(
                    ctx,
                    `SELECT LossReasonID, LossNotes FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(
                    after.LossReasonID === null,
                    'a reopened deal is OPEN and must not still carry the reason it was lost for — ' +
                        `it is still '${after.LossReasonID}'`,
                );

                /**
                 * AND `LossNotes` SURVIVES, which is the half that looks like an oversight and is not.
                 *
                 * `close-lock.ts` keeps `LossNotes` — and only `LossNotes` — editable on a locked lost
                 * deal, because *"notes are the channel for corrections"*. Clearing it would destroy
                 * the one thing a rep is invited to write after a close, and with golive#224 merged the
                 * workspace reopen SAVES an in-progress note first: the two together would save the
                 * text and then immediately null it.
                 *
                 * Asserted rather than left implicit, because "clear the loss fields" reads as the
                 * tidier rule and a later change would make it without knowing what it costs.
                 */
                Assert(
                    (after.LossNotes ?? '') === LOSS_NOTES,
                    'the loss NOTES must survive the reopen — they are the correction channel ' +
                        `close-lock deliberately keeps open, and they now read '${after.LossNotes}'`,
                );

                // ...but the reason must not have been destroyed on the way out.
                const event = await TxOne<{ Notes: string | null }>(
                    ctx,
                    `SELECT TOP 1 Notes FROM ${SALES_SCHEMA}.DealStageEvent WHERE DealID = '${dealID}' ` +
                        `ORDER BY ChangedAt DESC`,
                );
                Assert(
                    String(event.Notes ?? '').includes(reason.Name),
                    `the reopen cleared the loss reason without recording it. The event note reads ` +
                        `'${event.Notes}' and nothing else on this host stores it, so clearing alone ` +
                        `loses it outright`,
                );

                /**
                 * AND THE POINT OF ALL OF IT: the next close has to ask again. Supplying no reason
                 * must now be refused, exactly as CD8 requires of a deal that was never lost.
                 */
                const second = await close(ctx, { DealID: dealID, DealStatusTypeID: f.LostStatusID });
                Assert(
                    !second.Success,
                    'closing Lost a SECOND time with no loss reason must be refused — a stale reason ' +
                        'from a previous close is not an answer for this one',
                );
                Assert(
                    second.Issues.some((i) => String(i.Field) === 'LossReasonID'),
                    `the refusal must name the field — got ${JSON.stringify(second.Issues)}`,
                );
            }),
    },
    {
        Id: 'close-deal.CD33',
        Name: 'CD33: a deal ALREADY parked in the losing stage still gets its order back on reopen',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * THE SHAPE CD19 NAMES AND DOES NOT COVER, and the one the first version of this
                 * branch's recovery could not reach.
                 *
                 * CD19 asserts that a status-only close restores nothing and fires nothing. True, and
                 * benign in ITS setup, because that deal parks in a winning stage whose order is left
                 * at `Quoted` — editable, workable, nothing owed. Park the same shape in the LOSING
                 * stage and the identical "nothing fires" becomes the D-OS1 violation:
                 *
                 *   1. `save-deal.SD35`: moving into a stage whose status locks does NOT close the
                 *      deal, so it sits OPEN in the losing stage. `applyStageOrderStatus` used to void
                 *      the order on entry; it no longer does, but deals parked that way remain, so the
                 *      setup forces the voided order.
                 *   2. Closing Lost derives that same stage, so nothing moves and the close event
                 *      records `FromStageID === ToStageID`.
                 *   3. The reopen restores the stage the deal is already in.
                 *
                 * Measured before the fix: the deal came back OPEN, `Issues` empty, order still
                 * `Voided`. Two mechanisms swallowed it — `planStageOrderStatus` returns at its
                 * stage-did-not-move gate, and even past that the restored stage IS the losing stage,
                 * so the plan's target equals the order's status and the writer no-ops without a
                 * warning. That is why the recovery runs AFTER the plan rather than inside it.
                 */
                const f = await ResolveSalesFixture(ctx);

                const losing = await TxOne<{ ID: string; OrderStatusOnEntry: string | null }>(
                    ctx,
                    `SELECT TOP 1 ID, OrderStatusOnEntry FROM ${SALES_SCHEMA}.PipelineStage
                      WHERE PipelineID = '${f.ContractPolicyPipelineID}'
                        AND DealStatusTypeID = '${f.LostStatusID}' AND IsActive = 1`,
                );
                Assert(
                    !!losing?.OrderStatusOnEntry && !IsEditable(String(losing.OrderStatusOnEntry)),
                    'setup: the losing stage must declare a NON-editable order status, or parking in it ' +
                        'leaves nothing for the reopen to recover',
                );

                // Parked in the losing stage from birth. SD35 is what makes this an OPEN deal.
                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, losing.ID, 'CD33 parked in the losing stage',
                );
                /**
                 * A plain move no longer applies a closing stage's order status (SD35), so the voided
                 * order a parked deal used to get is forced here. Deals parked before that rule still
                 * carry one, and they are what the recovery is for.
                 */
                await TxExec(
                    ctx,
                    `UPDATE o SET o.Status = '${losing.OrderStatusOnEntry}'
                       FROM ${ORDERS_SCHEMA}.OrderHeader o
                       JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID
                      WHERE d.ID = '${dealID}'`,
                    'CD33: give the parked deal the order status its losing stage names',
                );

                const parked = await TxOne<{ IsOpen: boolean; Status: string }>(
                    ctx,
                    `SELECT t.IsOpen, o.Status
                       FROM ${SALES_SCHEMA}.Deal d
                       JOIN ${SALES_SCHEMA}.DealStatusType t ON t.ID = d.DealStatusTypeID
                       JOIN ${ORDERS_SCHEMA}.OrderHeader o ON o.ID = d.OrderID
                      WHERE d.ID = '${dealID}'`,
                );
                Assert(
                    parked.IsOpen === true,
                    'setup: SD35 says a locking STAGE must not close the deal — if this fails, the ' +
                        'premise of this check is gone and SD35 is the thing to look at',
                );
                Assert(
                    !IsEditable(String(parked.Status)),
                    `setup: the parked deal's order must be non-editable — it is '${parked.Status}'`,
                );

                // No ClosingStageID: the close derives the stage the deal is already in, so nothing moves.
                const closed = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.LostStatusID,
                    LossReasonID: f.LossReasonPlainID,
                });
                Assert(closed.Success, `setup: the lost close failed — ${JSON.stringify(closed.Issues)}`);

                const out = await reopen(ctx, { DealID: dealID, Reason: 'CD33: reopening a parked loss.' });
                Assert(out.Success, `the reopen failed — ${JSON.stringify(out.Issues)}`);

                const after = await TxOne<{ Status: string }>(
                    ctx,
                    `SELECT o.Status FROM ${ORDERS_SCHEMA}.OrderHeader o
                       JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${dealID}'`,
                );
                Assert(
                    IsEditable(String(after.Status)),
                    `the deal reopened with its order still '${after.Status}'. Nothing MOVED here — the ` +
                        `close and the reopen both landed on the stage the deal was already in — so only ` +
                        `a check that runs after the stage plan can put the order back`,
                );
            }),
    },
    {
        Id: 'close-deal.CD34',
        Name: 'CD34: a stage that ASKED and was refused keeps its answer — the recovery stands down',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * THE OTHER HALF OF CD31, and the one that makes the recovery honest rather than eager.
                 *
                 * CD31 covers "nobody asked": a restored stage declaring nothing, so the order sat
                 * voided in silence. This covers "somebody asked and orders said no", which needs the
                 * OPPOSITE handling — and the two are indistinguishable if you look only at the order's
                 * status, which is what the first version of the recovery did.
                 *
                 * With a stage declaring `Confirmed`, `CanTransition('Voided', 'Confirmed')` refuses,
                 * `applyStageOrderStatus` warns "its order stayed Voided", and the recovery then moved
                 * it to `Draft` anyway. The order ended `Draft` while the reopen's own Issues said it
                 * stayed `Voided` — two outputs contradicting each other, and a deliberate stage
                 * declaration silently replaced.
                 *
                 * `Confirmed` is legal under `CK_PipelineStage_OrderStatusOnEntry` and unused only
                 * because DN-10 is open, so this sets it for the life of this check's transaction
                 * rather than waiting for the seed to grow one.
                 */
                const f = await ResolveSalesFixture(ctx);
                const startStage = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT TOP 1 ID FROM ${SALES_SCHEMA}.PipelineStage
                      WHERE PipelineID = '${f.ContractPolicyPipelineID}' AND OrderStatusOnEntry IS NULL
                        AND IsActive = 1 ORDER BY DisplayOrder ASC`,
                );
                Assert(!!startStage?.ID, 'setup: a stage that declares nothing is needed to start from');

                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, startStage.ID, 'CD34 refused stage declaration',
                );

                const lostStage = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT TOP 1 ID FROM ${SALES_SCHEMA}.PipelineStage
                      WHERE PipelineID = '${f.ContractPolicyPipelineID}'
                        AND DealStatusTypeID = '${f.LostStatusID}' AND IsActive = 1`,
                );
                Assert(
                    (await close(ctx, {
                        DealID: dealID,
                        DealStatusTypeID: f.LostStatusID,
                        ClosingStageID: lostStage.ID,
                        LossReasonID: f.LossReasonPlainID,
                    })).Success,
                    'setup: the lost close must succeed',
                );

                const voided = await TxOne<{ Status: string }>(
                    ctx,
                    `SELECT o.Status FROM ${ORDERS_SCHEMA}.OrderHeader o
                       JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${dealID}'`,
                );
                Assert(
                    !IsEditable(String(voided.Status)),
                    `setup: the close must have voided the order — it is '${voided.Status}'`,
                );

                /**
                 * Now make the stage the reopen will restore ask for something orders refuses FROM
                 * `Voided`. Asserted rather than assumed: if orders ever permits this move the check
                 * would be testing nothing, and should fail loudly rather than pass empty.
                 */
                Assert(
                    !CanTransition(String(voided.Status), 'Confirmed').Allowed,
                    'setup: orders must REFUSE this move, or there is no refusal for the recovery to ' +
                        'defer to and this check proves nothing',
                );
                await TxExec(
                    ctx,
                    `UPDATE ${SALES_SCHEMA}.PipelineStage SET OrderStatusOnEntry = 'Confirmed'
                      WHERE ID = '${startStage.ID}'`,
                    'declare Confirmed on the stage the reopen will restore',
                );

                const out = await reopen(ctx, { DealID: dealID, Reason: 'CD34: reopening into a refusal.' });
                Assert(out.Success, `the reopen must still succeed — ${JSON.stringify(out.Issues)}`);

                const after = await TxOne<{ Status: string }>(
                    ctx,
                    `SELECT o.Status FROM ${ORDERS_SCHEMA}.OrderHeader o
                       JOIN ${SALES_SCHEMA}.Deal d ON d.OrderID = o.ID WHERE d.ID = '${dealID}'`,
                );
                AssertEqual(
                    String(after.Status).toLowerCase(),
                    String(voided.Status).toLowerCase(),
                    'the order must keep the status the refusal left it in — substituting Draft here ' +
                        'would discard that declaration AND contradict the warning beside it',
                );
                Assert(
                    out.Issues.length > 0,
                    'and the refusal must be REPORTED — a stage that asked and was refused with nothing ' +
                        'on screen is the silence D-OS1 forbids, arrived at the other way',
                );
            }),
    },
    {
        Id: 'close-deal.CD35',
        Name: 'CD35: the CLOSE event names the reason, and names the one actually closed with',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * `close-lock.ts` freezes `LossReasonID` on every deal because *"the close event records
                 * which reason was chosen, and rewriting it would make that event dishonest"*. That was
                 * the rationale for a rule that ships; the close event recorded no such thing.
                 * `routingNote()` wrote the caller's note and the routing outcomes, so the only copy of
                 * the reason was the deal header -- one mutable field, frozen on the strength of a
                 * record that did not exist.
                 *
                 * CD32 covers the REOPEN event, and it is the easier half: that deal is being changed,
                 * so somebody is looking. The deal this check is for is the one that stays LOST and is
                 * never reopened -- it has no reopen event, so before this fix nothing anywhere recorded
                 * what it was lost for at the moment it was lost.
                 *
                 * ── AND IT MUST BE THE REASON THIS CLOSE USED ──────────────────────────────────────
                 *
                 * `validateClose` closes with the CALLER's reason (#400), so the id being closed with
                 * is not always the id on the header -- and `LossReasonID` is an ordinary
                 * editable field on an OPEN deal, so the two genuinely diverge in the product. A note
                 * built from the denormalized `deal.LossReason` would name the reason the deal happened
                 * to be carrying, which is the wrong one, and would be wrong in the direction nobody
                 * checks: confidently, in a row that cannot be corrected.
                 *
                 * So this sets a DIFFERENT reason on the header first and asserts the other name is
                 * absent as well as the right one present. Asserting only presence would pass on a note
                 * that named both.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD35 the close event names it',
                );

                const closedWith = await TxOne<{ ID: string; Name: string }>(
                    ctx,
                    `SELECT ID, Name FROM ${SALES_SCHEMA}.LossReason WHERE ID = '${f.LossReasonPlainID}'`,
                );
                const onHeader = await TxOne<{ ID: string; Name: string }>(
                    ctx,
                    `SELECT ID, Name FROM ${SALES_SCHEMA}.LossReason WHERE ID = '${f.LossReasonNeedsNotesID}'`,
                );
                Assert(
                    closedWith.Name !== onHeader.Name,
                    'setup: the two fixture reasons must have DIFFERENT names or this check cannot tell ' +
                        'them apart and would pass vacuously',
                );

                // A reason on the header of an OPEN deal -- settable, exactly as the close panel allows.
                await TxExec(
                    ctx,
                    `UPDATE ${SALES_SCHEMA}.Deal SET LossReasonID = '${onHeader.ID}' WHERE ID = '${dealID}'`,
                    'CD35: put a DIFFERENT reason on the header of the still-open deal',
                );

                Assert(
                    (await close(ctx, {
                        DealID: dealID,
                        DealStatusTypeID: f.LostStatusID,
                        LossReasonID: closedWith.ID,
                    })).Success,
                    'setup: the lost close must succeed',
                );

                /**
                 * Keyed on the status the event LANDED ON, not on `TOP 1 ... ORDER BY ChangedAt DESC`.
                 * Opening the deal writes an event of its own and both can share a timestamp, so an
                 * ordering-based pick is a coin toss that usually lands right.
                 */
                const event = await TxOne<{ Notes: string | null }>(
                    ctx,
                    `SELECT Notes FROM ${SALES_SCHEMA}.DealStageEvent
                      WHERE DealID = '${dealID}' AND ToDealStatusTypeID = '${f.LostStatusID}'`,
                );
                Assert(
                    String(event.Notes ?? '').includes(closedWith.Name),
                    `the CLOSE event must name the reason the deal was lost for. It reads ` +
                        `'${event.Notes}', and on a deal that is never reopened the header is then the ` +
                        `only copy -- which is what close-lock.ts freezes it on the strength of`,
                );
                Assert(
                    !String(event.Notes ?? '').includes(onHeader.Name),
                    `the event names '${onHeader.Name}', which is what the header happened to carry, ` +
                        `not the reason this close supplied. A note built from the denormalized ` +
                        `LossReason field fails exactly here`,
                );

                // And the deal really did stay lost -- no reopen ran, so no second event carried it.
                const still = await TxOne<{ N: number }>(
                    ctx,
                    `SELECT COUNT(*) AS N FROM ${SALES_SCHEMA}.Deal d
                       JOIN ${SALES_SCHEMA}.DealStatusType t ON t.ID = d.DealStatusTypeID
                      WHERE d.ID = '${dealID}' AND t.IsLost = 1`,
                );
                AssertEqual(Number(still.N), 1, 'setup: the deal must still be lost when this is asserted');
            }),
    },
    {
        Id: 'close-deal.CD36',
        Name: 'CD36: a WON close writes the winning stage\'s probability and forecast category, and the event keeps the old one',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * ── bc-aidp-next-golive#345 ──────────────────────────────────────────────────────────
                 *
                 * A close declares its transition, which switches the stage defaults off, and nothing
                 * else wrote the probability: a won deal kept the 42 it had while open. The expected
                 * figures are read from the stage the outcome names rather than hardcoded, so this holds
                 * on a pipeline whose winning stage carries 95.
                 */
                const f = await ResolveSalesFixture(ctx);
                const winning = await stageDeclaring(ctx, f.OrderOnlyPolicyPipelineID, 'IsWon = 1');
                Assert(!!winning, 'the pipeline needs a stage declaring a WON status');
                const expected = await TxOne<{ Probability: number | null; ForecastCategoryTypeID: string | null }>(
                    ctx,
                    `SELECT Probability, ForecastCategoryTypeID FROM ${SALES_SCHEMA}.PipelineStage
                      WHERE ID = '${winning!.ID}'`,
                );
                const PRE_CLOSE = 42;
                Assert(
                    Number(expected.Probability ?? 100) !== PRE_CLOSE,
                    `setup: the winning stage's probability must differ from ${PRE_CLOSE}, or nothing is proven`,
                );

                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD36 won probability',
                );
                const priced = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await priced.Load(dealID), 'the open deal loads');
                priced.Probability = PRE_CLOSE;
                Assert(await priced.Save(), `an open deal accepts a probability — ${priced.LatestResult?.CompleteMessage ?? ''}`);
                const before = await TxOne<{ ForecastCategoryTypeID: string | null }>(
                    ctx, `SELECT ForecastCategoryTypeID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );

                const out = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(out.Success, `the close failed: ${JSON.stringify(out.Issues)}`);

                const row = await TxOne<{ Probability: number | null; ForecastCategoryTypeID: string | null }>(
                    ctx, `SELECT Probability, ForecastCategoryTypeID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    Number(row.Probability),
                    Number(expected.Probability ?? 100),
                    'the won deal carries the winning stage\'s probability (100 by flag if the stage has none)',
                );
                if (expected.ForecastCategoryTypeID) {
                    AssertEqual(
                        String(row.ForecastCategoryTypeID).toLowerCase(),
                        String(expected.ForecastCategoryTypeID).toLowerCase(),
                        'and the winning stage\'s forecast category',
                    );
                    Assert(
                        String(before.ForecastCategoryTypeID ?? '').toLowerCase() !==
                            String(expected.ForecastCategoryTypeID).toLowerCase(),
                        'setup: the open deal must not already carry the closing category, or nothing is proven',
                    );
                }

                const ev = await TxOne<{ ProbabilityAtTransition: number | null }>(
                    ctx,
                    `SELECT ProbabilityAtTransition FROM ${SALES_SCHEMA}.DealStageEvent
                      WHERE DealID = '${dealID}' AND ToDealStatusTypeID = '${f.WonStatusID}'`,
                );
                AssertEqual(
                    Number(ev.ProbabilityAtTransition),
                    PRE_CLOSE,
                    'the close event still stamps the probability the deal carried BEFORE the close',
                );
            }),
    },
    {
        Id: 'close-deal.CD37',
        Name: 'CD37: a LOST close on a pipeline with no losing stage still lands at 0, stays put, and WARNS',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * The pipeline's losing stages are switched off inside this check's transaction, which
                 * is the shape a pipeline missing its stage has. Before bc-aidp-next-golive#345 this
                 * close succeeded silently with the deal still in an open stage at its open probability.
                 */
                const f = await ResolveSalesFixture(ctx);
                await TxExec(
                    ctx,
                    `UPDATE s SET s.IsActive = 0
                       FROM ${SALES_SCHEMA}.PipelineStage s
                       JOIN ${SALES_SCHEMA}.DealStatusType t ON t.ID = s.DealStatusTypeID
                      WHERE s.PipelineID = '${f.OrderOnlyPolicyPipelineID}' AND t.IsLost = 1`,
                    'CD37: retire the losing stages inside the rolled-back transaction',
                );
                // `stageDeclaring` reads through `TxOne`, which throws on no rows, so the absence is
                // counted here instead.
                const remaining = await TxAll<{ ID: string }>(
                    ctx,
                    `SELECT s.ID FROM ${SALES_SCHEMA}.PipelineStage s
                       JOIN ${SALES_SCHEMA}.DealStatusType t ON t.ID = s.DealStatusTypeID
                      WHERE s.PipelineID = '${f.OrderOnlyPolicyPipelineID}' AND s.IsActive = 1 AND t.IsLost = 1`,
                );
                AssertEqual(remaining.length, 0, 'setup: the pipeline must have no active losing stage');

                const start = f.OrderOnlyPolicyStageID;
                const dealID = await openDeal(ctx, f, f.OrderOnlyPolicyPipelineID, start, 'CD37 no losing stage');
                const priced = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await priced.Load(dealID), 'the open deal loads');
                priced.Probability = 35;
                Assert(await priced.Save(), `an open deal accepts a probability — ${priced.LatestResult?.CompleteMessage ?? ''}`);

                const out = await close(ctx, {
                    DealID: dealID,
                    DealStatusTypeID: f.LostStatusID,
                    LossReasonID: f.LossReasonPlainID,
                });
                Assert(out.Success, `the close must still succeed: ${JSON.stringify(out.Issues)}`);
                const warning = out.Issues.find(
                    (i) => i.Severity === 'warning' && i.Field === 'PipelineStageID' && i.Message.includes('no active lost stage'),
                );
                Assert(!!warning, `the close must say the pipeline has no losing stage; Issues: ${JSON.stringify(out.Issues)}`);

                const row = await TxOne<{ Probability: number | null; PipelineStageID: string }>(
                    ctx, `SELECT Probability, PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(String(row.PipelineStageID).toLowerCase(), start.toLowerCase(), 'the deal stayed where it was');
                AssertEqual(Number(row.Probability), 0, 'and a lost deal is at 0 from the status flag');
            }),
    },
    {
        Id: 'close-deal.CD38',
        Name: 'CD38: a reopen puts back the probability and forecast category the close overwrote',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * The close now writes 100 and the closing category, and the reopen's declared transition
                 * keeps the stage defaults off, so without the restore a reopened deal sat at 100 in the
                 * CLOSED category. The probability comes back from the close event's stamp; the category
                 * from the stage the deal returns to.
                 */
                const f = await ResolveSalesFixture(ctx);
                const start = f.OrderOnlyPolicyStageID;
                const startStage = await TxOne<{ ForecastCategoryTypeID: string | null }>(
                    ctx, `SELECT ForecastCategoryTypeID FROM ${SALES_SCHEMA}.PipelineStage WHERE ID = '${start}'`,
                );
                const dealID = await openDeal(ctx, f, f.OrderOnlyPolicyPipelineID, start, 'CD38 reopen restores');
                const HAND_SET = 37;
                const priced = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
                Assert(await priced.Load(dealID), 'the open deal loads');
                priced.Probability = HAND_SET;
                Assert(await priced.Save(), `an open deal accepts a probability — ${priced.LatestResult?.CompleteMessage ?? ''}`);

                Assert((await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID })).Success, 'closed');
                const closed = await TxOne<{ Probability: number | null }>(
                    ctx, `SELECT Probability FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(
                    Number(closed.Probability) !== HAND_SET,
                    'setup: the close must have changed the probability, or the restore proves nothing',
                );

                const out = await reopen(ctx, { DealID: dealID, Reason: 'Customer withdrew the signature.' });
                Assert(out.Success, `the reopen failed: ${JSON.stringify(out.Issues)}`);

                const row = await TxOne<{ Probability: number | null; ForecastCategoryTypeID: string | null; PipelineStageID: string }>(
                    ctx,
                    `SELECT Probability, ForecastCategoryTypeID, PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(String(row.PipelineStageID).toLowerCase(), start.toLowerCase(), 'the deal is back in its stage');
                AssertEqual(Number(row.Probability), HAND_SET, 'and back at the probability it had before the close');
                AssertEqual(
                    String(row.ForecastCategoryTypeID ?? '').toLowerCase(),
                    String(startStage.ForecastCategoryTypeID ?? '').toLowerCase(),
                    'and in the forecast category of the stage it returned to',
                );
            }),
    },
    {
        Id: 'close-deal.CD39',
        Name: 'CD39: a pipeline cannot lose its last active won stage through a stage save; a second one lets it',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * bc-aidp-next-golive#345. CD37 shows what a close does on a pipeline with no losing
                 * stage: it stays put and warns. This is the other half: a stage edit cannot put a
                 * pipeline into that state. Through the entity, so the server-side refusal is what is
                 * tested, not a form.
                 */
                const f = await ResolveSalesFixture(ctx);
                const winning = await stageDeclaring(ctx, f.OrderOnlyPolicyPipelineID, 'IsWon = 1');
                Assert(!!winning, 'the pipeline needs a stage declaring a WON status');
                const others = await TxOne<{ N: number }>(
                    ctx,
                    `SELECT COUNT(*) AS N FROM ${SALES_SCHEMA}.PipelineStage s
                       JOIN ${SALES_SCHEMA}.DealStatusType t ON t.ID = s.DealStatusTypeID
                      WHERE s.PipelineID = '${f.OrderOnlyPolicyPipelineID}' AND s.IsActive = 1 AND t.IsWon = 1
                        AND s.ID <> '${winning!.ID}'`,
                );
                AssertEqual(Number(others.N), 0, 'setup: the won stage must be the pipeline\'s only one');

                const stage = await ProviderOf(ctx).GetEntityObject<mjBizAppsSalesPipelineStageEntity>(
                    'MJ_BizApps_Sales: Pipeline Stages', ctx.User,
                );
                Assert(await stage.Load(winning!.ID), 'the won stage loads');
                stage.IsActive = false;
                Assert(!(await stage.Save()), 'deactivating the only won stage must be refused');
                Assert(
                    (stage.LatestResult?.Message ?? '').includes('no active won stage'),
                    `the refusal says why; it reads '${stage.LatestResult?.Message}'`,
                );

                // A second won stage on the same pipeline makes the first one free to go.
                const spare = await ProviderOf(ctx).GetEntityObject<mjBizAppsSalesPipelineStageEntity>(
                    'MJ_BizApps_Sales: Pipeline Stages', ctx.User,
                );
                spare.NewRecord();
                spare.PipelineID = f.OrderOnlyPolicyPipelineID;
                spare.Name = 'CD39 second won stage';
                spare.Code = 'CD39WON';
                spare.DisplayOrder = 999;
                spare.Probability = 100;
                spare.DealStatusTypeID = f.WonStatusID;
                spare.IsActive = true;
                Assert(await spare.Save(), `the second won stage saves — ${spare.LatestResult?.CompleteMessage ?? ''}`);

                const again = await ProviderOf(ctx).GetEntityObject<mjBizAppsSalesPipelineStageEntity>(
                    'MJ_BizApps_Sales: Pipeline Stages', ctx.User,
                );
                Assert(await again.Load(winning!.ID), 'the won stage loads again');
                again.IsActive = false;
                Assert(
                    await again.Save(),
                    `with another won stage active, deactivating this one is allowed — ${again.LatestResult?.CompleteMessage ?? ''}`,
                );
            }),
    },
    {
        Id: 'close-deal.CD40',
        Name: 'CD40: a closed deal\'s order lines refuse an edit and a delete, in Sales\' words',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * #328, and the half CD13 leaves open. The deal lock refuses a HEADER edit (CD5), but the
                 * order's lines are what the contract and the order were derived from, and Orders saves
                 * them without asking Sales. `DealLockOrderLineVeto` is Sales' answer to Orders' seam;
                 * this proves the answer reaches a real line save and a real delete, through
                 * `OrderLineEntityServer`, with nothing mocked.
                 *
                 * THE MESSAGE IS ASSERTED, NOT ONLY THE REFUSAL. Orders has refusals of its own, and a
                 * line on a confirmed order could be refused for an Orders reason with the veto never
                 * consulted. Sales' sentence in the result is what shows the veto answered.
                 *
                 * ORDER LINES ONLY. The order header is not frozen by the deal lock, by decision, so
                 * nothing here asserts on a header edit.
                 */
                Assert(
                    !!HostOrderLineEditVeto(),
                    'setup: no order-line veto is registered in this process, so Orders refuses nothing on a ' +
                        'closed deal. LoadBizAppsSalesServer() registers it; the harness must call it first.',
                );
                const f = await ResolveSalesFixture(ctx);
                const seeded = await SeedDealOnPipeline(ctx, f, {
                    PipelineID: f.OrderOnlyPolicyPipelineID,
                    StageID: f.OrderOnlyPolicyStageID,
                    CompanyID: f.OrderOnlyPolicyCompanyID,
                    LineCount: 1,
                });

                // Stamp a pre-close ServicePeriodEnd so the post-close edit changes an already-set date
                // rather than filling a blank (which Orders golive#322 exempts before confirm).
                const preLineRow = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT TOP 1 ID FROM ${ORDERS_SCHEMA}.OrderLine WHERE OrderHeaderID = '${seeded.OrderID}'`,
                );
                const preLine = await ProviderOf(ctx).GetEntityObject<mjBizAppsOrdersOrderLineEntity>(
                    E_ORDER_LINE, ctx.User,
                );
                Assert(await preLine.Load(String(preLineRow.ID)), 'setup: the open deal\'s order line loads');
                preLine.ServicePeriodEnd = LOCKED_LINE_END;
                Assert(await preLine.Save(), `setup: the open deal's order line saves — ${preLine.LatestResult?.CompleteMessage ?? ''}`);

                const out = await close(ctx, { DealID: seeded.DealID, DealStatusTypeID: seeded.WonStatusID });
                Assert(out.Success, `the won close failed: ${JSON.stringify(out.Issues)}`);
                Assert(out.Locked, 'the won status carries LocksDeal, so the close must report Locked');

                const lineRow = await TxOne<{ ID: string; ServicePeriodEnd: Date | string | null }>(
                    ctx,
                    `SELECT TOP 1 ID, ServicePeriodEnd FROM ${ORDERS_SCHEMA}.OrderLine
                      WHERE OrderHeaderID = '${seeded.OrderID}'`,
                );
                const lineID = String(lineRow.ID);
                const endBefore = lineRow.ServicePeriodEnd ? new Date(lineRow.ServicePeriodEnd).toISOString() : null;

                // ── AN EDIT: the line's ServicePeriodEnd, through the line's own save ──────────────
                const line = await ProviderOf(ctx).GetEntityObject<mjBizAppsOrdersOrderLineEntity>(
                    E_ORDER_LINE, ctx.User,
                );
                Assert(await line.Load(lineID), `the closed deal's order line ${lineID} loads`);
                const newEnd = endBefore === LOCKED_LINE_END.toISOString() ? LOCKED_LINE_END_ALT : LOCKED_LINE_END;
                line.ServicePeriodEnd = newEnd;
                Assert(line.Dirty, 'setup: the edit did not change the line, so a refusal would prove nothing');
                AssertEqual(await line.Save(), false, 'changing a line on a closed deal must be refused');
                const editMessage = line.LatestResult?.CompleteMessage ?? '';
                Assert(
                    editMessage.includes(DealLockRefusal('update')),
                    `the edit was refused, but not with Sales' lock message, so the veto may never have been ` +
                        `asked. The refusal reads: '${editMessage}'`,
                );
                const afterEdit = await TxOne<{ ServicePeriodEnd: Date | string | null }>(
                    ctx, `SELECT ServicePeriodEnd FROM ${ORDERS_SCHEMA}.OrderLine WHERE ID = '${lineID}'`,
                );
                AssertEqual(
                    afterEdit.ServicePeriodEnd ? new Date(afterEdit.ServicePeriodEnd).toISOString() : null,
                    endBefore,
                    'and the refused edit left the stored service period end as it was',
                );

                // ── A DELETE: validation does not run on this path, so it is checked on its own ────
                const doomed = await ProviderOf(ctx).GetEntityObject<mjBizAppsOrdersOrderLineEntity>(
                    E_ORDER_LINE, ctx.User,
                );
                Assert(await doomed.Load(lineID), `the closed deal's order line ${lineID} loads again`);
                AssertEqual(await doomed.Delete(), false, 'deleting a line on a closed deal must be refused');
                const deleteMessage = doomed.LatestResult?.CompleteMessage ?? doomed.LatestResult?.Message ?? '';
                Assert(
                    deleteMessage.includes(DealLockRefusal('delete')),
                    `the delete was refused, but not with Sales' lock message. The refusal reads: '${deleteMessage}'`,
                );
                const still = await TxOne<{ N: number }>(
                    ctx, `SELECT COUNT(*) AS N FROM ${ORDERS_SCHEMA}.OrderLine WHERE ID = '${lineID}'`,
                );
                AssertEqual(Number(still.N), 1, 'and the refused delete left the line in place');
            }),
    },
    {
        Id: 'close-deal.CD41',
        Name: 'CD41: a deal closed with NO stage reopens with no stage, its own probability and no forecast category',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * The close moves a stageless deal into the outcome's stage, and its event records
                 * `FromStageID` NULL. The reopen used to read that NULL as "nothing recorded" and leave the
                 * deal Open in the winning stage at 100% with a "Closed" forecast category. It now puts the
                 * deal back as it was: no stage, the probability it had (NULL here), no category.
                 */
                const f = await ResolveSalesFixture(ctx);
                const winning = await stageDeclaring(ctx, f.OrderOnlyPolicyPipelineID, 'IsWon = 1');
                Assert(!!winning, 'setup: the pipeline needs a stage declaring a WON status');

                const dealID = await openDeal(ctx, f, f.OrderOnlyPolicyPipelineID, null, 'CD41 stageless close');
                const before = await TxOne<{ PipelineStageID: string | null; Probability: number | null }>(
                    ctx, `SELECT PipelineStageID, Probability FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(before.PipelineStageID === null, 'setup: the deal must have no stage');
                Assert(before.Probability === null, 'setup: the deal must have no probability');

                const closed = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(closed.Success, `setup: the won close failed — ${JSON.stringify(closed.Issues)}`);
                const atClose = await TxOne<{ PipelineStageID: string | null }>(
                    ctx, `SELECT PipelineStageID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(atClose.PipelineStageID ?? '').toLowerCase(),
                    String(winning!.ID).toLowerCase(),
                    'setup: the close moved the stageless deal into the winning stage',
                );

                const out = await reopen(ctx, { DealID: dealID, Reason: 'CD41: reopening a stageless close.' });
                Assert(out.Success, `the reopen failed — ${JSON.stringify(out.Issues)}`);

                const after = await TxOne<{
                    PipelineStageID: string | null;
                    Probability: number | null;
                    ForecastCategoryTypeID: string | null;
                    IsOpen: boolean;
                }>(
                    ctx,
                    `SELECT d.PipelineStageID, d.Probability, d.ForecastCategoryTypeID, t.IsOpen
                       FROM ${SALES_SCHEMA}.Deal d
                       JOIN ${SALES_SCHEMA}.DealStatusType t ON t.ID = d.DealStatusTypeID
                      WHERE d.ID = '${dealID}'`,
                );
                Assert(after.IsOpen === true, 'the reopened deal is open');
                AssertEqual(after.PipelineStageID, null, 'the reopened deal has no stage, as before the close');
                AssertEqual(after.Probability, null, 'and the probability it had before the close, not 100');
                AssertEqual(after.ForecastCategoryTypeID, null, 'and no forecast category, not "Closed"');
            }),
    },
    {
        Id: 'close-deal.CD42',
        Name: 'CD42: a status-driven close whose save FAILED still closes when the same object is saved again',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * The save reverts the status before writing so the close can run against the committed
                 * row. A save that then failed (here: a required field left empty) used to leave the
                 * status clean, so fixing the field and saving the same object again skipped the close
                 * and reported success on an open deal.
                 */
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD42 retry after a failed save',
                );

                const md = new Metadata();
                const deal = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await deal.Load(dealID), 'the open deal loads');
                deal.DealStatusTypeID = f.WonStatusID;
                deal.Set('Name', null);
                Assert(!(await deal.Save()), 'setup: a deal with no name must not save');
                AssertEqual(
                    String(deal.DealStatusTypeID ?? '').toLowerCase(),
                    String(f.WonStatusID).toLowerCase(),
                    'the status the caller asked for is still on the object after the failed save',
                );

                deal.Name = 'CD42 retry after a failed save';
                Assert(
                    await deal.Save(),
                    `the retry must save and close: ${deal.LatestResult?.CompleteMessage ?? ''}`,
                );

                const row = await TxOne<{ DealStatusTypeID: string | null; ClosedAt: Date | null }>(
                    ctx,
                    `SELECT DealStatusTypeID, ClosedAt FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                AssertEqual(
                    String(row.DealStatusTypeID ?? '').toLowerCase(),
                    String(f.WonStatusID).toLowerCase(),
                    'the retry landed the status',
                );
                Assert(row.ClosedAt !== null, 'and ran the close, rather than reporting success on an open deal');
            }),
    },
    {
        Id: 'close-deal.CD43',
        Name: 'CD43: Close Won refuses an unanswered line whose product INHERITS its subscription type from its product type (#504)',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * A product with no subscription type of its own takes its product type's default, and
                 * confirm treats it as a subscription. The close's extend-or-new refusal reads orders'
                 * `FindUnansweredHeldLines`, which before orders 5.40.0 read only the product's own column,
                 * so an inheriting line closed Won unanswered and confirm moved it to the next term.
                 *
                 * The seeds hold no inheriting product, so the check makes one inside its transaction: a
                 * sellable product moved onto a product type found by its `DefaultSubscriptionTypeID` flag
                 * (never by name), with its own type cleared. The customer's existing subscription is made
                 * the same way, from a first deal's line, for the holder the second deal's order names.
                 */
                const f = await ResolveSalesFixture(ctx);
                const companyID = f.OrderOnlyPolicyCompanyID;
                const inheritingType = await TxOne<{ ID: string; DefaultSubscriptionTypeID: string }>(
                    ctx,
                    `SELECT TOP 1 CAST(ID AS nvarchar(50)) AS ID,
                            CAST(DefaultSubscriptionTypeID AS nvarchar(50)) AS DefaultSubscriptionTypeID
                       FROM ${ORDERS_SCHEMA}.ProductType
                      WHERE IsActive = 1 AND DefaultSubscriptionTypeID IS NOT NULL ORDER BY ID`,
                );
                const product = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT TOP 1 CAST(ID AS nvarchar(50)) AS ID FROM ${ORDERS_SCHEMA}.Product
                      WHERE CompanyID = '${companyID}' AND Status = 'Active'
                        AND (AvailableFrom IS NULL OR AvailableFrom <= CAST(GETUTCDATE() AS date))
                        AND (AvailableTo IS NULL OR AvailableTo >= CAST(GETUTCDATE() AS date))
                      ORDER BY Name`,
                );
                await TxExec(
                    ctx,
                    `UPDATE ${ORDERS_SCHEMA}.Product SET ProductTypeID = '${inheritingType.ID}', SubscriptionTypeID = NULL
                      WHERE ID = '${product.ID}'`,
                    'CD43: make a product inherit its subscription type',
                );

                const prior = await dealWithLine(ctx, f, 'CD43 earlier purchase', product.ID);
                const current = await dealWithLine(ctx, f, 'CD43 unanswered inheriting line', product.ID);
                const holder = await TxOne<{ HolderID: string | null }>(
                    ctx,
                    `SELECT CAST(COALESCE(l.ShipToOrganizationID, o.ShipToOrganizationID, o.BillToOrganizationID)
                                 AS nvarchar(50)) AS HolderID
                       FROM ${ORDERS_SCHEMA}.OrderLine l JOIN ${ORDERS_SCHEMA}.OrderHeader o ON o.ID = l.OrderHeaderID
                      WHERE l.ID = '${current.LineID}'`,
                );
                Assert(!!holder.HolderID, 'setup: the deal\'s order names an organization the line is for');
                await TxExec(
                    ctx,
                    `INSERT INTO ${ORDERS_SCHEMA}.Subscription
                        (SubscriptionNumber, CompanyID, OrderLineID, SubscriptionTypeID, ProductID,
                         HolderOrganizationID, Status, StartDate)
                     VALUES ('CD43-${Date.now()}', '${companyID}', '${prior.LineID}',
                             '${inheritingType.DefaultSubscriptionTypeID}', '${product.ID}',
                             '${holder.HolderID}', 'Active', CAST(GETUTCDATE() AS date))`,
                    'CD43: the customer already holds the product',
                );

                const out = await close(ctx, { DealID: current.DealID, DealStatusTypeID: f.WonStatusID });
                Assert(!out.Success, 'Close Won must refuse a line that has not answered extend-or-new');
                Assert(
                    (out.Issues ?? []).some((i) => i.Field === 'SubscriptionAction' && i.Severity === 'error'),
                    `the refusal names the line's choice: ${JSON.stringify(out.Issues)}`,
                );
                const row = await TxOne<{ DealStatusTypeID: string | null; ClosedAt: Date | null }>(
                    ctx,
                    `SELECT DealStatusTypeID, ClosedAt FROM ${SALES_SCHEMA}.Deal WHERE ID = '${current.DealID}'`,
                );
                Assert(row.ClosedAt === null, 'and the deal stays open');
                Assert(
                    String(row.DealStatusTypeID ?? '').toLowerCase() !== String(f.WonStatusID).toLowerCase(),
                    'with its status unchanged',
                );
            }),
    },
    {
        Id: 'close-deal.CD44',
        Name: 'CD44: direct saves writing close stamps are refused, status-driven closes stamp them, and deactivating the locking status does not prevent reopen (#439, #461)',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                const f = await ResolveSalesFixture(ctx);
                const dealID = await openDeal(
                    ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, 'CD44 close-stamp guard',
                );
                const md = new Metadata();

                for (const [field, value] of [
                    ['ClosedAt', new Date('2026-08-01T12:00:00Z')],
                    ['ActualCloseDate', new Date('2026-08-01T00:00:00Z')],
                    ['ClosedByUserID', ctx.User.ID],
                ] as const) {
                    const attempt = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                    Assert(await attempt.Load(dealID), `the open deal loads before setting ${field}`);
                    attempt.Set(field, value);
                    Assert(
                        !(await attempt.Save()),
                        `a direct save setting ${field} outside Sales.CloseDeal must be refused`,
                    );
                }

                const viaStatus = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await viaStatus.Load(dealID), 'the open deal loads for a status-driven close');
                viaStatus.DealStatusTypeID = f.WonStatusID;
                Assert(
                    await viaStatus.Save(),
                    `a status-driven close must succeed: ${viaStatus.LatestResult?.CompleteMessage ?? ''}`,
                );

                const stamped = await TxOne<{
                    ClosedAt: Date | null;
                    ActualCloseDate: Date | null;
                    ClosedByUserID: string | null;
                }>(
                    ctx,
                    `SELECT ClosedAt, ActualCloseDate, ClosedByUserID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(stamped.ClosedAt !== null, 'status-driven close stamped ClosedAt');
                Assert(stamped.ActualCloseDate !== null, 'status-driven close stamped ActualCloseDate');
                AssertEqual(
                    String(stamped.ClosedByUserID ?? '').toLowerCase(),
                    String(ctx.User.ID).toLowerCase(),
                    'status-driven close stamped ClosedByUserID',
                );

                // Deactivate the locking status and verify ReopenDeal still unlocks and clears close stamps (#461).
                const db = ctx.Provider as unknown as {
                    ExecuteSQL: (
                        sql: string,
                        params: Record<string, unknown>,
                        options: { isMutation: boolean; description: string },
                        user: unknown,
                    ) => Promise<unknown>;
                };
                await db.ExecuteSQL(
                    `UPDATE ${SALES_SCHEMA}.DealStatusType SET IsActive = 0 WHERE ID = '${f.WonStatusID}'`,
                    {},
                    { isMutation: true, description: 'CD44 deactivate won status' },
                    ctx.User,
                );

                const out = await reopen(ctx, {
                    DealID: dealID,
                    Reason: 'CD44: reopen while locking status is inactive (#461).',
                });
                Assert(out.Success, `reopen with inactive locking status failed — ${JSON.stringify(out.Issues)}`);
                Assert(out.Unlocked, 'reopen reports Unlocked');

                const reopened = await TxOne<{
                    ClosedAt: Date | null;
                    ActualCloseDate: Date | null;
                    ClosedByUserID: string | null;
                }>(
                    ctx,
                    `SELECT ClosedAt, ActualCloseDate, ClosedByUserID FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                Assert(reopened.ClosedAt === null, 'reopen cleared ClosedAt');
                Assert(reopened.ActualCloseDate === null, 'reopen cleared ActualCloseDate');
                Assert(reopened.ClosedByUserID === null, 'reopen cleared ClosedByUserID');
            }),
    },
    {
        Id: 'close-deal.CD45',
        Name: 'CD45: a typed amount takes the order total when the deal closes and when it reopens, and stays frozen while locked (#643, #351)',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * A deal whose Amount was typed and whose lines were then edited from the order form is
                 * never saved with a dirty order, so no ordinary save re-reads the total. The typed state
                 * is written with raw SQL after the line exists, which is exactly what the order-form edit
                 * leaves behind: a priced order, and a deal still holding a typed, uncomputed figure.
                 * A one-time product keeps the close off the next-term question (#426).
                 */
                const f = await ResolveSalesFixture(ctx);
                const product = await TxOne<{ ID: string }>(
                    ctx,
                    `SELECT TOP 1 CAST(p.ID AS nvarchar(50)) AS ID FROM ${ORDERS_SCHEMA}.Product p
                       LEFT JOIN ${ORDERS_SCHEMA}.ProductType t ON t.ID = p.ProductTypeID
                      WHERE p.CompanyID = '${f.OrderOnlyPolicyCompanyID}' AND p.Status = 'Active'
                        AND p.SubscriptionTypeID IS NULL AND t.DefaultSubscriptionTypeID IS NULL
                        AND (p.AvailableFrom IS NULL OR p.AvailableFrom <= CAST(GETUTCDATE() AS date))
                        AND (p.AvailableTo IS NULL OR p.AvailableTo >= CAST(GETUTCDATE() AS date))
                      ORDER BY p.Name`,
                );
                const { DealID: dealID } = await dealWithLine(ctx, f, 'CD45 typed amount at close', product.ID);
                const order = await TxOne<{ OrderID: string; TotalGross: number | null }>(
                    ctx,
                    `SELECT CAST(d.OrderID AS nvarchar(50)) AS OrderID, o.TotalGross
                       FROM ${SALES_SCHEMA}.Deal d JOIN ${ORDERS_SCHEMA}.OrderHeader o ON o.ID = d.OrderID
                      WHERE d.ID = '${dealID}'`,
                );
                Assert(order.TotalGross !== null, 'setup: the order has a total');
                const total = Number(order.TotalGross);
                const typed = total + 1000;

                const typeAmount = (label: string) => TxExec(
                    ctx,
                    `UPDATE ${SALES_SCHEMA}.Deal
                        SET Amount = ${typed}, AmountIsComputed = 0, AmountComputedAt = NULL, AmountSourceHash = NULL
                      WHERE ID = '${dealID}'`,
                    `CD45: ${label}`,
                );
                const stored = () => TxOne<{ Amount: number; AmountIsComputed: boolean }>(
                    ctx, `SELECT Amount, AmountIsComputed FROM ${SALES_SCHEMA}.Deal WHERE ID = '${dealID}'`,
                );
                const md = new Metadata();

                await typeAmount('a typed amount over a priced order');
                const closing = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await closing.Load(dealID), 'the open deal loads');
                closing.DealStatusTypeID = f.WonStatusID;
                Assert(await closing.Save(), `the close must succeed: ${closing.LatestResult?.CompleteMessage ?? ''}`);
                const afterClose = await stored();
                AssertEqual(Number(afterClose.Amount), total, 'the close replaced the typed amount with the order total');
                Assert(afterClose.AmountIsComputed === true, 'and marked it computed');

                // #351: a permitted edit on the locked deal leaves even a stale figure alone.
                await typeAmount('a figure that differs from the order on the locked deal');
                const edit = await md.GetEntityObject<mjBizAppsSalesDealEntity>(E_DEAL, ctx.User);
                Assert(await edit.Load(dealID), 'the closed deal loads');
                edit.Description = 'CD45 permitted edit';
                Assert(await edit.Save(), `the permitted edit must succeed: ${edit.LatestResult?.CompleteMessage ?? ''}`);
                AssertEqual(Number((await stored()).Amount), typed, 'a permitted edit does not refresh a locked deal');

                const out = await reopen(ctx, { DealID: dealID, Reason: 'CD45: reopen refreshes the amount.' });
                Assert(out.Success, `the reopen failed — ${JSON.stringify(out.Issues)}`);
                const afterReopen = await stored();
                AssertEqual(Number(afterReopen.Amount), total, 'the reopen replaced the typed amount with the order total');
                Assert(afterReopen.AmountIsComputed === true, 'and marked it computed');
            }),
    },
    {
        Id: 'close-deal.CD46',
        Name: 'CD46: a service period end set on a reopened deal\'s line survives the second won close (#328)',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                /**
                 * #328: a deal closed Won with a service period START and no END was reopened, the end
                 * set on its line, and the deal closed Won again; the order was reported to still show
                 * the old period. Every step here is the one the deal workspace takes, on a fresh read
                 * of the deal each time, and the line is read from the database after each.
                 *
                 * The line is edited THROUGH THE ORDER, as the deal line editor does: a deal's lines
                 * are its order's lines, and the editor saves the order rather than the line.
                 */
                const f = await ResolveSalesFixture(ctx);
                const productID = await lineDatedProduct(ctx, f.ContractPolicyCompanyID);
                const dealID = await openDeal(
                    ctx, f, f.ContractPolicyPipelineID, f.ContractPolicyStageID, 'CD46 reclose keeps the period',
                );
                const lineID = await addLine(ctx, dealID, productID, SERVICE_START);

                const steps: string[] = [];
                const record = async (step: string): Promise<LinePeriod> => {
                    const now = await linePeriod(ctx, lineID);
                    steps.push(`${step}: ${now.Start ?? 'null'} → ${now.End ?? 'null'} (order ${now.Status})`);
                    return now;
                };
                await record('line added');

                const first = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(first.Success, `the first won close failed: ${JSON.stringify(first.Issues)}`);
                await record('closed Won');

                const reopened = await reopen(ctx, { DealID: dealID, Reason: 'CD46: correcting the service period.' });
                Assert(reopened.Success, `the reopen failed: ${JSON.stringify(reopened.Issues)}`);
                await record('reopened');

                await setLineEnd(ctx, dealID, lineID, SERVICE_END);
                const edited = await record('end set and order saved');
                AssertEqual(
                    edited.End,
                    '2027-01-31',
                    `setup: the end set on the reopened deal's line did not persist. Steps: ${steps.join(' | ')}`,
                );

                const second = await close(ctx, { DealID: dealID, DealStatusTypeID: f.WonStatusID });
                Assert(second.Success, `the second won close failed: ${JSON.stringify(second.Issues)}`);
                const after = await record('closed Won again');

                AssertEqual(
                    after.Start,
                    '2026-02-01',
                    `the second close changed the line's service period start. Steps: ${steps.join(' | ')}`,
                );
                AssertEqual(
                    after.End,
                    '2027-01-31',
                    `the second close lost the service period end set while the deal was reopened, so the ` +
                        `order no longer agrees with the deal (#328). Steps: ${steps.join(' | ')}`,
                );
            }),
    },
];


/** The service period a rep states on a line whose dates only they can supply. */
const SERVICE_START = new Date('2026-02-01T00:00:00Z');
const SERVICE_END = new Date('2027-01-31T00:00:00Z');

interface LinePeriod {
    Start: string | null;
    End: string | null;
    Status: string;
}

/** A date column as the `YYYY-MM-DD` the line editor shows. */
function dayOf(value: Date | string | null | undefined): string | null {
    if (!value) {
        return null;
    }
    return value instanceof Date ? value.toISOString().slice(0, 10) : String(value).slice(0, 10);
}

/**
 * A sellable product whose service period comes from the LINE: orders' `ServicePeriodSource` answers
 * 'Line' for it, so nothing on the order dates it and the rep's dates are the only ones it has.
 * Discovered through orders' own rule, never named.
 */
async function lineDatedProduct(ctx: Ctx, companyID: string): Promise<string> {
    await OrdersEngine.Instance.Config(false, ctx.User);
    const r = await new RunView().RunView<{ ID: string }>(
        {
            EntityName: E_ORDERS_PRODUCT,
            ExtraFilter: `CompanyID = '${companyID.replace(/'/g, "''")}' AND (${ProductFilterFor(await businessToday(ctx))})`,
            OrderBy: 'Name ASC',
            ResultType: 'simple',
            Fields: ['ID'],
        },
        ctx.User,
    );
    Assert(r.Success, `reading orders' catalogue failed — ${r.ErrorMessage}`);
    const found = (r.Results ?? []).find((p) => OrdersEngine.Instance.ServicePeriodSource(p.ID) === 'Line');
    Assert(
        !!found,
        'setup: no sellable product for this company takes its service period from the line. Seed one — '
            + 'see scripts/dev/seed-orders-catalog.sql.',
    );
    return String(found?.ID);
}

/** Adds one line, dated from `start` with no end, to the deal's order and returns its id. */
async function addLine(ctx: Ctx, dealID: string, productID: string, start: Date): Promise<string> {
    const deal = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
    Assert(await deal.Load(dealID), `setup: deal ${dealID} could not be loaded`);
    const order = deal.OrderID_Object;
    Assert(!!order, 'setup: the deal has no embedded order');
    const line = await order.Lines.Create();
    line.ProductID = productID;
    line.Quantity = 1;
    line.ServicePeriodStart = start;
    Assert(
        await deal.Save(),
        `setup: the line could not be saved — ${deal.LatestResult?.CompleteMessage ?? 'unknown error'}`,
    );
    Assert(!!line.ID, 'setup: the saved line has no id');
    return line.ID;
}

/** Sets the line's end the way the deal line editor does: on a fresh read, saving the ORDER. */
async function setLineEnd(ctx: Ctx, dealID: string, lineID: string, end: Date): Promise<void> {
    const deal = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
    Assert(await deal.Load(dealID), `deal ${dealID} could not be loaded`);
    if (deal.OrderID && !deal.OrderID_Object) {
        await deal.OrderID_LoadObject();
    }
    const order = deal.OrderID_Object;
    Assert(!!order, 'the deal has no embedded order');
    await order.Lines.Load(true);
    const line = order.Lines.Items.find((l) => UUIDsEqual(l.ID, lineID));
    Assert(!!line, `line ${lineID} is not on the deal's order`);
    line.ServicePeriodEnd = end;
    Assert(
        await order.Save(),
        `saving the order with the line's end failed — ${order.LatestResult?.CompleteMessage ?? 'unknown error'}`,
    );
}

/** The line's service period and its order's status, read from the database. */
async function linePeriod(ctx: Ctx, lineID: string): Promise<LinePeriod> {
    const row = await TxOne<{ ServicePeriodStart: Date | null; ServicePeriodEnd: Date | null; Status: string }>(
        ctx,
        `SELECT l.ServicePeriodStart, l.ServicePeriodEnd, o.Status
           FROM ${ORDERS_SCHEMA}.OrderLine l
           JOIN ${ORDERS_SCHEMA}.OrderHeader o ON o.ID = l.OrderHeaderID
          WHERE l.ID = '${lineID}'`,
    );
    return { Start: dayOf(row.ServicePeriodStart), End: dayOf(row.ServicePeriodEnd), Status: String(row.Status) };
}

/** An open deal on the order-only pipeline with one line for `productID`, saved; its ID and the line's. */
async function dealWithLine(
    ctx: Ctx,
    f: SalesFixture,
    name: string,
    productID: string,
): Promise<{ DealID: string; LineID: string }> {
    const dealID = await openDeal(ctx, f, f.OrderOnlyPolicyPipelineID, f.OrderOnlyPolicyStageID, name);
    const deal = await ProviderOf(ctx).GetEntityObject<DealEntity>(E_DEAL, ctx.User);
    Assert(await deal.Load(dealID), `setup: ${name} reloads`);
    const order = deal.OrderID_Object;
    Assert(!!order, `setup: ${name} has an order`);
    const line = await order.Lines.Create();
    line.ProductID = productID;
    line.Quantity = 1;
    Assert(await deal.Save(), `setup: ${name}'s line could not be saved — ${deal.LatestResult?.CompleteMessage ?? ''}`);
    const saved = await TxOne<{ ID: string }>(
        ctx,
        `SELECT CAST(ID AS nvarchar(50)) AS ID FROM ${ORDERS_SCHEMA}.OrderLine
          WHERE OrderHeaderID = '${deal.OrderID}' AND ProductID = '${productID}'`,
    );
    return { DealID: dealID, LineID: saved.ID };
}

/** Orders' line entity, named here for the same reason as `ORDERS_SCHEMA`. */
const E_ORDER_LINE = 'MJ_BizApps_Orders: Order Lines';

/** A service period end CD40 tries to write on a locked line; the second is used if the line already has the first. */
const LOCKED_LINE_END = new Date('2030-12-31T00:00:00Z');
const LOCKED_LINE_END_ALT = new Date('2031-12-31T00:00:00Z');

for (const check of CloseDealChecks) {
    IntegrationCheckRegistry.Instance.Register(check);
}

/**
 * Setup and Teardown are BOTH NO-OPS, for the same reason as `save-deal`: the fixture is discovered from
 * the seeded database rather than created, and every check rolls its own transaction back.
 */
IntegrationCheckRegistry.Instance.RegisterLifecycle('close-deal', {
    Setup: async () => {
        // Nothing to create: the fixture is discovered, not built.
    },
    Teardown: async () => {
        // Nothing to sweep: every check rolled back.
    },
});

/** Referenced by index.ts so the registration side effect cannot be tree-shaken away. */
export function LoadCloseDealChecks(): void {
    void Metadata;
}
