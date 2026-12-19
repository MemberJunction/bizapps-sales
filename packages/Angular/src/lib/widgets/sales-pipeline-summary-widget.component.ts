import { CommonModule } from '@angular/common';
import {
    ChangeDetectionStrategy,
    ChangeDetectorRef,
    Component,
    EventEmitter,
    Input,
    Output,
} from '@angular/core';
import { RegisterClass } from '@memberjunction/global';
import type { JsonObject, WidgetHostProps } from '@memberjunction/interactive-component-types';
import {
    BaseDashboardPart,
    BuildWidgetDiscoveryFromCompiledClass,
    WidgetDiscoveryMetadata,
} from '@memberjunction/ng-dashboard-viewer';
import {
    MJBadgeComponent,
    MJCardComponent,
    MJIconComponent,
    MJRowComponent,
    MJRowContentDirective,
    MJRowLeadingDirective,
    MJStatTileComponent,
    MJSurfaceComponent,
} from '@memberjunction/ui-primitives-core/angular';
import { DEFAULT_DISPLAY_CURRENCY } from '../workspace/deal-workspace.service';
import {
    CreateRunQuery,
    FormatDealMoney,
    OpenSalesDealsSection,
    SALES_PIPELINE_SUMMARY_WIDGET_CLASS,
    SALES_WIDGET_CATEGORY,
    ToFiniteNumber,
    TryInjectNavigationService,
} from './sales-widget-helpers';

/** Row returned by the saved `Sales: Dashboard Summary` query (grouped by `CurrencyCode`). */
interface DashboardSummaryQueryRow {
    CurrencyCode?: string | null;
    OpenAmount?: number | string | null;
    OpenCount?: number | string | null;
    CommitAmount?: number | string | null;
    CommitCount?: number | string | null;
    WeightedAmount?: number | string | null;
    WonAmount?: number | string | null;
    WonCount?: number | string | null;
    PastExpectedCloseCount?: number | string | null;
    NoOwnerCount?: number | string | null;
    NoCloseDateCount?: number | string | null;
    TotalCount?: number | string | null;
}

/** Normalized headline view model for {@link SalesPipelineSummaryWidgetComponent}. */
export interface SalesPipelineSummarySnapshot {
    CurrencyCode: string;
    MixedCurrencies: boolean;
    OpenPipelineLabel: string;
    WeightedPipelineLabel: string;
    CommitLabel: string;
    WonLabel: string;
    OpenCount: number;
    CommitCount: number;
    WonCount: number;
    PastCloseCount: number;
    NoOwnerCount: number;
    NoCloseDateCount: number;
    DealCount: number;
}

const EMPTY_SNAPSHOT: SalesPipelineSummarySnapshot = {
    CurrencyCode: DEFAULT_DISPLAY_CURRENCY,
    MixedCurrencies: false,
    OpenPipelineLabel: '—',
    WeightedPipelineLabel: '—',
    CommitLabel: '—',
    WonLabel: '—',
    OpenCount: 0,
    CommitCount: 0,
    WonCount: 0,
    PastCloseCount: 0,
    NoOwnerCount: 0,
    NoCloseDateCount: 0,
    DealCount: 0,
};

/**
 * Projects rows from the saved `Sales: Dashboard Summary` query into display-ready KPI values.
 * All money aggregations happen in SQL; multi-currency books never sum across currencies in the browser.
 */
export function BuildPipelineSummarySnapshot(rows: readonly DashboardSummaryQueryRow[]): SalesPipelineSummarySnapshot {
    if (rows.length === 0) {
        return { ...EMPTY_SNAPSHOT };
    }
    const mixed = rows.length > 1;
    const single = mixed ? undefined : rows[0];
    const currencyCode = single?.CurrencyCode?.trim() || DEFAULT_DISPLAY_CURRENCY;
    const countOf = (selector: (row: DashboardSummaryQueryRow) => number | string | null | undefined): number => {
        let running = 0;
        for (const row of rows) {
            running += ToFiniteNumber(selector(row));
        }
        return running;
    };
    const moneyText = (value: number | string | null | undefined): string =>
        mixed ? 'Mixed' : FormatDealMoney(ToFiniteNumber(value), currencyCode);

    return {
        CurrencyCode: currencyCode,
        MixedCurrencies: mixed,
        OpenPipelineLabel: moneyText(single?.OpenAmount),
        WeightedPipelineLabel: moneyText(single?.WeightedAmount),
        CommitLabel: moneyText(single?.CommitAmount),
        WonLabel: moneyText(single?.WonAmount),
        OpenCount: countOf((r) => r.OpenCount),
        CommitCount: countOf((r) => r.CommitCount),
        WonCount: countOf((r) => r.WonCount),
        PastCloseCount: countOf((r) => r.PastExpectedCloseCount),
        NoOwnerCount: countOf((r) => r.NoOwnerCount),
        NoCloseDateCount: countOf((r) => r.NoCloseDateCount),
        DealCount: countOf((r) => r.TotalCount),
    };
}

/**
 * Standalone compiled Angular dashboard widget displaying SQL-aggregated Sales pipeline KPIs
 * (`Open`, `Weighted`, `Commit`, `Won`) and open-book attention counts from `Sales: Dashboard Summary`.
 */
@RegisterClass(BaseDashboardPart, SALES_PIPELINE_SUMMARY_WIDGET_CLASS)
@Component({
    standalone: true,
    selector: 'mjs-sales-pipeline-summary-widget',
    imports: [
        CommonModule,
        MJSurfaceComponent,
        MJCardComponent,
        MJStatTileComponent,
        MJBadgeComponent,
        MJRowComponent,
        MJRowLeadingDirective,
        MJRowContentDirective,
        MJIconComponent,
    ],
    templateUrl: './sales-pipeline-summary-widget.component.html',
    styleUrls: ['./sales-pipeline-summary-widget.component.css'],
    changeDetection: ChangeDetectionStrategy.OnPush,
})
export class SalesPipelineSummaryWidgetComponent extends BaseDashboardPart {
    public static readonly WidgetDiscoveryMetadata: WidgetDiscoveryMetadata = BuildWidgetDiscoveryFromCompiledClass(
        SALES_PIPELINE_SUMMARY_WIDGET_CLASS,
        {
            Title: 'Deal Pipeline Summary',
            Description: 'SQL-aggregated open, weighted, commit, and won pipeline figures with open-book attention counts.',
            Icon: 'fa-solid fa-chart-column',
            Category: SALES_WIDGET_CATEGORY,
            SupportedSurfaces: ['home', 'dashboard', 'companion'],
            DefaultSizeClass: 'md',
            DefaultColSpan: 6,
            DefaultRowSpan: 2,
        },
    );

    @Input() WidgetHostProps: WidgetHostProps | null = null;
    @Input() UserStateScope: string | null = null;
    @Output() UserSettingsChanged = new EventEmitter<JsonObject>();

    public Summary: SalesPipelineSummarySnapshot = { ...EMPTY_SNAPSHOT };

    private readonly navigationService = TryInjectNavigationService();

    constructor(cdr: ChangeDetectorRef) {
        super(cdr);
    }

    protected override initialize(): void {
        queueMicrotask(() => {
            void this.loadContent();
        });
    }

    public async loadContent(): Promise<void> {
        this.ErrorMessage = null;
        const provider = this.ProviderToUse;
        if (!provider) {
            this.resetSummary();
            return;
        }

        this.IsLoading = true;
        this.cdr.markForCheck();

        try {
            const rq = CreateRunQuery(provider);
            const result = await rq.RunQuery(
                {
                    QueryName: 'Sales: Dashboard Summary',
                    CategoryPath: 'Sales',
                },
                provider.CurrentUser,
            );
            if (!result?.Success) {
                this.ErrorMessage = result?.ErrorMessage || 'Pipeline summary figures are unavailable.';
                this.resetSummary();
                return;
            }
            const rows = Array.isArray(result.Results) ? (result.Results as DashboardSummaryQueryRow[]) : [];
            this.Summary = BuildPipelineSummarySnapshot(rows);
        } catch (err) {
            this.ErrorMessage = err instanceof Error ? err.message : 'Unable to load deal pipeline summary.';
            this.resetSummary();
        } finally {
            this.IsLoading = false;
            this.cdr.markForCheck();
        }
    }

    public OnOpenSalesDeals(): void {
        OpenSalesDealsSection(this, this.navigationService);
    }

    private resetSummary(): void {
        this.Summary = { ...EMPTY_SNAPSHOT };
        this.cdr.markForCheck();
    }
}

/**
 * Tree-shaking retention helper so `@RegisterClass(BaseDashboardPart, 'SalesPipelineSummaryWidget')`
 * survives production bundling.
 */
export function LoadSalesPipelineSummaryWidget(): void {
    void SalesPipelineSummaryWidgetComponent;
}
