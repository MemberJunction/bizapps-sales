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
import {
    ACCOUNTING_CURRENCY_ENTITY,
    BuildCurrencyCodeMap,
    BuildQuotedUuidList,
    FormatDealMoney,
    FormatWidgetDay,
    HasEntityInMetadata,
    OpenDealRecord,
    OpenSalesDealsSection,
    QuoteUuidForFilter,
    ReadEffectivePositiveInt,
    ResolveDealCurrencyCode,
    ResolveDealStatusTone,
    SALES_MY_OPEN_DEALS_WIDGET_CLASS,
    SALES_WIDGET_CATEGORY,
    TryInjectNavigationService,
    type SalesCurrencyLookupRow,
    type SalesWidgetTone,
} from './sales-widget-helpers';

const DEFAULT_MAX_OPEN_DEALS = 6;

/** Projected row returned by `RunView` on `MJ_BizApps_Sales: Deals` (`ResultType: 'simple'`). */
export interface MyOpenDealRow {
    ID: string;
    Name: string;
    Account?: string | null;
    PipelineStage?: string | null;
    Amount?: number | null;
    CurrencyID?: string | null;
    ExpectedCloseDate?: Date | string | null;
    Probability?: number | null;
    DealStatusTypeID?: string | null;
}

/** Display model for one row inside {@link SalesMyOpenDealsWidgetComponent}. */
export interface MyOpenDealItem {
    ID: string;
    Name: string;
    Subtitle: string;
    AmountLabel: string;
    CloseDateLabel: string;
    Tone: SalesWidgetTone;
}

/** Builds a display item from a projected deal row and loaded currency/status lookups. */
export function MapMyOpenDealItem(
    row: MyOpenDealRow,
    currencyCodes: ReadonlyMap<string, string>,
    tone: SalesWidgetTone,
): MyOpenDealItem {
    const parts = [row.Account?.trim(), row.PipelineStage?.trim()].filter((v): v is string => Boolean(v));
    const closeDay = FormatWidgetDay(row.ExpectedCloseDate);
    return {
        ID: row.ID,
        Name: row.Name,
        Subtitle: parts.length > 0 ? parts.join(' · ') : 'Open deal',
        AmountLabel: FormatDealMoney(row.Amount, ResolveDealCurrencyCode(row.CurrencyID, currencyCodes)),
        CloseDateLabel: closeDay || 'No close date',
        Tone: tone,
    };
}

/**
 * Standalone compiled Angular dashboard widget displaying open deals owned by the signed-in
 * user's linked employee record, resolved via `SalesEngineBase` status flags (never status names).
 */
@RegisterClass(BaseDashboardPart, SALES_MY_OPEN_DEALS_WIDGET_CLASS)
@Component({
    standalone: true,
    selector: 'mjs-sales-my-open-deals-widget',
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
    templateUrl: './sales-my-open-deals-widget.component.html',
    styleUrls: ['./sales-my-open-deals-widget.component.css'],
    changeDetection: ChangeDetectionStrategy.OnPush,
})
export class SalesMyOpenDealsWidgetComponent extends BaseDashboardPart {
    public static readonly WidgetDiscoveryMetadata: WidgetDiscoveryMetadata = BuildWidgetDiscoveryFromCompiledClass(
        SALES_MY_OPEN_DEALS_WIDGET_CLASS,
        {
            Title: 'My Open Deals',
            Description: 'Open deals owned by the current user with stage, account, stored amount, and expected close date.',
            Icon: 'fa-solid fa-handshake',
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
                    defaultValue: DEFAULT_MAX_OPEN_DEALS,
                    description: 'Maximum number of open deals displayed.',
                },
            ],
            SettingsSchema: {
                type: 'object',
                title: 'My Open Deals Settings',
                properties: {
                    maxItems: {
                        type: 'number',
                        title: 'Maximum deals shown',
                        default: DEFAULT_MAX_OPEN_DEALS,
                    },
                },
                additionalProperties: false,
            },
        },
    );

    @Input() WidgetHostProps: WidgetHostProps | null = null;
    @Input() UserStateScope: string | null = null;
    @Input() MaxItems: number = DEFAULT_MAX_OPEN_DEALS;
    @Output() UserSettingsChanged = new EventEmitter<JsonObject>();

    public Deals: MyOpenDealItem[] = [];
    public OpenDealCount = 0;
    public MissingEmployeeLink = false;

    private readonly navigationService = TryInjectNavigationService();

    constructor(cdr: ChangeDetectorRef) {
        super(cdr);
    }

    public get EffectiveMaxItems(): number {
        return ReadEffectivePositiveInt(this.WidgetHostProps, this.Panel, 'maxItems', this.MaxItems);
    }

    protected override initialize(): void {
        queueMicrotask(() => {
            void this.loadContent();
        });
    }

    public async loadContent(): Promise<void> {
        this.ErrorMessage = null;
        this.MissingEmployeeLink = false;
        const provider = this.ProviderToUse;
        if (!HasEntityInMetadata(provider, MJS_ENTITIES.Deal)) {
            this.resetState();
            return;
        }

        const rawOwnerId = provider.CurrentUser?.EmployeeID;
        const ownerId = rawOwnerId === null || rawOwnerId === undefined || String(rawOwnerId) === '' ? null : String(rawOwnerId);
        const quotedOwnerId = QuoteUuidForFilter(ownerId);
        if (!quotedOwnerId) {
            this.MissingEmployeeLink = true;
            this.resetState();
            return;
        }

        this.IsLoading = true;
        this.cdr.markForCheck();

        try {
            const engine = SalesEngineBase.Instance;
            await engine.EnsurePropertyLoaded('_DealStatusTypes', provider.CurrentUser, provider);
            const openStatusList = BuildQuotedUuidList(engine.OpenDealStatusTypes.map((s) => s.ID));
            if (!openStatusList) {
                this.resetState();
                return;
            }

            const rv = RunView.FromMetadataProvider(provider);
            const hasCurrency = HasEntityInMetadata(provider, ACCOUNTING_CURRENCY_ENTITY);
            const queries: RunViewParams[] = [
                {
                    EntityName: MJS_ENTITIES.Deal,
                    Fields: ['ID', 'Name', 'Account', 'PipelineStage', 'Amount', 'CurrencyID', 'ExpectedCloseDate', 'Probability', 'DealStatusTypeID'],
                    ExtraFilter: `OwnerEmployeeID = ${quotedOwnerId} AND DealStatusTypeID IN ${openStatusList}`,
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
                this.ErrorMessage = dealsRes?.ErrorMessage || 'Unable to load open deals.';
                this.resetState();
                return;
            }

            const currencyRows = hasCurrency && results[1]?.Success ? (results[1].Results as SalesCurrencyLookupRow[]) : [];
            const currencyCodes = BuildCurrencyCodeMap(currencyRows);
            const rows = (dealsRes.Results ?? []) as MyOpenDealRow[];

            this.OpenDealCount = dealsRes.TotalRowCount ?? rows.length;
            this.Deals = rows.map((row) =>
                MapMyOpenDealItem(row, currencyCodes, ResolveDealStatusTone(engine.DealStatusTypeById(row.DealStatusTypeID))),
            );
        } catch (err) {
            this.ErrorMessage = err instanceof Error ? err.message : 'Unable to load open deals.';
            this.resetState();
        } finally {
            this.IsLoading = false;
            this.cdr.markForCheck();
        }
    }

    public OnOpenDeal(item: MyOpenDealItem): void {
        OpenDealRecord(this, item.ID, this.WidgetHostProps, this.navigationService);
    }

    public OnOpenSalesDeals(): void {
        OpenSalesDealsSection(this, this.navigationService);
    }

    private resetState(): void {
        this.Deals = [];
        this.OpenDealCount = 0;
        this.cdr.markForCheck();
    }
}

/**
 * Tree-shaking retention helper so `@RegisterClass(BaseDashboardPart, 'SalesMyOpenDealsWidget')`
 * survives production bundling.
 */
export function LoadSalesMyOpenDealsWidget(): void {
    void SalesMyOpenDealsWidgetComponent;
}
