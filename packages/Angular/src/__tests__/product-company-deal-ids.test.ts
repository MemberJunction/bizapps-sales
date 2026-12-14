import '@angular/compiler';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { Metadata, RunQuery, type UserInfo } from '@memberjunction/core';
import { QueryEngine, type MJQueryEntityExtended } from '@memberjunction/core-entities';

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

/**
 * The roster's query metadata as `QueryEngine` holds it; `null` leaves it out. On MJ 6.3 the client
 * reads query metadata from `QueryEngine`: `Metadata.Queries` is empty in Explorer (seen live, PR 691).
 */
function rosterRunnable(canRun: boolean | null): ReturnType<typeof vi.spyOn> {
    const roster = { Name: 'Sales: Deal Roster', Category: 'Sales', UserHasRunPermissions: () => canRun } as unknown as MJQueryEntityExtended;
    const config = vi.spyOn(QueryEngine.Instance, 'Config').mockResolvedValue(undefined);
    vi.spyOn(QueryEngine.Instance, 'Queries', 'get').mockReturnValue(canRun === null ? [] : [roster]);
    vi.spyOn(Metadata.prototype, 'CurrentUser', 'get').mockReturnValue({ ID: 'U1' } as UserInfo);
    return config;
}

beforeEach(() => rosterRunnable(true));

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

    it("says the filter needs other roles, without running the roster, when the user's roles cannot run it", async () => {
        // #691 review: the roster reads every deal, so only roles that read Deals unfiltered may run it.
        rosterRunnable(false);
        const spy = answer({ Success: true, Results: [{ DealID: 'D1' }] });

        await expect(new DealWorkspaceService().LoadProductCompanyDealIDs(['PC1'])).rejects.toThrow(/Product company filter is not available for your roles/);
        expect(spy).not.toHaveBeenCalled();
    });

    it('loads the query metadata before reading it', async () => {
        const config = rosterRunnable(true);
        answer({ Success: true, Results: [] });

        await new DealWorkspaceService().LoadProductCompanyDealIDs(['PC1']);

        expect(config).toHaveBeenCalledTimes(1);
    });

    it('runs the roster and lets the server decide when the client does not list the query', async () => {
        rosterRunnable(null);
        answer({ Success: true, Results: [{ DealID: 'D1' }] });

        await expect(new DealWorkspaceService().LoadProductCompanyDealIDs(['PC1'])).resolves.toEqual(['D1']);
    });

    it('refuses to run without a product company', async () => {
        const spy = answer({ Success: true, Results: [] });

        await expect(new DealWorkspaceService().LoadProductCompanyDealIDs([])).rejects.toThrow(/at least one/);
        expect(spy).not.toHaveBeenCalled();
    });
});

describe('LoadRoster for a user whose roles cannot run the roster', () => {
    it('says so plainly without running it, instead of passing on MJ\'s "does not exist" refusal', async () => {
        // #691 review: the roster runs only for roles that read Deals unfiltered (bizapps-sales#692).
        rosterRunnable(false);
        const spy = answer({ Success: true, Results: [] });

        await expect(new DealWorkspaceService().LoadRoster()).rejects.toThrow(/Board and dashboard figures are not available for your roles/);
        expect(spy).not.toHaveBeenCalled();
    });
});
