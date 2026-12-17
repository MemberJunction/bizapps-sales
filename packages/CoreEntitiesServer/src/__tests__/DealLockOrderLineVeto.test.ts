import { afterEach, describe, expect, it, vi } from 'vitest';

/**
 * SALES' ANSWER TO ORDERS' QUESTION (golive#206 item 1).
 *
 * These drive the real `DealLockOrderLineVeto` against a stubbed `RunView`, so the lookup chain, the
 * flag reading and the failure behaviour are all exercised for real. Only the database is replaced.
 *
 * `RunView` is stubbed at the module boundary because the class constructs its own, the way the other
 * non-entity services in this package do. The stub records every query, which is what makes the
 * round-trip assertions possible — the cost of asking per line is a property worth pinning, not an
 * implementation detail.
 */
const runView = vi.fn();
/** The provider each `RunView` was constructed with, in order: which connection each read ran on. */
const constructedWith: unknown[] = [];
vi.mock('@memberjunction/core', async (importOriginal) => {
    const actual = await importOriginal<typeof import('@memberjunction/core')>();
    return {
        ...actual,
        LogError: () => undefined,
        RunView: class {
            public RunView = runView;
            constructor(provider?: unknown) {
                constructedWith.push(provider);
            }
        },
    };
});

const { DealLockOrderLineVeto, DealLockRefusal, DealLockRefusalUnreadable, DealAbsentStatusLockRefusal } = await import('../DealLockOrderLineVeto.js');
const { Metadata } = await import('@memberjunction/core');

/** Whether the caller may read Deals, as `EntityInfo.GetUserPermisions` would answer. */
let callerCanRead = true;
const entityByName = vi.spyOn(Metadata.prototype, 'EntityByName').mockImplementation(
    () => ({ GetUserPermisions: () => ({ CanRead: callerCanRead }) }) as never,
);
const { UserCache } = await import('@memberjunction/generic-database-provider');
const { RunWhileDeletingDealOrder } = await import('../deal-delete-scope.js');

const ORDER = 'b1c2d3e4-0000-4000-8000-000000000001';
const DEAL = 'b1c2d3e4-0000-4000-8000-000000000002';
const STATUS = 'b1c2d3e4-0000-4000-8000-000000000003';
const USER = { ID: 'user-1' } as never;

afterEach(() => {
    runView.mockReset();
    constructedWith.length = 0;
    callerCanRead = true;
});

/** Queue the two reads the veto makes: the deal behind the order, then that status' flag. */
function answers(opts: { deal?: { ID: string; DealStatusTypeID: string | null } | null; locks?: boolean }) {
    runView.mockImplementation(async ({ EntityName }: { EntityName: string }) => {
        if (EntityName === 'MJ_BizApps_Sales: Deals') {
            return { Success: true, Results: opts.deal === null ? [] : [opts.deal ?? { ID: DEAL, DealStatusTypeID: STATUS }] };
        }
        return { Success: true, Results: opts.locks === undefined ? [] : [{ LocksDeal: opts.locks }] };
    });
}

const ctx = (kind: 'create' | 'update' | 'delete' = 'update') => ({
    OrderHeaderID: ORDER,
    OrderLineID: null,
    Kind: kind,
    ContextUser: USER,
});

describe('a closed deal refuses edits to its order lines', () => {
    it('refuses when the status carries the lock flag', async () => {
        answers({ locks: true });
        const refusal = await new DealLockOrderLineVeto().MayEdit(ctx());
        expect(refusal).toBe('This deal is closed. Set the status back to Open before changing what was sold.');
    });

    it('names the gesture, because the seam passes it', async () => {
        answers({ locks: true });
        const v = new DealLockOrderLineVeto();
        expect(await v.MayEdit(ctx('create'))).toMatch(/before adding a product/);
        expect(await v.MayEdit(ctx('delete'))).toMatch(/before removing a product/);
    });

    it('reads the FLAG, never the status name', async () => {
        answers({ locks: true });
        await new DealLockOrderLineVeto().MayEdit(ctx());
        const statusQuery = runView.mock.calls.find(
            ([p]) => p.EntityName === 'MJ_BizApps_Sales: Deal Status Types',
        )?.[0];
        // "Won" and "Lost" and "Abandoned" all lock, and a deployment may add another. A rule that
        // matched names would quietly stop covering it.
        expect(statusQuery?.Fields, 'the lock is a flag on the status row').toContain('LocksDeal');
    });
});

describe('an open deal, and orders Sales has no claim on', () => {
    it('allows the edit when the status does not lock', async () => {
        answers({ locks: false });
        expect(await new DealLockOrderLineVeto().MayEdit(ctx())).toBeNull();
    });

    it('allows it when no deal owns the order at all', async () => {
        // Orders exist without deals. Saying "not mine" is not the same as approving anything.
        answers({ deal: null });
        expect(await new DealLockOrderLineVeto().MayEdit(ctx())).toBeNull();
    });

    it('allows it when the deal has no status to read', async () => {
        answers({ deal: { ID: DEAL, DealStatusTypeID: null } });
        expect(await new DealLockOrderLineVeto().MayEdit(ctx())).toBeNull();
    });

});

describe('a deal whose status row is missing (#401)', () => {
    it('refuses, because the header lock treats that deal as closed', async () => {
        // The deal points at a status that does not exist. The header is frozen in that state, so its
        // lines must be too, or the products change through Orders while the rest of the deal cannot.
        answers({ locks: undefined });
        expect(await new DealLockOrderLineVeto().MayEdit(ctx())).toBe(DealAbsentStatusLockRefusal('update'));
    });

    it('names the repair the header names: an open status, not "back to Open"', async () => {
        answers({ locks: undefined });
        const v = new DealLockOrderLineVeto();
        expect(await v.MayEdit(ctx('create'))).toMatch(/could not be found.*open one before adding a product/);
        expect(await v.MayEdit(ctx('delete'))).toMatch(/open one before removing a product/);
    });
});

describe('a lookup that cannot answer is not an approval', () => {
    it('THROWS when the deal read fails, so the seam turns it into a refusal', async () => {
        runView.mockResolvedValue({ Success: false, ErrorMessage: 'connection reset' });
        await expect(new DealLockOrderLineVeto().MayEdit(ctx())).rejects.toThrow(/could not be read/);
    });

    it('THROWS when the status read fails', async () => {
        runView.mockImplementation(async ({ EntityName }: { EntityName: string }) =>
            EntityName === 'MJ_BizApps_Sales: Deals'
                ? { Success: true, Results: [{ ID: DEAL, DealStatusTypeID: STATUS }] }
                : { Success: false, ErrorMessage: 'connection reset' },
        );
        await expect(new DealLockOrderLineVeto().MayEdit(ctx())).rejects.toThrow(/status could not be read/);
    });

    it('refuses an id that is not a usable record id, rather than building a filter from it', async () => {
        answers({ locks: true });
        await expect(
            new DealLockOrderLineVeto().MayEdit({ ...ctx(), OrderHeaderID: "x' OR '1'='1" }),
        ).rejects.toThrow(/not a usable record id/);
        expect(runView, 'nothing should have been queried').not.toHaveBeenCalled();
    });
});

describe('nothing is remembered, and that is the point', () => {
    it('re-reads the STATUS every time, so a deal that closes mid-session starts refusing', async () => {
        const v = new DealLockOrderLineVeto();
        answers({ locks: false });
        expect(await v.MayEdit(ctx()), 'open to begin with').toBeNull();

        // The same order, after the deal closed. A memo of the verdict would still say null here,
        // which is the dangerous direction: edits to a just-closed deal would keep going through.
        answers({ locks: true });
        expect(await v.MayEdit(ctx()), 'and refuses once it closes').toMatch(/This deal is closed/);
    });

    it('costs two reads per line, every line', async () => {
        // Orders asks ONCE PER LINE, so this is the real cost: a fifty-line save is a hundred round
        // trips. Pinned deliberately. An "optimisation" that makes it cheaper by remembering a
        // verdict would break the test above, which is the point -- that memo is the unsafe one.
        const v = new DealLockOrderLineVeto();
        answers({ locks: true });

        await v.MayEdit(ctx());
        expect(runView, 'the deal, then its status').toHaveBeenCalledTimes(2);

        runView.mockClear();
        await v.MayEdit(ctx());
        await v.MayEdit(ctx());
        expect(runView, 'and the same again for each further line').toHaveBeenCalledTimes(4);
    });
});

describe('the refusal wording', () => {
    it('opens with the sentence the rest of the lock already uses', () => {
        // The deal form's field refusal and the workspace's Add hint both begin this way (golive#207),
        // so a rep meets one voice across three screens rather than three descriptions of one rule.
        for (const kind of ['create', 'update', 'delete'] as const) {
            expect(DealLockRefusal(kind)).toMatch(/^This deal is closed\. Set the status back to Open before /);
        }
    });
});

/**
 * #423: the edit check read Deals as the caller, so a role that may edit order lines but cannot read
 * Deals had every edit refused. It reads as the system user when the cache holds one.
 */
describe('the user the deal is read as', () => {
    it('is the system user when the cache holds one', async () => {
        const system = { ID: 'system' } as never;
        const spy = vi.spyOn(UserCache.Instance, 'GetSystemUser').mockReturnValue(system);
        try {
            answers({ locks: false });
            expect(await new DealLockOrderLineVeto().MayEdit(ctx())).toBeNull();
            expect(runView.mock.calls.length).toBe(2);
            for (const call of runView.mock.calls) expect(call[1]).toBe(system);
        } finally {
            spy.mockRestore();
        }
    });

    it('is the caller when no system user is cached', async () => {
        answers({ locks: false });
        await new DealLockOrderLineVeto().MayEdit(ctx());
        for (const call of runView.mock.calls) expect(call[1]).toBe(USER);
    });
});

/** #423: the read runs as the system user, so a caller who cannot read Deals is told no deal field. */
describe('the refusal for a caller who cannot read Deals', () => {
    it('keeps the ordinary wording for a caller who can', async () => {
        answers({ locks: true });
        expect(await new DealLockOrderLineVeto().MayEdit(ctx())).toBe(DealLockRefusal('update'));
        expect(entityByName).toHaveBeenCalledWith('MJ_BizApps_Sales: Deals');
    });

    it('omits the deal and the status control for a caller who cannot', async () => {
        callerCanRead = false;
        answers({ deal: { ID: DEAL, DealStatusTypeID: STATUS }, locks: true });
        const refusal = await new DealLockOrderLineVeto().MayEdit(ctx());
        expect(refusal).toBe(DealLockRefusalUnreadable());
        expect(refusal).not.toContain(DEAL);
        expect(refusal).not.toContain('Set the status');
    });

    it('omits the status repair too when the status row is missing (#401)', async () => {
        callerCanRead = false;
        answers({ deal: { ID: DEAL, DealStatusTypeID: STATUS }, locks: undefined });
        expect(await new DealLockOrderLineVeto().MayEdit(ctx())).toBe(DealLockRefusalUnreadable());
    });
});

/**
 * THE READ RUNS ON THE CALLER'S CONNECTION WHEN THE SEAM SAYS WHICH ONE IT IS.
 *
 * Production, December 2026: deleting an open deal with a draft order hung for 30 seconds, CloudFront
 * answered 504, and nothing was deleted. `DealEntityServer.Delete` deletes the deal row inside a
 * transaction and then deletes the order, whose line deletes ask this veto. A `new RunView()` with no
 * provider reads on the global provider's pool -- a different connection -- and with
 * READ_COMMITTED_SNAPSHOT off it waits on the deleted deal row's lock until the request timeout. The
 * transaction waits on the read; SQL Server sees no deadlock, only a blocked session.
 */
describe('the connection the deal is read on', () => {
    it('is the provider the seam passes, for both reads', async () => {
        const provider = { name: 'the caller transaction provider' };
        answers({ locks: false });
        expect(await new DealLockOrderLineVeto().MayEdit({ ...ctx(), Provider: provider as never })).toBeNull();
        expect(constructedWith, 'one RunView, on the caller provider').toEqual([provider]);
        expect(runView, 'and both reads go through it: the deal, then its status').toHaveBeenCalledTimes(2);
    });

    it('is the default provider when the seam passes none (an orders release without the field)', async () => {
        answers({ locks: false });
        await new DealLockOrderLineVeto().MayEdit(ctx());
        expect(constructedWith).toEqual([undefined]);
    });

    it('is the default provider when the seam passes null', async () => {
        answers({ locks: false });
        await new DealLockOrderLineVeto().MayEdit({ ...ctx(), Provider: null });
        expect(constructedWith).toEqual([undefined]);
    });
});

/**
 * WHILE A DEAL DELETES ITS OWN ORDER, THE VETO HAS NOTHING TO GUARD.
 *
 * `DealEntityServer.Delete` refuses a deal that is closed, was ever closed, or whose order has booked,
 * BEFORE it deletes anything, and the deal row is gone by the time the order's lines are removed. The
 * veto's question -- is a closed deal holding these lines? -- has already been answered "no" by the
 * delete, so it answers without a read. That makes the delete work whatever orders release the host
 * runs, including one that passes no provider.
 */
describe('an order whose deal this delete is removing', () => {
    it('allows the line delete without reading anything', async () => {
        answers({ locks: true });
        const verdict = await RunWhileDeletingDealOrder(ORDER, () => new DealLockOrderLineVeto().MayEdit(ctx('delete')));
        expect(verdict).toBeNull();
        expect(runView, 'no read, so nothing can wait on the deleted deal row').not.toHaveBeenCalled();
    });

    it('still checks a different order inside the same delete', async () => {
        answers({ locks: true });
        const other = 'b1c2d3e4-0000-4000-8000-000000000009';
        const verdict = await RunWhileDeletingDealOrder(ORDER, () =>
            new DealLockOrderLineVeto().MayEdit({ ...ctx('delete'), OrderHeaderID: other }),
        );
        expect(verdict).toBe(DealLockRefusal('delete'));
    });

    it('still checks an edit that is not a delete', async () => {
        answers({ locks: true });
        const verdict = await RunWhileDeletingDealOrder(ORDER, () => new DealLockOrderLineVeto().MayEdit(ctx('update')));
        expect(verdict).toBe(DealLockRefusal('update'));
    });

    it('still checks the same order once the delete has returned', async () => {
        answers({ locks: true });
        await RunWhileDeletingDealOrder(ORDER, async () => null);
        expect(await new DealLockOrderLineVeto().MayEdit(ctx('delete'))).toBe(DealLockRefusal('delete'));
    });

    it('does not reach a concurrent request for the same order that is not part of the delete', async () => {
        // The scope follows the delete's own async chain, not the process: another user editing the
        // same order's lines while the delete runs is still asked about, and refused if the deal locks.
        answers({ locks: true });
        let release: () => void = () => undefined;
        const held = new Promise<void>((resolve) => { release = resolve; });
        const inside = RunWhileDeletingDealOrder(ORDER, async () => {
            await held;
            return new DealLockOrderLineVeto().MayEdit(ctx('delete'));
        });
        const outside = new DealLockOrderLineVeto().MayEdit(ctx('delete'));
        release();
        expect(await outside, 'the concurrent request').toBe(DealLockRefusal('delete'));
        expect(await inside, 'the delete itself').toBeNull();
    });

    it('matches the order id whatever its case', async () => {
        answers({ locks: true });
        const verdict = await RunWhileDeletingDealOrder(ORDER.toUpperCase(), () => new DealLockOrderLineVeto().MayEdit(ctx('delete')));
        expect(verdict).toBeNull();
    });
});
