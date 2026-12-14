import '@angular/compiler';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { RunQuery } from '@memberjunction/core';

import { DealWorkspaceService } from '../lib/workspace/deal-workspace.service';

/**
 * bizapps-sales#690: the deal lists' Product company filter.
 *
 * It was an ExtraFilter subquery over Order Lines, which MJ 6.3 refuses for any caller whose Order Lines
 * are row-filtered (every Sales User), so picking a product company broke both lists. The deals are now
 * resolved through `Sales: Deal Roster`, the definition the dashboard figures use, and the lists filter
 * Deals on their IDs.
 */

type QueryResult = Awaited<ReturnType<RunQuery['RunQuery']>>;

afterEach(() => vi.restoreAllMocks());

function answer(result: Partial<QueryResult>): ReturnType<typeof vi.spyOn> {
    return vi.spyOn(RunQuery.prototype, 'RunQuery').mockResolvedValue(result as QueryResult);
}

describe('LoadProductCompanyDealIDs', () => {
    it('asks the roster for the picked product companies only, and returns its deal IDs', async () => {
        const spy = answer({ Success: true, Results: [{ DealID: 'D1' }, { DealID: 'D2' }] });

        const ids = await new DealWorkspaceService().LoadProductCompanyDealIDs(['PC1', 'PC2']);

        expect(ids).toEqual(['D1', 'D2']);
        expect(spy).toHaveBeenCalledTimes(1);
        expect(spy.mock.calls[0][0]).toEqual({
            QueryName: 'Sales: Deal Roster',
            CategoryPath: 'Sales',
            Parameters: { ProductCompanyIDs: ['PC1', 'PC2'] },
        });
    });

    it('returns no IDs when no deal has those products', async () => {
        answer({ Success: true, Results: [] });

        await expect(new DealWorkspaceService().LoadProductCompanyDealIDs(['PC1'])).resolves.toEqual([]);
    });

    it('throws with the reason when the query fails, never an empty list', async () => {
        answer({ Success: false, ErrorMessage: 'refused' });

        await expect(new DealWorkspaceService().LoadProductCompanyDealIDs(['PC1'])).rejects.toThrow(/refused/);
    });

    it('throws on a row without DealID, rather than dropping the deal', async () => {
        answer({ Success: true, Results: [{ DealID: 'D1' }, { ID: 'D2' }] });

        await expect(new DealWorkspaceService().LoadProductCompanyDealIDs(['PC1'])).rejects.toThrow(/without DealID/);
    });

    it('refuses to run without a product company', async () => {
        const spy = answer({ Success: true, Results: [] });

        await expect(new DealWorkspaceService().LoadProductCompanyDealIDs([])).rejects.toThrow(/at least one/);
        expect(spy).not.toHaveBeenCalled();
    });
});
