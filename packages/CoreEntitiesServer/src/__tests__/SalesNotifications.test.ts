/**
 * Wave 4A Unified Inbox notification coverage for BizApps Sales:
 *   1. Metadata verification (`metadata/notification-types/` + `metadata/.mj-sync.json`)
 *   2. `Sales: Deal Assigned / Closed` on `DealTeamMemberEntityServer.Save()` (new/reassigned rep, self-exclusion)
 *   3. `Sales: Deal Assigned / Closed` on `DealEntityServer.NotifyDealClosed()` (Won/Lost team fanout, dedupe, self-exclusion)
 *   4. `Sales: Won Deal Missing Order` via `NotifyWonDealsMissingOrders` (deal owner + Sales Ops fanout & dedupe)
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { Metadata, type IRunViewProvider, type RunViewParams, type UserInfo } from '@memberjunction/core';
import { NotificationEngine } from '@memberjunction/notifications';

import { DealEntityServer } from '../DealEntityServer.js';
import { DealTeamMemberEntityServer } from '../DealTeamMemberEntityServer.js';
import {
    NotifyWonDealsMissingOrders,
    SALES_APPLICATION_ID,
    SALES_NOTIFICATION_TYPES,
    type ExtendedSendNotificationParams,
    type WonDealMissingOrderAlert,
} from '../notifications/sales-notifications.js';

const REPO_ROOT = fileURLToPath(new URL('../../../../', import.meta.url));
const DEAL_A = 'dddddddd-0000-4000-8000-00000000000a';
const ACTOR = { ID: '11111111-0000-4000-8000-000000000001', Name: 'Actor User' } as unknown as UserInfo;
const REP_USER = '22222222-0000-4000-8000-000000000002';
const TEAM_USER = '33333333-0000-4000-8000-000000000003';
const OPS_USER = '44444444-0000-4000-8000-000000000004';
const EMP_ACTOR = 'eeeeeeee-0000-4000-8000-000000000001';
const EMP_REP = 'eeeeeeee-0000-4000-8000-000000000002';
const EMP_TEAM = 'eeeeeeee-0000-4000-8000-000000000003';

function stubNotificationEngine() {
    vi.spyOn(Metadata.prototype, 'Applications', 'get').mockReturnValue([
        { ID: SALES_APPLICATION_ID, Name: 'Sales' },
    ] as never);
    const config = vi.spyOn(NotificationEngine.Instance, 'Config').mockResolvedValue(undefined);
    const send = vi.spyOn(NotificationEngine.Instance, 'SendNotification').mockResolvedValue({
        success: true,
        inAppNotificationId: 'notif-1',
        deliveryChannels: { inApp: true, email: false, sms: false },
    });
    return { config, send };
}

describe('MJ: User Notification Types metadata', () => {
    it('defines all three Sales notification types with required Unified Inbox defaults and sync ordering', () => {
        const rootSync = JSON.parse(readFileSync(`${REPO_ROOT}metadata/.mj-sync.json`, 'utf8')) as {
            directoryOrder: string[];
        };
        expect(rootSync.directoryOrder).toContain('notification-types');

        const dirSync = JSON.parse(
            readFileSync(`${REPO_ROOT}metadata/notification-types/.mj-sync.json`, 'utf8'),
        ) as { entity: string; filePattern: string };
        expect(dirSync.entity).toBe('MJ: User Notification Types');

        const records = JSON.parse(
            readFileSync(`${REPO_ROOT}metadata/notification-types/.sales-notification-types.json`, 'utf8'),
        ) as Array<{ fields: Record<string, unknown>; primaryKey: { ID: string } }>;
        expect(records).toHaveLength(3);

        const byName = new Map(records.map((r) => [String(r.fields.Name), r]));

        expect(byName.get('Sales: Lapsed Close-Date Digest')?.fields).toMatchObject({
            DefaultPriority: 'Normal',
            DefaultNeedsAction: true,
            Icon: 'fa-calendar-xmark',
            Color: '#D97706',
            DefaultInApp: true,
            DefaultEmail: true,
            DefaultSMS: false,
            AllowUserPreference: true,
            WrapInBrandKit: true,
            AutoExpireDays: 14,
            Priority: 20,
        });
        expect(byName.get('Sales: Deal Assigned / Closed')?.fields).toMatchObject({
            DefaultPriority: 'Normal',
            DefaultNeedsAction: false,
            Icon: 'fa-handshake',
            Color: '#2E7D32',
            DefaultInApp: true,
            DefaultEmail: false,
            DefaultSMS: false,
            AllowUserPreference: true,
            WrapInBrandKit: true,
            AutoExpireDays: 30,
            Priority: 25,
        });
        expect(byName.get('Sales: Won Deal Missing Order')?.fields).toMatchObject({
            DefaultPriority: 'High',
            DefaultNeedsAction: true,
            Icon: 'fa-file-circle-exclamation',
            Color: '#B45309',
            DefaultInApp: true,
            DefaultEmail: true,
            DefaultSMS: false,
            AllowUserPreference: true,
            WrapInBrandKit: true,
            AutoExpireDays: 30,
            Priority: 10,
        });
    });
});

describe('DealTeamMemberEntityServer deal assignment notifications', () => {
    afterEach(() => vi.restoreAllMocks());

    function makeMember(opts: {
        isSaved?: boolean;
        employeeId?: string;
        priorEmployeeId?: string | null;
        isOwnerRole?: boolean;
        roleName?: string;
        users?: Array<{ ID: string; EmployeeID: string; Email: string }>;
    }) {
        const instance = Object.create(DealTeamMemberEntityServer.prototype) as DealTeamMemberEntityServer;
        const employeeId = opts.employeeId ?? EMP_REP;
        const isSaved = opts.isSaved ?? false;

        Object.defineProperty(instance, 'DealID', { value: DEAL_A, writable: true });
        Object.defineProperty(instance, 'DealRoleID', { value: 'role-1', writable: true });
        Object.defineProperty(instance, 'EmployeeID', { value: employeeId, writable: true });
        Object.defineProperty(instance, 'IsActive', { value: true, writable: true });
        Object.defineProperty(instance, 'IsSaved', { value: isSaved, writable: true });
        Object.defineProperty(instance, 'ContextCurrentUser', { value: ACTOR, writable: true });
        Object.defineProperty(instance, 'Fields', { value: [], writable: true });
        Object.defineProperty(instance, 'RegisterResultHistoryEntry', { value: () => undefined, writable: true });
        Object.defineProperty(instance, 'GetFieldByName', {
            value: (name: string) => {
                if (name === 'DealID') return { OldValue: DEAL_A };
                if (name === 'DealRoleID') return { OldValue: 'role-1' };
                if (name === 'IsActive') return { OldValue: true };
                if (name === 'EmployeeID') return { OldValue: opts.priorEmployeeId ?? employeeId };
                return undefined;
            },
            writable: true,
        });
        Object.defineProperty(instance, 'ProviderToUse', {
            value: {
                GetEntityObject: async () => ({
                    Name: 'Acme Enterprise Expansion',
                    DealNumber: 'D-2042',
                    Load: async () => true,
                    Team: { Load: async () => true },
                    Save: async () => true,
                }),
                RunView: async (p: RunViewParams) => {
                    if (p.EntityName === 'MJ_BizApps_Sales: Deal Roles') {
                        return {
                            Success: true,
                            Results: [{
                                Name: opts.roleName ?? 'Owner / AE',
                                AllowsMultiplePerDeal: true,
                                IsOwnerRole: opts.isOwnerRole ?? true,
                            }],
                        };
                    }
                    if (p.EntityName === 'MJ: Users') {
                        return { Success: true, Results: opts.users ?? [] };
                    }
                    return { Success: true, Results: [] };
                },
            },
            writable: true,
        });
        return instance;
    }

    async function runSave(m: DealTeamMemberEntityServer): Promise<boolean> {
        const proto = Object.getPrototypeOf(Object.getPrototypeOf(m));
        const original = proto.Save;
        proto.Save = async () => true;
        try {
            return await m.Save();
        } finally {
            proto.Save = original;
        }
    }

    it('notifies a newly assigned deal owner via NotificationEngine with ExtendedSendNotificationParams', async () => {
        const { send } = stubNotificationEngine();
        const m = makeMember({
            isSaved: false,
            employeeId: EMP_REP,
            isOwnerRole: true,
            roleName: 'Owner / AE',
            users: [{ ID: REP_USER, EmployeeID: EMP_REP, Email: 'rep@example.invalid' }],
        });

        expect(await runSave(m)).toBe(true);
        expect(send).toHaveBeenCalledTimes(1);
        const params = send.mock.calls[0][0] as ExtendedSendNotificationParams;
        expect(params).toMatchObject({
            userId: REP_USER,
            typeNameOrId: SALES_NOTIFICATION_TYPES.DEAL_ASSIGNED_OR_CLOSED,
            priority: 'Normal',
            needsAction: false,
            sourceApplicationId: SALES_APPLICATION_ID,
            resourceEntityName: 'MJ_BizApps_Sales: Deals',
            resourceRecordId: DEAL_A,
            resourceConfiguration: {
                event: 'deal-assigned',
                dealId: DEAL_A,
                dealName: 'Acme Enterprise Expansion',
                dealNumber: 'D-2042',
                isOwnerRole: true,
                roleName: 'Owner / AE',
            },
        });
        expect(params.title).toContain('Assigned as deal owner');
        expect(params.title).toContain('Acme Enterprise Expansion');
    });

    it('excludes self-assignment when the assigned employee is the current actor', async () => {
        const { send } = stubNotificationEngine();
        const m = makeMember({
            isSaved: false,
            employeeId: EMP_ACTOR,
            users: [{ ID: ACTOR.ID, EmployeeID: EMP_ACTOR, Email: 'actor@example.invalid' }],
        });

        expect(await runSave(m)).toBe(true);
        expect(send).not.toHaveBeenCalled();
    });

    it('notifies when an existing team row is reassigned to a different employee', async () => {
        const { send } = stubNotificationEngine();
        const m = makeMember({
            isSaved: true,
            employeeId: EMP_REP,
            priorEmployeeId: EMP_ACTOR,
            isOwnerRole: false,
            roleName: 'Solutions Engineer',
            users: [{ ID: REP_USER, EmployeeID: EMP_REP, Email: 'rep@example.invalid' }],
        });

        expect(await runSave(m)).toBe(true);
        expect(send).toHaveBeenCalledTimes(1);
        const params = send.mock.calls[0][0] as ExtendedSendNotificationParams;
        expect(params.title).toContain('Added to deal team');
        expect(params.message).toContain('Solutions Engineer');
    });

    it('does not re-notify on an unrelated edit to the same active employee on the same deal', async () => {
        const { send } = stubNotificationEngine();
        const m = makeMember({
            isSaved: true,
            employeeId: EMP_REP,
            priorEmployeeId: EMP_REP,
            users: [{ ID: REP_USER, EmployeeID: EMP_REP, Email: 'rep@example.invalid' }],
        });

        expect(await runSave(m)).toBe(true);
        expect(send).not.toHaveBeenCalled();
    });

    it('still reports Save success even if NotificationEngine throws', async () => {
        const { send } = stubNotificationEngine();
        send.mockRejectedValueOnce(new Error('notification backend down'));
        const m = makeMember({
            isSaved: false,
            employeeId: EMP_REP,
            users: [{ ID: REP_USER, EmployeeID: EMP_REP, Email: 'rep@example.invalid' }],
        });

        expect(await runSave(m)).toBe(true);
        expect(send).toHaveBeenCalledTimes(1);
    });
});

describe('DealEntityServer.NotifyDealClosed', () => {
    afterEach(() => vi.restoreAllMocks());

    function makeDeal(teamEmployees: string[], users: Array<{ ID: string; EmployeeID: string; Email: string }>) {
        const deal = Object.create(DealEntityServer.prototype) as DealEntityServer;
        Object.defineProperty(deal, 'ID', { value: DEAL_A, writable: true });
        Object.defineProperty(deal, 'Name', { value: 'Enterprise Renewal', writable: true });
        Object.defineProperty(deal, 'DealNumber', { value: 'D-9001', writable: true });
        Object.defineProperty(deal, 'OwnerEmployeeID', { value: EMP_REP, writable: true });
        Object.defineProperty(deal, 'ContextCurrentUser', { value: ACTOR, writable: true });
        Object.defineProperty(deal, 'ProviderToUse', {
            value: {
                RunView: async (p: RunViewParams) => {
                    if (p.EntityName === 'MJ_BizApps_Sales: Deal Team Members') {
                        return { Success: true, Results: teamEmployees.map((EmployeeID) => ({ EmployeeID })) };
                    }
                    if (p.EntityName === 'MJ: Users') {
                        return { Success: true, Results: users };
                    }
                    return { Success: true, Results: [] };
                },
            },
            writable: true,
        });
        return deal;
    }

    it('notifies all active deal team members on Closed Won, deduplicating the owner and excluding the actor', async () => {
        const { send } = stubNotificationEngine();
        const deal = makeDeal([EMP_REP, EMP_TEAM, EMP_ACTOR], [
            { ID: REP_USER, EmployeeID: EMP_REP, Email: 'rep@example.invalid' },
            { ID: TEAM_USER, EmployeeID: EMP_TEAM, Email: 'se@example.invalid' },
            { ID: ACTOR.ID, EmployeeID: EMP_ACTOR, Email: 'actor@example.invalid' },
        ]);

        await deal.NotifyDealClosed({ isWon: true, isLost: false });

        expect(send).toHaveBeenCalledTimes(2);
        const sent = send.mock.calls.map((c) => c[0] as ExtendedSendNotificationParams);
        expect(sent.map((p) => p.userId).sort()).toEqual([REP_USER, TEAM_USER]);
        for (const params of sent) {
            expect(params).toMatchObject({
                typeNameOrId: SALES_NOTIFICATION_TYPES.DEAL_ASSIGNED_OR_CLOSED,
                priority: 'Normal',
                needsAction: false,
                sourceApplicationId: SALES_APPLICATION_ID,
                resourceEntityName: 'MJ_BizApps_Sales: Deals',
                resourceRecordId: DEAL_A,
                resourceConfiguration: {
                    event: 'deal-closed-won',
                    dealId: DEAL_A,
                    dealName: 'Enterprise Renewal',
                    dealNumber: 'D-9001',
                    isWon: true,
                    isLost: false,
                },
            });
            expect(params.title).toContain('Deal closed Won');
        }
    });

    it('notifies deal team members on Closed Lost with lost outcome metadata', async () => {
        const { send } = stubNotificationEngine();
        const deal = makeDeal([EMP_REP], [
            { ID: REP_USER, EmployeeID: EMP_REP, Email: 'rep@example.invalid' },
        ]);

        await deal.NotifyDealClosed({ isWon: false, isLost: true });

        expect(send).toHaveBeenCalledTimes(1);
        const params = send.mock.calls[0][0] as ExtendedSendNotificationParams;
        expect(params.title).toContain('Deal closed Lost');
        expect(params.message).toContain('Lost');
        expect(params.resourceConfiguration).toMatchObject({
            event: 'deal-closed-lost',
            isWon: false,
            isLost: true,
        });
    });

    it('does nothing when neither isWon nor isLost is true', async () => {
        const { send } = stubNotificationEngine();
        const deal = makeDeal([EMP_REP], [
            { ID: REP_USER, EmployeeID: EMP_REP, Email: 'rep@example.invalid' },
        ]);

        await deal.NotifyDealClosed({ isWon: false, isLost: false });
        expect(send).not.toHaveBeenCalled();
    });
});

describe('NotifyWonDealsMissingOrders', () => {
    afterEach(() => vi.restoreAllMocks());

    const baseAlert = (over: Partial<WonDealMissingOrderAlert> = {}): WonDealMissingOrderAlert => ({
        DealID: DEAL_A,
        DealNumber: 'D-555',
        CompanyID: 'co-1',
        OwnerEmployeeID: EMP_REP,
        OwnerUserID: REP_USER,
        OwnerName: 'Dana Rep',
        CloseDate: '2026-09-10',
        DaysSinceClose: 14,
        OrderID: null,
        OrderStatus: null,
        Summary: 'Deal D-555 closed Won on 2026-09-10 (14 days ago) and has no order, so it will not be billed.',
        ...over,
    });

    const opsProvider = (opsUserIds: string[]): IRunViewProvider => ({
        RunView: async (p: RunViewParams) => {
            if (p.EntityName === 'MJ: User Roles') {
                return { Success: true, Results: opsUserIds.map((UserID) => ({ UserID })) };
            }
            return { Success: true, Results: [] };
        },
        RunViews: async () => [],
    }) as unknown as IRunViewProvider;

    it('notifies both the deal owner and Sales Ops with High priority and needsAction=true, deduplicating overlap', async () => {
        const { send } = stubNotificationEngine();
        const summary = await NotifyWonDealsMissingOrders(
            [baseAlert()],
            ACTOR,
            opsProvider([OPS_USER, REP_USER.toUpperCase()]),
        );

        expect(summary).toEqual({ Sent: 2, Errors: [] });
        expect(send).toHaveBeenCalledTimes(2);
        const payloads = send.mock.calls.map((c) => c[0] as ExtendedSendNotificationParams);
        expect(payloads.map((p) => p.userId.toLowerCase()).sort()).toEqual([
            REP_USER.toLowerCase(),
            OPS_USER.toLowerCase(),
        ]);
        for (const p of payloads) {
            expect(p).toMatchObject({
                typeNameOrId: SALES_NOTIFICATION_TYPES.WON_DEAL_MISSING_ORDER,
                priority: 'High',
                needsAction: true,
                sourceApplicationId: SALES_APPLICATION_ID,
                resourceEntityName: 'MJ_BizApps_Sales: Deals',
                resourceRecordId: DEAL_A,
                resourceConfiguration: {
                    event: 'won-deal-missing-order',
                    dealId: DEAL_A,
                    dealNumber: 'D-555',
                    orderId: null,
                },
            });
            expect(p.title).toBe('Won deal missing order: Deal D-555');
            expect(p.message).toContain('has no order');
        }
    });

    it('still notifies Sales Ops when a won deal has no resolved owner login, and titles unconfirmed orders clearly', async () => {
        const { send } = stubNotificationEngine();
        const summary = await NotifyWonDealsMissingOrders(
            [baseAlert({ OwnerUserID: null, OrderID: 'ord-1', OrderStatus: 'Draft' })],
            ACTOR,
            opsProvider([OPS_USER]),
        );

        expect(summary).toEqual({ Sent: 1, Errors: [] });
        const params = send.mock.calls[0][0] as ExtendedSendNotificationParams;
        expect(params.userId).toBe(OPS_USER);
        expect(params.title).toBe('Won deal order not confirmed: Deal D-555');
    });

    it('records errors without throwing when one delivery fails and continues notifying others', async () => {
        const { send } = stubNotificationEngine();
        send
            .mockResolvedValueOnce({
                success: false,
                deliveryChannels: { inApp: false, email: false, sms: false },
                errors: ['smtp timeout'],
            })
            .mockResolvedValueOnce({
                success: true,
                inAppNotificationId: 'notif-2',
                deliveryChannels: { inApp: true, email: true, sms: false },
            });

        const summary = await NotifyWonDealsMissingOrders([baseAlert()], ACTOR, opsProvider([OPS_USER]));
        expect(summary.Sent).toBe(1);
        expect(summary.Errors).toHaveLength(1);
        expect(summary.Errors[0]).toContain('smtp timeout');
    });
});
