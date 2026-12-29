import { inject } from '@angular/core';
import type { IMetadataProvider, IRunQueryProvider } from '@memberjunction/core';
import { CompositeKey, RunQuery } from '@memberjunction/core';
import { NormalizeUUID } from '@memberjunction/global';
import type { JsonObject, WidgetHostProps } from '@memberjunction/interactive-component-types';
import type { BaseDashboardPart, DashboardPanel } from '@memberjunction/ng-dashboard-viewer';
import { NavigationService } from '@memberjunction/ng-shared';
import type { mjBizAppsSalesDealStatusTypeEntity } from '@mj-biz-apps/sales-entities';
import { MJS_ENTITIES, MJS_FOREIGN_ENTITIES } from '../data/entity-names';
import { DayLabel, UtcDatePart } from '../pages/dashboard-dates';
import { CurrencyCodeFor, DEFAULT_DISPLAY_CURRENCY } from '../workspace/deal-workspace.service';

export const SALES_APP_NAME = 'Sales';
export const SALES_WIDGET_NAMESPACE = 'Sales/Widgets';
export const SALES_WIDGET_CATEGORY = 'Sales';

export const SALES_PIPELINE_SUMMARY_WIDGET_CLASS = 'SalesPipelineSummaryWidget';
export const SALES_MY_OPEN_DEALS_WIDGET_CLASS = 'SalesMyOpenDealsWidget';
export const SALES_RECENT_DEAL_ACTIVITY_WIDGET_CLASS = 'SalesRecentDealActivityWidget';
export const SALES_CLOSING_SOON_DEALS_WIDGET_CLASS = 'SalesClosingSoonDealsWidget';

export type SalesWidgetTone = 'success' | 'warning' | 'error' | 'info' | 'neutral';

export const ACCOUNTING_CURRENCY_ENTITY = 'MJ_BizApps_Accounting: Currencies';

/** Projected currency lookup row from `MJ_BizApps_Accounting: Currencies`. */
export interface SalesCurrencyLookupRow {
    ID: string;
    Code?: string | null;
}

/**
 * Formats a stored deal money value with `Intl.NumberFormat` without altering or rounding
 * the underlying amount with arithmetic.
 */
export function FormatDealMoney(
    amount: number | null | undefined,
    currencyCode: string = DEFAULT_DISPLAY_CURRENCY,
): string {
    if (amount === null || amount === undefined || !Number.isFinite(amount)) {
        return '—';
    }
    const safeCode = currencyCode.trim() || DEFAULT_DISPLAY_CURRENCY;
    try {
        return new Intl.NumberFormat('en-US', {
            style: 'currency',
            currency: safeCode,
            maximumFractionDigits: 0,
        }).format(amount);
    } catch {
        return new Intl.NumberFormat('en-US', {
            maximumFractionDigits: 0,
        }).format(amount);
    }
}

/** Formats a stored calendar day (`DATE` column or ISO timestamp) using Sales' shared UTC day format. */
export function FormatWidgetDay(value: Date | string | null | undefined): string {
    return DayLabel(value);
}

/**
 * Resolves a badge/icon tone strictly from `DealStatusType` behaviour flags, never from a display name.
 */
export function ResolveDealStatusTone(
    status: Pick<mjBizAppsSalesDealStatusTypeEntity, 'IsWon' | 'IsLost' | 'IsOpen'> | undefined,
): SalesWidgetTone {
    if (!status) {
        return 'neutral';
    }
    if (status.IsWon) {
        return 'success';
    }
    if (status.IsLost) {
        return 'error';
    }
    if (status.IsOpen) {
        return 'info';
    }
    return 'neutral';
}

/** Reads a positive integer setting from host user settings, then panel config props, then fallback. */
export function ReadEffectivePositiveInt(
    hostProps: WidgetHostProps | null,
    panel: DashboardPanel | null,
    key: string,
    fallback: number,
): number {
    const settingVal = hostProps?.userSettings?.[key];
    if (typeof settingVal === 'number' && Number.isInteger(settingVal) && settingVal >= 1) {
        return settingVal;
    }
    const panelProps = panel?.config?.['props'];
    if (panelProps && typeof panelProps === 'object' && !Array.isArray(panelProps)) {
        const configured = (panelProps as JsonObject)[key];
        if (typeof configured === 'number' && Number.isInteger(configured) && configured >= 1) {
            return configured;
        }
    }
    return fallback;
}

/** Builds a SQL `IN (...)` list of quoted uppercase UUID strings, or `null` when no valid IDs exist. */
export function BuildQuotedUuidList(ids: readonly string[]): string | null {
    const cleaned: string[] = [];
    const seen = new Set<string>();
    for (const raw of ids) {
        const normalized = NormalizeUUID(raw);
        if (!normalized || !/^[0-9a-f-]{36}$/.test(normalized) || seen.has(normalized)) {
            continue;
        }
        seen.add(normalized);
        cleaned.push(`'${normalized.toUpperCase()}'`);
    }
    return cleaned.length > 0 ? `(${cleaned.join(', ')})` : null;
}

/** Safely quotes a single UUID for `ExtraFilter`, returning `null` when invalid. */
export function QuoteUuidForFilter(id: string | null | undefined): string | null {
    if (!id) {
        return null;
    }
    const normalized = NormalizeUUID(id);
    if (!normalized || !/^[0-9a-f-]{36}$/.test(normalized)) {
        return null;
    }
    return `'${normalized.toUpperCase()}'`;
}

/** Adds `days` to a `YYYY-MM-DD` UTC calendar day string. */
export function AddDaysToIsoDay(isoDay: string, days: number): string {
    const [year, month, day] = isoDay.split('-').map(Number);
    const utc = new Date(Date.UTC(year, month - 1, day));
    utc.setUTCDate(utc.getUTCDate() + days);
    return UtcDatePart(utc);
}

/** Signed UTC calendar day difference (`targetIsoDay - baseIsoDay`). */
export function DaysBetweenIsoDays(baseIsoDay: string, targetIsoDay: string): number {
    const [by, bm, bd] = baseIsoDay.split('-').map(Number);
    const [ty, tm, td] = targetIsoDay.split('-').map(Number);
    const baseMs = Date.UTC(by, bm - 1, bd);
    const targetMs = Date.UTC(ty, tm - 1, td);
    return Math.round((targetMs - baseMs) / 86_400_000);
}

/** Builds an uppercase-keyed ID -> currency code map from accounting lookup rows. */
export function BuildCurrencyCodeMap(rows: readonly SalesCurrencyLookupRow[]): Map<string, string> {
    const codes = new Map<string, string>();
    for (const row of rows) {
        const id = row.ID?.trim().toUpperCase();
        const code = row.Code?.trim();
        if (id && code) {
            codes.set(id, code);
        }
    }
    return codes;
}

/** Resolves a currency code for a deal row using the shared Sales display default. */
export function ResolveDealCurrencyCode(
    currencyId: string | null | undefined,
    codes: ReadonlyMap<string, string>,
): string {
    return CurrencyCodeFor(currencyId ?? null, codes);
}

/** Checks whether the active provider exposes the named entity in metadata. */
export function HasEntityInMetadata(
    provider: IMetadataProvider | null | undefined,
    entityName: string,
): boolean {
    return Boolean(provider && typeof provider.EntityByName === 'function' && provider.EntityByName(entityName));
}

function isRunQueryProvider(provider: IMetadataProvider): provider is IMetadataProvider & IRunQueryProvider {
    return typeof (provider as Partial<IRunQueryProvider>).RunQuery === 'function';
}

/** Creates a `RunQuery` scoped to `provider` when the provider supports query execution. */
export function CreateRunQuery(provider: IMetadataProvider | null | undefined): RunQuery {
    if (provider && isRunQueryProvider(provider)) {
        return new RunQuery(provider);
    }
    return new RunQuery();
}

/**
 * Resolves `NavigationService` when constructed inside an Angular injection context, returning `null`
 * in direct unit tests (`new SomeWidget(cdr)`) where no injector is active.
 */
export function TryInjectNavigationService(): NavigationService | null {
    try {
        return inject(NavigationService, { optional: true });
    } catch {
        return null;
    }
}

/** Opens a Sales deal record across Dashboard, Home/Host, or standalone Explorer navigation surfaces. */
export function OpenDealRecord(
    part: BaseDashboardPart,
    dealId: string,
    hostProps: WidgetHostProps | null,
    navigationService: NavigationService | null,
): void {
    if (!dealId) {
        return;
    }
    if (part.Panel && part.NavigationRequested.observers.length > 0) {
        part.RequestOpenEntityRecord(MJS_ENTITIES.Deal, dealId, 'view');
        return;
    }
    if (hostProps?.onOpenRecord) {
        void hostProps.onOpenRecord({
            entityName: MJS_ENTITIES.Deal,
            primaryKey: [{ fieldName: 'ID', value: dealId }],
            openMode: 'default',
        });
        return;
    }
    if (navigationService) {
        navigationService.OpenEntityRecord(MJS_ENTITIES.Deal, CompositeKey.FromID(dealId));
    }
}

/** Opens the Sales Deals section across Dashboard and standalone Explorer navigation surfaces. */
export function OpenSalesDealsSection(
    part: BaseDashboardPart,
    navigationService: NavigationService | null,
): void {
    if (part.Panel && part.NavigationRequested.observers.length > 0) {
        part.RequestOpenNavItem('Deals', SALES_APP_NAME);
        return;
    }
    if (navigationService) {
        void navigationService.SwitchToApp(SALES_APP_NAME);
    }
}

/** Converts an unknown numeric/string scalar from `RunQuery` to a finite number (or 0). */
export function ToFiniteNumber(value: number | string | boolean | null | undefined): number {
    if (value === null || value === undefined || typeof value === 'boolean') {
        return 0;
    }
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : 0;
}

/** Returns the foreign entity name for Activities when referenced by future widgets. */
export const SALES_ACTIVITY_ENTITY_NAME = MJS_FOREIGN_ENTITIES.Activity;
