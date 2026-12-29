import { describe, expect, it } from 'vitest';
import { BusinessTimeZoneEngine } from '@mj-biz-apps/common-entities';
import { DealEntityServer } from '../DealEntityServer.js';

/**
 * Pins the server-side close-date correction role gate, date validation, reason audit trail,
 * and refusal when the append-only DealStageEvent cannot be written (golive#515, #571).
 */

type Harness = {
    planCloseDateCorrection(): Promise<{
        Refusal: string | null;
        PriorDay: string | null;
        NewDay: string | null;
        IsWon: boolean;
    } | null>;
    recordCloseDateCorrection(plan: {
        PriorDay: string | null;
        NewDay: string | null;
        IsWon: boolean;
    }): Promise<void>;
    BeginCloseDateCorrection<T>(reason: string, body: () => Promise<T>): Promise<T>;
    LastStageEventID: string | null;
};

function makeDeal(opts: {
    roles?: string[];
    actualCloseDate?: Date | string | null;
    priorCloseDate?: Date | string | null;
    locksDeal?: boolean;
    isWon?: boolean;
    eventSaveResult?: boolean;
    eventSaveError?: string;
}) {
    const savedEvents: Record<string, unknown>[] = [];
    const instance = Object.create(DealEntityServer.prototype) as Harness;

    const fields: Record<string, { Value: unknown; OldValue: unknown; Dirty: boolean }> = {
        ActualCloseDate: {
            Value: opts.actualCloseDate ?? '2026-12-10',
            OldValue: opts.priorCloseDate ?? '2026-12-01',
            Dirty: true,
        },
        DealStatusTypeID: {
            Value: 'status-won',
            OldValue: 'status-won',
            Dirty: false,
        },
    };

    Object.defineProperty(instance, 'ID', { value: 'deal-1', configurable: true });
    Object.defineProperty(instance, 'IsSaved', { value: true, configurable: true });
    Object.defineProperty(instance, 'CompanyID', { value: null, configurable: true });
    Object.defineProperty(instance, 'PipelineStageID', { value: 'stage-won', configurable: true });
    Object.defineProperty(instance, 'DealStatusTypeID', { value: 'status-won', configurable: true });
    Object.defineProperty(instance, 'Amount', { value: 5000, configurable: true });
    Object.defineProperty(instance, 'Probability', { value: 100, configurable: true });
    Object.defineProperty(instance, 'OrderID', { value: null, configurable: true });
    Object.defineProperty(instance, 'ActualCloseDate', {
        get: () => fields.ActualCloseDate.Value,
        configurable: true,
    });
    Object.defineProperty(instance, 'Fields', { value: Object.values(fields), configurable: true });
    Object.defineProperty(instance, 'GetFieldByName', {
        value: (name: string) => fields[name],
        configurable: true,
    });
    Object.defineProperty(instance, 'callerSuppliedValue', {
        value: () => true,
        configurable: true,
    });
    Object.defineProperty(instance, 'readStatusLockFlags', {
        value: async () => ({
            LocksDeal: opts.locksDeal ?? true,
            IsWon: opts.isWon ?? true,
            IsLost: false,
        }),
        configurable: true,
    });
    Object.defineProperty(instance, 'ContextCurrentUser', {
        value: {
            ID: 'user-1',
            UserRoles: (opts.roles ?? []).map((Role) => ({ Role })),
        },
        configurable: true,
    });
    Object.defineProperty(instance, 'ProviderToUse', {
        value: {
            GetEntityObject: async () => {
                const ev: Record<string, unknown> = {
                    ID: 'event-123',
                    NewRecord: () => undefined,
                    LatestResult: opts.eventSaveResult === false ? { CompleteMessage: opts.eventSaveError ?? 'DB refused' } : null,
                    Save: async () => {
                        savedEvents.push({ ...ev });
                        return opts.eventSaveResult ?? true;
                    },
                };
                return ev;
            },
        },
        configurable: true,
    });

    // Ensure BusinessTimeZoneEngine.Instance.Config is a no-op in unit tests.
    BusinessTimeZoneEngine.Instance.Config = async () => undefined;

    return { instance, savedEvents };
}

describe('DealEntityServer close-date correction', () => {
    it('refuses non-authorized roles on a closed deal', async () => {
        const { instance } = makeDeal({ roles: ['Sales User'], actualCloseDate: '2026-12-10' });
        const plan = await instance.planCloseDateCorrection();
        expect(plan?.Refusal).toMatch(/Sales Admin or Finance/i);
    });

    it('allows Sales Admin and Finance roles with a valid non-future date', async () => {
        for (const role of ['Sales Admin', 'Finance']) {
            const { instance } = makeDeal({ roles: [role], actualCloseDate: '2026-12-10', priorCloseDate: '2026-12-01' });
            const plan = await instance.planCloseDateCorrection();
            expect(plan?.Refusal).toBeNull();
            expect(plan?.PriorDay).toBe('2026-12-01');
            expect(plan?.NewDay).toBe('2026-12-10');
        }
    });

    it('refuses a future close date even for Sales Admin', async () => {
        const { instance } = makeDeal({ roles: ['Sales Admin'], actualCloseDate: '2099-01-01' });
        const plan = await instance.planCloseDateCorrection();
        expect(plan?.Refusal).toMatch(/future/i);
    });

    it('records the correction reason in DealStageEvent.Notes when run via BeginCloseDateCorrection', async () => {
        const { instance, savedEvents } = makeDeal({ roles: ['Sales Admin'] });
        await instance.BeginCloseDateCorrection('Signed PDF arrived with earlier date', async () => {
            await instance.recordCloseDateCorrection({ PriorDay: '2026-12-01', NewDay: '2026-11-30', IsWon: false });
        });
        expect(savedEvents).toHaveLength(1);
        expect(savedEvents[0].Notes).toBe(
            'Close date corrected from 2026-12-01 to 2026-11-30. Reason: Signed PDF arrived with earlier date',
        );
        expect(instance.LastStageEventID).toBe('event-123');
    });

    it('throws when the DealStageEvent audit row fails to save so the correction cannot land unaudited', async () => {
        const { instance } = makeDeal({
            roles: ['Sales Admin'],
            eventSaveResult: false,
            eventSaveError: 'permission denied',
        });
        await expect(
            instance.BeginCloseDateCorrection('Audit test', () =>
                instance.recordCloseDateCorrection({ PriorDay: '2026-12-01', NewDay: '2026-11-30', IsWon: false }),
            ),
        ).rejects.toThrow(/permission denied/);
    });
});
