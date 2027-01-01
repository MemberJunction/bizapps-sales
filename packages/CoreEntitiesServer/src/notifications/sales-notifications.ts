/**
 * @fileoverview Unified Inbox notifications for BizApps Sales via `@memberjunction/notifications`.
 *
 * Centralises notification type names, forward-compatible `ExtendedSendNotificationParams`
 * (`priority`, `needsAction`, `sourceApplicationId`), employee-to-MJ-user lookup, and the three
 * Sales notification flows:
 *   - `Sales: Lapsed Close-Date Digest` (called from `digest/run.ts` for internal MJ users)
 *   - `Sales: Deal Assigned / Closed` (called from `DealTeamMemberEntityServer` and `DealEntityServer` / `CloseDealOperation`)
 *   - `Sales: Won Deal Missing Order` (called from `won-deal-order-detector.action.ts`)
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import {
    LogError,
    Metadata,
    RunView,
    type IRunViewProvider,
    type RunViewParams,
    type UserInfo,
} from '@memberjunction/core';
import { EscapeSQLString, NormalizeUUID, UUIDsEqual } from '@memberjunction/global';
import {
    NotificationEngine,
    type NotificationResult,
    type SendNotificationParams,
} from '@memberjunction/notifications';

export const SALES_NOTIFICATION_TYPES = {
    LAPSED_CLOSE_DATE_DIGEST: 'Sales: Lapsed Close-Date Digest',
    DEAL_ASSIGNED_OR_CLOSED: 'Sales: Deal Assigned / Closed',
    WON_DEAL_MISSING_ORDER: 'Sales: Won Deal Missing Order',
} as const;

export const SALES_APPLICATION_NAME = 'Sales';
/** Fixed primary key of the Sales application in `metadata/applications/.bizapps-sales-application.json`. */
export const SALES_APPLICATION_ID = 'D4F8A162-A001-4E71-B0A8-3F17C5E2D803';

const DEAL_ENTITY = 'MJ_BizApps_Sales: Deals';
const DEAL_TEAM_MEMBER_ENTITY = 'MJ_BizApps_Sales: Deal Team Members';
const USER_ENTITY = 'MJ: Users';
const USER_ROLE_ENTITY = 'MJ: User Roles';
const LOOKUP_CHUNK = 500;
const SALES_OPS_ROLES = ['Sales Ops', 'Sales Admin'] as const;

export type NotificationPriority = 'Low' | 'Normal' | 'High' | 'Urgent';

/**
 * Forward-compatible extension of `SendNotificationParams` carrying Unified Inbox fields
 * (`priority`, `needsAction`, `sourceApplicationId`) added in MJ 6.3.0-edge.10 while compiling
 * cleanly against MJ 6.3.0-edge.7.
 */
export interface ExtendedSendNotificationParams extends SendNotificationParams {
    priority?: NotificationPriority;
    needsAction?: boolean;
    sourceApplicationId?: string;
}

export interface ActiveUserRecord {
    ID: string;
    Email: string;
}

export interface DealAssignedNotificationInput {
    dealId: string;
    dealName?: string | null;
    dealNumber?: string | null;
    employeeId: string;
    dealRoleId?: string | null;
    roleName?: string | null;
    isOwnerRole: boolean;
    contextUser: UserInfo;
    provider?: IRunViewProvider;
}

export interface DealClosedNotificationInput {
    dealId: string;
    dealName?: string | null;
    dealNumber?: string | null;
    ownerEmployeeId?: string | null;
    isWon: boolean;
    isLost: boolean;
    contextUser: UserInfo;
    provider?: IRunViewProvider;
}

export interface WonDealMissingOrderAlert {
    DealID: string;
    DealNumber: string | null;
    CompanyID: string;
    OwnerEmployeeID: string | null;
    OwnerUserID: string | null;
    OwnerName: string | null;
    CloseDate: string | null;
    DaysSinceClose: number | null;
    OrderID: string | null;
    OrderStatus: string | null;
    Summary: string;
}

export interface WonDealNotificationSummary {
    Sent: number;
    Errors: string[];
}

function errorMessage(err: unknown): string {
    return err instanceof Error ? err.message : String(err);
}

/** Resolves the Sales `MJ: Applications` ID from metadata when available, falling back to its seeded UUID. */
export function ResolveSalesApplicationID(): string {
    try {
        const match = new Metadata().Applications?.find((a) => a.Name === SALES_APPLICATION_NAME);
        if (match?.ID) {
            return String(match.ID);
        }
    } catch {
        // Metadata may not be initialized in unit tests; fall back to the fixed Sales application ID.
    }
    return SALES_APPLICATION_ID;
}

async function runViewQuery<T>(
    params: RunViewParams,
    contextUser: UserInfo,
    provider?: IRunViewProvider,
): Promise<{ Success: boolean; Results?: T[]; ErrorMessage?: string }> {
    if (provider && typeof provider.RunView === 'function') {
        return provider.RunView<T>(params, contextUser);
    }
    return new RunView().RunView<T>(params, contextUser);
}

/**
 * Configures `NotificationEngine` (idempotently) and dispatches a notification with
 * forward-compatible `ExtendedSendNotificationParams`.
 */
export async function SendSalesNotification(
    params: ExtendedSendNotificationParams,
    contextUser: UserInfo,
    ensureConfigured?: () => Promise<void>,
): Promise<NotificationResult> {
    if (ensureConfigured) {
        await ensureConfigured();
    } else {
        await NotificationEngine.Instance.Config(false, contextUser);
    }
    return NotificationEngine.Instance.SendNotification(params, contextUser);
}

/**
 * Resolves active MJ users (`IsActive = 1`) linked to the given `EmployeeID`s, keyed by
 * `NormalizeUUID(EmployeeID)`. Returns an empty map on lookup error after logging so callers
 * can degrade gracefully (for example, falling back to external email for digest delivery).
 */
export async function ResolveActiveUsersByEmployeeIDs(
    employeeIDs: readonly string[],
    contextUser: UserInfo,
    provider?: IRunViewProvider,
): Promise<Map<string, ActiveUserRecord[]>> {
    const byEmployee = new Map<string, ActiveUserRecord[]>();
    const unique = [...new Map(employeeIDs.filter(Boolean).map((id) => [NormalizeUUID(id), id])).values()];
    if (unique.length === 0) {
        return byEmployee;
    }

    for (let i = 0; i < unique.length; i += LOOKUP_CHUNK) {
        const inList = unique
            .slice(i, i + LOOKUP_CHUNK)
            .map((id) => `'${EscapeSQLString(id)}'`)
            .join(', ');
        try {
            const res = await runViewQuery<{ ID?: string; Email?: string; EmployeeID?: string | null }>(
                {
                    EntityName: USER_ENTITY,
                    ExtraFilter: `IsActive = 1 AND EmployeeID IN (${inList})`,
                    Fields: ['ID', 'Email', 'EmployeeID'],
                    ResultType: 'simple',
                },
                contextUser,
                provider,
            );
            if (!res.Success) {
                LogError(`ResolveActiveUsersByEmployeeIDs failed: ${res.ErrorMessage ?? 'unknown error'}`);
                continue;
            }
            for (const row of res.Results ?? []) {
                if (!row.ID || !row.EmployeeID) {
                    continue;
                }
                const key = NormalizeUUID(String(row.EmployeeID));
                const list = byEmployee.get(key) ?? [];
                list.push({ ID: String(row.ID), Email: String(row.Email ?? '').trim() });
                byEmployee.set(key, list);
            }
        } catch (err) {
            LogError(`ResolveActiveUsersByEmployeeIDs threw: ${errorMessage(err)}`);
        }
    }
    return byEmployee;
}

/** Picks the best active MJ user ID for an employee, preferring an email match when multiple logins exist. */
export function PickUserForEmployee(
    users: readonly ActiveUserRecord[] | undefined,
    preferredEmail?: string | null,
): string | null {
    if (!users || users.length === 0) {
        return null;
    }
    if (users.length === 1) {
        return users[0].ID;
    }
    const normalizedEmail = (preferredEmail ?? '').trim().toLowerCase();
    if (normalizedEmail) {
        const emailMatch = users.find((u) => u.Email.trim().toLowerCase() === normalizedEmail);
        if (emailMatch) {
            return emailMatch.ID;
        }
    }
    return users[0].ID;
}

function formatDealLabel(dealId: string, dealName?: string | null, dealNumber?: string | null): string {
    const name = (dealName ?? '').trim();
    const num = (dealNumber ?? '').trim();
    if (name && num) {
        return `${name} (${num})`;
    }
    if (name) {
        return name;
    }
    if (num) {
        return `Deal ${num}`;
    }
    return `Deal ${dealId}`;
}

async function resolveDealDisplay(
    dealId: string,
    dealName: string | null | undefined,
    dealNumber: string | null | undefined,
    contextUser: UserInfo,
    provider?: IRunViewProvider,
): Promise<{ name: string | null; dealNumber: string | null }> {
    const existingName = (dealName ?? '').trim() || null;
    const existingNumber = (dealNumber ?? '').trim() || null;
    if (existingName || existingNumber) {
        return { name: existingName, dealNumber: existingNumber };
    }
    try {
        const res = await runViewQuery<{ Name?: string | null; DealNumber?: string | null }>(
            {
                EntityName: DEAL_ENTITY,
                ExtraFilter: `ID = '${EscapeSQLString(dealId)}'`,
                Fields: ['Name', 'DealNumber'],
                ResultType: 'simple',
            },
            contextUser,
            provider,
        );
        if (res.Success && res.Results && res.Results.length > 0) {
            const first = res.Results[0];
            return {
                name: (first.Name ?? '').trim() || null,
                dealNumber: (first.DealNumber ?? '').trim() || null,
            };
        }
    } catch (err) {
        LogError(`sales-notifications: could not read deal ${dealId} for notification copy: ${errorMessage(err)}`);
    }
    return { name: null, dealNumber: null };
}

/**
 * Notifies an internal MJ user when they are added or reassigned onto a deal team.
 * Excludes self-assignment (`assigneeUserId === contextUser.ID`) and never throws.
 */
export async function NotifyDealAssigned(input: DealAssignedNotificationInput): Promise<boolean> {
    if (!input.dealId || !input.employeeId || !input.contextUser) {
        return false;
    }
    try {
        const usersByEmployee = await ResolveActiveUsersByEmployeeIDs(
            [input.employeeId],
            input.contextUser,
            input.provider,
        );
        const recipientUserId = PickUserForEmployee(usersByEmployee.get(NormalizeUUID(input.employeeId)));
        if (!recipientUserId) {
            return false;
        }
        // Exclude self-assignment so a rep adding themselves to a deal does not get a redundant notice.
        if (input.contextUser.ID && UUIDsEqual(recipientUserId, input.contextUser.ID)) {
            return false;
        }

        const display = await resolveDealDisplay(
            input.dealId,
            input.dealName,
            input.dealNumber,
            input.contextUser,
            input.provider,
        );
        const dealLabel = formatDealLabel(input.dealId, display.name, display.dealNumber);
        const roleLabel = (input.roleName ?? '').trim() || null;
        const title = input.isOwnerRole
            ? `Assigned as deal owner: ${dealLabel}`
            : `Added to deal team: ${dealLabel}`;
        const message = roleLabel
            ? `You have been assigned to ${dealLabel} as ${roleLabel}.`
            : `You have been assigned to ${dealLabel}.`;

        const params: ExtendedSendNotificationParams = {
            userId: recipientUserId,
            typeNameOrId: SALES_NOTIFICATION_TYPES.DEAL_ASSIGNED_OR_CLOSED,
            title,
            message,
            priority: 'Normal',
            needsAction: false,
            sourceApplicationId: ResolveSalesApplicationID(),
            resourceEntityName: DEAL_ENTITY,
            resourceRecordId: input.dealId,
            resourceConfiguration: {
                event: 'deal-assigned',
                dealId: input.dealId,
                dealName: display.name,
                dealNumber: display.dealNumber,
                dealRoleId: input.dealRoleId ?? null,
                roleName: roleLabel,
                isOwnerRole: input.isOwnerRole,
            },
        };

        const result = await SendSalesNotification(params, input.contextUser);
        if (!result.success) {
            LogError(
                `NotifyDealAssigned failed for deal ${input.dealId} user ${recipientUserId}: `
                    + (result.errors?.join('; ') || 'unknown error'),
            );
            return false;
        }
        return true;
    } catch (err) {
        LogError(`NotifyDealAssigned threw for deal ${input.dealId}: ${errorMessage(err)}`);
        return false;
    }
}

/**
 * Notifies active deal team members (and the deal owner) when a deal transitions to Closed Won
 * or Closed Lost. Excludes the acting user (`contextUser.ID`) and never throws.
 *
 * Close-Won approval/follow-up tasks are NOT duplicated here; `CloseWonTaskService` already
 * notifies assignees through `bizapps-tasks`.
 */
export async function NotifyDealClosed(input: DealClosedNotificationInput): Promise<number> {
    if (!input.dealId || !input.contextUser || (!input.isWon && !input.isLost)) {
        return 0;
    }
    try {
        const employeeIds: string[] = [];
        if (input.ownerEmployeeId) {
            employeeIds.push(input.ownerEmployeeId);
        }

        const teamRes = await runViewQuery<{ EmployeeID?: string | null }>(
            {
                EntityName: DEAL_TEAM_MEMBER_ENTITY,
                ExtraFilter: `DealID = '${EscapeSQLString(input.dealId)}' AND IsActive = 1`,
                Fields: ['EmployeeID'],
                ResultType: 'simple',
            },
            input.contextUser,
            input.provider,
        );
        if (teamRes.Success) {
            for (const member of teamRes.Results ?? []) {
                if (member.EmployeeID) {
                    employeeIds.push(String(member.EmployeeID));
                }
            }
        } else {
            LogError(
                `NotifyDealClosed: could not read deal team for deal ${input.dealId}: `
                    + (teamRes.ErrorMessage ?? 'unknown error'),
            );
        }

        const usersByEmployee = await ResolveActiveUsersByEmployeeIDs(
            employeeIds,
            input.contextUser,
            input.provider,
        );
        const recipientUserIds = new Map<string, string>();
        for (const users of usersByEmployee.values()) {
            const userId = PickUserForEmployee(users);
            if (!userId) {
                continue;
            }
            if (input.contextUser.ID && UUIDsEqual(userId, input.contextUser.ID)) {
                continue;
            }
            recipientUserIds.set(NormalizeUUID(userId), userId);
        }
        if (recipientUserIds.size === 0) {
            return 0;
        }

        const dealLabel = formatDealLabel(input.dealId, input.dealName, input.dealNumber);
        const outcomeWord = input.isWon ? 'Won' : 'Lost';
        const title = input.isWon ? `Deal closed Won: ${dealLabel}` : `Deal closed Lost: ${dealLabel}`;
        const message = `${dealLabel} has been closed as ${outcomeWord}.`;
        const sourceApplicationId = ResolveSalesApplicationID();

        let configPromise: Promise<void> | null = null;
        const ensureConfigured = (): Promise<void> => {
            if (!configPromise) {
                configPromise = NotificationEngine.Instance.Config(false, input.contextUser);
            }
            return configPromise;
        };

        let sent = 0;
        for (const userId of recipientUserIds.values()) {
            try {
                const params: ExtendedSendNotificationParams = {
                    userId,
                    typeNameOrId: SALES_NOTIFICATION_TYPES.DEAL_ASSIGNED_OR_CLOSED,
                    title,
                    message,
                    priority: 'Normal',
                    needsAction: false,
                    sourceApplicationId,
                    resourceEntityName: DEAL_ENTITY,
                    resourceRecordId: input.dealId,
                    resourceConfiguration: {
                        event: input.isWon ? 'deal-closed-won' : 'deal-closed-lost',
                        dealId: input.dealId,
                        dealName: input.dealName ?? null,
                        dealNumber: input.dealNumber ?? null,
                        isWon: input.isWon,
                        isLost: input.isLost,
                    },
                };
                const res = await SendSalesNotification(params, input.contextUser, ensureConfigured);
                if (res.success) {
                    sent++;
                } else {
                    LogError(
                        `NotifyDealClosed failed for deal ${input.dealId} user ${userId}: `
                            + (res.errors?.join('; ') || 'unknown error'),
                    );
                }
            } catch (err) {
                LogError(`NotifyDealClosed threw for deal ${input.dealId} user ${userId}: ${errorMessage(err)}`);
            }
        }
        return sent;
    } catch (err) {
        LogError(`NotifyDealClosed failed for deal ${input.dealId}: ${errorMessage(err)}`);
        return 0;
    }
}

/** Resolves MJ user IDs belonging to Sales Ops / Sales Admin roles. */
async function resolveSalesOpsUserIDs(
    contextUser: UserInfo,
    provider?: IRunViewProvider,
): Promise<string[]> {
    const roleFilter = SALES_OPS_ROLES.map((r) => `'${EscapeSQLString(r)}'`).join(', ');
    try {
        const res = await runViewQuery<{ UserID?: string | null }>(
            {
                EntityName: USER_ROLE_ENTITY,
                ExtraFilter: `Role IN (${roleFilter})`,
                Fields: ['UserID'],
                ResultType: 'simple',
            },
            contextUser,
            provider,
        );
        if (!res.Success) {
            LogError(`resolveSalesOpsUserIDs failed: ${res.ErrorMessage ?? 'unknown error'}`);
            return [];
        }
        const unique = new Map<string, string>();
        for (const row of res.Results ?? []) {
            if (row.UserID) {
                const id = String(row.UserID);
                unique.set(NormalizeUUID(id), id);
            }
        }
        return [...unique.values()];
    } catch (err) {
        LogError(`resolveSalesOpsUserIDs threw: ${errorMessage(err)}`);
        return [];
    }
}

/**
 * Alerts the deal owner and Sales Ops (`Sales Ops` / `Sales Admin` role members) when a Closed Won
 * deal without a linked or confirmed Order/Contract is detected. Never throws.
 */
export async function NotifyWonDealsMissingOrders(
    alerts: readonly WonDealMissingOrderAlert[],
    contextUser: UserInfo,
    provider?: IRunViewProvider,
): Promise<WonDealNotificationSummary> {
    const summary: WonDealNotificationSummary = { Sent: 0, Errors: [] };
    if (alerts.length === 0 || !contextUser) {
        return summary;
    }

    const salesOpsUserIds = await resolveSalesOpsUserIDs(contextUser, provider);
    const sourceApplicationId = ResolveSalesApplicationID();

    let configPromise: Promise<void> | null = null;
    const ensureConfigured = (): Promise<void> => {
        if (!configPromise) {
            configPromise = NotificationEngine.Instance.Config(false, contextUser);
        }
        return configPromise;
    };

    for (const alert of alerts) {
        const recipients = new Map<string, string>();
        if (alert.OwnerUserID) {
            recipients.set(NormalizeUUID(alert.OwnerUserID), alert.OwnerUserID);
        }
        for (const opsUserId of salesOpsUserIds) {
            recipients.set(NormalizeUUID(opsUserId), opsUserId);
        }
        if (recipients.size === 0) {
            continue;
        }

        const dealLabel = alert.DealNumber ? `Deal ${alert.DealNumber}` : `Deal ${alert.DealID}`;
        const title = !alert.OrderID
            ? `Won deal missing order: ${dealLabel}`
            : `Won deal order not confirmed: ${dealLabel}`;

        for (const userId of recipients.values()) {
            try {
                const params: ExtendedSendNotificationParams = {
                    userId,
                    typeNameOrId: SALES_NOTIFICATION_TYPES.WON_DEAL_MISSING_ORDER,
                    title,
                    message: alert.Summary,
                    priority: 'High',
                    needsAction: true,
                    sourceApplicationId,
                    resourceEntityName: DEAL_ENTITY,
                    resourceRecordId: alert.DealID,
                    resourceConfiguration: {
                        event: 'won-deal-missing-order',
                        dealId: alert.DealID,
                        dealNumber: alert.DealNumber,
                        companyId: alert.CompanyID,
                        orderId: alert.OrderID,
                        orderStatus: alert.OrderStatus,
                        closeDate: alert.CloseDate,
                        daysSinceClose: alert.DaysSinceClose,
                    },
                };
                const res = await SendSalesNotification(params, contextUser, ensureConfigured);
                if (res.success) {
                    summary.Sent++;
                } else {
                    const msg = `Won-deal missing order notification failed for ${dealLabel} user ${userId}: `
                        + (res.errors?.join('; ') || 'unknown error');
                    LogError(msg);
                    summary.Errors.push(msg);
                }
            } catch (err) {
                const msg = `Won-deal missing order notification threw for ${dealLabel} user ${userId}: ${errorMessage(err)}`;
                LogError(msg);
                summary.Errors.push(msg);
            }
        }
    }

    return summary;
}
