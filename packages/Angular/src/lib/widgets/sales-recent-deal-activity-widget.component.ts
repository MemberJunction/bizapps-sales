import { CommonModule } from '@angular/common';
import {
    ChangeDetectionStrategy,
    ChangeDetectorRef,
    Component,
    EventEmitter,
    Input,
    Output,
} from '@angular/core';
import { RunView } from '@memberjunction/core';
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
} from '@memberjunction/ui-primitives-core/angular';
import { SalesEngineBase } from '@mj-biz-apps/sales-entities';
import { MJS_ENTITIES } from '../data/entity-names';
import {
    FormatWidgetDay,
    HasEntityInMetadata,
    OpenDealRecord,
    ReadEffectivePositiveInt,
    ResolveDealStatusTone,
    SALES_RECENT_DEAL_ACTIVITY_WIDGET_CLASS,
    SALES_WIDGET_CATEGORY,
    TryInjectNavigationService,
    type SalesWidgetTone,
} from './sales-widget-helpers';

const DEFAULT_MAX_ACTIVITY_ITEMS = 6;

/** Projected row returned by `RunView` on `MJ_BizApps_Sales: Deal Stage Events` (`ResultType: 'simple'`). */
export interface DealStageEventSummaryRow {
    ID: string;
    DealID: string;
    Deal?: string | null;
    FromStage?: string | null;
    ToStage?: string | null;
    ToDealStatusType?: string | null;
    ToDealStatusTypeID?: string | null;
    ChangedAt?: Date | string | null;
    DaysInPreviousStage?: number | null;
    ChangedByUser?: string | null;
}

/** Display model for one immutable stage transition row inside {@link SalesRecentDealActivityWidgetComponent}. */
export interface RecentDealActivityItem {
    ID: string;
    DealID: string;
    DealName: string;
    TransitionLabel: string;
    MetaLabel: string;
    BadgeLabel: string;
    Tone: SalesWidgetTone;
}

/** Maps a projected `DealStageEvent` row into a compact activity card row using status-type flags for tone. */
export function MapRecentDealActivityItem(
    row: DealStageEventSummaryRow,
    tone: SalesWidgetTone,
): RecentDealActivityItem {
    const fromStage = row.FromStage?.trim();
    const toStage = row.ToStage?.trim();
    const transitionLabel = fromStage && toStage
        ? `${fromStage} → ${toStage}`
        : toStage
            ? `Entered ${toStage}`
            : row.ToDealStatusType?.trim() || 'Stage updated';
    const metaParts: string[] = [];
    const day = FormatWidgetDay(row.ChangedAt);
    if (day) {
        metaParts.push(day);
    }
    if (row.ChangedByUser?.trim()) {
        metaParts.push(row.ChangedByUser.trim());
    }
    if (typeof row.DaysInPreviousStage === 'number' && Number.isFinite(row.DaysInPreviousStage)) {
        metaParts.push(`${row.DaysInPreviousStage}d in prior stage`);
    }
    return {
        ID: row.ID,
        DealID: row.DealID,
        DealName: row.Deal?.trim() || 'Deal',
        TransitionLabel: transitionLabel,
        MetaLabel: metaParts.join(' · ') || 'Recent transition',
        BadgeLabel: row.ToDealStatusType?.trim() || 'Updated',
        Tone: tone,
    };
}

/**
 * Standalone compiled Angular dashboard widget displaying the latest append-only
 * `DealStageEvent` transitions across Sales deals.
 */
@RegisterClass(BaseDashboardPart, SALES_RECENT_DEAL_ACTIVITY_WIDGET_CLASS)
@Component({
    standalone: true,
    selector: 'mjs-sales-recent-deal-activity-widget',
    imports: [
        CommonModule,
        MJCardComponent,
        MJBadgeComponent,
        MJRowComponent,
        MJRowLeadingDirective,
        MJRowContentDirective,
        MJRowTrailingDirective,
        MJIconComponent,
    ],
    templateUrl: './sales-recent-deal-activity-widget.component.html',
    styleUrls: ['./sales-recent-deal-activity-widget.component.css'],
    changeDetection: ChangeDetectionStrategy.OnPush,
})
export class SalesRecentDealActivityWidgetComponent extends BaseDashboardPart {
    public static readonly WidgetDiscoveryMetadata: WidgetDiscoveryMetadata = BuildWidgetDiscoveryFromCompiledClass(
        SALES_RECENT_DEAL_ACTIVITY_WIDGET_CLASS,
        {
            Title: 'Recent Deal Activity',
            Description: 'Latest immutable stage and status transitions across deals with actor and dwell time.',
            Icon: 'fa-solid fa-clock-rotate-left',
            Category: SALES_WIDGET_CATEGORY,
            SupportedSurfaces: ['home', 'dashboard', 'desktop-widget'],
            DefaultSizeClass: 'md',
            DefaultColSpan: 6,
            DefaultRowSpan: 2,
            Properties: [
                {
                    name: 'maxItems',
                    type: 'number',
                    required: false,
                    defaultValue: DEFAULT_MAX_ACTIVITY_ITEMS,
                    description: 'Maximum number of recent transitions displayed.',
                },
            ],
            SettingsSchema: {
                type: 'object',
                title: 'Recent Deal Activity Settings',
                properties: {
                    maxItems: {
                        type: 'number',
                        title: 'Maximum events shown',
                        default: DEFAULT_MAX_ACTIVITY_ITEMS,
                    },
                },
                additionalProperties: false,
            },
        },
    );

    @Input() WidgetHostProps: WidgetHostProps | null = null;
    @Input() UserStateScope: string | null = null;
    @Input() MaxItems: number = DEFAULT_MAX_ACTIVITY_ITEMS;
    @Output() UserSettingsChanged = new EventEmitter<JsonObject>();

    public Items: RecentDealActivityItem[] = [];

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
        const provider = this.ProviderToUse;
        if (!HasEntityInMetadata(provider, MJS_ENTITIES.DealStageEvent)) {
            this.Items = [];
            this.cdr.markForCheck();
            return;
        }

        this.IsLoading = true;
        this.cdr.markForCheck();

        try {
            const engine = SalesEngineBase.Instance;
            await engine.EnsurePropertyLoaded('_DealStatusTypes', provider.CurrentUser, provider);

            const rv = RunView.FromMetadataProvider(provider);
            const result = await rv.RunView<DealStageEventSummaryRow>(
                {
                    EntityName: MJS_ENTITIES.DealStageEvent,
                    Fields: [
                        'ID',
                        'DealID',
                        'Deal',
                        'FromStage',
                        'ToStage',
                        'ToDealStatusType',
                        'ToDealStatusTypeID',
                        'ChangedAt',
                        'DaysInPreviousStage',
                        'ChangedByUser',
                    ],
                    OrderBy: 'ChangedAt DESC',
                    MaxRows: this.EffectiveMaxItems,
                    ResultType: 'simple',
                },
                provider.CurrentUser,
            );
            if (!result?.Success) {
                this.ErrorMessage = result?.ErrorMessage || 'Unable to load recent deal activity.';
                this.Items = [];
                return;
            }
            const rows = result.Results ?? [];
            this.Items = rows.map((row) =>
                MapRecentDealActivityItem(row, ResolveDealStatusTone(engine.DealStatusTypeById(row.ToDealStatusTypeID))),
            );
        } catch (err) {
            this.ErrorMessage = err instanceof Error ? err.message : 'Unable to load recent deal activity.';
            this.Items = [];
        } finally {
            this.IsLoading = false;
            this.cdr.markForCheck();
        }
    }

    public OnOpenDeal(item: RecentDealActivityItem): void {
        OpenDealRecord(this, item.DealID, this.WidgetHostProps, this.navigationService);
    }
}

/**
 * Tree-shaking retention helper so `@RegisterClass(BaseDashboardPart, 'SalesRecentDealActivityWidget')`
 * survives production bundling.
 */
export function LoadSalesRecentDealActivityWidget(): void {
    void SalesRecentDealActivityWidgetComponent;
}
