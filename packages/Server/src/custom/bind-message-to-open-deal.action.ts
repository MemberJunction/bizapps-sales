/**
 * Axis 5 Inbox Contextual Message Action for BizApps Sales (`@mj-biz-apps/sales-server`).
 *
 * Registers `BindMessageToOpenDealAction` (`Sales.BindMessageToOpenDeal`), which activates
 * automatically whenever a Person/Contact or Organization/Account is linked on an MJ Inbox thread.
 * Queries open `MJ_BizApps_Sales: Deals` strictly under `ctx.ContextUser` using the
 * `MJ_BizApps_Sales: Deal Status Types` `IsOpen` behavior flag (never string-comparing status names):
 *
 *   - 1–3 matching open deals -> direct 1-click offers (`Bind to Deal: <DealName> (<Stage> · $<Amount>)`)
 *   - >3 matching open deals  -> single picker offer rendered by Inbox's shared generic input popover
 *   - Executing creates a confirmed `MJ: Inbox Entity Links` row with `RefreshConnectedRecords: true`
 *     so the Deal Preview Card appears immediately in the Inbox Connected Records right rail.
 *
 * SEAM NOTE: `@memberjunction/inbox-server` is not yet published on the npm edge channel targeted by
 * this repo's lockfile (which `lockfile-covers-manifests.test.ts` enforces strictly). Following the
 * optional-seam convention used in `DealOrderLink.ts`, `BaseInboxMessageAction` is stamped with
 * `StampClassName(BaseInboxMessageAction, 'BaseInboxMessageAction')` so `MJGlobal.Instance.ClassFactory`
 * discovers this plugin natively alongside `@memberjunction/inbox-server` at runtime. Swap to a direct
 * import from `@memberjunction/inbox-server` once it publishes in the target MJ edge release.
 */
import {
    LogError,
    RunView,
    type IMetadataProvider,
    type RunViewParams,
    type UserInfo,
} from '@memberjunction/core';
import {
    EscapeSQLString,
    NormalizeUUID,
    RegisterClass,
    RequiresSubclass,
    StampClassName,
    UUIDsEqual,
} from '@memberjunction/global';

/**
 * Maximum number of open deals surfaced as individual 1-click offers before collapsing
 * into a single select-picker offer in the Inbox right rail.
 */
const MAX_DIRECT_OPEN_DEAL_OFFERS = 3; // 1-3 deals get instant 1-click buttons; >3 switch to a clean picker

const ENTITY_COMMON_PEOPLE = 'MJ_BizApps_Common: People';
const ENTITY_COMMON_ORGANIZATIONS = 'MJ_BizApps_Common: Organizations';
const ENTITY_SALES_CONTACTS = 'MJ_BizApps_Sales: Sales Contacts';
const ENTITY_SALES_ACCOUNTS = 'MJ_BizApps_Sales: Sales Accounts';
const ENTITY_SALES_DEALS = 'MJ_BizApps_Sales: Deals';
const ENTITY_SALES_DEAL_STATUS_TYPES = 'MJ_BizApps_Sales: Deal Status Types';
const ENTITY_SALES_DEAL_CONTACT_ROLES = 'MJ_BizApps_Sales: Deal Contact Roles';
const ENTITY_CURRENCIES = 'MJ_BizApps_Accounting: Currencies';
const DEFAULT_DISPLAY_CURRENCY = 'USD';

const DIRECT_OFFER_PREFIX = 'bind-deal:';
const PICKER_OFFER_ID = 'bind-deal:select';

export type InboxActionInputFieldType = 'text' | 'textarea' | 'select' | 'checkbox' | 'number' | 'date';

export interface InboxActionInputFieldOption {
    Value: string;
    Label: string;
    Subtitle?: string;
}

export interface InboxActionInputField {
    Name: string;
    Label: string;
    Type: InboxActionInputFieldType;
    Required?: boolean;
    Placeholder?: string;
    HelpText?: string;
    DefaultValue?: string | number | boolean | null;
    Options?: ReadonlyArray<InboxActionInputFieldOption>;
}

export interface InboxMessageActionParticipant {
    Name?: string | null;
    Address?: string | null;
    Role?: string | null;
}

export interface InboxMessageActionLinkedRecord {
    LinkID: string;
    EntityID: string;
    EntityName: string;
    RecordID: string;
    DisplayName?: string | null;
    LinkType: string;
    State?: string;
}

export interface InboxCreateConfirmedLinkParams {
    EntityName: string;
    RecordID: string;
    DisplayName?: string | null;
    MessageID?: string | null;
}

export interface InboxCreatedLinkRef {
    LinkID: string;
    EntityID: string;
    EntityName: string;
    RecordID: string;
    DisplayName?: string | null;
}

export interface InboxMessageActionThreadRef {
    ID: string;
    Subject?: string | null;
}

export interface InboxMessageActionMessageRef {
    ID: string;
}

export interface InboxMessageActionContext {
    Provider: IMetadataProvider;
    ContextUser: UserInfo;
    Thread: InboxMessageActionThreadRef;
    Message?: InboxMessageActionMessageRef | null;
    Sender: InboxMessageActionParticipant;
    Participants: ReadonlyArray<InboxMessageActionParticipant>;
    LinkedRecords: ReadonlyArray<InboxMessageActionLinkedRecord>;
    CreateConfirmedLink?: (params: InboxCreateConfirmedLinkParams) => Promise<InboxCreatedLinkRef>;
}

export type InboxMessageActionGroup = 'Link' | 'Log' | 'Create' | 'Workflow';

export interface InboxMessageActionOffer {
    OfferID: string;
    ActionKey: string;
    Label: string;
    Subtitle?: string;
    IconClass: string;
    Group: InboxMessageActionGroup;
    Priority: number;
    AppName: string;
    InputFields?: ReadonlyArray<InboxActionInputField>;
}

export interface InboxMessageActionResult {
    Success: boolean;
    Message?: string;
    ErrorMessage?: string;
    RefreshConnectedRecords?: boolean;
    CreatedLinks?: ReadonlyArray<InboxCreatedLinkRef>;
    CreatedRecordEntityName?: string;
    CreatedRecordID?: string;
}

/**
 * Local seam base matching `@memberjunction/inbox-server`'s `BaseInboxMessageAction`.
 * Stamped with `'BaseInboxMessageAction'` so `MJGlobal.Instance.ClassFactory` discovers
 * subclasses identically across packages.
 */
@RequiresSubclass()
export abstract class BaseInboxMessageAction {
    public abstract readonly ActionKey: string;
    public abstract readonly AppName: string;
    public readonly TriggerEntityNames?: ReadonlyArray<string>;

    public abstract Evaluate(
        ctx: InboxMessageActionContext,
    ): Promise<ReadonlyArray<InboxMessageActionOffer>>;

    public abstract Execute(
        ctx: InboxMessageActionContext,
        offerID: string,
        inputs?: Record<string, unknown>,
    ): Promise<InboxMessageActionResult>;
}

StampClassName(BaseInboxMessageAction, 'BaseInboxMessageAction');

interface DealStatusTypeIdRow {
    ID: string;
}

interface DealContactRoleRow {
    DealID?: string | null;
}

interface CurrencyCodeRow {
    ID: string;
    Code?: string | null;
}

interface OpenDealSummaryRow {
    ID: string;
    Name?: string | null;
    DealNumber?: string | null;
    PipelineStage?: string | null;
    Amount?: number | null;
    CurrencyID?: string | null;
    CurrencyCode?: string;
    Account?: string | null;
}

function sqlInList(ids: ReadonlyArray<string>): string {
    return ids.map((id) => `'${EscapeSQLString(id)}'`).join(', ');
}

function collectUniqueIdsForEntities(
    ctx: InboxMessageActionContext,
    entityNames: ReadonlyArray<string>,
): string[] {
    const allowed = new Set(entityNames.map((n) => n.trim().toLowerCase()));
    const seen = new Set<string>();
    const ids: string[] = [];
    for (const link of ctx.LinkedRecords) {
        if (!allowed.has(link.EntityName.trim().toLowerCase())) continue;
        const trimmed = (link.RecordID ?? '').trim();
        if (!trimmed) continue;
        const key = NormalizeUUID(trimmed);
        if (seen.has(key)) continue;
        seen.add(key);
        ids.push(trimmed);
    }
    return ids;
}

function formatCompactCurrency(
    figure: number | null | undefined,
    currencyCode: string | null | undefined,
): string | null {
    if (typeof figure !== 'number' || !Number.isFinite(figure)) {
        return null;
    }
    const candidateCode = (currencyCode ?? '').trim().toUpperCase() || DEFAULT_DISPLAY_CURRENCY;
    try {
        return new Intl.NumberFormat('en-US', {
            style: 'currency',
            currency: candidateCode,
            notation: 'compact',
            maximumFractionDigits: 1,
        }).format(figure);
    } catch {
        return new Intl.NumberFormat('en-US', {
            style: 'currency',
            currency: DEFAULT_DISPLAY_CURRENCY,
            notation: 'compact',
            maximumFractionDigits: 1,
        }).format(figure);
    }
}

function buildDealSummaryTag(deal: OpenDealSummaryRow): string {
    const stageLabel = (deal.PipelineStage ?? '').trim();
    const formattedFigure = formatCompactCurrency(deal.Amount, deal.CurrencyCode);
    return [stageLabel, formattedFigure].filter(Boolean).join(' · ');
}

function buildDealOfferLabel(deal: OpenDealSummaryRow): string {
    const dealName = (deal.Name ?? '').trim() || 'Open Deal';
    const summaryTag = buildDealSummaryTag(deal);
    return summaryTag ? `Bind to Deal: ${dealName} (${summaryTag})` : `Bind to Deal: ${dealName}`;
}

function buildDealOfferSubtitle(deal: OpenDealSummaryRow): string {
    const parts = [deal.DealNumber, deal.Account]
        .map((s) => (s ?? '').trim())
        .filter(Boolean);
    return parts.length > 0 ? parts.join(' · ') : 'Connect this message thread to the open deal';
}

/**
 * Surfaces 1-click (for 1–3 deals) or picker-based (for >3 deals) offers to bind an
 * Inbox thread to open `MJ_BizApps_Sales: Deals` associated with the linked Person/Contact
 * or Organization/Account, honoring caller RLS/FLS and `DealStatusType.IsOpen`.
 */
@RegisterClass(BaseInboxMessageAction, 'Sales.BindMessageToOpenDeal')
export class BindMessageToOpenDealAction extends BaseInboxMessageAction {
    public readonly ActionKey = 'Sales.BindMessageToOpenDeal';
    public readonly AppName = 'Sales';
    public readonly TriggerEntityNames = [
        ENTITY_COMMON_PEOPLE,
        ENTITY_COMMON_ORGANIZATIONS,
        ENTITY_SALES_CONTACTS,
        ENTITY_SALES_ACCOUNTS,
    ];

    public async Evaluate(
        ctx: InboxMessageActionContext,
    ): Promise<ReadonlyArray<InboxMessageActionOffer>> {
        const openDeals = await this.findCandidateOpenDeals(ctx);
        if (openDeals.length === 0) {
            return [];
        }

        if (openDeals.length <= MAX_DIRECT_OPEN_DEAL_OFFERS) {
            return openDeals.map((deal, index) => ({
                OfferID: `${DIRECT_OFFER_PREFIX}${deal.ID}`,
                ActionKey: this.ActionKey,
                Label: buildDealOfferLabel(deal),
                Subtitle: buildDealOfferSubtitle(deal),
                IconClass: 'fa-solid fa-handshake',
                Group: 'Link',
                Priority: 25 + index,
                AppName: this.AppName,
            }));
        }

        return [
            {
                OfferID: PICKER_OFFER_ID,
                ActionKey: this.ActionKey,
                Label: `Bind to Open Deal (${openDeals.length} open)`,
                Subtitle: 'Choose an open deal to connect to this thread',
                IconClass: 'fa-solid fa-handshake',
                Group: 'Link',
                Priority: 25,
                AppName: this.AppName,
                InputFields: [
                    {
                        Name: 'DealID',
                        Label: 'Open Deal',
                        Type: 'select',
                        Required: true,
                        Options: openDeals.map((deal) => {
                            const summary = buildDealSummaryTag(deal);
                            return {
                                Value: deal.ID,
                                Label: (deal.Name ?? '').trim() || deal.ID,
                                ...(summary ? { Subtitle: summary } : {}),
                            };
                        }),
                    },
                ],
            },
        ];
    }

    public async Execute(
        ctx: InboxMessageActionContext,
        offerID: string,
        inputs?: Record<string, unknown>,
    ): Promise<InboxMessageActionResult> {
        if (!ctx.CreateConfirmedLink) {
            return { Success: false, ErrorMessage: 'Inbox link creation helper is unavailable.' };
        }

        const requestedDealId = this.extractRequestedDealId(offerID, inputs);
        if (!requestedDealId) {
            return { Success: false, ErrorMessage: 'A valid open deal selection is required.' };
        }

        // Re-query eligible open deals strictly under ctx.ContextUser to enforce live RLS and open-status rules.
        // Include already-linked open deals so repeated clicks confirm idempotently instead of reporting a false error.
        const openDeals = await this.findCandidateOpenDeals(ctx, { IncludeAlreadyLinked: true });
        const matched = openDeals.find((deal) => UUIDsEqual(deal.ID, requestedDealId));
        if (!matched) {
            return {
                Success: false,
                ErrorMessage: 'Selected deal is not an eligible open deal accessible to the caller.',
            };
        }

        const dealName = (matched.Name ?? '').trim() || 'Deal';
        const created = await ctx.CreateConfirmedLink({
            EntityName: ENTITY_SALES_DEALS,
            RecordID: matched.ID,
            DisplayName: dealName,
            MessageID: ctx.Message?.ID ?? null,
        });

        return {
            Success: true,
            Message: `Bound thread to open deal ${dealName}.`,
            RefreshConnectedRecords: true,
            CreatedLinks: [created],
        };
    }

    private extractRequestedDealId(
        offerID: string,
        inputs?: Record<string, unknown>,
    ): string | null {
        if (offerID === PICKER_OFFER_ID) {
            const raw = inputs?.DealID;
            return typeof raw === 'string' && raw.trim().length > 0 ? raw.trim() : null;
        }
        if (offerID.startsWith(DIRECT_OFFER_PREFIX)) {
            const suffix = offerID.slice(DIRECT_OFFER_PREFIX.length).trim();
            return suffix.length > 0 ? suffix : null;
        }
        return null;
    }

    private async findCandidateOpenDeals(
        ctx: InboxMessageActionContext,
        options: { IncludeAlreadyLinked?: boolean } = {},
    ): Promise<OpenDealSummaryRow[]> {
        if (
            !ctx.Provider.EntityByName(ENTITY_SALES_DEALS) ||
            !ctx.Provider.EntityByName(ENTITY_SALES_DEAL_STATUS_TYPES)
        ) {
            return [];
        }

        const contactIds = collectUniqueIdsForEntities(ctx, [
            ENTITY_COMMON_PEOPLE,
            ENTITY_SALES_CONTACTS,
        ]);
        const accountIds = collectUniqueIdsForEntities(ctx, [
            ENTITY_COMMON_ORGANIZATIONS,
            ENTITY_SALES_ACCOUNTS,
        ]);
        if (contactIds.length === 0 && accountIds.length === 0) {
            return [];
        }

        const alreadyLinkedDealKeys = options.IncludeAlreadyLinked
            ? new Set<string>()
            : new Set(
                  collectUniqueIdsForEntities(ctx, [ENTITY_SALES_DEALS]).map((id) => NormalizeUUID(id)),
              );

        const rv = RunView.FromMetadataProvider(ctx.Provider);
        const { OpenStatusIds, RoleDealIds, CurrencyCodeById } = await this.loadPreDealLookups(
            rv,
            ctx.Provider,
            ctx.ContextUser,
            contactIds,
        );
        if (OpenStatusIds.length === 0) {
            return [];
        }

        const matchPredicates: string[] = [];
        if (accountIds.length > 0) {
            matchPredicates.push(`AccountID IN (${sqlInList(accountIds)})`);
        }
        if (contactIds.length > 0) {
            const contactList = sqlInList(contactIds);
            matchPredicates.push(`PrimaryContactID IN (${contactList})`);
            matchPredicates.push(`BillingContactID IN (${contactList})`);
        }
        if (RoleDealIds.length > 0) {
            matchPredicates.push(`ID IN (${sqlInList(RoleDealIds)})`);
        }
        if (matchPredicates.length === 0) {
            return [];
        }

        const dealsRes = await rv.RunView<OpenDealSummaryRow>(
            {
                EntityName: ENTITY_SALES_DEALS,
                Fields: [
                    'ID',
                    'Name',
                    'DealNumber',
                    'PipelineStage',
                    'Amount',
                    'CurrencyID',
                    'Account',
                ],
                ExtraFilter:
                    `DealStatusTypeID IN (${sqlInList(OpenStatusIds)}) ` +
                    `AND (${matchPredicates.join(' OR ')})`,
                OrderBy: '__mj_UpdatedAt DESC',
                ResultType: 'simple',
            },
            ctx.ContextUser,
        );
        if (!dealsRes.Success) {
            LogError(`[${this.ActionKey}] Open deals lookup failed: ${dealsRes.ErrorMessage}`);
            return [];
        }

        const deduped = new Map<string, OpenDealSummaryRow>();
        for (const deal of dealsRes.Results) {
            const key = NormalizeUUID(deal.ID);
            if (alreadyLinkedDealKeys.has(key) || deduped.has(key)) continue;
            const resolvedCurrency =
                (deal.CurrencyID && CurrencyCodeById.get(NormalizeUUID(deal.CurrencyID))) ||
                DEFAULT_DISPLAY_CURRENCY;
            deduped.set(key, { ...deal, CurrencyCode: resolvedCurrency });
        }
        return [...deduped.values()];
    }

    private async loadPreDealLookups(
        rv: RunView,
        provider: IMetadataProvider,
        contextUser: UserInfo,
        contactIds: ReadonlyArray<string>,
    ): Promise<{
        OpenStatusIds: string[];
        RoleDealIds: string[];
        CurrencyCodeById: Map<string, string>;
    }> {
        const queries: RunViewParams[] = [
            {
                EntityName: ENTITY_SALES_DEAL_STATUS_TYPES,
                Fields: ['ID'],
                ExtraFilter: 'IsOpen = 1 AND IsActive = 1',
                ResultType: 'simple',
            },
        ];

        const hasContactRoles =
            contactIds.length > 0 && Boolean(provider.EntityByName(ENTITY_SALES_DEAL_CONTACT_ROLES));
        const rolesIndex = hasContactRoles ? queries.length : -1;
        if (hasContactRoles) {
            queries.push({
                EntityName: ENTITY_SALES_DEAL_CONTACT_ROLES,
                Fields: ['DealID'],
                ExtraFilter: `SalesContactID IN (${sqlInList(contactIds)})`,
                ResultType: 'simple',
            });
        }

        const hasCurrencies = Boolean(provider.EntityByName(ENTITY_CURRENCIES));
        const currenciesIndex = hasCurrencies ? queries.length : -1;
        if (hasCurrencies) {
            queries.push({
                EntityName: ENTITY_CURRENCIES,
                Fields: ['ID', 'Code'],
                ResultType: 'simple',
            });
        }

        const results = await rv.RunViews(queries, contextUser);

        const statusRes = results[0];
        if (statusRes && !statusRes.Success) {
            LogError(`[${this.ActionKey}] Deal status types lookup failed: ${statusRes.ErrorMessage}`);
        }
        const openStatusIds = statusRes?.Success
            ? (statusRes.Results as DealStatusTypeIdRow[])
                  .map((row) => row.ID)
                  .filter((id) => Boolean(id))
            : [];

        const roleDealIds: string[] = [];
        if (rolesIndex >= 0) {
            const rolesRes = results[rolesIndex];
            if (rolesRes && !rolesRes.Success) {
                LogError(`[${this.ActionKey}] Deal contact roles lookup failed: ${rolesRes.ErrorMessage}`);
            }
            if (rolesRes?.Success) {
                const seen = new Set<string>();
                for (const row of rolesRes.Results as DealContactRoleRow[]) {
                    const trimmed = (row.DealID ?? '').trim();
                    if (!trimmed) continue;
                    const key = NormalizeUUID(trimmed);
                    if (seen.has(key)) continue;
                    seen.add(key);
                    roleDealIds.push(trimmed);
                }
            }
        }

        const currencyCodeById = new Map<string, string>();
        if (currenciesIndex >= 0) {
            const currRes = results[currenciesIndex];
            if (currRes && !currRes.Success) {
                LogError(`[${this.ActionKey}] Currencies lookup failed: ${currRes.ErrorMessage}`);
            }
            if (currRes?.Success) {
                for (const row of currRes.Results as CurrencyCodeRow[]) {
                    const code = (row.Code ?? '').trim().toUpperCase();
                    if (row.ID && code) {
                        currencyCodeById.set(NormalizeUUID(row.ID), code);
                    }
                }
            }
        }

        return {
            OpenStatusIds: openStatusIds,
            RoleDealIds: roleDealIds,
            CurrencyCodeById: currencyCodeById,
        };
    }
}

/**
 * Tree-shaking anchor invoked from `LoadBizAppsSalesServer()` so `BindMessageToOpenDealAction`
 * stays registered in `MJGlobal.Instance.ClassFactory`.
 */
export function LoadBindMessageToOpenDealAction(): void {
    void BindMessageToOpenDealAction;
}
