// @vitest-environment jsdom
import '@angular/compiler';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest';
import { CommonModule } from '@angular/common';
import { CUSTOM_ELEMENTS_SCHEMA } from '@angular/core';
import { By } from '@angular/platform-browser';
import { TestBed } from '@angular/core/testing';
import { Metadata, RunView, type EntityFieldInfo, type EntityInfo, type IMetadataProvider, type UserInfo } from '@memberjunction/core';
import { UserInfoEngine, type MJUserViewEntityExtended, type MJViewTypeEntity } from '@memberjunction/core-entities';
import {
    EntityDataGridComponent,
    EntityViewerComponent,
    EntityViewerModule,
    GridViewRendererComponent,
    GridViewType,
    ViewTypeEngine,
} from '@memberjunction/ng-entity-viewer';
import { NavigationService } from '@memberjunction/ng-shared';
import { BusinessTimeZoneEngine } from '@mj-biz-apps/common-entities';

import * as dealViews from '../lib/pages/deal-views';
import { SalesSettings } from '../lib/data/sales-settings';
import { MJSSalesSectionComponent } from '../lib/sections/sales-section.component';
import { DealWorkspaceService } from '../lib/workspace/deal-workspace.service';
import {
    configureSection,
    initSectionTestEnvironment,
    mountSection,
    stubService,
} from './helpers/sales-section-mount';

const REPO_ROOT = join(dirname(fileURLToPath(import.meta.url)), '..', '..', '..', '..');
const PIPELINE_VIEW_PATH = join(REPO_ROOT, 'metadata', 'user-views', '.sales-pipeline-view.json');
const STATUS_TYPES_PATH = join(REPO_ROOT, 'metadata', 'deal-status-types', '.deal-status-types.json');

interface SeededStatusRecord {
    fields: {
        Name: string;
        IsWon: boolean;
        IsLost: boolean;
        IsOpen: boolean;
        IsClosed: boolean;
    };
}

interface ConditionalRule {
    condition: string;
    value?: string | number | boolean;
    style: {
        color?: string;
        backgroundColor?: string;
        bold?: boolean;
    };
}

interface GridFormatRule {
    id: string;
    field: string;
    style: string;
    op?: string;
    value?: string | number | boolean | null;
    tone?: string;
}

interface GridColumnSetting {
    Name: string;
    DisplayName?: string;
    orderIndex?: number;
    hidden?: boolean;
    format?: {
        type?: string;
        decimals?: number;
        align?: string;
        currencyCode?: string;
        conditionalRules?: ConditionalRule[];
    };
}

interface PipelineViewMetadataRecord {
    fields: {
        Name: string;
        ViewTypeID?: string;
        GridState: string;
        DisplayState?: {
            defaultMode?: string;
            viewTypeConfigs?: Array<{
                viewTypeId: string;
                config: {
                    conditionalFormatRules?: GridFormatRule[];
                };
            }>;
        };
    };
}

const SEEDED_STATUSES = (JSON.parse(readFileSync(STATUS_TYPES_PATH, 'utf8')) as SeededStatusRecord[]).map(
    (r) => r.fields,
);

function readPipelineViewMetadata(): PipelineViewMetadataRecord {
    const records = JSON.parse(readFileSync(PIPELINE_VIEW_PATH, 'utf8')) as PipelineViewMetadataRecord[];
    const match = records.find((r) => r.fields.Name === dealViews.SALES_PIPELINE_VIEW_NAME);
    if (!match) {
        throw new Error(`Expected ${dealViews.SALES_PIPELINE_VIEW_NAME} in ${PIPELINE_VIEW_PATH}`);
    }
    return match;
}

function expectedToneFor(status: { IsWon: boolean; IsLost: boolean; IsOpen: boolean }): string {
    if (status.IsWon) return 'success';
    if (status.IsLost) return 'error';
    if (status.IsOpen) return 'info';
    return 'warning';
}

beforeAll(initSectionTestEnvironment);

describe('Sales: Pipeline metadata view (#300)', () => {
    it('drops hardcoded USD on Amount and keeps the Currency column', () => {
        const meta = readPipelineViewMetadata();
        const grid = JSON.parse(meta.fields.GridState) as { columnSettings: GridColumnSetting[] };
        const amount = grid.columnSettings.find((c) => c.Name === 'Amount');
        const currency = grid.columnSettings.find((c) => c.Name === 'CurrencyID');

        expect(amount?.format).toEqual({ type: 'number', decimals: 0, align: 'right' });
        expect(amount?.format).not.toHaveProperty('currencyCode');
        expect(currency).toMatchObject({ DisplayName: 'Currency', orderIndex: 7 });
    });

    it('colours every seeded status in GridState conditionalRules, styling Abandoned as lost and On Hold distinctly', () => {
        const meta = readPipelineViewMetadata();
        const grid = JSON.parse(meta.fields.GridState) as { columnSettings: GridColumnSetting[] };
        const statusCol = grid.columnSettings.find((c) => c.Name === 'DealStatusType');
        const rules = statusCol?.format?.conditionalRules ?? [];

        for (const status of SEEDED_STATUSES) {
            const rule = rules.find((r) => r.value === status.Name);
            expect(rule, `missing GridState conditional rule for seeded status "${status.Name}"`).toBeDefined();
            expect(rule?.style.color).toMatch(/^var\(--mj-status-/);
            expect(rule?.style.backgroundColor).toMatch(/^var\(--mj-status-/);
        }

        const lostRule = rules.find((r) => r.value === 'Lost');
        const abandonedRule = rules.find((r) => r.value === 'Abandoned');
        const openRule = rules.find((r) => r.value === 'Open');
        const wonRule = rules.find((r) => r.value === 'Won');
        const holdRule = rules.find((r) => r.value === 'On Hold');

        expect(abandonedRule?.style).toEqual(lostRule?.style);
        expect(holdRule?.style).not.toEqual(lostRule?.style);
        expect(holdRule?.style).not.toEqual(openRule?.style);
        expect(holdRule?.style).not.toEqual(wonRule?.style);
    });

    it('ships Grid DisplayState conditionalFormatRules for every seeded status so mj-entity-data-grid renders badges', () => {
        const meta = readPipelineViewMetadata();
        const gridConfig = meta.fields.DisplayState?.viewTypeConfigs?.find(
            (v) => v.viewTypeId.includes('Grid'),
        );
        const rules = gridConfig?.config?.conditionalFormatRules ?? [];

        expect(meta.fields.DisplayState?.defaultMode).toBe('grid');
        expect(rules.length).toBeGreaterThanOrEqual(SEEDED_STATUSES.length);

        for (const status of SEEDED_STATUSES) {
            const rule = rules.find((r) => r.field === 'DealStatusType' && r.value === status.Name);
            expect(rule, `missing DisplayState badge rule for "${status.Name}"`).toBeDefined();
            expect(rule?.style).toBe('badge');
            expect(rule?.op).toBe('eq');
            expect(rule?.tone).toBe(expectedToneFor(status));
        }

        const lost = rules.find((r) => r.value === 'Lost');
        const abandoned = rules.find((r) => r.value === 'Abandoned');
        const open = rules.find((r) => r.value === 'Open');
        const won = rules.find((r) => r.value === 'Won');
        const onHold = rules.find((r) => r.value === 'On Hold');

        expect(abandoned?.tone).toBe(lost?.tone);
        expect(onHold?.tone).not.toBe(lost?.tone);
        expect(onHold?.tone).not.toBe(open?.tone);
        expect(onHold?.tone).not.toBe(won?.tone);
    });
});

describe('DealPipelineGridState and flag-driven status rules (#300)', () => {
    afterEach(() => {
        vi.restoreAllMocks();
    });

    it('includes Abandoned (styled as lost) and On Hold (distinct) in the default fallback GridState', () => {
        const columns = dealViews.DealPipelineGridState().columnSettings as GridColumnSetting[];
        const statusCol = columns.find((c) => c.Name === 'DealStatusType');
        const rules = statusCol?.format?.conditionalRules ?? [];

        const lostRule = rules.find((r) => r.value === 'Lost');
        const abandonedRule = rules.find((r) => r.value === 'Abandoned');
        const openRule = rules.find((r) => r.value === 'Open');
        const wonRule = rules.find((r) => r.value === 'Won');
        const holdRule = rules.find((r) => r.value === 'On Hold');

        expect(abandonedRule, 'Abandoned must have a rule').toBeDefined();
        expect(holdRule, 'On Hold must have a rule').toBeDefined();
        expect(abandonedRule?.style).toEqual(lostRule?.style);
        expect(holdRule?.style).not.toEqual(lostRule?.style);
        expect(holdRule?.style).not.toEqual(openRule?.style);
        expect(holdRule?.style).not.toEqual(wonRule?.style);
    });

    it('derives Grid DisplayState badge rules strictly from IsWon/IsLost/IsOpen flags, even for renamed or custom statuses', async () => {
        const customStatuses = [
            { Name: 'Signed', IsWon: true, IsLost: false, IsOpen: false },
            { Name: 'Withdrawn', IsWon: false, IsLost: true, IsOpen: false },
            { Name: 'Disqualified', IsWon: false, IsLost: true, IsOpen: false },
            { Name: 'Active', IsWon: false, IsLost: false, IsOpen: true },
            { Name: 'Deferred', IsWon: false, IsLost: false, IsOpen: false },
        ];

        const baseGrid = dealViews.DealPipelineGridState();
        const legacyTemplate = {
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            WhereClause: '',
            GridState: JSON.stringify(baseGrid),
            GridStateObject: baseGrid,
            DisplayState: null,
            DisplayStateObject: null,
        } as unknown as MJUserViewEntityExtended;

        expect(typeof dealViews.WithDealStatusRules).toBe('function');
        const styled = await dealViews.WithDealStatusRules(legacyTemplate, customStatuses);

        expect(styled).not.toBe(legacyTemplate);
        expect(legacyTemplate.DisplayState).toBeNull();

        const displayState = styled.DisplayStateObject as {
            defaultMode?: string;
            viewTypeConfigs?: Array<{ viewTypeId: string; config: { conditionalFormatRules?: GridFormatRule[] } }>;
        };
        const badgeRules = displayState?.viewTypeConfigs?.[0]?.config?.conditionalFormatRules ?? [];

        expect(badgeRules.find((r) => r.value === 'Signed')).toMatchObject({ field: 'DealStatusType', style: 'badge', op: 'eq', tone: 'success' });
        expect(badgeRules.find((r) => r.value === 'Withdrawn')).toMatchObject({ field: 'DealStatusType', style: 'badge', op: 'eq', tone: 'error' });
        expect(badgeRules.find((r) => r.value === 'Disqualified')).toMatchObject({ field: 'DealStatusType', style: 'badge', op: 'eq', tone: 'error' });
        expect(badgeRules.find((r) => r.value === 'Active')).toMatchObject({ field: 'DealStatusType', style: 'badge', op: 'eq', tone: 'info' });
        expect(badgeRules.find((r) => r.value === 'Deferred')).toMatchObject({ field: 'DealStatusType', style: 'badge', op: 'eq', tone: 'warning' });

        const gridCols = (JSON.parse(styled.GridState || '{}') as { columnSettings: GridColumnSetting[] }).columnSettings;
        const colRules = gridCols.find((c) => c.Name === 'DealStatusType')?.format?.conditionalRules ?? [];
        expect(colRules.find((r) => r.value === 'Withdrawn')?.style).toEqual(colRules.find((r) => r.value === 'Disqualified')?.style);
        expect(colRules.find((r) => r.value === 'Deferred')?.style).not.toEqual(colRules.find((r) => r.value === 'Active')?.style);
    });

    it('preserves non-status conditionalFormatRules and existing Grid viewTypeId UUID when updating DisplayState', async () => {
        const gridViewTypeId = '11111111-2222-3333-4444-555555555555';
        const existingDisplayState = {
            defaultMode: 'grid' as const,
            viewTypeConfigs: [
                {
                    viewTypeId: gridViewTypeId,
                    config: {
                        density: 'compact',
                        conditionalFormatRules: [
                            { id: 'deal-prob-bar', field: 'Probability', style: 'progress_bar', maxValue: 100, tone: 'brand' },
                            { id: 'stale-status', field: 'DealStatusType', style: 'badge', op: 'eq', value: 'Old', tone: 'info' },
                        ],
                    },
                },
            ],
        };
        const template = {
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            ViewTypeID: gridViewTypeId,
            WhereClause: '',
            GridState: JSON.stringify(dealViews.DealPipelineGridState()),
            DisplayState: JSON.stringify(existingDisplayState),
            DisplayStateObject: existingDisplayState,
        } as unknown as MJUserViewEntityExtended;

        const styled = await dealViews.WithDealStatusRules(template, SEEDED_STATUSES);
        const outDisplay = styled.DisplayStateObject as {
            viewTypeConfigs?: Array<{ viewTypeId: string; config: { density?: string; conditionalFormatRules?: GridFormatRule[] } }>;
        };
        const entry = outDisplay.viewTypeConfigs?.find((e) => e.viewTypeId === gridViewTypeId);

        expect(outDisplay.viewTypeConfigs).toHaveLength(1);
        expect(entry?.config.density).toBe('compact');
        const rules = entry?.config.conditionalFormatRules ?? [];
        expect(rules.find((r) => r.id === 'deal-prob-bar')).toBeDefined();
        expect(rules.find((r) => r.id === 'stale-status')).toBeUndefined();
        expect(rules.find((r) => r.value === 'Abandoned')?.tone).toBe('error');
        expect(rules.find((r) => r.value === 'On Hold')?.tone).toBe('warning');
    });

    it('attaches default DisplayState status rules to the in-memory fallback view when the saved view is absent', async () => {
        vi.spyOn(RunView.prototype, 'RunView').mockResolvedValue({ Success: true, Results: [] } as never);
        const entity = { ID: 'deal-entity', Name: 'MJ_BizApps_Sales: Deals' } as EntityInfo;

        const view = await dealViews.LoadDealPipelineViewTemplate(entity);
        const displayState = view.DisplayStateObject as {
            defaultMode?: string;
            viewTypeConfigs?: Array<{ viewTypeId: string; config: { conditionalFormatRules?: GridFormatRule[] } }>;
        };
        const rules = displayState?.viewTypeConfigs?.[0]?.config?.conditionalFormatRules ?? [];

        expect(displayState?.defaultMode).toBe('grid');
        expect(rules.find((r) => r.value === 'Abandoned')?.tone).toBe('error');
        expect(rules.find((r) => r.value === 'On Hold')?.tone).toBe('warning');
    });
});

describe('MJSSalesSectionComponent applies flag-derived status rules to All deals and Inspect grids (#300)', () => {
    afterEach(() => {
        TestBed.resetTestingModule();
        vi.restoreAllMocks();
    });

    it('applies live DealStatusTypes flags onto both AllDealsView and InspectView even when the DB view predates DisplayState', async () => {
        const legacyGrid = {
            sortSettings: [{ field: 'ClosedAt', dir: 'asc' }],
            columnSettings: [
                { Name: 'Name', DisplayName: 'Deal', orderIndex: 0, width: 260 },
                { Name: 'Pipeline', DisplayName: 'Pipeline', orderIndex: 1, width: 140 },
                {
                    Name: 'DealStatusType',
                    DisplayName: 'Status',
                    orderIndex: 2,
                    width: 110,
                    format: {
                        type: 'text',
                        conditionalRules: [
                            { condition: 'contains', value: 'Won', style: { color: '#047857', backgroundColor: '#d1fae5', bold: true } },
                        ],
                    },
                },
                { Name: 'Amount', DisplayName: 'Amount', orderIndex: 3, width: 120, format: { type: 'number', decimals: 0, align: 'right' } },
            ],
        };
        const legacySavedView = {
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            WhereClause: '',
            GridState: JSON.stringify(legacyGrid),
            GridStateObject: legacyGrid,
            DisplayState: null,
            DisplayStateObject: null,
        } as unknown as MJUserViewEntityExtended;

        vi.spyOn(RunView.prototype, 'RunView').mockResolvedValue({
            Success: true,
            Results: [legacySavedView],
        } as never);
        vi.spyOn(Metadata.prototype, 'Entities', 'get').mockReturnValue([
            { ID: 'deal-entity', Name: 'MJ_BizApps_Sales: Deals', SchemaName: '__mj_BizAppsSales', BaseTable: 'Deal', BaseView: 'vwDeals' },
        ] as unknown as EntityInfo[]);
        vi.spyOn(SalesSettings, 'LoadHidePipelines').mockResolvedValue(true);

        const service = stubService();
        service.LoadLookups.mockResolvedValue({
            Pipelines: [],
            Stages: [],
            DealTypes: [],
            DealStatusTypes: [
                { ID: 's-open', Name: 'Open', IsOpen: true, IsClosed: false, IsWon: false, IsLost: false, LocksDeal: false },
                { ID: 's-won', Name: 'Won', IsOpen: false, IsClosed: true, IsWon: true, IsLost: false, LocksDeal: true },
                { ID: 's-lost', Name: 'Lost', IsOpen: false, IsClosed: true, IsWon: false, IsLost: true, LocksDeal: true },
                { ID: 's-abandoned', Name: 'Abandoned', IsOpen: false, IsClosed: true, IsWon: false, IsLost: true, LocksDeal: true },
                { ID: 's-hold', Name: 'On Hold', IsOpen: false, IsClosed: false, IsWon: false, IsLost: false, LocksDeal: false },
                { ID: 's-walked', Name: 'Walked Away', IsOpen: false, IsClosed: true, IsWon: false, IsLost: true, LocksDeal: true },
            ],
            ForecastCategoryTypes: [],
            LossReasons: [],
            Accounts: [],
            Contacts: [],
            Companies: [],
            Employees: [],
        });

        configureSection(service);
        const fixture = await mountSection('list');
        const section = fixture.componentInstance;

        for (const [label, view] of [
            ['AllDealsView', section.AllDealsView],
            ['InspectView', section.InspectView],
        ] as const) {
            expect(view, label).not.toBeNull();
            const displayState = view?.DisplayStateObject as {
                viewTypeConfigs?: Array<{ viewTypeId: string; config: { conditionalFormatRules?: GridFormatRule[] } }>;
            };
            const rules = displayState?.viewTypeConfigs?.[0]?.config?.conditionalFormatRules ?? [];
            expect(rules.find((r) => r.value === 'Abandoned')?.tone, `${label} Abandoned`).toBe('error');
            expect(rules.find((r) => r.value === 'Walked Away')?.tone, `${label} Walked Away`).toBe('error');
            expect(rules.find((r) => r.value === 'On Hold')?.tone, `${label} On Hold`).toBe('warning');
            expect(rules.find((r) => r.value === 'Won')?.tone, `${label} Won`).toBe('success');
            expect(rules.find((r) => r.value === 'Open')?.tone, `${label} Open`).toBe('info');

            const cols = (JSON.parse(view?.GridState || '{}') as { columnSettings: GridColumnSetting[] }).columnSettings;
            expect(cols.find((c) => c.Name === 'Pipeline')?.hidden, `${label} keeps HidePipelines`).toBe(true);
            const colRules = cols.find((c) => c.Name === 'DealStatusType')?.format?.conditionalRules ?? [];
            expect(colRules.find((r) => r.value === 'Abandoned'), `${label} GridState Abandoned`).toBeDefined();
            expect(colRules.find((r) => r.value === 'On Hold'), `${label} GridState On Hold`).toBeDefined();
        }

        expect(section.AllDealsViewTypeConfigs).toEqual(section.AllDealsView?.DisplayStateObject?.viewTypeConfigs);
        expect(section.InspectViewTypeConfigs).toEqual(section.InspectView?.DisplayStateObject?.viewTypeConfigs);
    });
});

describe('WithDealStatusRules DisplayState edge cases (#300)', () => {
    it('preserves non-Grid entries when existing DisplayState.viewTypeConfigs uses legacy keyed-object shape', async () => {
        const legacyObjectDisplayState = {
            defaultMode: 'grid' as const,
            viewTypeConfigs: {
                Grid: {
                    density: 'compact',
                    conditionalFormatRules: [
                        { id: 'prob-bar', field: 'Probability', style: 'progress_bar', maxValue: 100, tone: 'brand' },
                    ],
                },
                Cards: { layout: 'compact' },
            },
        };
        const template = {
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            WhereClause: '',
            GridState: JSON.stringify(dealViews.DealPipelineGridState()),
            DisplayState: JSON.stringify(legacyObjectDisplayState),
            DisplayStateObject: legacyObjectDisplayState as unknown as MJUserViewEntityExtended['DisplayStateObject'],
        } as unknown as MJUserViewEntityExtended;

        const styled = await dealViews.WithDealStatusRules(template, SEEDED_STATUSES);
        const configs = dealViews.ViewTypeConfigsOf(styled) ?? [];
        const gridEntry = configs.find((c) => c.viewTypeId === 'Grid');
        const cardsEntry = configs.find((c) => c.viewTypeId === 'Cards');
        const rules = (gridEntry?.config['conditionalFormatRules'] as GridFormatRule[] | undefined) ?? [];

        expect(cardsEntry?.config).toEqual({ layout: 'compact' });
        expect(gridEntry?.config['density']).toBe('compact');
        expect(rules.find((r) => r.id === 'prob-bar')).toBeDefined();
        expect(rules.find((r) => r.value === 'Abandoned')?.tone).toBe('error');
        expect(rules.find((r) => r.value === 'On Hold')?.tone).toBe('warning');
    });

    it('normalizes an unpushed @lookup Grid viewTypeId when updating DisplayState', async () => {
        const meta = readPipelineViewMetadata();
        const rawTemplate = {
            Name: meta.fields.Name,
            ViewTypeID: null,
            WhereClause: '',
            GridState: meta.fields.GridState,
            DisplayState: JSON.stringify(meta.fields.DisplayState),
            DisplayStateObject: meta.fields.DisplayState as unknown as MJUserViewEntityExtended['DisplayStateObject'],
        } as unknown as MJUserViewEntityExtended;

        const styled = await dealViews.WithDealStatusRules(rawTemplate, SEEDED_STATUSES);
        const configs = dealViews.ViewTypeConfigsOf(styled) ?? [];
        expect(configs).toHaveLength(1);
        expect(configs[0].viewTypeId).toBe('Grid');
    });

    it('merges updated status rules into live viewer configs without dropping showTotalsFooter, pins, custom rules, or non-Grid entries', () => {
        const gridUuid = 'E0000001-0000-4000-8000-000000000001';
        const liveConfigs = [
            {
                viewTypeId: gridUuid,
                config: {
                    showTotalsFooter: true,
                    pinnedLeftFields: ['Name'],
                    density: 'compact',
                    conditionalFormatRules: [
                        { id: 'rule_user_amount', field: 'Amount', style: 'badge', op: 'gt', value: '50000', tone: 'brand' },
                        { id: 'rule_user_status', field: 'DealStatusType', style: 'badge', op: 'eq', value: 'VIP', tone: 'brand' },
                        { id: 'deal-status-open', field: 'DealStatusType', style: 'badge', op: 'eq', value: 'Open', tone: 'info' },
                    ],
                },
            },
            {
                viewTypeId: 'cards-uuid',
                config: { layout: 'compact' },
            },
        ];
        const derivedConfigs = [
            {
                viewTypeId: 'Grid',
                config: {
                    conditionalFormatRules: dealViews.BuildDealStatusConditionalFormatRules([
                        ...SEEDED_STATUSES,
                        { Name: 'Deferred', IsWon: false, IsLost: false, IsOpen: false },
                    ]),
                },
            },
        ];

        const merged = dealViews.MergeLiveViewTypeConfigs(liveConfigs, derivedConfigs, gridUuid);
        expect(merged).not.toBeNull();
        expect(merged).toHaveLength(2);

        const gridEntry = merged?.find((c) => c.viewTypeId === gridUuid);
        expect(gridEntry?.config['showTotalsFooter']).toBe(true);
        expect(gridEntry?.config['pinnedLeftFields']).toEqual(['Name']);
        expect(gridEntry?.config['density']).toBe('compact');
        expect(merged?.find((c) => c.viewTypeId === 'cards-uuid')?.config).toEqual({ layout: 'compact' });

        const rules = (gridEntry?.config['conditionalFormatRules'] as GridFormatRule[] | undefined) ?? [];
        expect(rules.find((r) => r.id === 'rule_user_amount')).toBeDefined();
        expect(rules.find((r) => r.id === 'rule_user_status')).toBeDefined();
        expect(rules.find((r) => r.id === 'deal-status-deferred')?.tone).toBe('warning');
        expect(rules.filter((r) => r.id === 'deal-status-open')).toHaveLength(1);
    });
});

interface MockFieldSpec {
    Name: string;
    DisplayName?: string;
    TSType: 'string' | 'number' | 'boolean' | 'Date';
    Type: string;
    IsPrimaryKey?: boolean;
    IsVirtual?: boolean;
    RelatedEntityID?: string | null;
    RelatedEntity?: string | null;
}

function buildDealEntityInfo(): EntityInfo {
    const specs: MockFieldSpec[] = [
        { Name: 'ID', TSType: 'string', Type: 'uniqueidentifier', IsPrimaryKey: true },
        { Name: 'Name', DisplayName: 'Deal', TSType: 'string', Type: 'nvarchar' },
        { Name: 'DealNumber', DisplayName: 'Number', TSType: 'string', Type: 'nvarchar' },
        { Name: 'Account', DisplayName: 'Customer', TSType: 'string', Type: 'nvarchar', IsVirtual: true },
        { Name: 'AccountID', TSType: 'string', Type: 'uniqueidentifier', RelatedEntityID: 'ent-account', RelatedEntity: 'MJ_BizApps_Sales: Sales Accounts' },
        { Name: 'Pipeline', DisplayName: 'Pipeline', TSType: 'string', Type: 'nvarchar', IsVirtual: true },
        { Name: 'PipelineStage', DisplayName: 'Stage', TSType: 'string', Type: 'nvarchar', IsVirtual: true },
        { Name: 'DealStatusType', DisplayName: 'Status', TSType: 'string', Type: 'nvarchar', IsVirtual: true },
        { Name: 'DealStatusTypeID', TSType: 'string', Type: 'uniqueidentifier', RelatedEntityID: 'ent-status', RelatedEntity: 'MJ_BizApps_Sales: Deal Status Types' },
        { Name: 'Amount', DisplayName: 'Amount', TSType: 'number', Type: 'decimal' },
        { Name: 'CurrencyID', DisplayName: 'Currency', TSType: 'string', Type: 'uniqueidentifier', RelatedEntityID: 'ent-currency', RelatedEntity: 'MJ_BizApps_Accounting: Currencies' },
        { Name: 'Probability', DisplayName: 'Prob', TSType: 'number', Type: 'decimal' },
        { Name: 'ExpectedCloseDate', DisplayName: 'Expected close', TSType: 'Date', Type: 'date' },
        { Name: 'ActualCloseDate', DisplayName: 'Closed on', TSType: 'Date', Type: 'date' },
        { Name: 'OwnerEmployee', DisplayName: 'Owner', TSType: 'string', Type: 'nvarchar', IsVirtual: true },
        { Name: 'ForecastCategoryType', DisplayName: 'Forecast', TSType: 'string', Type: 'nvarchar', IsVirtual: true },
        { Name: 'NextStep', DisplayName: 'Next step', TSType: 'string', Type: 'nvarchar' },
        { Name: 'ClosedAt', DisplayName: 'Closed at', TSType: 'Date', Type: 'datetimeoffset' },
    ];
    const fields = specs.map((s) => ({
        Name: s.Name,
        DisplayNameOrName: s.DisplayName ?? s.Name,
        TSType: s.TSType,
        Type: s.Type,
        IsPrimaryKey: s.IsPrimaryKey === true,
        IsVirtual: s.IsVirtual === true,
        RelatedEntityID: s.RelatedEntityID ?? null,
        RelatedEntity: s.RelatedEntity ?? null,
        ExtendedType: null,
        DefaultInView: !s.IsPrimaryKey && s.Name !== 'ClosedAt',
        AllowsNull: true,
        ReadOnly: false,
        Description: '',
    })) as unknown as EntityFieldInfo[];
    const pk = fields[0];
    return {
        ID: 'deal-entity-id',
        Name: 'MJ_BizApps_Sales: Deals',
        DisplayNameOrName: 'Deals',
        DisplayNamePlural: 'Deals',
        SchemaName: '__mj_BizAppsSales',
        BaseTable: 'Deal',
        BaseView: 'vwDeals',
        AllowCreateAPI: false,
        AllowUpdateAPI: false,
        AllowDeleteAPI: false,
        Fields: fields,
        PrimaryKeys: [pk],
        FirstPrimaryKey: pk,
        GetUserPermisions: () => ({ CanCreate: false, CanRead: true, CanUpdate: false, CanDelete: false }),
        GetDeniedReadFields: () => new Set<string>(),
        GetDeniedCreateFields: () => new Set<string>(),
        GetDeniedUpdateFields: () => new Set<string>(),
        UserExemptFromRowLevelSecurity: () => true,
        GetRowLevelSecurityFilter: () => '',
    } as unknown as EntityInfo;
}

const GRID_VIEW_TYPE_UUID = 'E0000001-0000-4000-8000-000000000001';

async function mountRealEntityViewerWithGrid(
    entity: EntityInfo,
    view: MJUserViewEntityExtended,
    viewTypeConfigs: ReturnType<typeof dealViews.ViewTypeConfigsOf>,
    records: Record<string, string | number | null>[],
) {
    const gridDescriptor = new GridViewType();
    const gridRow = {
        ID: GRID_VIEW_TYPE_UUID,
        Name: 'Grid',
        DriverClass: 'GridViewType',
        IsActive: true,
    } as unknown as MJViewTypeEntity;

    const mockProvider = {
        Entities: [entity],
        CurrentUser: { ID: 'test-user-id', Name: 'Test User' } as UserInfo,
        EntityByName: (name: string) => (name === entity.Name ? entity : undefined),
        EntityByID: (id: string) => (id === entity.ID ? entity : undefined),
    } as unknown as IMetadataProvider;

    vi.spyOn(Metadata, 'Provider', 'get').mockReturnValue(mockProvider);
    vi.spyOn(ViewTypeEngine.Instance, 'Config').mockResolvedValue(true);
    vi.spyOn(ViewTypeEngine.Instance, 'EnsureAvailabilityData').mockResolvedValue(undefined);
    vi.spyOn(ViewTypeEngine.Instance, 'GetAvailableViewTypeRows').mockReturnValue([
        { ViewType: gridRow, Descriptor: gridDescriptor },
    ]);
    vi.spyOn(UserInfoEngine.Instance, 'Config').mockResolvedValue(true);
    vi.spyOn(UserInfoEngine.Instance, 'GetSetting').mockReturnValue(undefined);
    vi.spyOn(UserInfoEngine.Instance, 'SetSetting').mockResolvedValue(undefined);

    TestBed.configureTestingModule({
        imports: [EntityViewerModule],
    });

    const fixture = TestBed.createComponent(EntityViewerComponent);
    const viewer = fixture.componentInstance;
    viewer.Provider = mockProvider;
    viewer.ShowRecycleBin = false;
    viewer.Entity = entity;
    viewer.ViewEntity = view;
    if (viewTypeConfigs !== undefined) {
        viewer.ViewTypeConfigs = viewTypeConfigs;
    }
    viewer.Records = records;
    fixture.detectChanges();

    let grid: EntityDataGridComponent | null = null;
    await vi.waitFor(() => {
        fixture.detectChanges();
        const debugEl = fixture.debugElement.query(By.directive(EntityDataGridComponent));
        expect(debugEl, 'real mj-entity-data-grid should mount inside mj-entity-viewer').not.toBeNull();
        grid = debugEl.componentInstance as EntityDataGridComponent;
        expect(grid.AgColumnDefs.length).toBeGreaterThan(0);
    });
    return { fixture, viewer, grid: grid! };
}

function invokeCellRenderer(
    grid: EntityDataGridComponent,
    fieldName: string,
    row: Record<string, string | number | null>,
): { rendered: HTMLElement | string | null; classes: string[] } {
    const colDef = grid.AgColumnDefs.find((c) => c.field === fieldName);
    expect(colDef, `AgColumnDefs should include ${fieldName}`).toBeDefined();
    const params = { value: row[fieldName], data: row } as Parameters<NonNullable<typeof colDef>['cellRenderer']>[0];
    const rendered = typeof colDef?.cellRenderer === 'function'
        ? (colDef.cellRenderer(params) as HTMLElement | string | null)
        : null;
    const rawClass = typeof colDef?.cellClass === 'function'
        ? colDef.cellClass(params)
        : colDef?.cellClass;
    const classes = Array.isArray(rawClass)
        ? rawClass
        : typeof rawClass === 'string' && rawClass.trim()
            ? rawClass.trim().split(/\s+/)
            : [];
    return { rendered, classes };
}

describe('Real @memberjunction/ng-entity-viewer grid cell rendering (#300)', () => {
    afterEach(() => {
        TestBed.resetTestingModule();
        vi.restoreAllMocks();
    });

    const sampleDeals: Record<string, string | number | null>[] = [
        { ID: 'd1', Name: 'Alpine Pavilion', DealNumber: 'DEAL-1', DealStatusType: 'Won', DealStatusTypeID: 's-won', Amount: 20950, CurrencyID: 'cur-usd', Probability: 100 },
        { ID: 'd2', Name: 'EU Tasting Suite', DealNumber: 'DEAL-2', DealStatusType: 'Open', DealStatusTypeID: 's-open', Amount: 42500, CurrencyID: 'cur-eur', Probability: 60 },
        { ID: 'd3', Name: 'Tokyo Pop-Up', DealNumber: 'DEAL-3', DealStatusType: 'Lost', DealStatusTypeID: 's-lost', Amount: 310000, CurrencyID: 'cur-jpy', Probability: 0 },
        { ID: 'd4', Name: 'UK Retail Pilot', DealNumber: 'DEAL-4', DealStatusType: 'Abandoned', DealStatusTypeID: 's-abandoned', Amount: 18400, CurrencyID: 'cur-gbp', Probability: 0 },
        { ID: 'd5', Name: 'Winter Freeze', DealNumber: 'DEAL-5', DealStatusType: 'On Hold', DealStatusTypeID: 's-hold', Amount: 14750, CurrencyID: 'cur-cad', Probability: 35 },
        { ID: 'd6', Name: 'Zurich Renewal', DealNumber: 'DEAL-6', DealStatusType: 'Walked Away', DealStatusTypeID: 's-walked', Amount: 9500, CurrencyID: 'cur-chf', Probability: 0 },
    ];

    it('reproduces the legacy GridState-only failure mode (zero badges rendered without DisplayState rules)', async () => {
        const entity = buildDealEntityInfo();
        const legacyGrid = {
            sortSettings: [{ field: 'ClosedAt', dir: 'asc' }],
            columnSettings: [
                { Name: 'Name', DisplayName: 'Deal', orderIndex: 0, width: 260 },
                {
                    Name: 'DealStatusType',
                    DisplayName: 'Status',
                    orderIndex: 1,
                    width: 110,
                    format: {
                        type: 'text',
                        conditionalRules: [
                            { condition: 'contains', value: 'Won', style: { color: '#047857', backgroundColor: '#d1fae5', bold: true } },
                            { condition: 'contains', value: 'Lost', style: { color: '#b45309', backgroundColor: '#fef3c7' } },
                            { condition: 'equals', value: 'Open', style: { color: '#1d4ed8', backgroundColor: '#dbeafe' } },
                        ],
                    },
                },
                { Name: 'Amount', DisplayName: 'Amount', orderIndex: 2, width: 120, format: { type: 'currency', currencyCode: 'USD', decimals: 0, align: 'right' } },
            ],
        };
        const legacyView = {
            ID: 'A11DEA15-0001-4E71-B0A8-3F17C5E2D803',
            EntityID: entity.ID,
            Entity: entity.Name,
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            WhereClause: '',
            GridState: JSON.stringify(legacyGrid),
            GridStateObject: legacyGrid,
            DisplayState: null,
            DisplayStateObject: null,
        } as unknown as MJUserViewEntityExtended;

        const { grid } = await mountRealEntityViewerWithGrid(entity, legacyView, null, sampleDeals);

        expect(grid.ConditionalFormatRules).toEqual([]);
        const abandonedCell = invokeCellRenderer(grid, 'DealStatusType', sampleDeals[3]);
        expect(abandonedCell.rendered instanceof HTMLElement).toBe(false);
        expect(abandonedCell.classes).not.toContain('mj-cf-badge');

        const eurAmountCell = invokeCellRenderer(grid, 'Amount', sampleDeals[1]);
        expect(String(eurAmountCell.rendered)).toContain('$42,500');
    });

    it('renders semantic status badges for Won, Open, Lost, Abandoned, On Hold, and custom statuses AND formats non-USD Amount without $ in the real MJ grid', async () => {
        const entity = buildDealEntityInfo();
        const baseTemplate = {
            ID: 'A11DEA15-0001-4E71-B0A8-3F17C5E2D803',
            EntityID: entity.ID,
            Entity: entity.Name,
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            WhereClause: '',
            GridState: JSON.stringify(dealViews.DealPipelineGridState()),
            GridStateObject: dealViews.DealPipelineGridState(),
            DisplayState: null,
            DisplayStateObject: null,
        } as unknown as MJUserViewEntityExtended;

        const liveStatuses: dealViews.DealStatusStyleRow[] = [
            ...SEEDED_STATUSES,
            { Name: 'Walked Away', IsWon: false, IsLost: true, IsOpen: false },
        ];
        const styledView = await dealViews.WithDealStatusRules(baseTemplate, liveStatuses);
        const viewTypeConfigs = dealViews.ViewTypeConfigsOf(styledView);

        const { grid } = await mountRealEntityViewerWithGrid(entity, styledView, viewTypeConfigs, sampleDeals);

        const expectedTones: ReadonlyArray<readonly [number, string, string]> = [
            [0, 'Won', 'mj-cf-tone-success'],
            [1, 'Open', 'mj-cf-tone-info'],
            [2, 'Lost', 'mj-cf-tone-error'],
            [3, 'Abandoned', 'mj-cf-tone-error'],
            [4, 'On Hold', 'mj-cf-tone-warning'],
            [5, 'Walked Away', 'mj-cf-tone-error'],
        ];

        for (const [idx, label, toneClass] of expectedTones) {
            const { rendered, classes } = invokeCellRenderer(grid, 'DealStatusType', sampleDeals[idx]);
            expect(rendered instanceof HTMLElement, `${label} must render a badge element`).toBe(true);
            const el = rendered as HTMLElement;
            expect(el.tagName).toBe('SPAN');
            expect(el.textContent).toBe(label);
            expect(el.classList.contains('mj-cf-badge')).toBe(true);
            expect(el.classList.contains(toneClass), `${label} should carry ${toneClass}`).toBe(true);
            expect(classes).toContain('mj-cf-cell');
            expect(classes).toContain('mj-cf-badge');
            expect(classes).toContain(toneClass);
        }

        // Verify non-USD amounts format cleanly as numbers without hardcoded "$"
        for (const [idx, expectedNumber] of [[1, '42,500'], [2, '310,000'], [3, '18,400'], [4, '14,750']] as const) {
            const { rendered } = invokeCellRenderer(grid, 'Amount', sampleDeals[idx]);
            const html = typeof rendered === 'string' ? rendered : rendered?.textContent ?? '';
            expect(html).toContain(expectedNumber);
            expect(html).not.toContain('$');
        }
    });

    it('pushes updated flag-derived rules on a quiet refresh (same ViewEntity.ID) via [ViewTypeConfigs]', async () => {
        const entity = buildDealEntityInfo();
        const baseTemplate = {
            ID: 'A11DEA15-0001-4E71-B0A8-3F17C5E2D803',
            EntityID: entity.ID,
            Entity: entity.Name,
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            WhereClause: '',
            GridState: JSON.stringify(dealViews.DealPipelineGridState()),
            GridStateObject: dealViews.DealPipelineGridState(),
            DisplayState: null,
            DisplayStateObject: null,
        } as unknown as MJUserViewEntityExtended;

        const initialView = await dealViews.WithDealStatusRules(baseTemplate, SEEDED_STATUSES);
        const { fixture, viewer, grid } = await mountRealEntityViewerWithGrid(
            entity,
            initialView,
            dealViews.ViewTypeConfigsOf(initialView),
            sampleDeals,
        );

        // Before quiet refresh, custom "Deferred" status falls back to base text rendering (no badge)
        const deferredRow = { ID: 'd7', Name: 'Deferred Deal', DealStatusType: 'Deferred', Amount: 12000, CurrencyID: 'cur-eur' };
        const beforeCell = invokeCellRenderer(grid, 'DealStatusType', deferredRow);
        expect(beforeCell.rendered instanceof HTMLElement).toBe(false);
        expect(beforeCell.classes).not.toContain('mj-cf-badge');

        // Quiet refresh keeps the SAME ViewEntity.ID, adding the new paused status.
        // Without [ViewTypeConfigs], EntityViewerComponent sees same ViewEntity.ID and does not re-seed rules.
        const refreshedView = await dealViews.WithDealStatusRules(baseTemplate, [
            ...SEEDED_STATUSES,
            { Name: 'Deferred', IsWon: false, IsLost: false, IsOpen: false },
        ]);
        viewer.ViewEntity = refreshedView;
        fixture.detectChanges();
        expect(invokeCellRenderer(grid, 'DealStatusType', deferredRow).rendered instanceof HTMLElement).toBe(false);

        // Passing [ViewTypeConfigs] pushes the refreshed rules straight to the mounted grid renderer.
        viewer.ViewTypeConfigs = dealViews.ViewTypeConfigsOf(refreshedView);
        fixture.detectChanges();

        const afterCell = invokeCellRenderer(grid, 'DealStatusType', deferredRow);
        expect(afterCell.rendered instanceof HTMLElement).toBe(true);
        const badge = afterCell.rendered as HTMLElement;
        expect(badge.classList.contains('mj-cf-badge')).toBe(true);
        expect(badge.classList.contains('mj-cf-tone-warning')).toBe(true);
        expect(badge.textContent).toBe('Deferred');
    });

    it('renders badges on BOTH AllDealsView and InspectView outputs produced by MJSSalesSectionComponent', async () => {
        const entity = buildDealEntityInfo();
        const baseTemplate = {
            ID: 'A11DEA15-0001-4E71-B0A8-3F17C5E2D803',
            EntityID: entity.ID,
            Entity: entity.Name,
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            WhereClause: '',
            GridState: JSON.stringify(dealViews.DealPipelineGridState()),
            GridStateObject: dealViews.DealPipelineGridState(),
            DisplayState: null,
            DisplayStateObject: null,
        } as unknown as MJUserViewEntityExtended;

        const liveStatuses: dealViews.DealStatusStyleRow[] = [
            ...SEEDED_STATUSES,
            { Name: 'Walked Away', IsWon: false, IsLost: true, IsOpen: false },
        ];
        const prepared = await dealViews.WithDealStatusRules(baseTemplate, liveStatuses);
        const allDealsView = await dealViews.DealPipelineViewWith(prepared);
        const inspectView = await dealViews.DealPipelineViewWith(prepared, "ID IN ('d4','d5')");

        for (const [surface, view] of [
            ['All deals', allDealsView],
            ['Inspect', inspectView],
        ] as const) {
            TestBed.resetTestingModule();
            const { grid } = await mountRealEntityViewerWithGrid(
                entity,
                view,
                dealViews.ViewTypeConfigsOf(view),
                sampleDeals,
            );
            const abandoned = invokeCellRenderer(grid, 'DealStatusType', sampleDeals[3]);
            const onHold = invokeCellRenderer(grid, 'DealStatusType', sampleDeals[4]);
            const eurAmount = invokeCellRenderer(grid, 'Amount', sampleDeals[1]);

            expect((abandoned.rendered as HTMLElement).classList.contains('mj-cf-tone-error'), `${surface}: Abandoned`).toBe(true);
            expect((onHold.rendered as HTMLElement).classList.contains('mj-cf-tone-warning'), `${surface}: On Hold`).toBe(true);
            expect(String(eurAmount.rendered), `${surface}: EUR Amount`).toContain('42,500');
            expect(String(eurAmount.rendered), `${surface}: EUR Amount has no $`).not.toContain('$');
        }
    }, 20_000);

    it('preserves showTotalsFooter and user conditional format rules on real EntityViewerComponent across filter changes, Inspect slice clicks, and quiet refreshes', async () => {
        const entity = buildDealEntityInfo();
        const statusEntity = {
            ID: 'status-entity-id',
            Name: 'MJ_BizApps_Sales: Deal Status Types',
            SchemaName: '__mj_BizAppsSales',
            BaseTable: 'DealStatusType',
            BaseView: 'vwDealStatusTypes',
        } as unknown as EntityInfo;
        const pipelineEntity = {
            ID: 'pipeline-entity-id',
            Name: 'MJ_BizApps_Sales: Pipelines',
            SchemaName: '__mj_BizAppsSales',
            BaseTable: 'Pipeline',
            BaseView: 'vwPipelines',
        } as unknown as EntityInfo;
        const forecastEntity = {
            ID: 'forecast-entity-id',
            Name: 'MJ_BizApps_Sales: Forecast Category Types',
            SchemaName: '__mj_BizAppsSales',
            BaseTable: 'ForecastCategoryType',
            BaseView: 'vwForecastCategoryTypes',
        } as unknown as EntityInfo;
        const allEntities = [entity, statusEntity, pipelineEntity, forecastEntity];

        const savedView = {
            ID: 'A11DEA15-0001-4E71-B0A8-3F17C5E2D803',
            EntityID: entity.ID,
            Entity: entity.Name,
            Name: dealViews.SALES_PIPELINE_VIEW_NAME,
            WhereClause: '',
            GridState: JSON.stringify(dealViews.DealPipelineGridState()),
            GridStateObject: dealViews.DealPipelineGridState(),
            DisplayState: JSON.stringify(dealViews.DealPipelineDisplayState()),
            DisplayStateObject: dealViews.DealPipelineDisplayState(),
        } as unknown as MJUserViewEntityExtended;

        const gridDescriptor = new GridViewType();
        const gridRow = {
            ID: GRID_VIEW_TYPE_UUID,
            Name: 'Grid',
            DriverClass: 'GridViewType',
            IsActive: true,
        } as unknown as MJViewTypeEntity;

        const mockProvider = {
            Entities: allEntities,
            CurrentUser: { ID: 'test-user-id', Name: 'Test User' } as UserInfo,
            EntityByName: (name: string) => allEntities.find((e) => e.Name === name),
            EntityByID: (id: string) => allEntities.find((e) => e.ID === id),
            RunView: vi.fn().mockImplementation(async (params: { EntityName?: string }) => {
                if (params.EntityName === 'MJ: User Views') {
                    return { Success: true, Results: [savedView], TotalRowCount: 1, RowCount: 1 };
                }
                return { Success: true, Results: sampleDeals, TotalRowCount: sampleDeals.length, RowCount: sampleDeals.length };
            }),
            RunViews: vi.fn().mockImplementation(async (paramsList: Array<{ EntityName?: string }>) =>
                paramsList.map((params) =>
                    params.EntityName === 'MJ: User Views'
                        ? { Success: true, Results: [savedView], TotalRowCount: 1, RowCount: 1 }
                        : { Success: true, Results: sampleDeals, TotalRowCount: sampleDeals.length, RowCount: sampleDeals.length },
                ),
            ),
        } as unknown as IMetadataProvider;

        vi.spyOn(Metadata, 'Provider', 'get').mockReturnValue(mockProvider);
        vi.spyOn(Metadata.prototype, 'Entities', 'get').mockReturnValue(allEntities);
        vi.spyOn(RunView.prototype, 'RunView').mockImplementation(async (params) => {
            if (params.EntityName === 'MJ: User Views') {
                return { Success: true, Results: [savedView], TotalRowCount: 1, RowCount: 1 } as never;
            }
            return { Success: true, Results: sampleDeals, TotalRowCount: sampleDeals.length, RowCount: sampleDeals.length } as never;
        });
        vi.spyOn(ViewTypeEngine.Instance, 'Config').mockResolvedValue(true);
        vi.spyOn(ViewTypeEngine.Instance, 'EnsureAvailabilityData').mockResolvedValue(undefined);
        vi.spyOn(ViewTypeEngine.Instance, 'GetAvailableViewTypeRows').mockReturnValue([
            { ViewType: gridRow, Descriptor: gridDescriptor },
        ]);
        vi.spyOn(UserInfoEngine.Instance, 'Config').mockResolvedValue(true);
        vi.spyOn(UserInfoEngine.Instance, 'GetSetting').mockReturnValue(undefined);
        vi.spyOn(UserInfoEngine.Instance, 'SetSetting').mockResolvedValue(undefined);
        vi.spyOn(BusinessTimeZoneEngine.prototype, 'Config').mockResolvedValue(undefined);
        vi.spyOn(SalesSettings, 'LoadHidePipelines').mockResolvedValue(false);

        const baseStatuses = [
            { ID: 's-open', Name: 'Open', IsOpen: true, IsClosed: false, IsWon: false, IsLost: false, LocksDeal: false },
            { ID: 's-won', Name: 'Won', IsOpen: false, IsClosed: true, IsWon: true, IsLost: false, LocksDeal: true },
            { ID: 's-lost', Name: 'Lost', IsOpen: false, IsClosed: true, IsWon: false, IsLost: true, LocksDeal: true },
            { ID: 's-abandoned', Name: 'Abandoned', IsOpen: false, IsClosed: true, IsWon: false, IsLost: true, LocksDeal: true },
            { ID: 's-hold', Name: 'On Hold', IsOpen: false, IsClosed: false, IsWon: false, IsLost: false, LocksDeal: false },
        ];
        const service = stubService();
        service.LoadLookups.mockResolvedValue({
            Pipelines: [{ ID: 'pipe-1', Name: 'B2B', CompanyID: 'comp-1', CompanyName: 'Acme' }],
            Stages: [],
            DealTypes: [],
            DealStatusTypes: baseStatuses,
            ForecastCategoryTypes: [],
            LossReasons: [],
            Accounts: [],
            Contacts: [],
            Companies: [{ ID: 'comp-1', Name: 'Acme' }],
            Employees: [],
        });

        const sectionTemplate = readFileSync(
            join(REPO_ROOT, 'packages', 'Angular', 'src', 'lib', 'sections', 'sales-section.component.html'),
            'utf8',
        );
        TestBed.configureTestingModule({
            imports: [MJSSalesSectionComponent],
            providers: [
                { provide: DealWorkspaceService, useValue: service },
                { provide: NavigationService, useValue: { OpenEntityRecord: vi.fn(), OpenNewEntityRecord: vi.fn() } },
            ],
        });
        TestBed.overrideComponent(MJSSalesSectionComponent, {
            set: {
                template: sectionTemplate,
                templateUrl: undefined,
                styleUrls: undefined,
                styles: [],
                imports: [CommonModule, EntityViewerModule],
                schemas: [CUSTOM_ELEMENTS_SCHEMA],
            },
        });

        const fixture = TestBed.createComponent(MJSSalesSectionComponent);
        const section = fixture.componentInstance;
        fixture.detectChanges();
        await vi.waitFor(() => expect(section.DetailLoading).toBe(false));
        fixture.detectChanges();

        let inspectRenderer!: GridViewRendererComponent;
        let allDealsRenderer!: GridViewRendererComponent;
        let allDealsGrid!: EntityDataGridComponent;
        await vi.waitFor(() => {
            fixture.detectChanges();
            const viewers = fixture.debugElement.queryAll(By.directive(EntityViewerComponent));
            expect(viewers).toHaveLength(2);
            const inspectRendererEl = viewers[0].query(By.directive(GridViewRendererComponent));
            const allDealsRendererEl = viewers[1].query(By.directive(GridViewRendererComponent));
            expect(inspectRendererEl, 'Inspect GridViewRendererComponent should mount').not.toBeNull();
            expect(allDealsRendererEl, 'All deals GridViewRendererComponent should mount').not.toBeNull();
            inspectRenderer = inspectRendererEl.componentInstance as GridViewRendererComponent;
            allDealsRenderer = allDealsRendererEl.componentInstance as GridViewRendererComponent;
            const gridEl = allDealsRendererEl.query(By.directive(EntityDataGridComponent));
            expect(gridEl, 'All deals EntityDataGridComponent should mount').not.toBeNull();
            allDealsGrid = gridEl.componentInstance as EntityDataGridComponent;
            expect(allDealsGrid.AgColumnDefs.length).toBeGreaterThan(0);
        });

        const initialAllDealsConfigsRef = section.AllDealsViewTypeConfigs;
        const initialInspectConfigsRef = section.InspectViewTypeConfigs;

        // Turn on Totals footer on BOTH grids and add a custom conditional format rule on All deals.
        allDealsRenderer.ToggleTotalsFooter();
        allDealsRenderer.DraftRuleField = 'Amount';
        allDealsRenderer.DraftRuleStyle = 'badge';
        allDealsRenderer.DraftRuleOp = 'gt';
        allDealsRenderer.DraftRuleValue = '20000';
        allDealsRenderer.DraftRuleTone = 'brand';
        allDealsRenderer.AddConditionalFormatRule();
        inspectRenderer.ToggleTotalsFooter();
        fixture.detectChanges();

        expect(allDealsRenderer.EffectiveShowTotalsFooter).toBe(true);
        expect(inspectRenderer.EffectiveShowTotalsFooter).toBe(true);
        const userRule = allDealsRenderer.ConditionalFormatRules.find((r) => r.field === 'Amount');
        expect(userRule, 'user-added Amount rule should exist before refresh').toBeDefined();

        // 1. Trigger a filter change on All deals (must NOT clear Totals footer or user rule).
        section.ToggleFilter('CompanyIDs', 'comp-1');
        await vi.waitFor(() => {
            expect(section.AllDealsView?.WhereClause).toContain("'comp-1'");
        });
        fixture.detectChanges();

        expect(section.AllDealsViewTypeConfigs).toBe(initialAllDealsConfigsRef);
        expect(allDealsRenderer.EffectiveShowTotalsFooter, 'Totals footer must stay on after filter change').toBe(true);
        await vi.waitFor(() => {
            fixture.detectChanges();
            expect(allDealsRenderer.records.length).toBe(sampleDeals.length);
            expect(allDealsRenderer.FooterSummaries.length).toBeGreaterThan(0);
        });
        expect(
            allDealsRenderer.ConditionalFormatRules.some((r) => r.id === userRule?.id),
            'user-added conditional format rule must survive filter change',
        ).toBe(true);

        // 2. Trigger an Inspect slice click (must NOT clear Totals footer on Inspect grid).
        section.SetInspect('won');
        await vi.waitFor(() => {
            expect(section.InspectView?.WhereClause).toContain('IsWon = 1');
        });
        fixture.detectChanges();

        expect(section.InspectViewTypeConfigs).toBe(initialInspectConfigsRef);
        expect(inspectRenderer.EffectiveShowTotalsFooter, 'Inspect Totals footer must stay on after slice click').toBe(true);

        // 3. Trigger a quiet refresh (RefreshAfterSave path) with unchanged statuses.
        await section.Refresh(true);
        fixture.detectChanges();

        expect(section.AllDealsViewTypeConfigs).toBe(initialAllDealsConfigsRef);
        expect(section.InspectViewTypeConfigs).toBe(initialInspectConfigsRef);
        expect(allDealsRenderer.EffectiveShowTotalsFooter, 'All deals Totals footer must survive quiet refresh').toBe(true);
        expect(inspectRenderer.EffectiveShowTotalsFooter, 'Inspect Totals footer must survive quiet refresh').toBe(true);
        expect(
            allDealsRenderer.ConditionalFormatRules.some((r) => r.id === userRule?.id),
            'user-added conditional format rule must survive quiet refresh',
        ).toBe(true);

        // 4. Trigger a quiet refresh where DealStatusTypes ACTUALLY changes (adds "Deferred").
        // Must merge the new status rule into the live viewer config WITHOUT discarding Totals or user rule.
        service.LoadLookups.mockResolvedValue({
            Pipelines: [{ ID: 'pipe-1', Name: 'B2B', CompanyID: 'comp-1', CompanyName: 'Acme' }],
            Stages: [],
            DealTypes: [],
            DealStatusTypes: [
                ...baseStatuses,
                { ID: 's-deferred', Name: 'Deferred', IsOpen: false, IsClosed: false, IsWon: false, IsLost: false, LocksDeal: false },
            ],
            ForecastCategoryTypes: [],
            LossReasons: [],
            Accounts: [],
            Contacts: [],
            Companies: [{ ID: 'comp-1', Name: 'Acme' }],
            Employees: [],
        });
        await section.Refresh(true);
        fixture.detectChanges();

        expect(allDealsRenderer.EffectiveShowTotalsFooter, 'All deals Totals footer must survive status-rule merge').toBe(true);
        expect(inspectRenderer.EffectiveShowTotalsFooter, 'Inspect Totals footer must survive status-rule merge').toBe(true);
        expect(
            allDealsRenderer.ConditionalFormatRules.some((r) => r.id === userRule?.id),
            'user-added rule must survive status-rule merge',
        ).toBe(true);

        const deferredRow = { ID: 'd7', Name: 'Deferred Deal', DealStatusType: 'Deferred', Amount: 12000, CurrencyID: 'cur-eur' };
        const deferredCell = invokeCellRenderer(allDealsGrid, 'DealStatusType', deferredRow);
        expect(deferredCell.rendered instanceof HTMLElement, 'newly added Deferred status must render as badge').toBe(true);
        expect((deferredCell.rendered as HTMLElement).classList.contains('mj-cf-tone-warning')).toBe(true);
    }, 20_000);
});
