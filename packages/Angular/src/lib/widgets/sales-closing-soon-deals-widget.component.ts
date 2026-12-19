import { CommonModule } from '@angular/common';
import {
    ChangeDetectionStrategy,
    ChangeDetectorRef,
    Component,
    EventEmitter,
    Input,
    Output,
} from '@angular/core';
import { RunView, type RunViewParams } from '@memberjunction/core';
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
    MJRowTrailingDirective,
    MJStatTileComponent,
    MJSurfaceComponent,
} from '@memberjunction/ui-primitives-core/angular';
import { SalesEngineBase } from '@mj-biz-apps/sales-entities';
import { MJS_ENTITIES } from '../data/entity-names';
import { BusinessToday, UtcDatePart } from '../pages/dashboard-dates';
import {
    ACCOUNTING_CURRENCY_ENTITY,
    AddDaysToIsoDay,
    BuildCurrencyCodeMap,
    BuildQuotedUuidList,
    DaysBetweenIsoDays,
    FormatDealMoney,
    FormatWidgetDay,
    HasEntityInMetadata,
    OpenDealRecord,
    OpenSalesDealsSection,
    ReadEffectivePositiveInt,
    ResolveDealCurrencyCode,
    SALES_CLOSING_SOON_DEALS_WIDGET_CLASS,
    SALES_WIDGET_CATEGORY,
    TryInjectNavigationService,
    type SalesCurrencyLookupRow,
    type SalesWidgetTone,
} from './sales-widget-helpers';

const DEFAULT_MAX_CLOSING_DEALS = 6;
const DEFAULT_WINDOW_DAYS = 30;

/** Projected row returned by `RunView` on `MJ_BizApps_Sales: Deals` (`ResultType: 'simple'`). */
export interface ClosingSoonDealRow {
    ID: string;
    Name: string;
    Account?: string | null;
    OwnerEmployee?: string | null;
    Amount?: number | null;
    CurrencyID?: string | null;
    ExpectedCloseDate?: Date | string | null;
    PredictedWinRiskBand?: 'Critical' | 'High' | 'Low' | 'Medium' | null;
}

/** Display model for one overdue or closing-soon deal row. */
export interface ClosingSoonDealItem {
    ID: string;
    Name: string;
    MetaLabel: string;
    AmountLabel: string;
    DueLabel: string;
    DueTone: SalesWidgetTone;
    IsOverdue: boolean;
    IsHighRisk: boolean;
    RiskLabel: string | null;
}

/** Maps a projected deal row into a Closing Soon / At-Risk display item anchored to `todayIsoDay`. */
export function MapClosingSoonDealItem(
    row: ClosingSoonDealRow,
    todayIsoDay: string,
    currencyCodes: ReadonlyMap<string, string>,
): ClosingSoonDealItem {
    const closeIso = row.ExpectedCloseDate ? UtcDatePart(row.ExpectedCloseDate) : null;
    const daysRemaining = closeIso ? DaysBetweenIsoDays(todayIsoDay, closeIso) : null;
    const isOverdue = daysRemaining !== null && daysRemaining < 0;
    const riskBand = row.PredictedWinRiskBand ?? null;
    const isHighRisk = riskBand === 'Critical' || riskBand === 'High';

    let dueLabel = 'Scheduled';
    let dueTone: SalesWidgetTone = 'info';
    if (daysRemaining !== null) {
        if (daysRemaining < 0) {
            dueLabel = `${Math.abs(daysRemaining)}d overdue`;
            dueTone = 'error';
        } else if (daysRemaining === 0) {
            dueLabel = 'Due today';
            dueTone = 'warning';
        } else {
            dueLabel = `Due in ${daysRemaining}d`;
            dueTone = daysRemaining <= 7 ? 'warning' : 'info';
        }
    }

    const metaParts: string[] = [];
    if (row.Account?.trim()) {
        metaParts.push(row.Account.trim());
    }
    if (row.OwnerEmployee?.trim()) {
        metaParts.push(row.OwnerEmployee.trim());
    }
    const dayText = FormatWidgetDay(row.ExpectedCloseDate);
    if (dayText) {
        metaParts.push(dayText);
    }

    return {
        ID: row.ID,
        Name: row.Name,
        MetaLabel: metaParts.join(' · ') || 'Open forecast deal',
        AmountLabel: FormatDealMoney(row.Amount, ResolveDealCurrencyCode(row.CurrencyID, currencyCodes)),
        DueLabel: dueLabel,
        DueTone: dueTone,
        IsOverdue: isOverdue,
        IsHighRisk: isHighRisk,
        RiskLabel: isHighRisk ? `${riskBand} risk` : null,
    };
}

/**
 * Standalone compiled Angular dashboard widget highlighting open forecastable deals that are
 * overdue past expected close or closing inside the configured lookahead window.
 */
@RegisterClass(BaseDashboardPart, SALES_CLOSING_SOON_DEALS_WIDGET_CLASS)
@Component({
    standalone: true,
    selector: 'mjs-sales-closing-soon-deals-widget',
    imports: [
        CommonModule,
        MJSurfaceComponent,
        MJCardComponent,
        MJStatTileComponent,
        MJBadgeComponent,
        MJRowComponent,
        MJRowLeadingDirective,
        MJRowContentDirective,
        MJRowTrailingDirective,
        MJIconComponent,
    ],
    templateUrl: './sales-closing-soon-deals-widget.component.html',
    styleUrls: ['./sales-closing-soon-deals-widget.component.css'],
    changeDetection: ChangeDetectionStrategy.OnPush,
})
export class SalesClosingSoonDealsWidgetComponent extends BaseDashboardPart {
    public static readonly WidgetDiscoveryMetadata: WidgetDiscoveryMetadata = BuildWidgetDiscoveryFromCompiledClass(
        SALES_CLOSING_SOON_DEALS_WIDGET_CLASS,
        {
            Title: 'Closing Soon & At-Risk Deals',
            Description: 'Overdue and soon-closing forecastable deals with business-day countdowns and win-risk flags.',
            Icon: 'fa-solid fa-triangle-exclamation',
            Category: SALES_WIDGET_CATEGORY,
            SupportedSurfaces: ['home', 'dashboard', 'companion'],
            DefaultSizeClass: 'md',
            DefaultColSpan: 6,
            DefaultRowSpan: 2,
            Properties: [
                {
                    name: 'maxItems',
                    type: 'number',
                    required: false,
                    defaultValue: DEFAULT_MAX_CLOSING_DEALS,
                    description: 'Maximum number of deals displayed.',
                },
                {
                    name: 'windowDays',
                    type: 'number',
                    required: false,
                    defaultValue: DEFAULT_WINDOW_DAYS,
                    description: 'Lookahead window in calendar days for closing-soon deals.',
                },
            ],
            SettingsSchema: {
                type: 'object',
                title: 'Closing Soon Deals Settings',
                properties: {
                    maxItems: {
                        type: 'number',
                        title: 'Maximum deals shown',
                        default: DEFAULT_MAX_CLOSING_DEALS,
                    },
                    windowDays: {
                        type: 'number',
                        title: 'Lookahead window (days)',
                        default: DEFAULT_WINDOW_DAYS,
                    },
                },
                additionalProperties: false,
            },
        },
    );

    @Input() WidgetHostProps: WidgetHostProps | null = null;
    @Input() UserStateScope: string | null = null;
    @Input() MaxItems: number = DEFAULT_MAX_CLOSING_DEALS;
    @Input() WindowDays: number = DEFAULT_WINDOW_DAYS;
    @Output() UserSettingsChanged = new EventEmitter<JsonObject>();

    public Deals: ClosingSoonDealItem[] = [];
    public OverdueCount = 0;
    public ClosingSoonCount = 0;
    public HighRiskCount = 0;

    private readonly navigationService = TryInjectNavigationService();

    constructor(cdr: ChangeDetectorRef) {
        super(cdr);
    }

    public get EffectiveMaxItems(): number {
        return ReadEffectivePositiveInt(this.WidgetHostProps, this.Panel, 'maxItems', this.MaxItems);
    }

    public get EffectiveWindowDays(): number {
        return ReadEffectivePositiveInt(this.WidgetHostProps, this.Panel, 'windowDays', this.WindowDays);
    }

    protected override initialize(): void {
        queueMicrotask(() => {
            void this.loadContent();
        });
    }

    public async loadContent(): Promise<void> {
        this.ErrorMessage = null;
        const provider = this.ProviderToUse;
        if (!HasEntityInMetadata(provider, MJS_ENTITIES.Deal)) {
            this.resetState();
            return;
        }

        this.IsLoading = true;
        this.cdr.markForCheck();

        try {
            const engine = SalesEngineBase.Instance;
            await engine.EnsurePropertyLoaded('_DealStatusTypes', provider.CurrentUser, provider);
            await engine.EnsurePropertyLoaded('_Pipelines', provider.CurrentUser, provider);

            const openStatusList = BuildQuotedUuidList(engine.OpenDealStatusTypes.map((s) => s.ID));
            const forecastPipelineList = BuildQuotedUuidList(
                engine.Pipelines.filter((p) => p.IncludeInForecast === true).map((p) => p.ID),
            );
            if (!openStatusList || !forecastPipelineList) {
                this.resetState();
                return;
            }

            const todayIso = BusinessToday();
            const windowEndIso = AddDaysToIsoDay(todayIso, this.EffectiveWindowDays);
            const rv = RunView.FromMetadataProvider(provider);
            const hasCurrency = HasEntityInMetadata(provider, ACCOUNTING_CURRENCY_ENTITY);
            const queries: RunViewParams[] = [
                {
                    EntityName: MJS_ENTITIES.Deal,
                    Fields: ['ID', 'Name', 'Account', 'OwnerEmployee', 'Amount', 'CurrencyID', 'ExpectedCloseDate', 'PredictedWinRiskBand'],
                    ExtraFilter: `DealStatusTypeID IN ${openStatusList} AND PipelineID IN ${forecastPipelineList} AND ExpectedCloseDate IS NOT NULL AND ExpectedCloseDate <= '${windowEndIso}'`,
                    OrderBy: 'ExpectedCloseDate ASC, __mj_UpdatedAt DESC',
                    MaxRows: this.EffectiveMaxItems,
                    ResultType: 'simple',
                },
                ...(hasCurrency
                    ? [
                          {
                              EntityName: ACCOUNTING_CURRENCY_ENTITY,
                              Fields: ['ID', 'Code'],
                              ResultType: 'simple' as const,
                          },
                      ]
                    : []),
            ];

            const results = await rv.RunViews(queries, provider.CurrentUser);
            const dealsRes = results[0];
            if (!dealsRes?.Success) {
                this.ErrorMessage = dealsRes?.ErrorMessage || 'Unable to load closing-soon deals.';
                this.resetState();
                return;
            }

            const currencyRows = hasCurrency && results[1]?.Success ? (results[1].Results as SalesCurrencyLookupRow[]) : [];
            const currencyCodes = BuildCurrencyCodeMap(currencyRows);
            const rows = (dealsRes.Results ?? []) as ClosingSoonDealRow[];
            const items = rows.map((row) => MapClosingSoonDealItem(row, todayIso, currencyCodes));

            this.Deals = items;
            this.OverdueCount = items.filter((item) => item.IsOverdue).length;
            this.ClosingSoonCount = items.filter((item) => !item.IsOverdue).length;
            this.HighRiskCount = items.filter((item) => item.IsHighRisk).length;
        } catch (err) {
            this.ErrorMessage = err instanceof Error ? err.message : 'Unable to load closing-soon deals.';
            this.resetState();
        } finally {
            this.IsLoading = false;
            this.cdr.markForCheck();
        }
    }

    public OnOpenDeal(item: ClosingSoonDealItem): void {
        OpenDealRecord(this, item.ID, this.WidgetHostProps, this.navigationService);
    }

    public OnOpenSalesDeals(): void {
        OpenSalesDealsSection(this, this.navigationService);
    }

    private resetState(): void {
        this.Deals = [];
        this.OverdueCount = 0;
        this.ClosingSoonCount = 0;
        this.HighRiskCount = 0;
        this.cdr.markForCheck();
    }
}

/**
 * Tree-shaking retention helper so `@RegisterClass(BaseDashboardPart, 'SalesClosingSoonDealsWidget')`
 * survives production bundling.
 */
export function LoadSalesClosingSoonDealsWidget(): void {
    void SalesClosingSoonDealsWidgetComponent;
}
