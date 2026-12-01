// @vitest-environment jsdom
/**
 * Deterministic Vitest unit and DOM tests verifying MJ UI Primitives adoption across
 * `packages/Angular/src/lib/sections/` (`MJSSalesSectionComponent`, `MJSSalesFilterBarComponent`,
 * `MJSSalesSettingsPageComponent`).
 */
import '@angular/compiler';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { CommonModule } from '@angular/common';
import { CUSTOM_ELEMENTS_SCHEMA, ɵresolveComponentResources as resolveComponentResources } from '@angular/core';
import { TestBed, type ComponentFixture } from '@angular/core/testing';
import { BrowserTestingModule, platformBrowserTesting } from '@angular/platform-browser/testing';
import { Metadata } from '@memberjunction/core';
import { MJGlobal } from '@memberjunction/global';
import { BaseResourceComponent, NavigationService } from '@memberjunction/ng-shared';
import type { MJLeftNavItem } from '@memberjunction/ng-ui-components';
import {
    MJBadgeComponent,
    MJCardBodyDirective,
    MJCardComponent,
    MJCardFooterDirective,
    MJCardHeaderDirective,
    MJIconComponent,
    MJMetricComponent,
    MJRowComponent,
    MJRowContentDirective,
    MJRowLeadingDirective,
    MJRowTrailingDirective,
    MJStatTileComponent,
    MJSurfaceBodyDirective,
    MJSurfaceComponent,
    MJSurfaceFooterDirective,
    MJSurfaceHeaderDirective,
} from '@memberjunction/ui-primitives-core/angular';
import { BusinessTimeZoneEngine } from '@mj-biz-apps/common-entities';
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest';

import { NO_FILTERS } from '../pages/dashboard-filters';
import type { CloseBucket } from '../pages/dashboard-inspect';
import { DealWorkspaceService, type DealDashboardSummary, type DealRosterRow } from '../workspace/deal-workspace.service';
import { MJSSalesFilterBarComponent, type SalesFilterBarState } from './sales-filter-bar.component';
import {
    LoadSalesSection,
    MJSSalesSectionComponent,
    SalesDealsSectionResource,
    StripSalesMarkdownToPlainText,
} from './sales-section.component';
import { MJSSalesSettingsPageComponent } from './sales-settings-page.component';

LoadSalesSection();

const SECTIONS_DIR = dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = join(SECTIONS_DIR, '..', '..', '..', '..', '..');
const SECTION_TEMPLATE_FILES = new Set(['./sales-section.component.html', './sales-section.component.css']);

interface PackageManifest {
    peerDependencies?: Record<string, string>;
    devDependencies?: Record<string, string>;
}

interface StubWorkspaceService {
    LoadFiscalYearStart: ReturnType<typeof vi.fn>;
    LoadRoster: ReturnType<typeof vi.fn>;
    LoadLookups: ReturnType<typeof vi.fn>;
    LoadDashboardSummary: ReturnType<typeof vi.fn>;
    LoadWinRate: ReturnType<typeof vi.fn>;
    LoadStageEntries: ReturnType<typeof vi.fn>;
}

function createSummary(overrides: Partial<DealDashboardSummary> = {}): DealDashboardSummary {
    return {
        OpenAmount: 240000,
        OpenCount: 6,
        OpenOmittedCount: 1,
        CommitAmount: 110000,
        CommitCount: 2,
        BestCaseOnlyAmount: 75000,
        PipelineOnlyAmount: 55000,
        WeightedAmount: 145000,
        TotalCount: 9,
        PastExpectedCloseCount: 2,
        NoOwnerCount: 1,
        NoCloseDateCount: 1,
        WonCount: 3,
        WonAmount: 95000,
        NoLinesDealCount: 1,
        OpenPricedAmount: 200000,
        OpenStatedAmount: 40000,
        OpenNoAmountCount: 0,
        ...overrides,
    };
}

function createStubService(summary: DealDashboardSummary | null = createSummary()): StubWorkspaceService {
    return {
        LoadFiscalYearStart: vi.fn().mockResolvedValue({ Start: { Month: 1, Day: 1 }, Basis: 'no-accounting' }),
        LoadRoster: vi.fn().mockResolvedValue([]),
        LoadLookups: vi.fn().mockResolvedValue({ Pipelines: [], Stages: [], DealStatusTypes: [], Companies: [] }),
        LoadDashboardSummary: vi.fn().mockResolvedValue(summary),
        LoadWinRate: vi.fn().mockResolvedValue([{ ClosedCount: 4, WonCount: 3, WonAmount: 95000, LostAmount: 25000 }]),
        LoadStageEntries: vi.fn().mockResolvedValue(new Map<string, string>()),
    };
}

function createRosterDeal(overrides: Partial<DealRosterRow> = {}): DealRosterRow {
    return {
        ID: 'deal-prim-1',
        DealNumber: 'DEAL-901',
        Name: 'Northwind Annual Expansion',
        AccountID: 'acct-1',
        CustomerName: 'Northwind Traders',
        Amount: 110000,
        AmountIsComputed: true,
        Probability: 60,
        ExpectedCloseDate: '2026-08-20',
        ActualCloseDate: null,
        Pipeline: 'Enterprise Sales',
        PipelineStage: 'Negotiation',
        DealType: 'Expansion',
        DealStatusType: 'Open',
        OwnerEmployee: 'Elena Rostova',
        OwnerEmployeeID: 'emp-1',
        CompanyID: 'comp-1',
        ProductCompanyIDs: [],
        ForecastCategoryType: 'Commit',
        DealStatusTypeID: 'status-open',
        PipelineID: 'pipe-1',
        PipelineStageID: 'stage-1',
        PipelineIncludeInForecast: true,
        IsOpen: true,
        IsWon: false,
        IsLost: false,
        IsClosed: false,
        IsPastExpectedClose: false,
        IncludeInCommit: true,
        IncludeInBestCase: true,
        IncludeInPipeline: true,
        WeightedAmount: 66000,
        StageOrder: 30,
        CurrencyID: 'curr-usd',
        CurrencyCode: 'USD',
        ...overrides,
    };
}

function configureSectionWithRealPrimitives(service: StubWorkspaceService): void {
    vi.spyOn(BusinessTimeZoneEngine.prototype, 'Config').mockResolvedValue(undefined);
    vi.spyOn(Metadata.prototype, 'Entities', 'get').mockReturnValue([]);
    TestBed.configureTestingModule({
        imports: [MJSSalesSectionComponent],
        providers: [
            { provide: DealWorkspaceService, useValue: service },
            { provide: NavigationService, useValue: { OpenEntityRecord: vi.fn(), OpenNewEntityRecord: vi.fn() } },
        ],
    });
    TestBed.overrideComponent(MJSSalesSectionComponent, {
        set: {
            template: readFileSync(join(SECTIONS_DIR, 'sales-section.component.html'), 'utf8'),
            templateUrl: undefined,
            styleUrls: undefined,
            styles: [],
            imports: [
                CommonModule,
                MJSurfaceComponent,
                MJSurfaceHeaderDirective,
                MJSurfaceBodyDirective,
                MJSurfaceFooterDirective,
                MJCardComponent,
                MJCardHeaderDirective,
                MJCardBodyDirective,
                MJCardFooterDirective,
                MJStatTileComponent,
                MJMetricComponent,
                MJBadgeComponent,
                MJRowComponent,
                MJRowLeadingDirective,
                MJRowContentDirective,
                MJRowTrailingDirective,
                MJIconComponent,
            ],
            schemas: [CUSTOM_ELEMENTS_SCHEMA],
        },
    });
}

async function mountDashboard(service: StubWorkspaceService): Promise<ComponentFixture<MJSSalesSectionComponent>> {
    configureSectionWithRealPrimitives(service);
    const fixture = TestBed.createComponent(MJSSalesSectionComponent);
    fixture.detectChanges();
    await vi.waitFor(() => expect(fixture.componentInstance.Loading).toBe(false));
    await vi.waitFor(() => expect(fixture.componentInstance.DetailLoading).toBe(false));
    fixture.componentInstance.OnNav({ id: 'dashboard' } as MJLeftNavItem);
    fixture.detectChanges();
    return fixture;
}

beforeAll(async () => {
    try {
        TestBed.initTestEnvironment(BrowserTestingModule, platformBrowserTesting());
    } catch {
        // TestBed environment may already be initialized in the worker.
    }
    await resolveComponentResources((url) =>
        Promise.resolve(SECTION_TEMPLATE_FILES.has(url) ? readFileSync(join(SECTIONS_DIR, url), 'utf8') : ''),
    );
});

afterEach(() => {
    TestBed.resetTestingModule();
    vi.restoreAllMocks();
});

describe('Sales dashboard MJ UI Primitives adoption', () => {
    it('composes <mj-surface>, <mj-card>, <mj-stat-tile>, <mj-metric>, <mj-badge>, and <mj-row> on the dashboard', async () => {
        vi.useFakeTimers({ toFake: ['Date'] });
        vi.setSystemTime(new Date('2026-08-15T15:00:00Z'));
        try {
            const service = createStubService();
            service.LoadRoster.mockResolvedValue([createRosterDeal()]);
            const fixture = await mountDashboard(service);
        const root = fixture.nativeElement as HTMLElement;
        const dashboard = root.querySelector('.wrap--dashboard') as HTMLElement;
        expect(dashboard).not.toBeNull();

        // <mj-surface> overview + header/body/footer + sunken pipeline metric strip
        const overviewSurface = dashboard.querySelector('mj-surface.dash-overview-surface');
        expect(overviewSurface?.classList.contains('mj-surface-base')).toBe(true);
        expect(overviewSurface?.querySelector('.mj-surface-header')).not.toBeNull();
        expect(overviewSurface?.querySelector('.mj-surface-body')).not.toBeNull();
        expect(overviewSurface?.querySelector('.mj-surface-footer')).not.toBeNull();

        const metricStrip = dashboard.querySelector('mj-surface[data-testid="sales-pipeline-metric-strip"]');
        expect(metricStrip?.classList.contains('mj-surface-sunken')).toBe(true);

        // <mj-metric> items inside pipeline metric strip
        const metricEls = metricStrip?.querySelectorAll('mj-metric') ?? [];
        expect(metricEls.length).toBe(5);
        expect(metricEls[0]?.classList.contains('mj-metric-compact')).toBe(true);
        expect(metricEls[0]?.classList.contains('mj-metric-trend-up')).toBe(true);
        expect(metricEls[0]?.textContent).toContain('Forecast total');
        expect(metricEls[0]?.textContent).toContain('$335,000');

        // <mj-card> KPI cards preserve .kpi / .l / .v / data-testid and toggle aria-pressed on activation
        const kpiCards = dashboard.querySelectorAll('mj-card.kpi');
        expect(kpiCards.length).toBe(5);
        expect(kpiCards[0]?.classList.contains('mj-card-elevated')).toBe(true);
        expect(kpiCards[0]?.classList.contains('mj-card-interactive')).toBe(true);
        expect(kpiCards[0]?.getAttribute('role')).toBe('button');
        expect(kpiCards[0]?.getAttribute('aria-pressed')).toBe('false');
        expect(kpiCards[2]?.querySelector('mj-badge')?.textContent?.trim()).toBe('1 excluded');

        (kpiCards[0] as HTMLElement).click();
        fixture.detectChanges();
        expect(fixture.componentInstance.InspectFilter).toBe('won');
        expect(kpiCards[0]?.getAttribute('aria-pressed')).toBe('true');
        expect(kpiCards[0]?.classList.contains('is-selected')).toBe(true);

        // <mj-badge> forecast category badges & undated deal alert badge
        const forecastBadges = dashboard.querySelectorAll('[data-testid="sales-forecast-badges"] mj-badge');
        expect(forecastBadges.length).toBe(4);
        expect(forecastBadges[0]?.classList.contains('mj-badge-pill')).toBe(true);
        expect(forecastBadges[0]?.classList.contains('mj-badge-dot')).toBe(true);
        expect(forecastBadges[0]?.classList.contains('mj-badge-interactive')).toBe(true);

        (forecastBadges[1] as HTMLElement).click();
        fixture.detectChanges();
        expect(fixture.componentInstance.InspectFilter).toBe('commit');

        const undatedBadge = dashboard.querySelector('mj-badge[data-testid="sales-forecast-undated"]') as HTMLElement | null;
        expect(undatedBadge).not.toBeNull();
        expect(undatedBadge?.textContent).toContain('1 open deal has no close date');
        undatedBadge?.click();
        fixture.detectChanges();
        expect(fixture.componentInstance.InspectFilter).toBe('nodate');

        // <mj-stat-tile> Expected to close bucket tiles
        const bucketTiles = dashboard.querySelectorAll('mj-stat-tile.bucket');
        expect(bucketTiles.length).toBe(4);
        expect(bucketTiles[0]?.classList.contains('mj-stat-tile-interactive')).toBe(true);
        expect(bucketTiles[0]?.querySelector('mj-metric')).not.toBeNull();
        expect(bucketTiles[0]?.querySelector('mj-badge')).not.toBeNull();
        (bucketTiles[0] as HTMLElement).click();
        fixture.detectChanges();
        expect(fixture.componentInstance.InspectFilter).toBe('week');

        // <mj-row> Needs attention and Commit by deal owner rows have zero nested interactive buttons
        const attentionRows = dashboard.querySelectorAll('mj-row.queue');
        expect(attentionRows.length).toBe(4);
        for (const row of Array.from(attentionRows)) {
            expect(row.classList.contains('mj-row-interactive')).toBe(true);
            expect(row.querySelector('.mj-row-leading')).not.toBeNull();
            expect(row.querySelector('.mj-row-content')).not.toBeNull();
            expect(row.querySelector('.mj-row-trailing')).not.toBeNull();
            expect(row.querySelector('button, a[href], input, select, textarea')).toBeNull();
        }
        (attentionRows[0] as HTMLElement).click();
        fixture.detectChanges();
        expect(fixture.componentInstance.InspectFilter).toBe('slipped');
        expect(attentionRows[0]?.getAttribute('aria-pressed')).toBe('true');

            const ownerRows = dashboard.querySelectorAll('mj-row.barrow');
            expect(ownerRows.length).toBe(1);
            expect(ownerRows[0]?.textContent).toContain('Elena Rostova');
            expect(ownerRows[0]?.querySelector('button, a[href], input, select, textarea')).toBeNull();
        } finally {
            vi.useRealTimers();
        }
    });

    it('renders safe empty/zero-deal and unavailable summary states without NaN or uncaught errors', async () => {
        const emptyService = createStubService(
            createSummary({
                OpenAmount: 0,
                OpenCount: 0,
                OpenOmittedCount: 0,
                CommitAmount: 0,
                CommitCount: 0,
                BestCaseOnlyAmount: 0,
                PipelineOnlyAmount: 0,
                WeightedAmount: 0,
                TotalCount: 0,
                PastExpectedCloseCount: 0,
                NoOwnerCount: 0,
                NoCloseDateCount: 0,
                WonCount: 0,
                WonAmount: 0,
                OpenPricedAmount: 0,
                OpenStatedAmount: 0,
            }),
        );
        const emptyFixture = await mountDashboard(emptyService);
        const emptyComp = emptyFixture.componentInstance;
        expect(emptyComp.SummaryHealthTone).toBe('neutral');
        expect(emptyComp.SummaryHealthIcon).toBe('chart-line');
        expect(emptyComp.PipelineMetrics[0]?.Value).toBe('$0');
        expect(emptyComp.PipelineMetrics[0]?.Trend).toBe('flat');
        expect(emptyComp.AttentionTotalCount).toBe(0);
        expect(emptyFixture.nativeElement.querySelector('mj-badge[data-testid="sales-forecast-undated"]')).toBeNull();

        TestBed.resetTestingModule();

        const unavailableService = createStubService(null);
        unavailableService.LoadRoster.mockRejectedValue(new Error('### **Roster unavailable** see `docs`'));
        const unavailableFixture = await mountDashboard(unavailableService);
        const unavailableComp = unavailableFixture.componentInstance;
        expect(unavailableComp.SummaryHealthTone).toBe('warning');
        expect(unavailableComp.SummaryHealthIcon).toBe('alert-triangle');
        expect(unavailableComp.PipelineMetrics[0]?.Value).toBe('—');
        expect(unavailableComp.PipelineMetrics[0]?.FormattedDelta).toBe('figures unavailable');
        expect(unavailableComp.AttentionTotalCount).toBeNull();

        const alertText = unavailableFixture.nativeElement.querySelector('.wrap--dashboard .msg[role="alert"]')?.textContent ?? '';
        expect(alertText).toContain('Roster unavailable see docs');
        expect(alertText).not.toContain('###');
        expect(alertText).not.toContain('**');
        expect(alertText).not.toContain('`');
    });

    it('gates NoCloseDateCount warning in SummaryHealthTone and SummaryHealthIcon on Period !== alltime', async () => {
        const service = createStubService(createSummary({ NoCloseDateCount: 2, WonAmount: 95000 }));
        const fixture = await mountDashboard(service);
        const comp = fixture.componentInstance;

        expect(comp.Period).toBe('quarter');
        expect(comp.SummaryHealthTone).toBe('warning');
        expect(comp.SummaryHealthIcon).toBe('alert-triangle');
        expect(fixture.nativeElement.querySelector('mj-badge[data-testid="sales-forecast-undated"]')).not.toBeNull();

        await comp.SetPeriod('alltime');
        fixture.detectChanges();
        expect(comp.Period).toBe('alltime');
        expect(comp.SummaryHealthTone).toBe('success');
        expect(comp.SummaryHealthIcon).toBe('chart-line');
        expect(fixture.nativeElement.querySelector('mj-badge[data-testid="sales-forecast-undated"]')).toBeNull();

        service.LoadDashboardSummary.mockResolvedValue(createSummary({ NoCloseDateCount: 2, WonAmount: 0, WonCount: 0 }));
        await comp.SetPeriod('year');
        fixture.detectChanges();
        expect(comp.SummaryHealthTone).toBe('warning');
        expect(comp.SummaryHealthIcon).toBe('alert-triangle');

        await comp.SetPeriod('alltime');
        fixture.detectChanges();
        expect(comp.SummaryHealthTone).toBe('neutral');
        expect(comp.SummaryHealthIcon).toBe('chart-line');

        comp.RosterError = 'Roster read failed';
        expect(comp.SummaryHealthTone).toBe('warning');
        expect(comp.SummaryHealthIcon).toBe('alert-triangle');
    });

    it('maps BucketTone, KpiPrimitiveTone, and StripSalesMarkdownToPlainText deterministically across edge cases', () => {
        const weekBucket: CloseBucket = { Key: 'week', Label: 'Next 7 days', Amount: 5000, Count: 1 };
        const undatedBucket: CloseBucket = { Key: 'nodate', Label: 'No date', Amount: 2000, Count: 2 };
        const emptyBucket: CloseBucket = { Key: 'later', Label: 'Later', Amount: 0, Count: 0 };

        const service = createStubService();
        configureSectionWithRealPrimitives(service);
        const fixture = TestBed.createComponent(MJSSalesSectionComponent);
        const comp = fixture.componentInstance;

        expect(comp.BucketTone(weekBucket)).toBe('info');
        expect(comp.BucketTone(undatedBucket)).toBe('warning');
        expect(comp.BucketTone(emptyBucket)).toBe('neutral');
        expect(comp.BucketCountLabel(weekBucket)).toBe('1 deal');
        expect(comp.BucketCountLabel(undatedBucket)).toBe('2 deals');

        expect(comp.KpiPrimitiveTone({ Label: 'A', Value: '1', Footnote: '', Tooltip: '', Filter: 'won', Tone: 'warn' })).toBe('warning');
        expect(comp.KpiPrimitiveTone({ Label: 'B', Value: '1', Footnote: '', Tooltip: '', Filter: 'won', Tone: 'err' })).toBe('error');
        expect(comp.KpiPrimitiveTone({ Label: 'C', Value: '1', Footnote: '', Tooltip: '', Filter: 'won' })).toBe('neutral');

        expect(StripSalesMarkdownToPlainText('### **Forecast** [Details](https://example.com) `USD`')).toBe('Forecast Details USD');
        expect(StripSalesMarkdownToPlainText(null)).toBe('');
        expect(StripSalesMarkdownToPlainText('Response not successful: Received status code 504')).toBe(
            'Response not successful: Received status code 504',
        );
    });

    it('renders <mj-surface> and <mj-badge> in MJSSalesFilterBarComponent and <mj-card> and <mj-badge> in MJSSalesSettingsPageComponent', () => {
        const barState: SalesFilterBarState = {
            Period: 'quarter',
            CustomStart: null,
            CustomEnd: null,
            WindowLabel: 'Jul 1, 2026 – Sep 30, 2026',
            PeriodTooltip: 'Fiscal quarter',
            Filters: NO_FILTERS,
            Options: { CompanyIDs: [], ProductCompanyIDs: [], PipelineIDs: [], OwnerEmployeeIDs: [] },
            MyEmployeeID: null,
            NoLinesLeftOut: 2,
        };
        TestBed.configureTestingModule({ imports: [MJSSalesFilterBarComponent] });
        TestBed.overrideComponent(MJSSalesFilterBarComponent, {
            set: {
                template: readFileSync(join(SECTIONS_DIR, 'sales-filter-bar.component.html'), 'utf8'),
                templateUrl: undefined,
                styleUrls: undefined,
                styles: [],
                imports: [CommonModule, MJSurfaceComponent, MJBadgeComponent],
                schemas: [CUSTOM_ELEMENTS_SCHEMA],
            },
        });
        const barFixture = TestBed.createComponent(MJSSalesFilterBarComponent);
        barFixture.componentRef.setInput('State', barState);
        barFixture.detectChanges();
        const barEl = barFixture.nativeElement as HTMLElement;
        expect(barEl.querySelector('mj-surface.filterbar-surface')?.classList.contains('mj-surface-sunken')).toBe(true);
        const noLinesBadge = barEl.querySelector('mj-badge[data-testid="sales-filter-no-lines"]');
        expect(noLinesBadge?.classList.contains('mj-badge-pill')).toBe(true);
        expect(noLinesBadge?.textContent).toContain('2 deals with no products left out');

        TestBed.resetTestingModule();

        TestBed.configureTestingModule({ imports: [MJSSalesSettingsPageComponent] });
        const settingsFixture: ComponentFixture<MJSSalesSettingsPageComponent> =
            TestBed.createComponent(MJSSalesSettingsPageComponent);
        settingsFixture.componentRef.setInput('HidePipelines', true);
        settingsFixture.detectChanges();
        const settingsEl = settingsFixture.nativeElement as HTMLElement;
        expect(settingsEl.querySelector('mj-card.setting-card')?.classList.contains('mj-card-elevated')).toBe(true);
        expect(settingsEl.querySelector('mj-badge')?.textContent?.trim()).toBe('Active');
    });

    it('upholds package.json pins, BaseResourceComponent registration, and strict token/type hygiene under sections/', () => {
        const angularPkg = JSON.parse(readFileSync(join(REPO_ROOT, 'packages/Angular/package.json'), 'utf8')) as PackageManifest;
        expect(angularPkg.peerDependencies?.['@memberjunction/ui-primitives-core']).toBe('^6.3.0-edge.1');
        expect(angularPkg.peerDependencies?.['@memberjunction/ng-dashboard-viewer']).toBe('^6.3.0-edge.1');
        expect(angularPkg.devDependencies?.['@memberjunction/ui-primitives-core']).toBe('6.3.0-edge.1');
        expect(angularPkg.devDependencies?.['@memberjunction/ng-dashboard-viewer']).toBe('6.3.0-edge.1');

        const resourceReg = MJGlobal.Instance.ClassFactory.GetRegistration(BaseResourceComponent, 'SalesDealsSectionResource');
        expect(resourceReg?.SubClass).toBe(SalesDealsSectionResource);

        const rawColorPattern = /#[0-9a-fA-F]{3,8}\b|\brgba?\s*\(|\bhsla?\s*\(/;
        const printPattern = new RegExp('\\bwindow\\.' + 'print\\s*\\(');
        const storagePattern = new RegExp('\\b(?:' + 'local' + 'Storage|' + 'session' + 'Storage)\\b');
        const sectionFiles = readdirSync(SECTIONS_DIR).filter(
            (name) => /\.(ts|html|css)$/.test(name) && !name.endsWith('.spec.ts'),
        );
        for (const name of sectionFiles) {
            const full = join(SECTIONS_DIR, name);
            expect(existsSync(full)).toBe(true);
            const raw = readFileSync(full, 'utf8');
            const strippedComments = raw
                .replace(/\/\*[\s\S]*?\*\//g, '')
                .replace(/<!--[\s\S]*?-->/g, '')
                .replace(/^\s*\/\/.*$/gm, '');
            if (name.endsWith('.css')) {
                expect(strippedComments, `${name} must use --mj-* tokens only`).not.toMatch(rawColorPattern);
            }
            expect(strippedComments, `${name} must not use window print`).not.toMatch(printPattern);
            expect(strippedComments, `${name} must not use browser storage`).not.toMatch(storagePattern);
            if (name.endsWith('.ts')) {
                expect(strippedComments, `${name} must not use : any`).not.toMatch(new RegExp(':\\s*' + 'any\\b'));
                expect(strippedComments, `${name} must not use as any`).not.toMatch(new RegExp('\\bas\\s+' + 'any\\b'));
                expect(strippedComments, `${name} must not use : unknown`).not.toMatch(new RegExp(':\\s*' + 'unknown\\b'));
                expect(strippedComments, `${name} must not use as unknown`).not.toMatch(new RegExp('\\bas\\s+' + 'unknown\\b'));
                expect(strippedComments, `${name} must not use .Get(`).not.toMatch(new RegExp('\\.\\s*' + 'Get\\s*\\(\\s*[\'"]'));
                expect(strippedComments, `${name} must not use .Set(`).not.toMatch(new RegExp('\\.\\s*' + 'Set\\s*\\(\\s*[\'"]'));
            }
        }
    });
});
