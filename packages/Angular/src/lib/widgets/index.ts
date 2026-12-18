import {
    LoadSalesClosingSoonDealsWidget,
    SalesClosingSoonDealsWidgetComponent,
} from './sales-closing-soon-deals-widget.component';
import {
    LoadSalesMyOpenDealsWidget,
    SalesMyOpenDealsWidgetComponent,
} from './sales-my-open-deals-widget.component';
import {
    LoadSalesPipelineSummaryWidget,
    SalesPipelineSummaryWidgetComponent,
} from './sales-pipeline-summary-widget.component';
import {
    LoadSalesRecentDealActivityWidget,
    SalesRecentDealActivityWidgetComponent,
} from './sales-recent-deal-activity-widget.component';

export {
    ACCOUNTING_CURRENCY_ENTITY,
    AddDaysToIsoDay,
    BuildCurrencyCodeMap,
    BuildQuotedUuidList,
    CreateRunQuery,
    DaysBetweenIsoDays,
    FormatDealMoney,
    FormatWidgetDay,
    HasEntityInMetadata,
    OpenDealRecord,
    OpenSalesDealsSection,
    QuoteUuidForFilter,
    ReadEffectivePositiveInt,
    ResolveDealCurrencyCode,
    ResolveDealStatusTone,
    SALES_ACTIVITY_ENTITY_NAME,
    SALES_APP_NAME,
    SALES_CLOSING_SOON_DEALS_WIDGET_CLASS,
    SALES_MY_OPEN_DEALS_WIDGET_CLASS,
    SALES_PIPELINE_SUMMARY_WIDGET_CLASS,
    SALES_RECENT_DEAL_ACTIVITY_WIDGET_CLASS,
    SALES_WIDGET_CATEGORY,
    SALES_WIDGET_NAMESPACE,
    ToFiniteNumber,
    type SalesCurrencyLookupRow,
    type SalesWidgetTone,
} from './sales-widget-helpers';

export {
    BuildPipelineSummarySnapshot,
    LoadSalesPipelineSummaryWidget,
    SalesPipelineSummaryWidgetComponent,
    type SalesPipelineSummarySnapshot,
} from './sales-pipeline-summary-widget.component';

export {
    LoadSalesMyOpenDealsWidget,
    MapMyOpenDealItem,
    SalesMyOpenDealsWidgetComponent,
    type MyOpenDealItem,
    type MyOpenDealRow,
} from './sales-my-open-deals-widget.component';

export {
    LoadSalesRecentDealActivityWidget,
    MapRecentDealActivityItem,
    SalesRecentDealActivityWidgetComponent,
    type DealStageEventSummaryRow,
    type RecentDealActivityItem,
} from './sales-recent-deal-activity-widget.component';

export {
    LoadSalesClosingSoonDealsWidget,
    MapClosingSoonDealItem,
    SalesClosingSoonDealsWidgetComponent,
    type ClosingSoonDealItem,
    type ClosingSoonDealRow,
} from './sales-closing-soon-deals-widget.component';

/**
 * Tree-shaking retention helper anchoring all compiled Sales Home and dashboard widgets so their
 * `@RegisterClass(BaseDashboardPart, ...)` decorators survive production bundling.
 */
export function LoadSalesWidgets(): void {
    LoadSalesPipelineSummaryWidget();
    LoadSalesMyOpenDealsWidget();
    LoadSalesRecentDealActivityWidget();
    LoadSalesClosingSoonDealsWidget();
    void SalesPipelineSummaryWidgetComponent;
    void SalesMyOpenDealsWidgetComponent;
    void SalesRecentDealActivityWidgetComponent;
    void SalesClosingSoonDealsWidgetComponent;
}
