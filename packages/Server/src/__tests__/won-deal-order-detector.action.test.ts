/**
 * `Sales.DetectWonDealsWithUnconfirmedOrders` reports the detector's outcome as the Action result.
 *
 * The detector is stubbed; its own behaviour is proved in sales-core-entities-server. What is pinned
 * here is the mapping a scheduled-job log reads: a refused raise and a thrown error are failed runs.
 */
import { afterEach, describe, expect, it, vi } from 'vitest';
import type { RunActionParams } from '@memberjunction/actions-base';

const detect = vi.fn();
const notifyMissingOrders = vi.fn();
vi.mock('@mj-biz-apps/sales-core-entities-server', () => ({
    DetectWonDealsWithUnconfirmedOrders: detect,
    NotifyWonDealsMissingOrders: notifyMissingOrders,
}));
vi.mock('@memberjunction/core', async (importOriginal) => {
    const actual = await importOriginal<typeof import('@memberjunction/core')>();
    return { ...actual, Metadata: { Provider: {} } };
});

const { DetectWonDealsWithUnconfirmedOrdersAction } = await import('../custom/won-deal-order-detector.action.js');

/** Exposes the protected entry point without widening the class. */
class Harness extends DetectWonDealsWithUnconfirmedOrdersAction {
    public Run(params: RunActionParams) {
        return this.InternalRunAction(params);
    }
}

function params(): RunActionParams {
    return { Params: [], ContextUser: { ID: 'user-1' } } as never;
}

function outcome(overrides: Record<string, unknown>) {
    return {
        Success: true,
        Outcome: 'RAISED',
        Found: 2,
        Created: 1,
        AlreadyRaised: 1,
        SkippedByAccounting: 0,
        CreatorUnresolved: 1,
        Issues: [],
        ...overrides,
    };
}

afterEach(() => {
    detect.mockReset();
    notifyMissingOrders.mockReset();
});

describe('the Action result', () => {
    it('reports a raised run with its tallies as outputs', async () => {
        detect.mockResolvedValue(outcome({}));
        const p = params();
        const result = await new Harness().Run(p);
        expect(result).toMatchObject({ Success: true, ResultCode: 'RAISED' });
        expect(result.Message).toMatch(/created 1, already raised 1/);
        expect(p.Params.find((x) => x.Name === 'CreatorUnresolved')?.Value).toBe(1);
    });

    it('fails when accounting refused the raise', async () => {
        detect.mockResolvedValue(
            outcome({ Success: false, Outcome: 'RAISE_FAILED', Created: 0, AlreadyRaised: 0, Issues: ['refused: X'] }),
        );
        const result = await new Harness().Run(params());
        expect(result).toMatchObject({ Success: false, ResultCode: 'RAISE_FAILED' });
        expect(result.Message).toMatch(/refused: X/);
    });

    it('fails, without throwing, when the detector throws', async () => {
        detect.mockRejectedValue(new Error("The 'Accounting.RaiseFinanceExceptions' operation is not registered."));
        const result = await new Harness().Run(params());
        expect(result).toMatchObject({ Success: false, ResultCode: 'ERROR' });
        expect(result.Message).toMatch(/not registered/);
    });

    it('reports a skip as a success with the reason', async () => {
        detect.mockResolvedValue(outcome({ Outcome: 'SKIPPED', Found: 0, Created: 0, AlreadyRaised: 0, CreatorUnresolved: 0, Issues: ['type is inactive'] }));
        const result = await new Harness().Run(params());
        expect(result).toMatchObject({ Success: true, ResultCode: 'SKIPPED', Message: 'type is inactive' });
        expect(notifyMissingOrders).not.toHaveBeenCalled();
    });

    it('dispatches Sales: Won Deal Missing Order notifications when newly raised deals exist', async () => {
        const alert = {
            DealID: 'deal-1',
            DealNumber: 'D-100',
            CompanyID: 'co-1',
            OwnerEmployeeID: 'emp-1',
            OwnerUserID: 'user-owner',
            OwnerName: 'Dana Rep',
            CloseDate: '2026-09-10',
            DaysSinceClose: 17,
            OrderID: null,
            OrderStatus: null,
            Summary: 'Deal D-100 closed Won on 2026-09-10 (17 days ago) and has no order, so it will not be billed.',
        };
        detect.mockResolvedValue(outcome({ NewlyRaisedDeals: [alert] }));
        notifyMissingOrders.mockResolvedValue({ Sent: 2, Errors: [] });
        const p = params();
        const result = await new Harness().Run(p);

        expect(result).toMatchObject({ Success: true, ResultCode: 'RAISED' });
        expect(notifyMissingOrders).toHaveBeenCalledTimes(1);
        expect(notifyMissingOrders).toHaveBeenCalledWith([alert], p.ContextUser);
    });

    it('does not fail the action if notification dispatch throws', async () => {
        const alert = {
            DealID: 'deal-1',
            DealNumber: 'D-100',
            CompanyID: 'co-1',
            OwnerEmployeeID: 'emp-1',
            OwnerUserID: 'user-owner',
            OwnerName: 'Dana Rep',
            CloseDate: '2026-09-10',
            DaysSinceClose: 17,
            OrderID: null,
            OrderStatus: null,
            Summary: 'Deal D-100 has no order.',
        };
        detect.mockResolvedValue(outcome({ NewlyRaisedDeals: [alert] }));
        notifyMissingOrders.mockRejectedValue(new Error('notification service unavailable'));
        const result = await new Harness().Run(params());

        expect(result).toMatchObject({ Success: true, ResultCode: 'RAISED' });
    });
});
