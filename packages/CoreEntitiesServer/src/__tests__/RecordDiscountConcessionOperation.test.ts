import { afterEach, describe, expect, it, vi } from 'vitest';
import type { IMetadataProvider, UserInfo } from '@memberjunction/core';
import type { SalesRecordDiscountConcessionInput, SalesRecordDiscountConcessionOutput } from '@mj-biz-apps/sales-entities';

vi.mock('../orders-availability.js', () => ({ OrdersIsInstalled: vi.fn(() => true) }));

import { OrdersIsInstalled } from '../orders-availability.js';
import { CONCESSION_REFUSED_WITHOUT_REASON } from '@mj-biz-apps/sales-entities';
import { RecordDiscountConcessionOperation } from '../RecordDiscountConcessionOperation.js';

/**
 * `Sales.RecordDiscountConcession` creates the concession on the server so orders' subclass fills and
 * decides it (golive#340), and hands back orders' own refusal instead of an empty message.
 */
type Harness = {
    InternalExecute(
        input: SalesRecordDiscountConcessionInput,
        provider: IMetadataProvider,
        user: UserInfo,
    ): Promise<SalesRecordDiscountConcessionOutput>;
};

const LINE = 'aaaaaaaa-0000-4000-8000-000000000001';
const USER = { ID: 'user-1' } as UserInfo;

function concession(saved: boolean, decidedBy: string | null, completeMessage = '') {
    return {
        ID: 'concession-1',
        NewRecord: vi.fn(),
        Save: vi.fn(async () => saved),
        DecidedByUserID: decidedBy,
        LatestResult: { CompleteMessage: completeMessage },
    } as Record<string, unknown>;
}

/** An earlier concession on the line; `withdrawable` is what orders answers when it is set to Withdrawn. */
function earlier(id: string, withdrawable: boolean, log: string[]) {
    const row = {
        ID: id,
        Status: 'Approved',
        Save: vi.fn(async () => {
            log.push(`withdraw ${id} (${row.Status})`);
            return withdrawable;
        }),
        LatestResult: {
            CompleteMessage: withdrawable ? '' : 'This concession was approved on an order that is confirmed, so it cannot be withdrawn.',
        },
    };
    return row;
}

function providerReturning(entity: Record<string, unknown>, existing: Array<Record<string, unknown>> = [], log: string[] = []) {
    const save = entity.Save as () => Promise<boolean>;
    entity.Save = vi.fn(async () => {
        log.push('save new');
        return save();
    });
    const get = vi.fn(async () => entity);
    const runView = vi.fn(async () => ({ Success: true, Results: existing }));
    const begin = vi.fn(async () => log.push('begin'));
    const commit = vi.fn(async () => log.push('commit'));
    const rollback = vi.fn(async () => log.push('rollback'));
    const provider = {
        GetEntityObject: get,
        RunView: runView,
        BeginTransaction: begin,
        CommitTransaction: commit,
        RollbackTransaction: rollback,
    } as unknown as IMetadataProvider;
    return { provider, get, runView, commit, rollback, log };
}

function run(input: Partial<SalesRecordDiscountConcessionInput>, provider: IMetadataProvider) {
    const op = new RecordDiscountConcessionOperation() as unknown as Harness;
    return op.InternalExecute(
        { OrderLineID: LINE, ReasonCategory: 'Retention', Reason: 'keep the account', ...input },
        provider,
        USER,
    );
}

afterEach(() => vi.mocked(OrdersIsInstalled).mockReturnValue(true));

describe('Sales.RecordDiscountConcession', () => {
    it('creates a Price concession on the line as the calling user, with the trimmed reason', async () => {
        const entity = concession(true, 'user-1');
        const { provider, get } = providerReturning(entity);
        const out = await run({ Reason: '  keep the account ' }, provider);

        expect(get).toHaveBeenCalledWith('MJ_BizApps_Orders: Order Concessions', USER);
        expect(entity).toMatchObject({ OrderLineID: LINE, DeliveryForm: 'Price', ReasonCategory: 'Retention', Reason: 'keep the account' });
        expect(out).toEqual({ Success: true, ConcessionID: 'concession-1', AwaitingApproval: false, Message: null });
    });

    it('reports a concession orders left undecided as awaiting approval', async () => {
        const { provider } = providerReturning(concession(true, null));
        expect(await run({}, provider)).toMatchObject({ Success: true, AwaitingApproval: true });
    });

    it('returns orders\' refusal, including reasons carried only in the result\'s errors', async () => {
        const { provider } = providerReturning(concession(false, null, 'OrderHeaderID cannot be null'));
        expect(await run({}, provider)).toEqual({
            Success: false,
            AwaitingApproval: false,
            ConcessionID: null,
            Message: 'OrderHeaderID cannot be null',
        });
    });

    it('falls back to a fixed message only when orders gives no text at all', async () => {
        const { provider } = providerReturning(concession(false, null, '   '));
        expect(await run({}, provider)).toMatchObject({ Success: false, Message: CONCESSION_REFUSED_WITHOUT_REASON });
    });

    it('refuses a blank reason, a missing line or a missing category without creating anything', async () => {
        const { provider, get } = providerReturning(concession(true, null));
        expect(await run({ Reason: '  ' }, provider)).toMatchObject({ Success: false });
        expect(await run({ OrderLineID: '' }, provider)).toMatchObject({ Success: false });
        expect(await run({ ReasonCategory: '' }, provider)).toMatchObject({ Success: false });
        expect(get).not.toHaveBeenCalled();
    });

    it('refuses a line ID that is not a UUID before reading or withdrawing anything', async () => {
        const { provider, get, runView } = providerReturning(concession(true, null));
        expect(await run({ OrderLineID: "x' OR '1'='1" }, provider)).toMatchObject({ Success: false });
        expect(runView).not.toHaveBeenCalled();
        expect(get).not.toHaveBeenCalled();
    });

    it('refuses on a host without orders', async () => {
        vi.mocked(OrdersIsInstalled).mockReturnValue(false);
        const { provider, get } = providerReturning(concession(true, null));
        expect(await run({}, provider)).toMatchObject({ Success: false });
        expect(get).not.toHaveBeenCalled();
    });

    it('turns a thrown save into a refusal with its message', async () => {
        const entity = concession(true, null);
        entity.Save = vi.fn(async () => {
            throw new Error('connection reset');
        });
        const { provider, rollback } = providerReturning(entity);
        expect(await run({}, provider)).toMatchObject({ Success: false, Message: 'connection reset' });
        expect(rollback).toHaveBeenCalled();
    });

    describe('a raised discount on a line that already has a concession', () => {
        it('withdraws the earlier one (status Withdrawn, not deleted) before recording, in one committed transaction', async () => {
            const log: string[] = [];
            const { provider, runView } = providerReturning(concession(true, null), [earlier('A', true, log)], log);
            expect(await run({}, provider)).toMatchObject({ Success: true });
            expect(log).toEqual(['begin', 'withdraw A (Withdrawn)', 'save new', 'commit']);
            expect(runView).toHaveBeenCalledWith(
                expect.objectContaining({
                    EntityName: 'MJ_BizApps_Orders: Order Concessions',
                    ExtraFilter:
                        `OrderLineID = '${LINE}' AND DeliveryForm IN ('Price', 'Scope') AND SubscriptionTermID IS NULL ` +
                        `AND Status IN ('Pending', 'Approved')`,
                    ResultType: 'entity_object',
                }),
                USER,
            );
        });

        it('refuses the recording and rolls back when orders will not withdraw an earlier one, giving orders\' reason', async () => {
            const log: string[] = [];
            const entity = concession(true, 'user-1');
            const { provider, commit } = providerReturning(entity, [earlier('B', true, log), earlier('confirmed', false, log)], log);
            const out = await run({}, provider);
            expect(out).toMatchObject({ Success: false, ConcessionID: null });
            expect(out.Message).toContain('order that is confirmed');
            expect(log).toEqual(['begin', 'withdraw B (Withdrawn)', 'withdraw confirmed (Withdrawn)', 'rollback']);
            expect(commit).not.toHaveBeenCalled();
        });

        it('rolls the withdrawal back when orders refuses the new one', async () => {
            const log: string[] = [];
            const { provider, commit } = providerReturning(concession(false, null, 'no tier'), [earlier('A', true, log)], log);
            expect(await run({}, provider)).toMatchObject({ Success: false, Message: 'no tier' });
            expect(log).toEqual(['begin', 'withdraw A (Withdrawn)', 'save new', 'rollback']);
            expect(commit).not.toHaveBeenCalled();
        });

        it('records nothing when the earlier concessions cannot be read', async () => {
            const entity = concession(true, null);
            const { provider, runView, rollback } = providerReturning(entity);
            runView.mockResolvedValueOnce({ Success: false, Results: [], ErrorMessage: 'timeout' } as never);
            expect(await run({}, provider)).toMatchObject({ Success: false });
            expect(entity.Save).not.toHaveBeenCalled();
            expect(rollback).toHaveBeenCalled();
        });

        it('stamps a client-generated ConcessionID onto a newly created concession (#512)', async () => {
            const clientID = 'cccccccc-0000-4000-8000-000000000001';
            const entity = concession(true, null);
            const { provider } = providerReturning(entity);
            const out = await run({ ConcessionID: clientID }, provider);

            expect(entity.ID).toBe(clientID);
            expect(out).toEqual({
                Success: true,
                ConcessionID: clientID,
                AwaitingApproval: true,
                Message: null,
            });
        });

        it('returns the existing concession without withdrawing or recreating on a retry with the same ConcessionID (#512)', async () => {
            const clientID = 'cccccccc-0000-4000-8000-000000000001';
            const log: string[] = [];
            const alreadyRecorded = {
                ...earlier(clientID, true, log),
                DecidedByUserID: null,
            };
            const entity = concession(true, null);
            const { provider, get } = providerReturning(entity, [alreadyRecorded], log);

            const out = await run({ ConcessionID: clientID.toUpperCase() }, provider);

            expect(out).toEqual({
                Success: true,
                ConcessionID: clientID,
                AwaitingApproval: true,
                Message: null,
            });
            expect(log).toEqual(['begin', 'commit']);
            expect(alreadyRecorded.Save).not.toHaveBeenCalled();
            expect(get).not.toHaveBeenCalled();
        });

        it('finds an already-withdrawn or rejected retry row by ConcessionID instead of re-inserting it', async () => {
            const clientID = 'cccccccc-0000-4000-8000-000000000002';
            const log: string[] = [];
            const alreadyWithdrawn = {
                ...earlier(clientID, true, log),
                Status: 'Withdrawn',
                DecidedByUserID: null,
                WithdrawnAt: new Date('2026-11-20T00:00:00Z'),
            };
            const entity = concession(true, null);
            const { provider, runView, get } = providerReturning(entity, [alreadyWithdrawn], log);

            const out = await run({ ConcessionID: clientID }, provider);

            expect(runView).toHaveBeenCalledWith(
                expect.objectContaining({
                    ExtraFilter:
                        `OrderLineID = '${LINE}' AND DeliveryForm IN ('Price', 'Scope') AND SubscriptionTermID IS NULL ` +
                        `AND (Status IN ('Pending', 'Approved') OR ID = '${clientID}')`,
                }),
                USER,
            );
            expect(out).toEqual({
                Success: true,
                ConcessionID: clientID,
                AwaitingApproval: false,
                Message: null,
            });
            expect(log).toEqual(['begin', 'commit']);
            expect(alreadyWithdrawn.Save).not.toHaveBeenCalled();
            expect(get).not.toHaveBeenCalled();
        });

        it('refuses a malformed ConcessionID before opening a transaction (#512)', async () => {
            const { provider, runView, get } = providerReturning(concession(true, null));
            const out = await run({ ConcessionID: 'not-a-uuid' }, provider);

            expect(out).toMatchObject({
                Success: false,
                Message: 'A discount concession needs a valid concession ID.',
            });
            expect(runView).not.toHaveBeenCalled();
            expect(get).not.toHaveBeenCalled();
        });
    });
});
