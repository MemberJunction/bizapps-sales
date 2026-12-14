import { afterEach, describe, expect, it, vi } from 'vitest';

/**
 * THE IDLE FLAG READS THE WHOLE STAGE HISTORY, OR NONE OF IT (bizapps-sales#450).
 *
 * Deal Stage Events and Deals both carry `UserViewMaxRows = 1000`. A capped event read reports success
 * and drops the older deals' newest events, so those deals date from their creation and the Board flags
 * them as idle for hundreds of days. These pin that the read lifts the cap, and that a read which still
 * comes back short throws (no card flagged) instead of dating deals from creation.
 *
 * NO FILTER READS THE DEALS VIEW (found in the bizapps-sales#690 smoke). MJ 6.3 refuses an ExtraFilter
 * whose subquery reads an entity that is row-level-security filtered for the caller: the subquery would
 * see rows the caller's RunView may not. Deals is filtered for every Sales User, so the old
 * `DealID IN (SELECT ID FROM vwDeals …)` failed for all of them and no card was ever flagged idle. The
 * open deals are read first, with RunView, and the events by their IDs.
 */

const runViews = vi.fn();

vi.mock('@memberjunction/core', async (importOriginal) => {
    const actual = await importOriginal<typeof import('@memberjunction/core')>();
    return {
        ...actual,
        Metadata: class {
            public get Entities() {
                return [
                    { Name: 'MJ_BizApps_Sales: Deals', SchemaName: 's', BaseView: 'vwDeals' },
                    { Name: 'MJ_BizApps_Sales: Deal Status Types', SchemaName: 's', BaseView: 'vwDealStatusTypes' },
                ];
            }
        },
        RunView: class { public RunViews = runViews; },
    };
});

const { DealWorkspaceService, IsTruncatedRead } = await import('../lib/workspace/deal-workspace.service');

interface SentParams { EntityName: string; ExtraFilter?: string; IgnoreMaxRows?: boolean }

const EVENT = { DealID: 'D1', ToStageID: 'S1', ChangedAt: '2026-10-17T15:00:00Z' };
const DEAL = { ID: 'D1', PipelineStageID: 'S1', __mj_CreatedAt: '2025-06-01T15:00:00Z' };
const ok = (rows: unknown[]) => ({ Success: true, Results: rows, TotalRowCount: rows.length });

/** Every params object sent, across every RunViews call. */
const sent = (): SentParams[] => runViews.mock.calls.flatMap((call) => call[0] as SentParams[]);

afterEach(() => runViews.mockReset());

describe('LoadStageEntries', () => {
    it('reads the open deals, then their events, without the entity row cap', async () => {
        runViews.mockResolvedValueOnce([ok([DEAL])]).mockResolvedValueOnce([ok([EVENT])]);
        const days = await new DealWorkspaceService().LoadStageEntries();
        expect(days.get('d1')).toBe('2026-10-17');
        expect(sent().map((p) => p.IgnoreMaxRows)).toEqual([true, true]);
    });

    it('never reads the Deals view inside a filter', async () => {
        runViews.mockResolvedValueOnce([ok([DEAL])]).mockResolvedValueOnce([ok([EVENT])]);
        await new DealWorkspaceService().LoadStageEntries();
        const [deals, events] = sent();
        expect(deals.ExtraFilter).toBe('DealStatusTypeID IN (SELECT ID FROM [s].[vwDealStatusTypes] WHERE IsOpen = 1)');
        expect(events.ExtraFilter).toBe("DealID IN ('D1')");
        for (const p of sent()) {
            expect(p.ExtraFilter ?? '').not.toContain('vwDeals]');
        }
    });

    it('reads no events when there is no open deal', async () => {
        runViews.mockResolvedValueOnce([ok([])]);
        const days = await new DealWorkspaceService().LoadStageEntries();
        expect(days.size).toBe(0);
        expect(runViews).toHaveBeenCalledTimes(1);
    });

    it('bounds each event read to 500 deal IDs, all in one batch', async () => {
        const deals = Array.from({ length: 501 }, (_, i) => ({ ...DEAL, ID: `D${i}` }));
        runViews.mockResolvedValueOnce([ok(deals)]).mockResolvedValueOnce([ok([]), ok([])]);
        await new DealWorkspaceService().LoadStageEntries();
        expect(runViews).toHaveBeenCalledTimes(2);
        const events = runViews.mock.calls[1][0] as SentParams[];
        expect(events.map((p) => (p.ExtraFilter ?? '').split(',').length)).toEqual([500, 1]);
    });

    it('throws on a short event read rather than dating the deal from its creation', async () => {
        runViews.mockResolvedValueOnce([ok([DEAL])]).mockResolvedValueOnce([{ Success: true, Results: [], TotalRowCount: 1 }]);
        await expect(new DealWorkspaceService().LoadStageEntries()).rejects.toThrow(/incomplete/);
    });

    it('throws on a short deal read', async () => {
        runViews.mockResolvedValueOnce([{ Success: true, Results: [], TotalRowCount: 1 }]);
        await expect(new DealWorkspaceService().LoadStageEntries()).rejects.toThrow(/incomplete/);
    });

    it('throws with the reason when a read fails', async () => {
        runViews.mockResolvedValueOnce([ok([DEAL])]).mockResolvedValueOnce([{ Success: false, ErrorMessage: 'refused', Results: [] }]);
        await expect(new DealWorkspaceService().LoadStageEntries()).rejects.toThrow('refused');
    });
});

describe('IsTruncatedRead', () => {
    it('is true only when fewer rows came back than matched', () => {
        expect(IsTruncatedRead({ Results: [1, 2], TotalRowCount: 3 })).toBe(true);
        expect(IsTruncatedRead({ Results: [1, 2], TotalRowCount: 2 })).toBe(false);
        expect(IsTruncatedRead({ Results: [], TotalRowCount: 0 })).toBe(false);
        expect(IsTruncatedRead({ Results: [1] })).toBe(false);
    });
});
