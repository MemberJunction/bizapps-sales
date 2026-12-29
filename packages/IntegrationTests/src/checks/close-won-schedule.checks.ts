/**
 * @fileoverview `close-won-schedule` — CS1–CS5. A deal's payment schedule is its ORDER's schedule
 * (bc-aidp-next-golive#507). Nothing is copied from the deal's own schedule table any more, and Close Won
 * refuses an order schedule that cannot be billed.
 *
 * The order's rows are written the way the deal form's editor writes them (`Orders.ReplacePaymentSchedule`);
 * these checks drive the sales side through the real close operation and the real entity saves, and read
 * the order's rows back from the database.
 *
 *   CS1  a deal whose order has no installments closes Won, and the order still has none
 *   CS2  installments entered on the order that add up to it let the deal close Won, unchanged
 *   CS3  installments one cent short of the order refuse the close, and the deal stays open
 *   CS4  rows in the deal's own schedule table are not copied to the order at Close Won
 *   CS5  after Won, a saved change to a row in the deal's own table leaves the order's schedule alone
 *
 * ⚠️ REQUIRES bizapps-orders 5.56 or later (the schedule draft loader and its checks).
 *
 * @module @mj-biz-apps/sales-integration-tests
 */
import { CompositeKey, RunView, type BaseEntity } from '@memberjunction/core';
import { Assert, AssertEqual, IntegrationCheckRegistry, type NamedCheck } from '@memberjunction/testing-integration';
import { OrdersReplacePaymentScheduleOperation, type OrdersReplacePaymentScheduleOutput } from '@mj-biz-apps/orders-entities';
import { OrdersIsInstalled } from '@mj-biz-apps/sales-core-entities-server';
import { SalesCloseDealOperation, type SalesCloseDealInput, type SalesCloseDealOutput } from '@mj-biz-apps/sales-entities';

import { E_DEAL, E_SCHEDULE, InRolledBackTransaction, ResolveSalesFixture, TxOne, type SalesFixture } from '../fixture.js';
import { SeedDealOnPipeline, type SeededOrderDeal } from './close-won-order.fixture.js';

type Ctx = Parameters<NamedCheck['Fn']>[0];

const ORDERS_SCHEMA = '__mj_BizAppsOrders';
const DATES = ['2026-11-01', '2027-02-01', '2027-05-01', '2027-08-01'];

function requireOrders(): void {
    Assert(OrdersIsInstalled(), 'bizapps-orders is NOT installed on this host, so these checks cannot prove anything.');
}

async function close(ctx: Ctx, input: SalesCloseDealInput): Promise<SalesCloseDealOutput> {
    const result = await new SalesCloseDealOperation().Execute(input, { provider: ctx.Provider, user: ctx.User });
    const output = (result as { Output?: SalesCloseDealOutput })?.Output;
    Assert(!!output, `Sales.CloseDeal returned no Output envelope: ${JSON.stringify(result).slice(0, 300)}`);
    return output as SalesCloseDealOutput;
}

async function exec(ctx: Ctx, sql: string): Promise<void> {
    const provider = ctx.Provider as unknown as {
        ExecuteSQL: (sql: string, params: Record<string, unknown>, options: { isMutation: boolean; description: string }, user: unknown) => Promise<unknown>;
    };
    await provider.ExecuteSQL(sql, {}, { isMutation: true, description: 'close-won-schedule setup' }, ctx.User);
}

/** The order's schedule as stored, `n:date:amount:status` per row in instalment order. */
async function orderSchedule(ctx: Ctx, orderID: string): Promise<string> {
    const r = await new RunView().RunView<{ InstallmentNumber: number; DueDate: string; Amount: number; Status: string }>(
        {
            EntityName: 'MJ_BizApps_Orders: Order Header Payment Schedules',
            ExtraFilter: `OrderHeaderID = '${orderID}'`,
            OrderBy: 'InstallmentNumber',
            Fields: ['InstallmentNumber', 'DueDate', 'Amount', 'Status'],
            ResultType: 'simple',
            BypassCache: true,
        },
        ctx.User,
    );
    Assert(r.Success, `reading the order's schedule failed — ${r.ErrorMessage}`);
    return (r.Results ?? [])
        .map((row) => `${row.InstallmentNumber}:${new Date(row.DueDate).toISOString().slice(0, 10)}:${Number(row.Amount).toFixed(2)}:${row.Status}`)
        .join(' | ');
}

/** Four amounts that tie to the order's total: 1.00 three times and the rest on the last row. */
function fourAmounts(gross: number): number[] {
    return [1, 1, 1, Math.round((gross - 3) * 100) / 100]; // money-grep-allow: a test fixture splits the order's own total so the rows tie; no price is derived.
}

/** A deal on the order-only pipeline with one line, and the four amounts that add up to its order. */
async function seedDeal(ctx: Ctx, f: SalesFixture): Promise<SeededOrderDeal & { Gross: number; Amounts: number[] }> {
    const seeded = await SeedDealOnPipeline(ctx, f, {
        PipelineID: f.OrderOnlyPolicyPipelineID,
        StageID: f.OrderOnlyPolicyStageID,
        CompanyID: f.OrderOnlyPolicyCompanyID,
        LineCount: 1,
    });
    const { TotalGross } = await TxOne<{ TotalGross: number }>(ctx, `SELECT TotalGross FROM ${ORDERS_SCHEMA}.OrderHeader WHERE ID = '${seeded.OrderID}'`);
    const gross = Number(TotalGross);
    Assert(gross > 3, `setup: the seeded order needs a total above 3.00 to split, got ${gross}`);
    return { ...seeded, Gross: gross, Amounts: fourAmounts(gross) };
}

/** Put four installments on the ORDER, the way the deal form's editor does while the order is a draft. */
async function scheduleOnOrder(ctx: Ctx, orderID: string, amounts: number[]): Promise<void> {
    const result = await new OrdersReplacePaymentScheduleOperation().Execute(
        { OrderHeaderID: orderID, Rows: amounts.map((Amount, i) => ({ DueDate: DATES[i], Amount, Description: null })) },
        { provider: ctx.Provider, user: ctx.User },
    );
    const output = (result as { Output?: OrdersReplacePaymentScheduleOutput })?.Output;
    Assert(!!output?.Success, `setup: the order's schedule could not be saved — ${JSON.stringify(result).slice(0, 300)}`);
}

/** Four rows in the deal's OWN schedule table, which nothing reads for billing any more. */
async function scheduleOnDeal(ctx: Ctx, dealID: string, amounts: number[]): Promise<void> {
    const deal = await loadDeal(ctx, dealID);
    await deal.PaymentSchedule.Load();
    for (let i = 0; i < 4; i++) {
        const row = await deal.PaymentSchedule.Create();
        row.PaymentDate = new Date(`${DATES[i]}T00:00:00Z`);
        row.Amount = amounts[i];
    }
    Assert(await deal.Save(), `setup: the deal's own rows could not be saved — ${deal.LatestResult?.CompleteMessage ?? ''}`);
}

type DealWithSchedule = BaseEntity & {
    PaymentSchedule: {
        Load(): Promise<unknown>;
        Create(): Promise<{ PaymentDate: Date | null; Amount: number | null }>;
    };
};

async function loadDeal(ctx: Ctx, dealID: string): Promise<DealWithSchedule> {
    const deal = (await ctx.Provider.GetEntityObject(E_DEAL, ctx.User)) as unknown as DealWithSchedule;
    const key = new CompositeKey();
    key.KeyValuePairs.push({ FieldName: 'ID', Value: dealID });
    Assert(await deal.InnerLoad(key), `deal ${dealID} could not be loaded`);
    return deal;
}

/** One deal schedule row, loaded on its own the way the Explorer grid saves it. */
async function dealRow(ctx: Ctx, dealID: string, date: string): Promise<BaseEntity> {
    const { ID } = await TxOne<{ ID: string }>(
        ctx,
        `SELECT ID FROM __mj_BizAppsSales.DealPaymentSchedule WHERE DealID = '${dealID}' AND PaymentDate = '${date}'`,
    );
    const row = (await ctx.Provider.GetEntityObject(E_SCHEDULE, ctx.User)) as BaseEntity;
    const key = new CompositeKey();
    key.KeyValuePairs.push({ FieldName: 'ID', Value: ID });
    Assert(await row.InnerLoad(key), `schedule row ${ID} could not be loaded`);
    return row;
}

const expected = (amounts: number[], dates = DATES, status = 'Scheduled') =>
    amounts.map((a, i) => `${i + 1}:${dates[i]}:${a.toFixed(2)}:${status}`).join(' | ');

/** Whether the deal's persisted status is the won one. */
async function dealIsWon(ctx: Ctx, seeded: SeededOrderDeal): Promise<boolean> {
    const { DealStatusTypeID } = await TxOne<{ DealStatusTypeID: string | null }>(
        ctx,
        `SELECT DealStatusTypeID FROM __mj_BizAppsSales.Deal WHERE ID = '${seeded.DealID}'`,
    );
    return String(DealStatusTypeID ?? '').toLowerCase() === String(seeded.WonStatusID).toLowerCase();
}

export const CloseWonScheduleChecks: NamedCheck[] = [
    {
        Id: 'close-won-schedule.CS1',
        Name: 'CS1: a deal whose order has no installments closes Won, and the order still has none',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                requireOrders();
                const f = await ResolveSalesFixture(ctx);
                const seeded = await seedDeal(ctx, f);
                const out = await close(ctx, { DealID: seeded.DealID, DealStatusTypeID: seeded.WonStatusID });
                Assert(out.Success, `the close should succeed — ${JSON.stringify(out.Issues).slice(0, 400)}`);
                AssertEqual(await orderSchedule(ctx, seeded.OrderID), '', 'the order is billed in full: no installments were invented');
            }),
    },
    {
        Id: 'close-won-schedule.CS2',
        Name: 'CS2: installments on the order that add up to it let the deal close Won, unchanged',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                requireOrders();
                const f = await ResolveSalesFixture(ctx);
                const seeded = await seedDeal(ctx, f);
                await scheduleOnOrder(ctx, seeded.OrderID, seeded.Amounts);
                AssertEqual(await orderSchedule(ctx, seeded.OrderID), expected(seeded.Amounts), 'setup: the order holds the four installments');

                const out = await close(ctx, { DealID: seeded.DealID, DealStatusTypeID: seeded.WonStatusID });
                Assert(out.Success, `the close should succeed — ${JSON.stringify(out.Issues).slice(0, 400)}`);
                const after = (await orderSchedule(ctx, seeded.OrderID)).replace(/:[A-Za-z]+( \||$)/g, '$1');
                AssertEqual(after, expected(seeded.Amounts).replace(/:[A-Za-z]+( \||$)/g, '$1'), 'the close left the dates and amounts as entered');
            }),
    },
    {
        Id: 'close-won-schedule.CS3',
        Name: 'CS3: installments one cent short of the order refuse the close, and the deal stays open',
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                requireOrders();
                const f = await ResolveSalesFixture(ctx);
                const seeded = await seedDeal(ctx, f);
                const short = [...seeded.Amounts];
                short[3] = Math.round((short[3] - 0.01) * 100) / 100; // money-grep-allow: a deliberate one-cent shortfall in a test fixture.
                await scheduleOnOrder(ctx, seeded.OrderID, short);

                const out = await close(ctx, { DealID: seeded.DealID, DealStatusTypeID: seeded.WonStatusID });
                Assert(!out.Success, 'the close must be refused');
                Assert(/\$0\.01 short of the \$[\d,.]+ order total/.test(JSON.stringify(out.Issues)), `the refusal says by how much: ${JSON.stringify(out.Issues).slice(0, 400)}`);
                Assert(!(await dealIsWon(ctx, seeded)), 'the deal is not won');
                AssertEqual(await orderSchedule(ctx, seeded.OrderID), expected(short), "the order's schedule is as the rep left it, to be fixed");
            }),
    },
    {
        Id: 'close-won-schedule.CS4',
        Name: "CS4: rows in the deal's own schedule table are not copied to the order at Close Won",
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                requireOrders();
                const f = await ResolveSalesFixture(ctx);
                const seeded = await seedDeal(ctx, f);
                await scheduleOnDeal(ctx, seeded.DealID, seeded.Amounts);

                const out = await close(ctx, { DealID: seeded.DealID, DealStatusTypeID: seeded.WonStatusID });
                Assert(out.Success, `the close should succeed — ${JSON.stringify(out.Issues).slice(0, 400)}`);
                AssertEqual(await orderSchedule(ctx, seeded.OrderID), '', "the order's schedule is its own: nothing came across from the deal's table");
            }),
    },
    {
        Id: 'close-won-schedule.CS5',
        Name: "CS5: after Won, a change to a row in the deal's own table leaves the order's schedule alone",
        RequiresMutation: true,
        Fn: async (ctx) =>
            InRolledBackTransaction(ctx, async () => {
                requireOrders();
                const f = await ResolveSalesFixture(ctx);
                const seeded = await seedDeal(ctx, f);
                await scheduleOnOrder(ctx, seeded.OrderID, seeded.Amounts);
                await scheduleOnDeal(ctx, seeded.DealID, seeded.Amounts);
                Assert((await close(ctx, { DealID: seeded.DealID, DealStatusTypeID: seeded.WonStatusID })).Success, 'setup: close Won');
                const before = await orderSchedule(ctx, seeded.OrderID);

                const row = await dealRow(ctx, seeded.DealID, DATES[1]);
                row.Set('PaymentDate', new Date('2027-03-15T00:00:00Z'));
                Assert(await row.Save(), `the row saves on its own: ${row.LatestResult?.CompleteMessage ?? ''}`);
                AssertEqual(await orderSchedule(ctx, seeded.OrderID), before, "the order's installments did not move");
            }),
    },
];

for (const check of CloseWonScheduleChecks) {
    IntegrationCheckRegistry.Instance.Register(check);
}

IntegrationCheckRegistry.Instance.RegisterLifecycle('close-won-schedule', {
    Setup: async () => {
        /* every check seeds and rolls back its own deal */
    },
    Teardown: async () => {
        /* nothing survives the rollback */
    },
});
