// @vitest-environment jsdom
import '@angular/compiler';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest';
import { TestBed } from '@angular/core/testing';
import { Metadata, RunView, type EntityInfo } from '@memberjunction/core';
import type { MJUserViewEntityExtended } from '@memberjunction/core-entities';

import * as dealViews from '../lib/pages/deal-views';
import { SalesSettings } from '../lib/data/sales-settings';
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
    beforeAll(initSectionTestEnvironment);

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
    });
});
