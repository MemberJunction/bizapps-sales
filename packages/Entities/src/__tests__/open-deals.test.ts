import { afterEach, describe, expect, it, vi } from 'vitest';
import type { IRunViewProvider, RunViewParams, RunViewResult, UserInfo } from '@memberjunction/core';
import { FindOpenDealsForParty } from '../open-deals.js';
import { SalesEngineBase } from '../sales-engine-base.js';

const USER = { ID: '10000000-0000-4000-8000-000000000001', Email: 'rep@example.test' } as unknown as UserInfo;
const ACCT_1 = '11111111-1111-4111-8111-111111111111';
const CONTACT_1 = '22222222-2222-4222-8222-222222222222';
const PERSON_2 = '33333333-3333-4333-8333-333333333333';
const ST_OPEN = '44444444-4444-4444-8444-444444444441';
const ST_INACTIVE_OPEN = '44444444-4444-4444-8444-444444444442';
const ST_CLOSED = '44444444-4444-4444-8444-444444444443';
const ST_UNKNOWN = '44444444-4444-4444-8444-444444444499';
const DEAL_1 = '55555555-5555-4555-8555-555555555551';
const DEAL_2 = '55555555-5555-4555-8555-555555555552';

const DEFAULT_STATUSES = [
    { ID: ST_OPEN, IsClosed: false, IsActive: true },
    { ID: ST_INACTIVE_OPEN, IsClosed: false, IsActive: false },
    { ID: ST_CLOSED, IsClosed: true, IsActive: true },
] as never[];

function stubStatuses(rows = DEFAULT_STATUSES, ready = true) {
    const ensureSpy = vi.spyOn(SalesEngineBase.Instance, 'EnsurePropertyLoaded').mockResolvedValue(ready);
    vi.spyOn(SalesEngineBase.Instance, 'DealStatusTypes', 'get').mockReturnValue(rows);
    return ensureSpy;
}

function makeProvider(handler: (params: RunViewParams[], user?: UserInfo) => Promise<RunViewResult[]>) {
    const calls: Array<{ params: RunViewParams[]; user?: UserInfo }> = [];
    const provider: IRunViewProvider = {
        RunView: vi.fn(),
        RunViews: vi.fn(async (params: RunViewParams[], user?: UserInfo) => {
            calls.push({ params, user });
            return handler(params, user);
        }),
    } as unknown as IRunViewProvider;
    return { provider, calls };
}

function ok(results: unknown[]): RunViewResult {
    return { Success: true, Results: results } as unknown as RunViewResult;
}

function makeUuid(n: number): string {
    return `66666666-6666-4666-8666-${String(n).padStart(12, '0')}`;
}

afterEach(() => {
    vi.restoreAllMocks();
});

describe('FindOpenDealsForParty', () => {
    it('fails closed with zero reads on invalid UUIDs, empty/blank party, or missing contextUser', async () => {
        const ensureSpy = stubStatuses();
        const { provider, calls } = makeProvider(async () => []);

        for (const bad of [
            { AccountID: 'not-a-uuid' },
            { SalesContactID: '123' },
            { PersonID: 'xyz' },
            {},
            { AccountID: '   ', SalesContactID: '', PersonID: null },
        ]) {
            const res = await FindOpenDealsForParty(bad, provider, USER);
            expect(res.Status).toBe('ReadFailed');
            expect('HasOpenDeal' in res).toBe(false);
        }

        const noUser = await FindOpenDealsForParty({ AccountID: ACCT_1 }, provider, undefined as unknown as UserInfo);
        expect(noUser.Status).toBe('ReadFailed');
        expect(ensureSpy).not.toHaveBeenCalled();
        expect(calls).toHaveLength(0);
    });

    it('emits exact wave-1 and wave-2 filters with IgnoreMaxRows:true and forwards contextUser', async () => {
        const ensureSpy = stubStatuses();
        const { provider, calls } = makeProvider(async (params) => {
            if (calls.length === 1) {
                return [
                    ok([]),
                    ok([{ DealID: DEAL_1, SalesContactID: CONTACT_1 }]),
                    ok([{ DealID: DEAL_2, PersonID: CONTACT_1, IsActive: true }]),
                ];
            }
            return [
                ok([
                    { ID: DEAL_1, Name: 'D1', DealStatusTypeID: ST_OPEN, AccountID: null, PrimaryContactID: null, BillingContactID: null },
                    { ID: DEAL_2, Name: 'D2', DealStatusTypeID: ST_CLOSED, AccountID: null, PrimaryContactID: null, BillingContactID: null },
                ]),
            ];
        });

        // Blank PersonID falls back to SalesContactID
        const res = await FindOpenDealsForParty({ AccountID: ACCT_1, SalesContactID: CONTACT_1, PersonID: '  ' }, provider, USER);
        expect(res.Status).toBe('Ok');
        if (res.Status !== 'Ok') return;
        expect(res.HasOpenDeal).toBe(true);
        expect(res.OpenDeals.map((d) => d.DealID)).toEqual([DEAL_1]);

        expect(ensureSpy).toHaveBeenCalledWith('_DealStatusTypes', USER, provider);
        expect(calls).toHaveLength(2);
        expect(calls[0].user).toBe(USER);
        expect(calls[1].user).toBe(USER);

        // No ad-hoc Deal Status Types query
        expect(calls[0].params.map((p) => p.EntityName)).toEqual([
            'MJ_BizApps_Sales: Deals',
            'MJ_BizApps_Sales: Deal Contact Roles',
            'MJ_BizApps_Sales: Deal Team Members',
        ]);
        expect(calls[0].params[0].ExtraFilter).toBe(
            `(AccountID = '${ACCT_1}' OR PrimaryContactID = '${CONTACT_1}' OR BillingContactID = '${CONTACT_1}') ` +
                `AND (DealStatusTypeID IS NULL OR DealStatusTypeID NOT IN ('${ST_CLOSED}'))`,
        );
        expect(calls[0].params[1].ExtraFilter).toBe(`SalesContactID = '${CONTACT_1}'`);
        expect(calls[0].params[2].ExtraFilter).toBe(`PersonID = '${CONTACT_1}' AND IsActive = 1`);
        expect(calls[0].params.every((p) => p.IgnoreMaxRows === true)).toBe(true);

        expect(calls[1].params).toHaveLength(1);
        expect(calls[1].params[0].ExtraFilter).toBe(`ID IN ('${DEAL_1}', '${DEAL_2}')`);
        expect(calls[1].params[0].IgnoreMaxRows).toBe(true);
    });

    it('matches each of the five join paths independently and deduplicates multi-path hits with merged reasons', async () => {
        stubStatuses();

        // 1. AccountID
        const p1 = makeProvider(async () => [ok([{ ID: DEAL_1, Name: 'A', DealStatusTypeID: ST_OPEN, AccountID: ACCT_1, PrimaryContactID: null, BillingContactID: null }])]);
        const r1 = await FindOpenDealsForParty({ AccountID: ACCT_1 }, p1.provider, USER);
        expect(r1).toEqual({
            Status: 'Ok',
            HasOpenDeal: true,
            OpenDeals: [expect.objectContaining({ DealID: DEAL_1, Reasons: ['AccountID'] })],
        });

        // 2. PrimaryContactID
        const p2 = makeProvider(async () => [
            ok([{ ID: DEAL_1, Name: 'P', DealStatusTypeID: ST_OPEN, AccountID: null, PrimaryContactID: CONTACT_1, BillingContactID: null }]),
            ok([]),
            ok([]),
        ]);
        const r2 = await FindOpenDealsForParty({ SalesContactID: CONTACT_1 }, p2.provider, USER);
        expect(r2.Status === 'Ok' && r2.OpenDeals[0].Reasons).toEqual(['PrimaryContactID']);

        // 3. BillingContactID
        const p3 = makeProvider(async () => [
            ok([{ ID: DEAL_1, Name: 'B', DealStatusTypeID: ST_OPEN, AccountID: null, PrimaryContactID: null, BillingContactID: CONTACT_1 }]),
            ok([]),
            ok([]),
        ]);
        const r3 = await FindOpenDealsForParty({ SalesContactID: CONTACT_1 }, p3.provider, USER);
        expect(r3.Status === 'Ok' && r3.OpenDeals[0].Reasons).toEqual(['BillingContactID']);

        // 4. DealContactRole
        let w4 = 0;
        const p4 = makeProvider(async () =>
            ++w4 === 1
                ? [ok([]), ok([{ DealID: DEAL_1, SalesContactID: CONTACT_1 }]), ok([])]
                : [ok([{ ID: DEAL_1, Name: 'R', DealStatusTypeID: ST_OPEN, AccountID: null, PrimaryContactID: null, BillingContactID: null }])],
        );
        const r4 = await FindOpenDealsForParty({ SalesContactID: CONTACT_1 }, p4.provider, USER);
        expect(r4.Status === 'Ok' && r4.OpenDeals[0].Reasons).toEqual(['DealContactRole']);

        // 5. DealTeamMember (explicit PersonID; inactive ignored)
        let w5 = 0;
        const p5 = makeProvider(async () =>
            ++w5 === 1
                ? [ok([{ DealID: DEAL_1, PersonID: PERSON_2, IsActive: true }, { DealID: DEAL_2, PersonID: PERSON_2, IsActive: false }])]
                : [ok([{ ID: DEAL_1, Name: 'T', DealStatusTypeID: ST_OPEN, AccountID: null, PrimaryContactID: null, BillingContactID: null }])],
        );
        const r5 = await FindOpenDealsForParty({ PersonID: PERSON_2 }, p5.provider, USER);
        expect(r5.Status === 'Ok' && r5.OpenDeals[0].Reasons).toEqual(['DealTeamMember']);
        expect(p5.calls[0].params).toHaveLength(1);
        expect(p5.calls[0].params[0].ExtraFilter).toBe(`PersonID = '${PERSON_2}' AND IsActive = 1`);

        // Multi-path merge (uppercase/lowercase UUID dedupe)
        const pAll = makeProvider(async () => [
            ok([{ ID: DEAL_1.toUpperCase(), Name: 'All', DealStatusTypeID: ST_OPEN, AccountID: ACCT_1, PrimaryContactID: CONTACT_1, BillingContactID: CONTACT_1 }]),
            ok([{ DealID: DEAL_1.toLowerCase(), SalesContactID: CONTACT_1 }]),
            ok([{ DealID: DEAL_1.toUpperCase(), PersonID: PERSON_2, IsActive: true }]),
        ]);
        const rAll = await FindOpenDealsForParty({ AccountID: ACCT_1, SalesContactID: CONTACT_1, PersonID: PERSON_2 }, pAll.provider, USER);
        expect(rAll.Status).toBe('Ok');
        if (rAll.Status === 'Ok') {
            expect(rAll.OpenDeals).toHaveLength(1);
            expect(rAll.OpenDeals[0].Reasons.sort()).toEqual([
                'AccountID',
                'BillingContactID',
                'DealContactRole',
                'DealTeamMember',
                'PrimaryContactID',
            ]);
        }
    });

    it('treats null, unknown, and deactivated non-closed DealStatusTypeIDs as open', async () => {
        stubStatuses();
        const { provider } = makeProvider(async () => [
            ok([
                { ID: makeUuid(1), Name: 'Null', DealStatusTypeID: null, AccountID: ACCT_1, PrimaryContactID: null, BillingContactID: null },
                { ID: makeUuid(2), Name: 'Unknown', DealStatusTypeID: ST_UNKNOWN, AccountID: ACCT_1, PrimaryContactID: null, BillingContactID: null },
                { ID: makeUuid(3), Name: 'InactiveOpen', DealStatusTypeID: ST_INACTIVE_OPEN, AccountID: ACCT_1, PrimaryContactID: null, BillingContactID: null },
            ]),
        ]);
        const res = await FindOpenDealsForParty({ AccountID: ACCT_1 }, provider, USER);
        expect(res.Status).toBe('Ok');
        if (res.Status === 'Ok') {
            expect(res.HasOpenDeal).toBe(true);
            expect(res.OpenDeals).toHaveLength(3);
        }
    });

    it('finds 1 open deal alongside 1,001 closed deals (no 1,000-row truncation) and chunks wave-2 IDs', async () => {
        stubStatuses();
        // 1,001 closed + 1 open all returned via DealContactRole (also checks wave-2 chunking at 200 -> 6 chunks)
        const roleRows = Array.from({ length: 1002 }, (_, i) => ({ DealID: makeUuid(i + 1), SalesContactID: CONTACT_1 }));
        const { provider, calls } = makeProvider(async (params) => {
            if (calls.length === 1) {
                return [ok([]), ok(roleRows), ok([])];
            }
            return params.map((q) => {
                const ids = [...(q.ExtraFilter?.matchAll(/'([0-9a-f-]+)'/gi) ?? [])].map((m) => m[1]);
                return ok(
                    ids.map((id) => ({
                        ID: id,
                        Name: id === makeUuid(1002) ? 'OpenNeedle' : 'ClosedHay',
                        DealStatusTypeID: id === makeUuid(1002) ? ST_OPEN : ST_CLOSED,
                        AccountID: ACCT_1,
                        PrimaryContactID: null,
                        BillingContactID: null,
                    })),
                );
            });
        });

        const res = await FindOpenDealsForParty({ AccountID: ACCT_1, SalesContactID: CONTACT_1 }, provider, USER);
        expect(res.Status).toBe('Ok');
        if (res.Status === 'Ok') {
            expect(res.HasOpenDeal).toBe(true);
            expect(res.OpenDeals).toHaveLength(1);
            expect(res.OpenDeals[0].DealID).toBe(makeUuid(1002));
        }
        expect(calls[1].params).toHaveLength(6); // ceil(1002 / 200)
        expect(calls[1].params.every((q) => q.IgnoreMaxRows === true)).toBe(true);
    });

    it('returns ReadFailed on status load failure, wave-1/wave-2 throw, or wave-2 short result', async () => {
        // Status load returns false
        stubStatuses(DEFAULT_STATUSES, false);
        const p0 = makeProvider(async () => []);
        expect((await FindOpenDealsForParty({ AccountID: ACCT_1 }, p0.provider, USER)).Status).toBe('ReadFailed');
        vi.restoreAllMocks();

        // Status load throws
        vi.spyOn(SalesEngineBase.Instance, 'EnsurePropertyLoaded').mockRejectedValue(new Error('boom'));
        expect((await FindOpenDealsForParty({ AccountID: ACCT_1 }, p0.provider, USER)).Status).toBe('ReadFailed');
        vi.restoreAllMocks();

        // Wave 2 throws
        stubStatuses();
        const pThrow = makeProvider(async () => {
            if (pThrow.calls.length === 1) return [ok([]), ok([{ DealID: DEAL_1, SalesContactID: CONTACT_1 }]), ok([])];
            throw new Error('network down');
        });
        expect((await FindOpenDealsForParty({ SalesContactID: CONTACT_1 }, pThrow.provider, USER)).Status).toBe('ReadFailed');

        // Wave 2 short result (missing DEAL_2)
        const pShort = makeProvider(async () => {
            if (pShort.calls.length === 1) {
                return [ok([]), ok([{ DealID: DEAL_1, SalesContactID: CONTACT_1 }, { DealID: DEAL_2, SalesContactID: CONTACT_1 }]), ok([])];
            }
            return [ok([{ ID: DEAL_1, Name: 'OnlyOne', DealStatusTypeID: ST_OPEN, AccountID: null, PrimaryContactID: null, BillingContactID: null }])];
        });
        const rShort = await FindOpenDealsForParty({ SalesContactID: CONTACT_1 }, pShort.provider, USER);
        expect(rShort.Status).toBe('ReadFailed');
        if (rShort.Status === 'ReadFailed') {
            expect(rShort.ErrorMessage).toContain(DEAL_2);
        }
    });
});
