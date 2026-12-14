import '@angular/compiler';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { RunQuery, type RunQueryParams, type RunQueryResult } from '@memberjunction/core';
import { QueryEngine } from '@memberjunction/core-entities';

import { DealWonInPeriodWhere } from '../lib/pages/deal-views';
import { DealWorkspaceService } from '../lib/workspace/deal-workspace.service';

/**
 * bizapps-sales#209: the roster is read with `ClosedSince`, and the Won list is filtered on the server.
 */

afterEach(() => vi.restoreAllMocks());

// LoadRoster asks MJ's QueryEngine whether the caller may run the roster (PR 691); here it lists no
// queries, so the server's answer (the RunQuery mock) decides.
beforeEach(() => {
    vi.spyOn(QueryEngine.Instance, 'Config').mockResolvedValue(undefined);
    vi.spyOn(QueryEngine.Instance, 'Queries', 'get').mockReturnValue([]);
});

/** Records what `RunQuery` was asked, and answers with `result`. */
function recordRunQuery(result: Partial<RunQueryResult>): RunQueryParams[] {
    const calls: RunQueryParams[] = [];
    vi.spyOn(RunQuery.prototype, 'RunQuery').mockImplementation(async (params: RunQueryParams) => {
        calls.push(params);
        return result as RunQueryResult;
    });
    return calls;
}

describe('LoadRoster', () => {
    it('passes ClosedSince when given, and no parameters when not', async () => {
        const calls = recordRunQuery({ Success: true, Results: [] });
        const service = new DealWorkspaceService();

        await service.LoadRoster('2026-07-01');
        await service.LoadRoster();

        expect(calls[0].Parameters).toEqual({ ClosedSince: '2026-07-01' });
        expect(calls[1].Parameters).toBeUndefined();
    });

    it("passes ClosedUntil, the Board's period end, with the filter lists (bc-aidp-next-golive#351)", async () => {
        const calls = recordRunQuery({ Success: true, Results: [] });
        const filters = { CompanyIDs: ['C1'], ProductCompanyIDs: [], OwnerEmployeeIDs: [], PipelineIDs: [], StageIDs: [] };

        await new DealWorkspaceService().LoadRoster('2026-04-01', filters, '2026-06-30');

        expect(calls[0].Parameters).toEqual({ ClosedSince: '2026-04-01', ClosedUntil: '2026-06-30', CompanyID: 'C1', CompanyIDs: ['C1'] });
    });

    it('throws with the reason when the query fails, rather than returning an empty roster', async () => {
        // What MJ answers when a host's query definition predates the parameter.
        recordRunQuery({ Success: false, ErrorMessage: "Unknown parameter: 'ClosedSince'" });

        await expect(new DealWorkspaceService().LoadRoster('2026-07-01')).rejects.toThrow("Unknown parameter: 'ClosedSince'");
    });
});

describe('DealWonInPeriodWhere', () => {
    const STATUS = { SchemaName: '__mj_BizAppsSales', BaseView: 'vwDealStatusTypes' };
    const WON = 'DealStatusTypeID IN (SELECT ID FROM [__mj_BizAppsSales].[vwDealStatusTypes] WHERE IsWon = 1)';

    it('bounds ActualCloseDate by the window, as WonCount does', () => {
        expect(DealWonInPeriodWhere(STATUS, { Key: 'quarter', Label: 'This quarter', Start: '2026-07-01', End: '2026-09-30' })).toBe(
            `${WON} AND ActualCloseDate >= '2026-07-01' AND ActualCloseDate <= '2026-09-30'`,
        );
    });

    it('matches every won deal, undated ones included, when the window is unbounded (All time)', () => {
        expect(DealWonInPeriodWhere(STATUS, { Key: 'alltime', Label: 'All time', Start: null, End: null })).toBe(WON);
        expect(DealWonInPeriodWhere(STATUS)).toBe(WON);
    });
});
