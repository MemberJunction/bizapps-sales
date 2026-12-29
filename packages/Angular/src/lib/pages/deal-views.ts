/**
 * @fileoverview Named-view helpers for Deal grids.
 *
 * `mj-entity-viewer` reads columns from `UserView.GridState`, falling back to
 * `EntityField.DefaultInView`. The inspect strip and All Deals both bind a view
 * named {@link SALES_PIPELINE_VIEW_NAME} so column order, currency, and status
 * colour live in one place — metadata when pushed, this fallback until then.
 *
 * @module @mj-biz-apps/sales-ng
 */
import { BaseEntity, CompositeKey, Metadata, RunView } from '@memberjunction/core';
import type { EntityInfo } from '@memberjunction/core';
import type {
    MJUserViewEntityExtended,
    MJUserViewEntity_IColumnConditionalRule,
    MJUserViewEntity_IColumnFormat,
    MJUserViewEntity_IColumnTextStyle,
    MJUserViewEntity_IDisplayState,
    MJUserViewEntity_IViewTypeConfigEntry,
} from '@memberjunction/core-entities';
import type { ViewRelatedRecordNavigation } from '@memberjunction/ng-entity-viewer';
import { MJS_ENTITIES } from '../data/entity-names';
import type { PeriodWindow } from './dashboard-period';
import { GRID_DAY_FORMAT } from './dashboard-dates';
import { InspectDateBounds, NO_OWNER_ARG, PERIOD_BOUND_KEYS, type InspectKey } from './dashboard-inspect';
import { NO_FILTERS, SplitStageIDs, type DashboardFilters } from './dashboard-filters';

export const SALES_PIPELINE_VIEW_NAME = 'Sales: Pipeline';

const DEAL_STATUS_FIELD = 'DealStatusType';
const DEAL_STATUS_RULE_ID_PREFIX = 'deal-status-';
const GRID_VIEW_TYPE_KEY = 'Grid';

/** Status flags that drive how a deal's status cell is coloured — never the status's name. */
export interface DealStatusStyleRow {
    readonly Name: string;
    readonly IsWon: boolean;
    readonly IsLost: boolean;
    readonly IsOpen: boolean;
}

/** Semantic badge tone accepted by `mj-entity-data-grid` conditional formatting rules. */
export type DealStatusGridTone = 'success' | 'error' | 'info' | 'warning';

/** Serializable badge rule persisted in `DisplayState.viewTypeConfigs[Grid].config.conditionalFormatRules`. */
export interface DealGridConditionalFormatRule {
    id: string;
    field: string;
    style: 'badge';
    op: 'eq';
    value: string;
    tone: DealStatusGridTone;
}

/**
 * Default seeded `DealStatusType` rows mirroring `metadata/deal-status-types/.deal-status-types.json`.
 * Used only as a fallback when live status lookups have not loaded; whenever live statuses are loaded,
 * {@link WithDealStatusRules} derives every rule directly from their boolean flags.
 */
const DEFAULT_DEAL_STATUS_ROWS: readonly DealStatusStyleRow[] = [
    { Name: 'Won', IsWon: true, IsLost: false, IsOpen: false },
    { Name: 'Lost', IsWon: false, IsLost: true, IsOpen: false },
    { Name: 'Abandoned', IsWon: false, IsLost: true, IsOpen: false },
    { Name: 'Open', IsWon: false, IsLost: false, IsOpen: true },
    { Name: 'On Hold', IsWon: false, IsLost: false, IsOpen: false },
];

const DEAL_STATUS_COLUMN_STYLE: Readonly<Record<DealStatusGridTone, MJUserViewEntity_IColumnTextStyle>> = {
    success: { color: 'var(--mj-status-success-text)', backgroundColor: 'var(--mj-status-success-bg)', bold: true },
    error: { color: 'var(--mj-status-error-text)', backgroundColor: 'var(--mj-status-error-bg)' },
    info: { color: 'var(--mj-status-info-text)', backgroundColor: 'var(--mj-status-info-bg)' },
    warning: { color: 'var(--mj-status-warning-text)', backgroundColor: 'var(--mj-status-warning-bg)' },
};

type GridCol = {
    Name: string;
    DisplayName: string;
    orderIndex: number;
    width: number;
    pinned?: 'left' | 'right' | null;
    hidden?: boolean;
    format?: MJUserViewEntity_IColumnFormat;
};

/**
 * Maps a `DealStatusType` row's behaviour flags (`IsWon`, `IsLost`, `IsOpen`) to a semantic grid badge tone:
 * won -> `success`, lost (including Abandoned and any custom lost status) -> `error`,
 * open -> `info`, and paused/other (e.g. On Hold) -> `warning`.
 */
export function DealStatusGridToneFor(
    flags: Pick<DealStatusStyleRow, 'IsWon' | 'IsLost' | 'IsOpen'>,
): DealStatusGridTone {
    if (flags.IsWon) return 'success';
    if (flags.IsLost) return 'error';
    if (flags.IsOpen) return 'info';
    return 'warning';
}

function normalizeStatusRows(rows: readonly DealStatusStyleRow[]): DealStatusStyleRow[] {
    const out: DealStatusStyleRow[] = [];
    const seen = new Set<string>();
    for (const row of rows) {
        const label = row.Name.trim();
        const key = label.toLowerCase();
        if (!label || seen.has(key)) continue;
        seen.add(key);
        out.push({ Name: label, IsWon: row.IsWon, IsLost: row.IsLost, IsOpen: row.IsOpen });
    }
    return out;
}

function statusRuleId(label: string, index: number, used: Set<string>): string {
    const slug = label.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || String(index);
    const base = `${DEAL_STATUS_RULE_ID_PREFIX}${slug}`;
    let id = base;
    let suffix = 2;
    while (used.has(id)) {
        id = `${base}-${suffix++}`;
    }
    used.add(id);
    return id;
}

/**
 * Builds `mj-entity-data-grid` badge conditional format rules for `DealStatusType` strictly from
 * each status row's boolean flags.
 */
export function BuildDealStatusConditionalFormatRules(
    rows: readonly DealStatusStyleRow[],
): DealGridConditionalFormatRule[] {
    const usedIds = new Set<string>();
    return normalizeStatusRows(rows).map((row, index) => ({
        id: statusRuleId(row.Name, index, usedIds),
        field: DEAL_STATUS_FIELD,
        style: 'badge',
        op: 'eq',
        value: row.Name,
        tone: DealStatusGridToneFor(row),
    }));
}

/**
 * Builds `GridState.columnSettings[DealStatusType].format.conditionalRules` strictly from
 * each status row's boolean flags using semantic `--mj-status-*` tokens.
 */
export function BuildDealStatusColumnConditionalRules(
    rows: readonly DealStatusStyleRow[],
): MJUserViewEntity_IColumnConditionalRule[] {
    return normalizeStatusRows(rows).map((row) => ({
        condition: 'equals',
        value: row.Name,
        style: { ...DEAL_STATUS_COLUMN_STYLE[DealStatusGridToneFor(row)] },
    }));
}

/**
 * Default Grid `DisplayState` carrying badge rules for `DealStatusType` so `mj-entity-data-grid`
 * renders semantic status badges even before a saved view is pushed to the database.
 */
export function DealPipelineDisplayState(
    rows: readonly DealStatusStyleRow[] = DEFAULT_DEAL_STATUS_ROWS,
): MJUserViewEntity_IDisplayState {
    return {
        defaultMode: 'grid',
        viewTypeConfigs: [
            {
                viewTypeId: GRID_VIEW_TYPE_KEY,
                config: {
                    conditionalFormatRules: BuildDealStatusConditionalFormatRules(rows),
                },
            },
        ],
    };
}

export function DealPipelineGridState(
    rows: readonly DealStatusStyleRow[] = DEFAULT_DEAL_STATUS_ROWS,
): { sortSettings: { field: string; dir: 'asc' | 'desc' }[]; columnSettings: GridCol[] } {
    return {
        // Matches the saved view: open deals (no ClosedAt) first, then Expected Close (bizapps-sales#371).
        sortSettings: [{ field: 'ClosedAt', dir: 'asc' }, { field: 'ExpectedCloseDate', dir: 'asc' }],
        columnSettings: [
            { Name: 'Name', DisplayName: 'Deal', orderIndex: 0, width: 260, pinned: 'left' },
            { Name: 'DealNumber', DisplayName: 'Number', orderIndex: 1, width: 120 },
            { Name: 'Account', DisplayName: 'Customer', orderIndex: 2, width: 180 },
            { Name: 'Pipeline', DisplayName: 'Pipeline', orderIndex: 3, width: 140 },
            { Name: 'PipelineStage', DisplayName: 'Stage', orderIndex: 4, width: 130 },
            {
                Name: DEAL_STATUS_FIELD, DisplayName: 'Status', orderIndex: 5, width: 110,
                format: {
                    type: 'text',
                    conditionalRules: BuildDealStatusColumnConditionalRules(rows),
                },
            },
            { Name: 'Amount', DisplayName: 'Amount', orderIndex: 6, width: 120, format: { type: 'number', decimals: 0, align: 'right' } },
            { Name: 'CurrencyID', DisplayName: 'Currency', orderIndex: 7, width: 110 },
            // Stored as 0-100; the grid's percent format divides by 100, so 40 renders "40%" (bizapps-sales#371).
            { Name: 'Probability', DisplayName: 'Prob', orderIndex: 8, width: 80, format: { type: 'percent', decimals: 0, align: 'right' } },
            /**
             * TWO DATE COLUMNS, because a grid column binds one field (bizapps-sales#371). A single "Close"
             * column showed the forecast day even on a won or lost deal. "Expected close" is the forecast;
             * "Closed on" is the day a closed deal closed and is empty on an open one.
             */
            { Name: 'ExpectedCloseDate', DisplayName: 'Expected close', orderIndex: 9, width: 130, format: { type: 'date', dateFormat: GRID_DAY_FORMAT } },
            { Name: 'ActualCloseDate', DisplayName: 'Closed on', orderIndex: 10, width: 120, format: { type: 'date', dateFormat: GRID_DAY_FORMAT } },
            { Name: 'OwnerEmployee', DisplayName: 'Owner', orderIndex: 11, width: 140 },
            { Name: 'ForecastCategoryType', DisplayName: 'Forecast', orderIndex: 12, width: 130 },
            { Name: 'NextStep', DisplayName: 'Next step', orderIndex: 13, width: 200 },
            /**
             * Hidden, and here only because it is the first sort key (bizapps-sales#371). The grid can
             * show a sort only on one of its columns; with ClosedAt missing, its sort never matched
             * the saved one, it reported the difference as a user's sort, and the viewer then re-sorted
             * by Expected close and rebuilt the columns with the entity's own headers.
             */
            { Name: 'ClosedAt', DisplayName: 'Closed at', orderIndex: 14, width: 120, hidden: true },
        ],
    };
}

export function DealActivityGridState(): { sortSettings: { field: string; dir: 'asc' | 'desc' }[]; columnSettings: GridCol[] } {
    return {
        sortSettings: [{ field: 'StartedAt', dir: 'desc' }],
        columnSettings: [
            { Name: 'StartedAt', DisplayName: 'When', orderIndex: 0, width: 160, format: { type: 'datetime', dateFormat: GRID_DAY_FORMAT } },
            { Name: 'ActivityType', DisplayName: 'Type', orderIndex: 1, width: 110 },
            { Name: 'Title', DisplayName: 'Subject', orderIndex: 2, width: 280, pinned: 'left' },
            { Name: 'Direction', DisplayName: 'Direction', orderIndex: 3, width: 90 },
            { Name: 'Status', DisplayName: 'Status', orderIndex: 4, width: 110 },
            { Name: 'SourceSystem', DisplayName: 'Source', orderIndex: 5, width: 120 },
        ],
    };
}

/**
 * Read the shared pipeline view once. Falls back to an in-memory view with the same GridState and
 * DisplayState when the metadata row is not pushed yet.
 *
 * ── ONE READ, MANY GRIDS (bizapps-sales#261) ────────────────────────────────────────────────────
 *
 * The inspect strip and All Deals each used to read this view by name, one after the other, after
 * every other read on the section had finished, and the inspect strip read it again on every slice
 * click. The view does not change between those reads, so the caller reads it once and gives each grid
 * its own copy through {@link DealPipelineViewWith}, which costs no round trip.
 */
export async function LoadDealPipelineViewTemplate(entity: EntityInfo): Promise<MJUserViewEntityExtended> {
    const named = await loadViewByName(SALES_PIPELINE_VIEW_NAME);
    if (named) {
        return named;
    }
    const grid = DealPipelineGridState();
    const display = DealPipelineDisplayState();
    return {
        EntityID: entity.ID,
        Entity: entity.Name,
        Name: SALES_PIPELINE_VIEW_NAME,
        WhereClause: '',
        GridState: JSON.stringify(grid),
        GridStateObject: grid,
        DisplayState: JSON.stringify(display),
        DisplayStateObject: display,
        OrderByClause: 'ClosedAt ASC, ExpectedCloseDate ASC',
    } as unknown as MJUserViewEntityExtended;
}

/**
 * A copy of `template` with `whereClause` overlaid, never saved. With no clause the copy keeps the
 * template's own.
 *
 * A COPY, not the template itself: each grid re-runs when its `ViewEntity` changes identity, and two
 * grids holding one object would share one WhereClause. The saved view is copied through
 * `LoadFromData`, which reads nothing from the server.
 */
export async function DealPipelineViewWith(
    template: MJUserViewEntityExtended,
    whereClause?: string,
): Promise<MJUserViewEntityExtended> {
    // The fallback view is a plain object typed as the entity, so the type system cannot see this branch.
    const copy = template instanceof BaseEntity
        ? await copyEntity(template)
        : ({ ...(template as object) } as MJUserViewEntityExtended);
    if (whereClause != null) {
        copy.WhereClause = whereClause;
    }
    return copy;
}

/**
 * A copy of `template` with flag-derived `DealStatusType` conditional formatting rules applied to
 * both `DisplayState` (rendered as badges by `mj-entity-data-grid`) and `GridState` (read by the
 * View Studio). Preserves non-status rules, other view types, and any host column customizations.
 */
export async function WithDealStatusRules(
    template: MJUserViewEntityExtended,
    rows: readonly DealStatusStyleRow[],
): Promise<MJUserViewEntityExtended> {
    const badgeRules = BuildDealStatusConditionalFormatRules(rows);
    const columnRules = BuildDealStatusColumnConditionalRules(rows);
    if (!badgeRules.length) {
        return template;
    }
    const copy = await DealPipelineViewWith(template);
    applyStatusRulesToGridState(copy, columnRules);
    applyStatusRulesToDisplayState(copy, badgeRules);
    return copy;
}

function applyStatusRulesToGridState(
    view: MJUserViewEntityExtended,
    columnRules: MJUserViewEntity_IColumnConditionalRule[],
): void {
    const parsed = parseGridState(view);
    if (!parsed?.columnSettings?.length) {
        return;
    }
    const nextGrid = {
        ...parsed,
        columnSettings: parsed.columnSettings.map((col) =>
            col.Name === DEAL_STATUS_FIELD
                ? { ...col, format: { ...col.format, type: col.format?.type ?? 'text', conditionalRules: columnRules } }
                : col,
        ),
    };
    view.GridState = JSON.stringify(nextGrid);
    if (!(view instanceof BaseEntity)) {
        Object.assign(view, { GridStateObject: nextGrid });
    }
}

function parseGridState(view: MJUserViewEntityExtended): { columnSettings?: GridCol[] } | null {
    if (typeof view.GridState === 'string' && view.GridState.trim()) {
        try {
            return JSON.parse(view.GridState) as { columnSettings?: GridCol[] };
        } catch {
            return null;
        }
    }
    return (view.GridStateObject as { columnSettings?: GridCol[] } | null | undefined) ?? null;
}

function parseDisplayState(view: MJUserViewEntityExtended): MJUserViewEntity_IDisplayState | null {
    if (view.DisplayStateObject) {
        return view.DisplayStateObject;
    }
    if (typeof view.DisplayState === 'string' && view.DisplayState.trim()) {
        try {
            return JSON.parse(view.DisplayState) as MJUserViewEntity_IDisplayState;
        } catch {
            return null;
        }
    }
    return null;
}

function findGridConfigIndex(
    configs: readonly MJUserViewEntity_IViewTypeConfigEntry[],
    viewTypeId: string | null | undefined,
): number {
    const targetId = viewTypeId?.trim().toLowerCase();
    if (targetId) {
        const byId = configs.findIndex((c) => c.viewTypeId.trim().toLowerCase() === targetId);
        if (byId >= 0) return byId;
    }
    const byAlias = configs.findIndex((c) => {
        const id = c.viewTypeId.trim().toLowerCase();
        return id === 'grid' || id === 'gridviewtype' || id === '@lookup:mj: view types.name=grid';
    });
    if (byAlias >= 0) return byAlias;
    const byRules = configs.findIndex((c) => Array.isArray(c.config?.['conditionalFormatRules']));
    if (byRules >= 0) return byRules;
    return configs.findIndex((c) => 'showTotalsFooter' in (c.config ?? {}) || 'gridState' in (c.config ?? {}));
}

interface GridConditionalRuleEntry {
    id?: string;
    field?: string;
}

interface GridViewTypeConfigPayload {
    conditionalFormatRules?: GridConditionalRuleEntry[];
}

function isDealStatusRule(rule: GridConditionalRuleEntry | null | undefined): boolean {
    return typeof rule?.field === 'string' && rule.field.trim().toLowerCase() === DEAL_STATUS_FIELD.toLowerCase();
}

function isManagedDealStatusRule(rule: GridConditionalRuleEntry | null | undefined): boolean {
    if (!isDealStatusRule(rule)) {
        return false;
    }
    return typeof rule?.id === 'string' && rule.id.startsWith(DEAL_STATUS_RULE_ID_PREFIX);
}

function cloneViewTypeConfigs(
    raw:
        | readonly MJUserViewEntity_IViewTypeConfigEntry[]
        | Record<string, MJUserViewEntity_IViewTypeConfigEntry['config']>
        | null
        | undefined,
): MJUserViewEntity_IViewTypeConfigEntry[] {
    if (Array.isArray(raw)) {
        return raw.map((entry) => ({ viewTypeId: entry.viewTypeId, config: { ...entry.config } }));
    }
    if (raw && typeof raw === 'object') {
        const out: MJUserViewEntity_IViewTypeConfigEntry[] = [];
        for (const [viewTypeId, config] of Object.entries(raw)) {
            if (config && typeof config === 'object' && !Array.isArray(config)) {
                out.push({ viewTypeId, config: { ...config } });
            }
        }
        return out;
    }
    return [];
}

/**
 * Extracts per-view-type configs from a view's `DisplayState`, ready to pass to
 * `mj-entity-viewer`'s `[ViewTypeConfigs]` input so quiet refreshes and fallback views
 * always push updated conditional formatting rules to the mounted grid renderer.
 */
export function ViewTypeConfigsOf(
    view: MJUserViewEntityExtended | null | undefined,
): MJUserViewEntity_IViewTypeConfigEntry[] | null {
    if (!view) {
        return null;
    }
    const display = parseDisplayState(view);
    const entries = cloneViewTypeConfigs(display?.viewTypeConfigs);
    return entries.length > 0 ? entries : null;
}

/** Stable serialization key for comparing derived `[ViewTypeConfigs]` across refreshes. */
export function ViewTypeConfigsKey(
    configs: readonly MJUserViewEntity_IViewTypeConfigEntry[] | null | undefined,
): string {
    return JSON.stringify(configs ?? null);
}

function extractGridStatusRules(
    configs: readonly MJUserViewEntity_IViewTypeConfigEntry[],
    gridViewTypeId?: string | null,
): GridConditionalRuleEntry[] {
    const idx = findGridConfigIndex(configs, gridViewTypeId);
    if (idx < 0) {
        return [];
    }
    const payload = configs[idx].config as GridViewTypeConfigPayload;
    const rules = Array.isArray(payload.conditionalFormatRules) ? payload.conditionalFormatRules : [];
    return rules.filter((rule) => isDealStatusRule(rule));
}

function appendMissingNonGridEntries(
    merged: MJUserViewEntity_IViewTypeConfigEntry[],
    derived: readonly MJUserViewEntity_IViewTypeConfigEntry[],
    derivedGridIdx: number,
): void {
    for (let i = 0; i < derived.length; i++) {
        if (i === derivedGridIdx) continue;
        const entry = derived[i];
        const key = entry.viewTypeId.trim().toLowerCase();
        if (!merged.some((m) => m.viewTypeId.trim().toLowerCase() === key)) {
            merged.push({ viewTypeId: entry.viewTypeId, config: { ...entry.config } });
        }
    }
}

/**
 * Merges updated flag-derived `DealStatusType` badge rules from `derived` into a mounted viewer's
 * `live` configs, preserving in-session user settings (`showTotalsFooter`, custom conditional format
 * rules, column pins, density, etc.) while refreshing the managed `deal-status-*` rules.
 */
export function MergeLiveViewTypeConfigs(
    live: readonly MJUserViewEntity_IViewTypeConfigEntry[] | null | undefined,
    derived: readonly MJUserViewEntity_IViewTypeConfigEntry[] | null | undefined,
    gridViewTypeId?: string | null,
): MJUserViewEntity_IViewTypeConfigEntry[] | null {
    if (!derived?.length) {
        return null;
    }
    if (!live?.length) {
        return cloneViewTypeConfigs(derived);
    }
    const merged = cloneViewTypeConfigs(live);
    const derivedGridIdx = findGridConfigIndex(derived, gridViewTypeId);
    const derivedGridId = derivedGridIdx >= 0 ? derived[derivedGridIdx].viewTypeId : null;
    const statusRules = extractGridStatusRules(derived, gridViewTypeId);

    let liveGridIdx = findGridConfigIndex(merged, gridViewTypeId ?? derivedGridId);
    if (liveGridIdx < 0 && derivedGridId) {
        liveGridIdx = findGridConfigIndex(merged, derivedGridId);
    }
    if (liveGridIdx >= 0) {
        const payload = merged[liveGridIdx].config as GridViewTypeConfigPayload;
        const currentRules = Array.isArray(payload.conditionalFormatRules) ? payload.conditionalFormatRules : [];
        const keptRules = currentRules.filter((rule) => !isManagedDealStatusRule(rule));
        merged[liveGridIdx] = {
            viewTypeId: merged[liveGridIdx].viewTypeId,
            config: { ...merged[liveGridIdx].config, conditionalFormatRules: [...keptRules, ...statusRules] },
        };
    } else if (derivedGridIdx >= 0) {
        merged.push({
            viewTypeId: gridViewTypeId?.trim() || derived[derivedGridIdx].viewTypeId,
            config: { ...derived[derivedGridIdx].config },
        });
    }
    appendMissingNonGridEntries(merged, derived, derivedGridIdx);
    return merged;
}

function applyStatusRulesToDisplayState(
    view: MJUserViewEntityExtended,
    badgeRules: DealGridConditionalFormatRule[],
): void {
    const existing = parseDisplayState(view);
    const configs = cloneViewTypeConfigs(existing?.viewTypeConfigs);
    const idx = findGridConfigIndex(configs, view.ViewTypeID);
    const resolvedGridKey = view.ViewTypeID?.trim() || GRID_VIEW_TYPE_KEY;
    if (idx >= 0) {
        const payload = configs[idx].config as GridViewTypeConfigPayload;
        const currentRules = Array.isArray(payload.conditionalFormatRules) ? payload.conditionalFormatRules : [];
        const kept = currentRules.filter((rule) => !isDealStatusRule(rule));
        const entryId = configs[idx].viewTypeId.trim().startsWith('@lookup:')
            ? resolvedGridKey
            : configs[idx].viewTypeId;
        configs[idx] = {
            viewTypeId: entryId,
            config: { ...configs[idx].config, conditionalFormatRules: [...kept, ...badgeRules] },
        };
    } else {
        configs.push({
            viewTypeId: resolvedGridKey,
            config: { conditionalFormatRules: badgeRules },
        });
    }
    const nextDisplay: MJUserViewEntity_IDisplayState = {
        ...(existing ?? { defaultMode: 'grid' }),
        defaultMode: existing?.defaultMode ?? 'grid',
        viewTypeConfigs: configs,
    };
    if (view instanceof BaseEntity) {
        view.DisplayStateObject = nextDisplay;
    } else {
        Object.assign(view as object, {
            DisplayState: JSON.stringify(nextDisplay),
            DisplayStateObject: nextDisplay,
        });
    }
}

/**
 * A copy of `template` with the Pipeline column hidden, for the `HidePipelines` setting. The saved view
 * is left as it is, so turning the setting off brings the column back.
 */
export async function WithoutPipelineColumn(template: MJUserViewEntityExtended): Promise<MJUserViewEntityExtended> {
    const copy = await DealPipelineViewWith(template);
    const grid = JSON.parse(copy.GridState || '{}') as { columnSettings?: GridCol[] };
    grid.columnSettings = (grid.columnSettings ?? []).map((c) => (c.Name === 'Pipeline' ? { ...c, hidden: true } : c));
    copy.GridState = JSON.stringify(grid);
    if (!(copy instanceof BaseEntity)) {
        // The fallback view is a plain object, and the grid reads the parsed state off it directly.
        Object.assign(copy, { GridStateObject: grid });
    }
    return copy;
}

async function copyEntity(template: MJUserViewEntityExtended): Promise<MJUserViewEntityExtended> {
    const copy = await new Metadata().GetEntityObject<MJUserViewEntityExtended>('MJ: User Views');
    await copy.LoadFromData(template.GetAll());
    return copy;
}

export function SyntheticActivityView(entity: EntityInfo, whereClause: string): MJUserViewEntityExtended {
    const grid = DealActivityGridState();
    return {
        EntityID: entity.ID,
        Entity: entity.Name,
        Name: 'Deal activities',
        WhereClause: whereClause,
        GridState: JSON.stringify(grid),
        GridStateObject: grid,
        OrderByClause: 'StartedAt DESC',
    } as unknown as MJUserViewEntityExtended;
}

async function loadViewByName(name: string): Promise<MJUserViewEntityExtended | null> {
    // One round trip: the row comes back as the entity object, rather than an ID to `Load` afterwards.
    const rv = new RunView();
    const found = await rv.RunView<MJUserViewEntityExtended>({
        EntityName: 'MJ: User Views',
        ExtraFilter: `Name = '${name.replace(/'/g, "''")}'`,
        MaxRows: 1,
        ResultType: 'entity_object',
    });
    return found.Success ? (found.Results?.[0] ?? null) : null;
}

export function DealInListWhere(ids: readonly string[]): string {
    const clean = ids.filter(Boolean);
    if (!clean.length) return '1 = 0';
    return `ID IN (${clean.map((id) => `'${id.replace(/'/g, "''")}'`).join(',')})`;
}

const sqlString = (value: string): string => `'${value.replace(/'/g, "''")}'`;
const sqlList = (values: readonly string[]): string => `(${values.map(sqlString).join(', ')})`;

/** An entity's schema and base view, read from metadata so no schema name is hardcoded here. MJAPI accepts a subquery only on a base view. */
export interface SqlTable {
    SchemaName: string;
    BaseView: string;
}

const tableRef = (t: SqlTable): string => `[${t.SchemaName}].[${t.BaseView}]`;

/** The tables an Inspect filter reads type flags from. */
export interface InspectTables {
    Status: SqlTable;
    Pipeline: SqlTable;
    Forecast: SqlTable;
}

/** What narrows an Inspect list beside its own slice: the period, the filter bar, and an argument. */
export interface InspectScope {
    /** The selected period. Applied only to the keys in `PERIOD_BOUND_KEYS`. */
    Window?: PeriodWindow;
    Filters?: DashboardFilters;
    /** The stage ID for `stage`; the owner's employee ID, or `NO_OWNER_ARG`, for `owner`. */
    Arg?: string | null;
    /** The deals the Product company filter keeps, from `LoadProductCompanyDealIDs`. Read only while that filter is set. */
    ProductDealIDs?: readonly string[] | null;
}

/** The Inspect slices {@link InspectCriteriaWhere} expresses as criteria. `idle` is a list of IDs. */
export type CriteriaInspectKey = Exclude<InspectKey, 'idle'>;

/**
 * The filter bar's lists as a filter on the Deals view, for All Deals (bc-aidp-next-golive#453): the
 * same criteria the Inspect lists apply, with no period. Empty when no list is set, so the grid lists
 * every deal.
 */
export function DealFiltersWhere(filters: DashboardFilters, productDealIDs: readonly string[] | null): string {
    return filterParts(filters, productDealIDs).join(' AND ');
}

/**
 * The filter bar's lists as criteria on the Deals view, the same rule each dashboard query applies.
 *
 * Product company keeps a deal when one line of its order belongs to a selected company. That rule is
 * NOT written here as a subquery over Order Lines (bizapps-sales#690): MJ 6.3 refuses an ExtraFilter
 * subquery over an entity that is row-filtered for the caller, and Order Lines is, for every Sales
 * User. `productDealIDs` are the deals `Sales: Deal Roster` keeps for the same companies, so the list
 * and the figures share one definition, and the Deals view still applies the caller's own access.
 */
function filterParts(filters: DashboardFilters, productDealIDs: readonly string[] | null | undefined): string[] {
    const parts: string[] = [];
    if (filters.CompanyIDs.length) parts.push(`CompanyID IN ${sqlList(filters.CompanyIDs)}`);
    if (filters.OwnerEmployeeIDs.length) parts.push(`OwnerEmployeeID IN ${sqlList(filters.OwnerEmployeeIDs)}`);
    if (filters.PipelineIDs.length) parts.push(`PipelineID IN ${sqlList(filters.PipelineIDs)}`);
    const stage = stageFilterPart(filters.StageIDs);
    if (stage) parts.push(stage);
    if (filters.ProductCompanyIDs.length) {
        // Unresolved IDs match no deal, rather than ignoring the filter and listing deals the figure did not count.
        parts.push(productDealIDs ? DealInListWhere(productDealIDs) : '1 = 0');
    }
    return parts;
}

/**
 * The Stage list as one criterion (bc-aidp-next-golive#488): the picked stages, or no stage on a pipeline
 * whose "No stage" entry is picked. The same rule as the queries' `StageIDs` / `UnstagedPipelineIDs`.
 */
function stageFilterPart(ids: readonly string[]): string | null {
    const split = SplitStageIDs(ids);
    const either: string[] = [];
    if (split.StageIDs.length) either.push(`PipelineStageID IN ${sqlList(split.StageIDs)}`);
    if (split.UnstagedPipelineIDs.length) either.push(`(PipelineStageID IS NULL AND PipelineID IN ${sqlList(split.UnstagedPipelineIDs)})`);
    if (!either.length) return null;
    return either.length === 1 ? either[0] : `(${either.join(' OR ')})`;
}

/** `column` inside the window. A null bound is no bound; a NULL date fails a bounded window. */
function windowParts(column: string, window: PeriodWindow | undefined): string[] {
    const parts: string[] = [];
    if (window?.Start) parts.push(`${column} >= ${sqlString(window.Start)}`);
    if (window?.End) parts.push(`${column} <= ${sqlString(window.End)}`);
    return parts;
}

/**
 * An Inspect slice as a filter on the Deals view, built from the slice's own criteria (bizapps-sales#449).
 *
 * Each case is the server-side form of the same case in `FilterInspect` and of the matching column in
 * `dashboard-summary.sql` / `win-rate.sql`, so the grid lists the deals the figure counted:
 *
 *  - open slices are OPEN deals (the status's `IsOpen` flag) in pipelines that count toward the forecast
 *    (`Pipeline.IncludeInForecast`), unless the Pipeline filter names pipelines, which includes them;
 *  - forecast slices read the category's `IncludeInCommit` / `IncludeInBestCase` / `IncludeInPipeline`
 *    flags; a deal with no category counts toward the pipeline, as the roster's `ISNULL(…, 1)` does;
 *  - the period bounds open slices on `ExpectedCloseDate` and `won` / `closed` on `ActualCloseDate`
 *    (bc-aidp-next-golive#350). The attention slices and `closing` ignore it;
 *  - date buckets compare `ExpectedCloseDate` with the same business-day bounds the buckets use;
 *  - the filter bar's lists narrow every slice.
 */
export function InspectCriteriaWhere(
    key: CriteriaInspectKey,
    tables: InspectTables,
    today: string,
    scope: InspectScope = {},
): string {
    const filters = scope.Filters ?? NO_FILTERS;
    const bounded = PERIOD_BOUND_KEYS.includes(key) ? scope.Window : undefined;
    const status = (flag: string): string => `DealStatusTypeID IN (SELECT ID FROM ${tableRef(tables.Status)} WHERE ${flag} = 1)`;
    if (key === 'won' || key === 'closed') {
        return [status(key === 'won' ? 'IsWon' : 'IsClosed'), ...windowParts('ActualCloseDate', bounded), ...filterParts(filters, scope.ProductDealIDs)].join(' AND ');
    }
    const open = [
        status('IsOpen'),
        // Naming pipelines in the filter includes them, as the summary query's PipelineIDs does.
        ...(filters.PipelineIDs.length ? [] : [`PipelineID IN (SELECT ID FROM ${tableRef(tables.Pipeline)} WHERE IncludeInForecast = 1)`]),
    ];
    return [...open, ...sliceParts(key, tables, today, scope.Arg ?? null), ...windowParts('ExpectedCloseDate', bounded), ...filterParts(filters, scope.ProductDealIDs)]
        .join(' AND ');
}

/** The criteria one open slice adds to "open, in the forecast". */
function sliceParts(key: Exclude<CriteriaInspectKey, 'won' | 'closed'>, tables: InspectTables, today: string, arg: string | null): string[] {
    const category = (flags: string): string => `ForecastCategoryTypeID IN (SELECT ID FROM ${tableRef(tables.Forecast)} WHERE ${flags})`;
    const notCategory = (flags: string): string =>
        `(ForecastCategoryTypeID IS NULL OR ForecastCategoryTypeID NOT IN (SELECT ID FROM ${tableRef(tables.Forecast)} WHERE ${flags}))`;
    const inPipeline = notCategory('IncludeInPipeline = 0');
    const bounds = InspectDateBounds(today);
    switch (key) {
        case 'closing':
            return [`ExpectedCloseDate >= ${sqlString(today)}`, `ExpectedCloseDate <= ${sqlString(bounds.ClosingEnd)}`];
        case 'commit':
            return [inPipeline, category('IncludeInCommit = 1')];
        case 'best':
            return [inPipeline, notCategory('IncludeInCommit = 1'), category('IncludeInBestCase = 1')];
        case 'pipe':
        case 'weighted':
            return [inPipeline];
        case 'remainder':
            return [notCategory('IncludeInPipeline = 0 OR IncludeInCommit = 1 OR IncludeInBestCase = 1')];
        case 'slipped':
            return ['ExpectedCloseDate IS NOT NULL', `ExpectedCloseDate < ${sqlString(today)}`];
        case 'noowner':
            return ['OwnerEmployeeID IS NULL'];
        case 'nodate':
            return ['ExpectedCloseDate IS NULL'];
        case 'week':
            return [`ExpectedCloseDate >= ${sqlString(today)}`, `ExpectedCloseDate <= ${sqlString(bounds.WeekEnd)}`];
        case 'month':
            return [`ExpectedCloseDate > ${sqlString(bounds.WeekEnd)}`, `ExpectedCloseDate <= ${sqlString(bounds.MonthEnd)}`];
        case 'later':
            return [`ExpectedCloseDate > ${sqlString(bounds.LaterFrom)}`];
        case 'stage':
            return stageParts(arg);
        case 'owner':
            return [
                inPipeline,
                category('IncludeInCommit = 1'),
                !arg || arg === NO_OWNER_ARG ? 'OwnerEmployeeID IS NULL' : `OwnerEmployeeID = ${sqlString(arg)}`,
            ];
    }
}

/** A `stage` argument as criteria: a stage ID, or `unstaged:<pipeline ID>` for that pipeline's unstaged deals. */
function stageParts(arg: string | null): string[] {
    if (!arg || arg.toLowerCase().startsWith('unstaged')) {
        const pipeline = (arg ?? '').slice('unstaged:'.length);
        return ['PipelineStageID IS NULL', ...(pipeline ? [`PipelineID = ${sqlString(pipeline)}`] : [])];
    }
    return [`PipelineStageID = ${sqlString(arg)}`];
}

/**
 * The deals the Won tile counts, as a filter on the Deals view (bizapps-sales#209).
 *
 * The same predicate as `WonCount` in `dashboard-summary.sql`: the status's `IsWon` FLAG, and
 * `ActualCloseDate` inside the window when it has bounds. `ActualCloseDate` is a DATE column, so
 * `<= End` includes every deal won on the last day. With no bounds ("All time") every won deal matches,
 * including one with no close date; with bounds such a deal does not. A thin wrapper over
 * {@link InspectCriteriaWhere}'s `won` case, kept for its callers.
 */
export function DealWonInPeriodWhere(
    statusTable: SqlTable,
    window?: PeriodWindow,
    filters: DashboardFilters = NO_FILTERS,
    productDealIDs: readonly string[] | null = null,
): string {
    const tables: InspectTables = { Status: statusTable, Pipeline: statusTable, Forecast: statusTable };
    return InspectCriteriaWhere('won', tables, '', { Window: window, Filters: filters, ProductDealIDs: productDealIDs });
}

/**
 * The record behind a grid's linked cell, or null when it cannot be opened.
 *
 * `mj-entity-viewer` does not open a linked cell's record itself: it emits `OpenRelatedRecordRequested`
 * and leaves routing to the host. This is the resolution MJ's own Explorer hosts do: the related entity
 * can be any entity, so the key is read against its metadata rather than assumed to be `ID`. An entity
 * this host does not know, or a missing key, is not a click that can be honoured.
 */
export function RelatedRecordTarget(
    nav: ViewRelatedRecordNavigation | null | undefined,
): { EntityName: string; Key: CompositeKey } | null {
    if (!nav?.entityName || nav.recordKey === null || nav.recordKey === undefined || nav.recordKey === '') {
        return null;
    }
    const entity = new Metadata().Entities.find((e) => e.Name === nav.entityName);
    if (!entity) {
        return null;
    }
    return { EntityName: entity.Name, Key: CompositeKey.FromURLSegment(entity, String(nav.recordKey)) };
}

export { MJS_ENTITIES };
