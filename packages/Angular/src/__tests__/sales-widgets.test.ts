import '@angular/compiler';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import type { ChangeDetectorRef } from '@angular/core';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { RunView, type IMetadataProvider, type RunViewResult } from '@memberjunction/core';
import { MJGlobal } from '@memberjunction/global';
import { BaseDashboardPart, DiscoverCompiledWidgets } from '@memberjunction/ng-dashboard-viewer';
import { SalesEngineBase } from '@mj-biz-apps/sales-entities';
import {
    AddDaysToIsoDay,
    BuildCurrencyCodeMap,
    BuildPipelineSummarySnapshot,
    BuildQuotedUuidList,
    DaysBetweenIsoDays,
    FormatDealMoney,
    LoadSalesWidgets,
    MapClosingSoonDealItem,
    MapMyOpenDealItem,
    MapRecentDealActivityItem,
    QuoteUuidForFilter,
    ReadEffectivePositiveInt,
    ResolveDealStatusTone,
    SALES_CLOSING_SOON_DEALS_WIDGET_CLASS,
    SALES_MY_OPEN_DEALS_WIDGET_CLASS,
    SALES_PIPELINE_SUMMARY_WIDGET_CLASS,
    SALES_RECENT_DEAL_ACTIVITY_WIDGET_CLASS,
    SALES_WIDGET_CATEGORY,
    SALES_WIDGET_NAMESPACE,
    SalesClosingSoonDealsWidgetComponent,
    SalesMyOpenDealsWidgetComponent,
    SalesPipelineSummaryWidgetComponent,
    SalesRecentDealActivityWidgetComponent,
} from '../lib/widgets';

function makeCdr(): ChangeDetectorRef {
    return {
        markForCheck: vi.fn(),
        detectChanges: vi.fn(),
        detach: vi.fn(),
        reattach: vi.fn(),
        checkNoChanges: vi.fn(),
    } as ChangeDetectorRef;
}

interface ComponentMetadataEntry {
    fields: {
        ApplicationID: string;
        Name: string;
        Namespace: string;
        Version: string;
        Title: string;
        Description: string;
        Type: string;
        Status: string;
        ApprovalStatus: string;
        ExecutionMode: string;
        DriverClass: string;
        Icon: string;
        Category: string;
        SupportedSurfaces: string;
        Specification: {
            name: string;
            namespace: string;
            version: string;
            title: string;
            description: string;
            type: string;
            driverClass: string;
            defaultColSpan: number;
            defaultRowSpan: number;
            supportedSurfaces: string[];
            selfHeaded: boolean;
        };
    };
    primaryKey: { ID: string };
    sync?: Record<string, string>;
}

describe('BizApps Sales Dashboard Widgets', () => {
    afterEach(() => {
        vi.restoreAllMocks();
    });

    it('registers and discovers all four compiled widgets under BaseDashboardPart', () => {
        LoadSalesWidgets();

        const expected = [
            { key: SALES_PIPELINE_SUMMARY_WIDGET_CLASS, cls: SalesPipelineSummaryWidgetComponent },
            { key: SALES_MY_OPEN_DEALS_WIDGET_CLASS, cls: SalesMyOpenDealsWidgetComponent },
            { key: SALES_RECENT_DEAL_ACTIVITY_WIDGET_CLASS, cls: SalesRecentDealActivityWidgetComponent },
            { key: SALES_CLOSING_SOON_DEALS_WIDGET_CLASS, cls: SalesClosingSoonDealsWidgetComponent },
        ];

        for (const entry of expected) {
            const reg = MJGlobal.Instance.ClassFactory.GetRegistration(BaseDashboardPart, entry.key);
            expect(reg?.SubClass).toBe(entry.cls);
        }

        const discovered = DiscoverCompiledWidgets(BaseDashboardPart);
        const byClass = new Map(discovered.map((d) => [d.CompiledWidgetClassName, d]));

        for (const entry of expected) {
            const meta = byClass.get(entry.key);
            expect(meta, `${entry.key} should be discovered`).toBeDefined();
            expect(meta?.Kind).toBe('compiled-angular');
            expect(meta?.Category).toBe(SALES_WIDGET_CATEGORY);
            expect(meta?.SupportedSurfaces).toContain('home');
            expect(meta?.SupportedSurfaces).toContain('dashboard');
            expect(meta?.DefaultColSpan).toBe(6);
            expect(meta?.DefaultRowSpan).toBe(2);
        }
    });

    it('keeps MJ: Components metadata in lockstep with compiled widget discovery metadata', () => {
        LoadSalesWidgets();
        const appPath = resolve(process.cwd(), 'metadata/applications/.bizapps-sales-application.json');
        const apps = JSON.parse(readFileSync(appPath, 'utf8')) as Array<{
            relatedEntities?: { 'MJ: Components'?: ComponentMetadataEntry[] };
        }>;
        const entries = apps[0]?.relatedEntities?.['MJ: Components'] ?? [];
        expect(entries).toHaveLength(4);

        const seenIds = new Set<string>();
        const discovered = new Map(
            DiscoverCompiledWidgets(BaseDashboardPart).map((d) => [d.CompiledWidgetClassName, d]),
        );

        for (const entry of entries) {
            expect(entry.sync).toBeUndefined();
            expect(entry.primaryKey.ID).toMatch(/^[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}$/i);
            expect(seenIds.has(entry.primaryKey.ID.toUpperCase())).toBe(false);
            seenIds.add(entry.primaryKey.ID.toUpperCase());

            const f = entry.fields;
            expect(f.ApplicationID).toBe('@parent:ID');
            expect(f.Namespace).toBe(SALES_WIDGET_NAMESPACE);
            expect(f.Type).toBe('Widget');
            expect(f.Status).toBe('Published');
            expect(f.ApprovalStatus).toBe('Approved');
            expect(f.ExecutionMode).toBe('Compiled');
            expect(f.DriverClass).toBe(f.Name);
            expect(f.Specification.driverClass).toBe(f.DriverClass);
            expect(f.Specification.type).toBe('widget');

            const runtime = discovered.get(f.DriverClass);
            expect(runtime, `Compiled metadata missing for ${f.DriverClass}`).toBeDefined();
            expect(f.Title).toBe(runtime?.Title);
            expect(f.Icon).toBe(runtime?.Icon);
            expect(f.SupportedSurfaces.split(',')).toEqual(runtime?.SupportedSurfaces);
            expect(f.Specification.supportedSurfaces).toEqual(runtime?.SupportedSurfaces);
        }
    });

    it('formats pipeline summary snapshots for empty, single-currency, and mixed-currency results', () => {
        expect(BuildPipelineSummarySnapshot([]).OpenPipelineLabel).toBe('—');

        const single = BuildPipelineSummarySnapshot([
            {
                CurrencyCode: 'USD',
                OpenAmount: 250000,
                OpenCount: 5,
                CommitAmount: 100000,
                CommitCount: 2,
                WeightedAmount: '150000',
                WonAmount: 80000,
                WonCount: 1,
                PastExpectedCloseCount: 2,
                NoOwnerCount: 1,
                NoCloseDateCount: 0,
                TotalCount: 8,
            },
        ]);
        expect(single.MixedCurrencies).toBe(false);
        expect(single.OpenPipelineLabel).toBe('$250,000');
        expect(single.WeightedPipelineLabel).toBe('$150,000');
        expect(single.CommitLabel).toBe('$100,000');
        expect(single.WonLabel).toBe('$80,000');
        expect(single.OpenCount).toBe(5);
        expect(single.PastCloseCount).toBe(2);
        expect(single.DealCount).toBe(8);

        const mixed = BuildPipelineSummarySnapshot([
            { CurrencyCode: 'USD', OpenAmount: 100000, OpenCount: 2, TotalCount: 3 },
            { CurrencyCode: 'EUR', OpenAmount: 50000, OpenCount: 1, TotalCount: 2 },
        ]);
        expect(mixed.MixedCurrencies).toBe(true);
        expect(mixed.OpenPipelineLabel).toBe('Mixed');
        expect(mixed.OpenCount).toBe(3);
        expect(mixed.DealCount).toBe(5);
    });

    it('resolves status tones from flags and maps deal/activity/closing-soon rows', () => {
        expect(ResolveDealStatusTone({ IsWon: true, IsLost: false, IsOpen: false })).toBe('success');
        expect(ResolveDealStatusTone({ IsWon: false, IsLost: true, IsOpen: false })).toBe('error');
        expect(ResolveDealStatusTone({ IsWon: false, IsLost: false, IsOpen: true })).toBe('info');
        expect(ResolveDealStatusTone(undefined)).toBe('neutral');

        const codes = BuildCurrencyCodeMap([{ ID: 'abc-123', Code: 'EUR' }]);
        const openItem = MapMyOpenDealItem(
            {
                ID: 'deal-1',
                Name: 'Renewal Deal',
                Account: 'Example Account A',
                PipelineStage: 'Proposal',
                Amount: 42000,
                CurrencyID: 'ABC-123',
                ExpectedCloseDate: '2026-12-30',
            },
            codes,
            'info',
        );
        expect(openItem.Subtitle).toBe('Example Account A · Proposal');
        expect(openItem.AmountLabel).toBe('€42,000');
        expect(openItem.CloseDateLabel).toBe('Dec 30, 2026');

        const activityItem = MapRecentDealActivityItem(
            {
                ID: 'evt-1',
                DealID: 'deal-1',
                Deal: 'Renewal Deal',
                FromStage: 'Qualification',
                ToStage: 'Proposal',
                ToDealStatusType: 'Active',
                ChangedAt: '2026-12-15T12:00:00Z',
                DaysInPreviousStage: 6,
                ChangedByUser: 'Jordan Lee',
            },
            'info',
        );
        expect(activityItem.TransitionLabel).toBe('Qualification → Proposal');
        expect(activityItem.MetaLabel).toContain('6d in prior stage');
        expect(activityItem.MetaLabel).toContain('Jordan Lee');

        const overdue = MapClosingSoonDealItem(
            {
                ID: 'deal-2',
                Name: 'Expansion',
                Account: 'Example Account B',
                OwnerEmployee: 'Alex Rivera',
                Amount: 15000,
                ExpectedCloseDate: '2026-12-10',
                PredictedWinRiskBand: 'High',
            },
            '2026-12-18',
            new Map(),
        );
        expect(overdue.IsOverdue).toBe(true);
        expect(overdue.DueLabel).toBe('8d overdue');
        expect(overdue.DueTone).toBe('error');
        expect(overdue.IsHighRisk).toBe(true);
        expect(overdue.RiskLabel).toBe('High risk');

        const soon = MapClosingSoonDealItem(
            {
                ID: 'deal-3',
                Name: 'New Logo',
                ExpectedCloseDate: '2026-12-23',
                PredictedWinRiskBand: 'Low',
            },
            '2026-12-18',
            new Map(),
        );
        expect(soon.IsOverdue).toBe(false);
        expect(soon.DueLabel).toBe('Due in 5d');
        expect(soon.DueTone).toBe('warning');
        expect(soon.IsHighRisk).toBe(false);
        expect(soon.RiskLabel).toBeNull();
    });

    it('provides safe UUID filtering, date math, money formatting, and setting fallback helpers', () => {
        expect(FormatDealMoney(null, 'USD')).toBe('—');
        expect(FormatDealMoney(12345, 'USD')).toBe('$12,345');
        expect(QuoteUuidForFilter('not-a-uuid')).toBeNull();
        expect(QuoteUuidForFilter('d4f8a162-a001-4e71-b0a8-3f17c5e2d803')).toBe("'D4F8A162-A001-4E71-B0A8-3F17C5E2D803'");
        expect(
            BuildQuotedUuidList([
                'd4f8a162-a001-4e71-b0a8-3f17c5e2d803',
                'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
                'bad',
            ]),
        ).toBe("('D4F8A162-A001-4E71-B0A8-3F17C5E2D803')");
        expect(AddDaysToIsoDay('2026-12-18', 15)).toBe('2027-01-02');
        expect(DaysBetweenIsoDays('2026-12-18', '2026-12-18')).toBe(0);
        expect(ReadEffectivePositiveInt({ userSettings: { maxItems: 10 } }, null, 'maxItems', 6)).toBe(10);
        expect(ReadEffectivePositiveInt({ userSettings: { maxItems: 0 } }, null, 'maxItems', 6)).toBe(6);
    });

    it('loads pipeline summary via RunQuery and surfaces query errors cleanly', async () => {
        const widget = new SalesPipelineSummaryWidgetComponent(makeCdr());
        const mockRunQuery = vi.fn().mockResolvedValue({
            Success: true,
            Results: [{ CurrencyCode: 'USD', OpenAmount: 100000, OpenCount: 3, TotalCount: 4 }],
        });
        const provider = { CurrentUser: { ID: 'user-1' }, RunQuery: mockRunQuery } as unknown as IMetadataProvider;
        Object.defineProperty(widget, 'ProviderToUse', { get: () => provider });

        await widget.loadContent();
        expect(mockRunQuery).toHaveBeenCalledWith(
            { QueryName: 'Sales: Dashboard Summary', CategoryPath: 'Sales' },
            provider.CurrentUser,
        );
        expect(widget.Summary.OpenPipelineLabel).toBe('$100,000');
        expect(widget.ErrorMessage).toBeNull();

        mockRunQuery.mockResolvedValueOnce({ Success: false, ErrorMessage: 'Permission denied' });
        await widget.loadContent();
        expect(widget.ErrorMessage).toBe('Permission denied');
        expect(widget.Summary.OpenPipelineLabel).toBe('—');
    });

    it('handles missing employee link and loads owned open deals via RunViews batch', async () => {
        const widget = new SalesMyOpenDealsWidgetComponent(makeCdr());
        const noEmpProvider = {
            CurrentUser: { ID: 'user-1', EmployeeID: null },
            EntityByName: vi.fn((name: string) => (name === 'MJ_BizApps_Sales: Deals' ? { Name: name } : undefined)),
        } as unknown as IMetadataProvider;
        Object.defineProperty(widget, 'ProviderToUse', { configurable: true, get: () => noEmpProvider });

        await widget.loadContent();
        expect(widget.MissingEmployeeLink).toBe(true);
        expect(widget.Deals).toEqual([]);

        const statusId = '11111111-1111-4111-8111-111111111111';
        const ownerId = '22222222-2222-4222-8222-222222222222';
        vi.spyOn(SalesEngineBase.Instance, 'EnsurePropertyLoaded').mockResolvedValue(undefined);
        vi.spyOn(SalesEngineBase.Instance, 'OpenDealStatusTypes', 'get').mockReturnValue([
            { ID: statusId, IsOpen: true, IsActive: true } as ReturnType<typeof SalesEngineBase.Instance.OpenDealStatusTypes.at>,
        ] as ReturnType<typeof SalesEngineBase.Instance.OpenDealStatusTypes.slice>);
        vi.spyOn(SalesEngineBase.Instance, 'DealStatusTypeById').mockReturnValue({
            ID: statusId,
            IsWon: false,
            IsLost: false,
            IsOpen: true,
        } as ReturnType<typeof SalesEngineBase.Instance.DealStatusTypeById>);

        const runViewsMock = vi.fn().mockResolvedValue([
            {
                Success: true,
                TotalRowCount: 3,
                Results: [
                    {
                        ID: 'deal-1',
                        Name: 'Example Deal Alpha',
                        Account: 'Example Account A',
                        PipelineStage: 'Proposal',
                        Amount: 25000,
                        CurrencyID: 'CUR-1',
                        ExpectedCloseDate: '2026-12-28',
                        DealStatusTypeID: statusId,
                    },
                ],
            } as Partial<RunViewResult>,
            {
                Success: true,
                Results: [{ ID: 'CUR-1', Code: 'USD' }],
            } as Partial<RunViewResult>,
        ]);
        vi.spyOn(RunView, 'FromMetadataProvider').mockReturnValue({ RunViews: runViewsMock } as unknown as RunView);

        const provider = {
            CurrentUser: { ID: 'user-1', EmployeeID: ownerId },
            EntityByName: vi.fn((name: string) =>
                name === 'MJ_BizApps_Sales: Deals' || name === 'MJ_BizApps_Accounting: Currencies'
                    ? { Name: name }
                    : undefined,
            ),
        } as unknown as IMetadataProvider;
        Object.defineProperty(widget, 'ProviderToUse', { configurable: true, get: () => provider });

        await widget.loadContent();
        expect(widget.MissingEmployeeLink).toBe(false);
        expect(widget.OpenDealCount).toBe(3);
        expect(widget.Deals).toHaveLength(1);
        expect(widget.Deals[0].AmountLabel).toBe('$25,000');
        expect(runViewsMock).toHaveBeenCalledTimes(1);
    });

    it('loads Recent Deal Activity using SalesEngineBase status flags and opens the Deal record', async () => {
        const widget = new SalesRecentDealActivityWidgetComponent(makeCdr());
        const statusId = '11111111-1111-4111-8111-111111111111';
        const ensureSpy = vi.spyOn(SalesEngineBase.Instance, 'EnsurePropertyLoaded').mockResolvedValue(undefined);
        vi.spyOn(SalesEngineBase.Instance, 'DealStatusTypeById').mockReturnValue({
            ID: statusId,
            IsWon: true,
            IsLost: false,
            IsOpen: false,
        } as ReturnType<typeof SalesEngineBase.Instance.DealStatusTypeById>);

        const runViewMock = vi.fn().mockResolvedValue({
            Success: true,
            Results: [
                {
                    ID: 'evt-1',
                    DealID: 'deal-42',
                    Deal: 'Example Deal Beta',
                    FromStage: 'Negotiation',
                    ToStage: 'Signed',
                    ToDealStatusType: 'Won',
                    ToDealStatusTypeID: statusId,
                    ChangedAt: '2026-12-18T10:00:00Z',
                },
            ],
        });
        vi.spyOn(RunView, 'FromMetadataProvider').mockReturnValue({ RunView: runViewMock } as unknown as RunView);

        const provider = {
            CurrentUser: { ID: 'user-1' },
            EntityByName: vi.fn((name: string) => (name === 'MJ_BizApps_Sales: Deal Stage Events' ? { Name: name } : undefined)),
        } as unknown as IMetadataProvider;
        Object.defineProperty(widget, 'ProviderToUse', { get: () => provider });

        await widget.loadContent();
        expect(ensureSpy).toHaveBeenCalledTimes(1);
        expect(widget.Items).toHaveLength(1);
        expect(widget.Items[0].Tone).toBe('success');

        const emitted: Array<{ request: { type: string; entityName?: string; recordId?: string } }> = [];
        widget.Panel = { id: 'p-1', type: 'widget', title: 'Recent', config: {} } as typeof widget.Panel;
        widget.NavigationRequested.subscribe((event) => emitted.push(event));
        widget.OnOpenDeal(widget.Items[0]);

        expect(emitted).toHaveLength(1);
        expect(emitted[0].request.entityName).toBe('MJ_BizApps_Sales: Deals');
        expect(emitted[0].request.recordId).toBe('deal-42');
    });

    it('loads Closing Soon & At-Risk deals using forecastable pipelines and flags overdue/risk counts', async () => {
        const widget = new SalesClosingSoonDealsWidgetComponent(makeCdr());
        const statusId = '11111111-1111-4111-8111-111111111111';
        const pipelineId = '33333333-3333-4333-8333-333333333333';
        vi.spyOn(SalesEngineBase.Instance, 'EnsurePropertyLoaded').mockResolvedValue(undefined);
        vi.spyOn(SalesEngineBase.Instance, 'OpenDealStatusTypes', 'get').mockReturnValue([
            { ID: statusId, IsOpen: true, IsActive: true },
        ] as ReturnType<typeof SalesEngineBase.Instance.OpenDealStatusTypes.slice>);
        vi.spyOn(SalesEngineBase.Instance, 'Pipelines', 'get').mockReturnValue([
            { ID: pipelineId, IncludeInForecast: true },
        ] as ReturnType<typeof SalesEngineBase.Instance.Pipelines.slice>);

        const runViewsMock = vi.fn().mockResolvedValue([
            {
                Success: true,
                Results: [
                    {
                        ID: 'deal-overdue',
                        Name: 'Late Renewal',
                        ExpectedCloseDate: '2020-01-01',
                        PredictedWinRiskBand: 'Critical',
                    },
                    {
                        ID: 'deal-soon',
                        Name: 'Upcoming Expansion',
                        ExpectedCloseDate: '2099-01-01',
                        PredictedWinRiskBand: 'Low',
                    },
                ],
            } as Partial<RunViewResult>,
        ]);
        vi.spyOn(RunView, 'FromMetadataProvider').mockReturnValue({ RunViews: runViewsMock } as unknown as RunView);

        const provider = {
            CurrentUser: { ID: 'user-1' },
            EntityByName: vi.fn((name: string) => (name === 'MJ_BizApps_Sales: Deals' ? { Name: name } : undefined)),
        } as unknown as IMetadataProvider;
        Object.defineProperty(widget, 'ProviderToUse', { get: () => provider });

        await widget.loadContent();
        expect(widget.Deals).toHaveLength(2);
        expect(widget.OverdueCount).toBe(1);
        expect(widget.ClosingSoonCount).toBe(1);
        expect(widget.HighRiskCount).toBe(1);
    });
});
