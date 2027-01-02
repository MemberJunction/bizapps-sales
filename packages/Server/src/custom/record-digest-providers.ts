/**
 * @fileoverview Core BizApps Sales Record Digest source providers (`sales.org.deals`,
 * `sales.person.deals`, `sales.deal.briefing.context`) with strict builder ∩ audience
 * RLS/FLS framing, semantic `DealStatusType` flag resolution via `SalesEngineBase`,
 * cumulative examined-record budgets, centralized deadline enforcement, local-vs-global
 * limit separation, presentation-independent knowledge-cutoff filtering, linear-time
 * Unicode-safe text sanitization, and startup-order-independent registry wiring.
 * @module @mj-biz-apps/sales-server
 */

import { createHash } from 'node:crypto';
import {
    GetIndexRestrictedFieldNames,
    OmitDeniedFieldKeys,
    ProjectEntityValuesForUser,
    RunView,
    UserInfo,
    type EntityInfo,
    type IMetadataProvider,
    type RunViewParams,
    type RunViewResult,
} from '@memberjunction/core';
import {
    EscapeSQLString,
    GetGlobalObjectStore,
    IsValidUUID,
    NormalizeUUID,
    SafeJSONParse,
    UUIDsEqual,
} from '@memberjunction/global';
import { SalesEngineBase } from '@mj-biz-apps/sales-entities';

export type RecordDigestSourceKindLike = 'ForeignKey' | 'Graph' | 'Semantic' | 'Web' | 'Plugin';
export type RecordDigestTrustTierLike = 'High' | 'Medium' | 'Low' | 'External' | 'First Person';
export type RecordDigestIdentityStatusLike = 'Internal' | 'Confirmed' | 'User Confirmed' | 'Held' | 'Rejected';
export type RecordDigestLimitReasonLike = 'None' | 'Cost Cap' | 'Time Limit' | 'Depth Limit' | 'Record Limit';
export type RecordDigestEpochScopeKindLike =
    | 'Global'
    | 'Entity'
    | 'Role'
    | 'App'
    | 'Source'
    | 'Subject'
    | 'Consent'
    | 'License'
    | 'Purpose';

export interface RecordDigestBuildLimitsLike {
    MaxCostUSD: number;
    MaxDurationSeconds: number;
    MaxDepth: number;
    MaxRecords: number;
    IdentityMatchThreshold: number;
}

export interface RecordDigestProfileInputLike {
    Purpose: string;
    ReaderRoleID: string;
    ExcludedEntityNames?: readonly string[];
    ExcludedRecordIDs?: readonly string[];
    ExcludedSourceKeys?: readonly string[];
    KnowledgeCutoffISO?: string | null;
    SecurityPartition?: string | null;
}

export interface RecordDigestTypeSourceLike {
    SourceKey: string;
    OwnerApp: string;
    Kind: RecordDigestSourceKindLike;
    ProviderKey?: string | null;
    ProviderVersion?: string | null;
    SourceEntityID?: string | null;
    PathExpression?: string | null;
    FilterExpression?: string | null;
    AllowedFieldsJSON?: string | null;
    TrustTier: RecordDigestTrustTierLike;
    IdentityThreshold?: number | null;
    MaxRecords?: number | null;
    MaxDepth?: number | null;
    MaxCostUSD?: number | null;
    ConfigurationJSON?: string | null;
    Enabled: boolean;
}

export interface RecordDigestTypeLike {
    ID: string;
    TypeKey: string;
    Name: string;
    Purpose: string;
    OwnerApp: string;
}

export interface RecordDigestEvidenceItemLike {
    EvidenceID: string;
    SourceKey: string;
    SourceKind: RecordDigestSourceKindLike;
    OwnerApp: string;
    SourceEntityID?: string | null;
    SourceEntityName?: string | null;
    SourceRecordID?: string | null;
    SourceURI?: string | null;
    EvidenceLocator: string;
    Title: string;
    ExcerptText: string;
    SourceDateISO?: string | null;
    ObservedAtISO: string;
    TrustTier: RecordDigestTrustTierLike;
    IdentityStatus: RecordDigestIdentityStatusLike;
    ConfidenceScore: number;
    AccessRuleLabel: string;
    ContentFingerprint: string;
    ConflictGroup?: string | null;
    Metadata?: Record<string, unknown>;
}

export interface RecordDigestDisambiguationCandidateLike {
    CandidateID: string;
    DisplayName: string;
    SourceKey: string;
    SourceURI?: string | null;
    MatchScore: number;
    Threshold: number;
    Reason: string;
    ExcerptPreview: string;
    Status: 'Pending' | 'ConfirmedSame' | 'ConfirmedDifferent';
    ResolvedByUserID?: string | null;
    ResolvedAtISO?: string | null;
    ResolutionNotes?: string | null;
}

export interface RecordDigestRevocationDependencyLike {
    ScopeKind: RecordDigestEpochScopeKindLike;
    ScopeKey: string;
}

export interface RecordDigestSourceEstimateLike {
    EstimatedCostUSD: number;
    EstimatedRecords: number;
    MaxPossibleCostUSD: number;
}

export interface RecordDigestSourceValidationResultLike {
    Valid: boolean;
    Errors: string[];
}

export interface RecordDigestCollectionContextLike {
    DigestType: RecordDigestTypeLike;
    Source: RecordDigestTypeSourceLike;
    TargetEntityID: string;
    TargetEntityName: string;
    TargetRecordID: string;
    TargetRecordFields: Record<string, unknown>;
    BuildUser: UserInfo;
    ReaderRoleID: string;
    Provider: IMetadataProvider;
    Limits: RecordDigestBuildLimitsLike;
    RemainingCostUSD: number;
    RemainingRecords: number;
    DeadlineEpochMs: number;
    Profile: RecordDigestProfileInputLike;
    AllowedFields: readonly string[];
}

export interface RecordDigestCollectionResultLike {
    Evidence: RecordDigestEvidenceItemLike[];
    HeldCandidates: RecordDigestDisambiguationCandidateLike[];
    CostUSD: number;
    RecordsExamined: number;
    LimitHit?: RecordDigestLimitReasonLike | null;
    RevocationDependencies?: RecordDigestRevocationDependencyLike[];
    Checkpoint?: Record<string, unknown> | null;
}

/**
 * Structural contract identical to `@memberjunction/record-digests-base`'s
 * `IRecordDigestSourceProvider`, enabling OpenApps to compile cleanly against published MJ
 * while registering directly into live `RecordDigestSourceProviderRegistry` instances.
 */
export interface RecordDigestSourceProviderContract {
    readonly ProviderKey: string;
    readonly ProviderVersion: string;
    readonly SupportedKinds: readonly RecordDigestSourceKindLike[];

    ValidateConfiguration(source: RecordDigestTypeSourceLike): RecordDigestSourceValidationResultLike;
    Estimate?(context: RecordDigestCollectionContextLike): Promise<RecordDigestSourceEstimateLike>;
    Collect(context: RecordDigestCollectionContextLike): Promise<RecordDigestCollectionResultLike>;
}

export interface RecordDigestSourceProviderRegistryLike {
    Register(
        provider: RecordDigestSourceProviderContract,
        options?: { IsDefaultForKinds?: boolean },
    ): void;
    Unregister?(providerKey: string): boolean;
    Get?(providerKey: string): RecordDigestSourceProviderContract | undefined;
    Has?(providerKey: string): boolean;
    List?(): RecordDigestSourceProviderContract[];
    ResolveForSource?(source: RecordDigestTypeSourceLike): RecordDigestSourceProviderContract | undefined;
}

export const SALES_DIGEST_OWNER_APP = 'BizApps Sales';
export const SALES_DIGEST_TYPE_KEYS = Object.freeze({
    DEAL_BRIEFING: 'sales.deal.briefing',
} as const);

export const SALES_DIGEST_PROVIDER_KEYS = Object.freeze({
    ORG_DEALS: 'sales.org.deals',
    PERSON_DEALS: 'sales.person.deals',
    DEAL_BRIEFING_CONTEXT: 'sales.deal.briefing.context',
} as const);

const REGISTRY_SINGLETON_GLOBAL_KEY = '___SINGLETON__RecordDigestSourceProviderRegistry';
const SINGLETON_BY_CTOR_GLOBAL_KEY = '___SINGLETON__BY_CTOR__';
const PENDING_PROVIDERS_GLOBAL_KEY = '___MJ_RECORD_DIGEST_PENDING_PROVIDERS__';
const REGISTRY_HOOK_GLOBAL_KEY = '___MJ_RECORD_DIGEST_REGISTRY_HOOK_INSTALLED__';
const REGISTRY_HOOK_V2_GLOBAL_KEY = '___MJ_RECORD_DIGEST_REGISTRY_HOOK_V2_INSTALLED__';
const CTOR_HOOK_GLOBAL_KEY = '___MJ_RECORD_DIGEST_CTOR_HOOK_INSTALLED__';
const LIVE_REGISTRY_GLOBAL_KEY = '___MJ_RECORD_DIGEST_LIVE_REGISTRY__';

const ENTITY_PEOPLE = 'MJ_BizApps_Common: People';
const ENTITY_ORGANIZATIONS = 'MJ_BizApps_Common: Organizations';
const ENTITY_SALES_ACCOUNTS = 'MJ_BizApps_Sales: Sales Accounts';
const ENTITY_SALES_CONTACTS = 'MJ_BizApps_Sales: Sales Contacts';
const ENTITY_DEALS = 'MJ_BizApps_Sales: Deals';
const ENTITY_DEAL_STATUS_TYPES = 'MJ_BizApps_Sales: Deal Status Types';
const ENTITY_DEAL_CONTACT_ROLES = 'MJ_BizApps_Sales: Deal Contact Roles';
const ENTITY_DEAL_STAGE_EVENTS = 'MJ_BizApps_Sales: Deal Stage Events';
const ENTITY_DEAL_PAYMENT_SCHEDULES = 'MJ_BizApps_Sales: Deal Payment Schedules';

const HARD_SOURCE_ROW_CAP = 50;
const DEFAULT_MAX_EXCERPT_CHARS = 1_200;
const MAX_DEAL_CONTACT_ROLES = 6;
const MAX_DEAL_STAGE_EVENTS = 6;
const MAX_DEAL_PAYMENT_SCHEDULES = 6;

const NUMBER_DISPLAY_FORMATTER = new Intl.NumberFormat('en-US', {
    maximumFractionDigits: 2,
    minimumFractionDigits: 0,
});

/** Preserves full `decimal(19,4)` precision of stored Orders-provided monetary figures without rounding. */
const STORED_MONEY_FORMATTER = new Intl.NumberFormat('en-US', {
    maximumFractionDigits: 4,
    minimumFractionDigits: 0,
});

const DEAL_SELECT_FIELDS: readonly string[] = [
    'ID',
    'DealNumber',
    'Name',
    'AccountID',
    'Account',
    'PrimaryContactID',
    'PrimaryContact',
    'BillingContactID',
    'BillingContact',
    'Pipeline',
    'PipelineStage',
    'DealType',
    'DealStatusTypeID',
    'DealStatusType',
    'ForecastCategoryType',
    'Amount',
    'ARR',
    'MRR',
    'TermMonths',
    'Probability',
    'PredictedWinProbability',
    'PredictedWinRiskBand',
    'ExpectedCloseDate',
    'ActualCloseDate',
    'AutoRenew',
    'RenewsContractID',
    'ContractID',
    'NextStep',
    'NextStepDate',
    'WinOutcome',
    'LossReason',
    'Description',
    'CreationDate',
    '__mj_UpdatedAt',
];

const DEAL_CONTACT_ROLE_SELECT_FIELDS: readonly string[] = [
    'ID',
    'DealID',
    'SalesContactID',
    'SalesContact',
    'BuyingRoleType',
    'Influence',
    'Notes',
    '__mj_UpdatedAt',
];

const DEAL_STAGE_EVENT_SELECT_FIELDS: readonly string[] = [
    'ID',
    'DealID',
    'FromStage',
    'ToStage',
    'FromDealStatusType',
    'ToDealStatusType',
    'ChangedAt',
    'DaysInPreviousStage',
    'AmountAtTransition',
    'ProbabilityAtTransition',
    'Notes',
    '__mj_UpdatedAt',
];

const DEAL_PAYMENT_SCHEDULE_SELECT_FIELDS: readonly string[] = [
    'ID',
    'DealID',
    'PaymentDate',
    'Amount',
    'Description',
    'DisplayOrder',
    '__mj_UpdatedAt',
];

interface OrgDealsConfig {
    includeClosedLost?: boolean;
}

interface PersonDealsConfig {
    includeClosedLost?: boolean;
    includeContactRoles?: boolean;
}

interface DealBriefingContextConfig {
    includeContactRoles?: boolean;
    includeStageEvents?: boolean;
    includePaymentSchedules?: boolean;
}

interface EffectiveBudget {
    SourceCap: number;
    GlobalRemaining: number;
    MaxDepth: number;
    LimitHit: RecordDigestLimitReasonLike | null;
}

interface ContactRoleMetadata {
    BuyingRole: string | null;
    Influence: number | null;
}

type EligibleDealStatusResolution =
    | { Kind: 'Ready'; StatusIds: string[]; StatusIdSet: ReadonlySet<string> }
    | { Kind: 'Unreadable' }
    | { Kind: 'TimeLimit' };

interface BriefingChildQuerySpec {
    Kind: 'ContactRoles' | 'StageEvents' | 'PaymentSchedules';
    Entity: EntityInfo;
    Cap: number;
    BuildParams(maxRows: number): RunViewParams;
}

/**
 * ASCII-only case folding guaranteed to preserve exact 1:1 UTF-16 code-unit offsets
 * across all Unicode characters (including Turkish dotted `İ`, where `toLowerCase()`
 * expands one code unit into two and shifts subsequent indices).
 */
function toAsciiLower(input: string): string {
    let out = '';
    for (let i = 0; i < input.length; i++) {
        const code = input.charCodeAt(i);
        if (code >= 65 && code <= 90) {
            out += String.fromCharCode(code + 32);
        } else {
            out += input[i];
        }
    }
    return out;
}

function stripHtmlBlock(input: string, tagName: string): string {
    const lower = toAsciiLower(input);
    const openPrefix = `<${tagName}`;
    const closePrefix = `</${tagName}`;
    let out = '';
    let cursor = 0;
    while (cursor < input.length) {
        const start = lower.indexOf(openPrefix, cursor);
        if (start === -1) {
            out += input.slice(cursor);
            break;
        }
        const afterOpen = lower[start + openPrefix.length] ?? '';
        const isBoundary = afterOpen === '' || afterOpen === '>' || afterOpen === '/' || /\s/.test(afterOpen);
        if (!isBoundary) {
            out += input.slice(cursor, start + openPrefix.length);
            cursor = start + openPrefix.length;
            continue;
        }
        out += input.slice(cursor, start) + ' ';
        const openEnd = lower.indexOf('>', start + openPrefix.length);
        if (openEnd === -1) {
            break;
        }
        let searchFrom = openEnd + 1;
        let closeEnd = -1;
        while (searchFrom < lower.length) {
            const closeStart = lower.indexOf(closePrefix, searchFrom);
            if (closeStart === -1) {
                break;
            }
            const nextCh = lower[closeStart + closePrefix.length] ?? '';
            if (nextCh === '>' || /\s/.test(nextCh)) {
                const gt = lower.indexOf('>', closeStart + closePrefix.length);
                closeEnd = gt === -1 ? lower.length : gt + 1;
                break;
            }
            searchFrom = closeStart + closePrefix.length;
        }
        if (closeEnd === -1) {
            break;
        }
        cursor = closeEnd;
    }
    return out;
}

function isHtmlTagStartChar(ch: string): boolean {
    if (!ch) {
        return false;
    }
    const code = ch.charCodeAt(0);
    return (
        (code >= 65 && code <= 90) ||
        (code >= 97 && code <= 122) ||
        ch === '/' ||
        ch === '!' ||
        ch === '?'
    );
}

function stripHtmlTagsLinear(input: string): string {
    const lastGt = input.lastIndexOf('>');
    if (lastGt === -1) {
        return input;
    }
    let out = '';
    let insideTag = false;
    for (let i = 0; i < input.length; i++) {
        const ch = input[i];
        if (!insideTag && ch === '<' && i < lastGt && isHtmlTagStartChar(input[i + 1] ?? '')) {
            insideTag = true;
            out += ' ';
        } else if (insideTag && ch === '>') {
            insideTag = false;
        } else if (!insideTag) {
            out += ch;
        }
    }
    return out;
}

/** Linear-time, ReDoS-safe, Unicode-offset-preserving untrusted evidence text sanitizer. */
export function SanitizeDigestEvidenceText(
    rawText: string,
    maxChars: number = DEFAULT_MAX_EXCERPT_CHARS,
): string {
    if (!rawText) {
        return '';
    }
    const withoutBlocks = stripHtmlBlock(stripHtmlBlock(stripHtmlBlock(rawText, 'script'), 'style'), 'iframe');
    const stripped = stripHtmlTagsLinear(withoutBlocks)
        .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, '')
        .replace(/\s+/g, ' ')
        .trim();
    if (stripped.length <= maxChars) {
        return stripped;
    }
    return stripped.slice(0, Math.max(0, maxChars - 1)).trimEnd() + '…';
}

function computeContentFingerprint(locator: string, excerpt: string, sourceDateISO?: string | null): string {
    const canonicalPayload = JSON.stringify({
        EvidenceLocator: locator,
        ExcerptText: excerpt,
        SourceDateISO: sourceDateISO ?? null,
    });
    return createHash('sha256').update(canonicalPayload, 'utf8').digest('hex');
}

function parseDateISO(value: unknown): string | null {
    if (value == null) {
        return null;
    }
    const d = value instanceof Date ? value : new Date(String(value));
    return Number.isNaN(d.getTime()) ? null : d.toISOString();
}

function formatDateOnly(value: unknown): string | null {
    const iso = parseDateISO(value);
    return iso ? iso.slice(0, 10) : null;
}

const STRICT_ISO_DATE_RE =
    /^(\d{4})-(\d{2})-(\d{2})(?:[Tt](\d{2}):(\d{2})(?::(\d{2})(?:\.(\d{1,9}))?)?([Zz]|[+-]\d{2}:\d{2}))?$/;

/**
 * Strictly validates an ISO-8601 calendar date or timestamp string without allowing
 * JS `Date.parse` overflow rollover (e.g. `2026-02-31T00:00:00Z` -> March 3).
 */
function parseStrictIsoTimestampMs(raw: string): number | null {
    const match = STRICT_ISO_DATE_RE.exec(raw);
    if (!match) {
        return null;
    }
    const year = Number(match[1]);
    const month = Number(match[2]);
    const day = Number(match[3]);
    if (month < 1 || month > 12 || day < 1 || day > 31) {
        return null;
    }
    const checkDate = new Date(Date.UTC(year, month - 1, day));
    if (
        checkDate.getUTCFullYear() !== year ||
        checkDate.getUTCMonth() !== month - 1 ||
        checkDate.getUTCDate() !== day
    ) {
        return null;
    }
    if (match[4] !== undefined) {
        const hour = Number(match[4]);
        const minute = Number(match[5]);
        const second = match[6] !== undefined ? Number(match[6]) : 0;
        if (hour > 23 || minute > 59 || second > 59) {
            return null;
        }
        const tz = match[8];
        if (tz && tz !== 'Z' && tz !== 'z') {
            const tzHour = Number(tz.slice(1, 3));
            const tzMin = Number(tz.slice(4, 6));
            if (tzHour > 23 || tzMin > 59) {
                return null;
            }
        }
    }
    const parsed = Date.parse(raw);
    return Number.isNaN(parsed) ? null : parsed;
}

/**
 * Evaluates temporal eligibility against `KnowledgeCutoffISO` independently of presentation
 * field selection (H-04). Fails closed when an active cutoff is whitespace/malformed/non-calendar
 * or when a record lacks a valid temporal timestamp under an active cutoff.
 */
function isExcludedByKnowledgeCutoff(
    temporalDateISO: string | null,
    cutoffISO: string | null | undefined,
): boolean {
    if (cutoffISO == null) {
        return false;
    }
    const trimmedCutoff = cutoffISO.trim();
    if (trimmedCutoff.length === 0) {
        // Explicit empty/whitespace cutoff string fails closed rather than silently disabling filtering.
        return true;
    }
    const cutoffMs = parseStrictIsoTimestampMs(trimmedCutoff);
    if (cutoffMs === null) {
        // Malformed or non-calendar cutoff (e.g. 2026-02-31) fails closed.
        return true;
    }
    if (!temporalDateISO) {
        // Undated records fail closed under an active historical cutoff.
        return true;
    }
    const recordMs = Date.parse(temporalDateISO);
    if (Number.isNaN(recordMs)) {
        return true;
    }
    return recordMs > cutoffMs;
}

/** Centralized deadline guard (H3): fails closed on non-finite deadlines and at exact expiry. */
function isDeadlineExpired(context: RecordDigestCollectionContextLike): boolean {
    if (!Number.isFinite(context.DeadlineEpochMs)) {
        return true;
    }
    return Date.now() >= context.DeadlineEpochMs;
}

function resolveEffectiveBudget(context: RecordDigestCollectionContextLike): EffectiveBudget {
    if (isDeadlineExpired(context)) {
        return { SourceCap: 0, GlobalRemaining: 0, MaxDepth: 0, LimitHit: 'Time Limit' };
    }
    const limitsMaxDepth = context.Limits.MaxDepth;
    const sourceMaxDepth = context.Source.MaxDepth ?? limitsMaxDepth;
    if (!Number.isFinite(limitsMaxDepth) || !Number.isFinite(sourceMaxDepth)) {
        return { SourceCap: 0, GlobalRemaining: 0, MaxDepth: 0, LimitHit: 'Depth Limit' };
    }
    const maxDepth = Math.min(sourceMaxDepth, limitsMaxDepth);
    if (maxDepth < 1) {
        return { SourceCap: 0, GlobalRemaining: 0, MaxDepth: 0, LimitHit: 'Depth Limit' };
    }
    if (!Number.isFinite(context.RemainingRecords)) {
        return { SourceCap: 0, GlobalRemaining: 0, MaxDepth: maxDepth, LimitHit: 'Record Limit' };
    }
    const globalRemaining = Math.max(0, Math.floor(context.RemainingRecords));
    if (globalRemaining <= 0) {
        return { SourceCap: 0, GlobalRemaining: 0, MaxDepth: maxDepth, LimitHit: 'Record Limit' };
    }
    const rawSourceMax = context.Source.MaxRecords;
    const sourceMax = rawSourceMax != null
        ? (Number.isFinite(rawSourceMax) ? Math.max(0, Math.floor(rawSourceMax)) : 0)
        : globalRemaining;
    const sourceCap = Math.min(sourceMax, globalRemaining, HARD_SOURCE_ROW_CAP);
    // Local source MaxRecords === 0 skips this source without aborting sibling sources (H4).
    return { SourceCap: sourceCap, GlobalRemaining: globalRemaining, MaxDepth: maxDepth, LimitHit: null };
}

/**
 * Only signal global `'Record Limit'` when the shared build allowance (`GlobalRemaining`)
 * has been exhausted — hitting a smaller per-source `Source.MaxRecords` cap MUST return
 * `null` so `RecordDigestEngine` continues executing sibling sources (H4).
 * Always re-evaluates the deadline with `'Time Limit'` precedence (H3).
 */
function resolvePostCollectionLimitHit(
    context: RecordDigestCollectionContextLike,
    timeExpired: boolean,
    examined: number,
    budget: EffectiveBudget,
): RecordDigestLimitReasonLike | null {
    if (timeExpired || isDeadlineExpired(context)) {
        return 'Time Limit';
    }
    if (examined >= budget.GlobalRemaining) {
        return 'Record Limit';
    }
    return null;
}

function isEntityExcluded(entityName: string, context: RecordDigestCollectionContextLike): boolean {
    const normalized = entityName.trim().toLowerCase();
    return Boolean(
        context.Profile.ExcludedEntityNames?.some((e) => e.trim().toLowerCase() === normalized),
    );
}

function isRecordExcluded(recordId: string | null | undefined, context: RecordDigestCollectionContextLike): boolean {
    if (!recordId) {
        return false;
    }
    return Boolean(
        context.Profile.ExcludedRecordIDs?.some((excluded) => UUIDsEqual(excluded, recordId)),
    );
}

/**
 * Constructs a synthetic single-role principal representing the digest's `ReaderRoleID` audience
 * so evidence collection enforces the true `BuildUser ∩ ReaderRole` entity and field-level
 * security intersection. Fails closed (`null`) if `ReaderRoleID` is blank or absent from
 * `provider.Roles`.
 *
 * Mirrors `RecordDigestSecurityService.BuildAudiencePrincipal` in
 * `MJ/packages/RecordDigests/engine/src/RecordDigestSecurityService.ts`. Switch to MJ's own
 * helper once `@mj-biz-apps/sales-server`'s MJ floor reaches `6.3.0-edge.9`.
 */
export function BuildDigestAudiencePrincipal(
    readerRoleId: string,
    provider: IMetadataProvider,
): UserInfo | null {
    const trimmed = (readerRoleId ?? '').trim();
    if (!trimmed) {
        return null;
    }
    const role = (provider.Roles ?? []).find((r) => UUIDsEqual(r.ID, trimmed));
    if (!role) {
        return null;
    }
    return new UserInfo(provider, {
        ID: '00000000-0000-0000-0000-000000000000',
        Name: `Audience:${role.Name}`,
        Email: `audience-${role.ID}@system.local`,
        Type: 'User',
        IsActive: true,
        UserRoles: [{ UserID: '00000000-0000-0000-0000-000000000000', RoleID: role.ID, Role: role.Name }],
    });
}

/**
 * Returns `true` when `entityInfo` declares any active read Row-Level Security filter
 * (`EntityPermissionInfo.ReadRLSFilterID`) OR when entity/permissions metadata is missing or
 * empty (failing closed so unloaded metadata never reads as "no row filter").
 *
 * Mirrors `RecordDigestSecurityService.EntityHasReadRLS` in
 * `MJ/packages/RecordDigests/engine/src/RecordDigestSecurityService.ts`, strengthened to fail
 * closed on missing/unloaded permissions metadata. Switch to MJ's helper once the Sales MJ floor
 * reaches `6.3.0-edge.9`.
 */
export function EntityHasReadRLSOrUnloadedPermissions(entityInfo: EntityInfo | null | undefined): boolean {
    if (!entityInfo) {
        return true;
    }
    const perms = entityInfo.Permissions;
    if (!Array.isArray(perms) || perms.length === 0) {
        return true;
    }
    return perms.some((p) => typeof p.ReadRLSFilterID === 'string' && p.ReadRLSFilterID.trim().length > 0);
}

/**
 * Enforces the `BuildUser ∩ ReaderRole` entity and field-level security intersection on an
 * evidence row before it enters digest synthesis or citations. Uses `@memberjunction/core`'s
 * `ProjectEntityValuesForUser`, `GetIndexRestrictedFieldNames`, and `OmitDeniedFieldKeys`
 * directly, plus explicit `Encrypt` and case-insensitive `ReadAccess === 'deny'` checks across
 * the IS-A `ParentEntityInfo` chain.
 *
 * Mirrors `RecordDigestSecurityService.ProjectRowForBuildAndAudience` in
 * `MJ/packages/RecordDigests/engine/src/RecordDigestSecurityService.ts`. Switch to MJ's helper
 * once the Sales MJ floor reaches `6.3.0-edge.9`.
 */
export function ProjectDigestRowForBuildAndAudience(
    provider: IMetadataProvider,
    entityInfo: EntityInfo,
    row: Record<string, unknown>,
    buildUser: UserInfo,
    audienceUser: UserInfo | null,
): Record<string, unknown> | null {
    if (!audienceUser) {
        return null;
    }
    if (!entityInfo.GetUserPermisions(buildUser).CanRead || !entityInfo.GetUserPermisions(audienceUser).CanRead) {
        return null;
    }
    const buildProjected = ProjectEntityValuesForUser(provider, entityInfo, row, buildUser) ?? {};
    const audienceProjected = ProjectEntityValuesForUser(provider, entityInfo, buildProjected, audienceUser) ?? {};
    const restricted = GetIndexRestrictedFieldNames(entityInfo);
    const restrictedLower = new Set<string>();
    for (const name of restricted) {
        restrictedLower.add(name.trim().toLowerCase());
    }
    let cursor: EntityInfo | null | undefined = entityInfo;
    const visitedEntities = new Set<string>();
    while (cursor) {
        const key = (cursor.ID ?? cursor.Name ?? '').trim().toLowerCase();
        if (key && visitedEntities.has(key)) break;
        if (key) visitedEntities.add(key);
        for (const field of cursor.Fields ?? []) {
            if (field.Encrypt) {
                restrictedLower.add(field.Name.trim().toLowerCase());
                if (field.CodeName) restrictedLower.add(field.CodeName.trim().toLowerCase());
                continue;
            }
            const rules = field.FieldPermissions ?? [];
            if (rules.some((r) => (r.ReadAccess ?? '').trim().toLowerCase() === 'deny')) {
                restrictedLower.add(field.Name.trim().toLowerCase());
                if (field.CodeName) restrictedLower.add(field.CodeName.trim().toLowerCase());
            }
        }
        cursor = cursor.ParentEntityInfo;
    }
    const afterIndexOmit = OmitDeniedFieldKeys(audienceProjected, restricted);
    if (restrictedLower.size === 0) {
        return afterIndexOmit;
    }
    const safeOut: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(afterIndexOmit)) {
        if (!restrictedLower.has(k.trim().toLowerCase())) {
            safeOut[k] = v;
        }
    }
    return safeOut;
}

function resolveAudienceReadableEntity(
    provider: IMetadataProvider,
    entityName: string,
    buildUser: UserInfo,
    audienceUser: UserInfo,
    options: { allowReadRLS: boolean },
): EntityInfo | null {
    const entity = provider.EntityByName(entityName);
    if (!entity) {
        return null;
    }
    if (!Array.isArray(entity.Permissions) || entity.Permissions.length === 0) {
        return null;
    }
    if (!options.allowReadRLS && EntityHasReadRLSOrUnloadedPermissions(entity)) {
        return null;
    }
    if (!entity.GetUserPermisions(buildUser).CanRead || !entity.GetUserPermisions(audienceUser).CanRead) {
        return null;
    }
    return entity;
}

function projectAllowedFields(
    provider: IMetadataProvider,
    entity: EntityInfo,
    rawRow: Record<string, unknown>,
    buildUser: UserInfo,
    audienceUser: UserInfo,
    allowedFields: readonly string[],
): Record<string, unknown> | null {
    const projected = ProjectDigestRowForBuildAndAudience(provider, entity, rawRow, buildUser, audienceUser);
    if (!projected) {
        return null;
    }
    if (!allowedFields || allowedFields.length === 0) {
        return projected;
    }
    const allowSet = new Set(allowedFields.map((f) => f.trim().toLowerCase()));
    const filtered: Record<string, unknown> = {};
    for (const [key, value] of Object.entries(projected)) {
        if (allowSet.has(key.toLowerCase())) {
            filtered[key] = value;
        }
    }
    return filtered;
}

function nonEmptyString(value: unknown): string | null {
    if (value == null) {
        return null;
    }
    const s = String(value).trim();
    return s.length > 0 ? s : null;
}

function parseFiniteNumber(value: unknown): number | null {
    if (value == null || value === '') {
        return null;
    }
    const n = Number(value);
    return Number.isFinite(n) ? n : null;
}

const EXACT_DECIMAL_STRING_RE = /^([+-]?)(\d+)(?:\.(\d+))?$/;

/**
 * Formats an exact decimal string with thousands separators and trimmed trailing fractional
 * zeros without converting through IEEE-754 `Number` (preserving precision beyond 15 digits).
 */
function formatExactDecimalString(raw: string): string | null {
    const trimmed = raw.trim();
    const match = EXACT_DECIMAL_STRING_RE.exec(trimmed);
    if (!match) {
        return null;
    }
    const sign = match[1] === '-' ? '-' : '';
    const intPartRaw = match[2].replace(/^0+(?=\d)/, '');
    const groupedInt = intPartRaw.replace(/\B(?=(\d{3})+(?!\d))/g, ',');
    const fracPart = match[3] ? match[3].replace(/0+$/, '') : '';
    if (groupedInt === '0' && fracPart.length === 0) {
        return '0';
    }
    return fracPart.length > 0 ? `${sign}${groupedInt}.${fracPart}` : `${sign}${groupedInt}`;
}

/** Formats stored `decimal(19,4)` money figures without arithmetic, float loss, or truncation. */
function formatStoredMoney(value: unknown): string | null {
    if (value == null) {
        return null;
    }
    if (typeof value === 'string') {
        return formatExactDecimalString(value);
    }
    if (typeof value === 'number') {
        if (!Number.isFinite(value)) {
            return null;
        }
        return STORED_MONEY_FORMATTER.format(value);
    }
    return null;
}

/** Formats stored percentage-point fields (`Probability`, `ProbabilityAtTransition`, 0..100). */
function formatPercentagePoints(value: unknown): string | null {
    const n = parseFiniteNumber(value);
    if (n === null) {
        return null;
    }
    return `${NUMBER_DISPLAY_FORMATTER.format(n)}%`;
}

/** Formats fractional probability fields (`PredictedWinProbability`, 0..1 -> 0%..100%). */
function formatFractionalProbability(value: unknown): string | null {
    const n = parseFiniteNumber(value);
    if (n === null) {
        return null;
    }
    const pct = n >= 0 && n <= 1 ? n * 100 : n;
    return `${NUMBER_DISPLAY_FORMATTER.format(pct)}%`;
}

function parseBooleanFlag(value: unknown): boolean | null {
    if (typeof value === 'boolean') {
        return value;
    }
    if (value === 1 || value === '1') {
        return true;
    }
    if (value === 0 || value === '0') {
        return false;
    }
    return null;
}

function normalizeStableId(rawId: string): string {
    return IsValidUUID(rawId) ? NormalizeUUID(rawId) : rawId.trim();
}

function buildRevocationDependencies(
    source: RecordDigestTypeSourceLike,
    entities: ReadonlyArray<EntityInfo | null>,
): RecordDigestRevocationDependencyLike[] {
    const deps: RecordDigestRevocationDependencyLike[] = [
        { ScopeKind: 'App', ScopeKey: source.OwnerApp || SALES_DIGEST_OWNER_APP },
        { ScopeKind: 'Source', ScopeKey: source.SourceKey },
    ];
    const seenEntityKeys = new Set<string>();
    for (const entity of entities) {
        if (!entity) {
            continue;
        }
        const normalizedKey = NormalizeUUID(entity.ID);
        if (seenEntityKeys.has(normalizedKey)) {
            continue;
        }
        seenEntityKeys.add(normalizedKey);
        deps.push({ ScopeKind: 'Entity', ScopeKey: entity.ID });
    }
    return deps;
}

function parsePlainObjectConfig(rawJson: string | null | undefined): Record<string, unknown> | null {
    if (!rawJson?.trim()) {
        return {};
    }
    const parsed = SafeJSONParse<unknown>(rawJson);
    if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) {
        return null;
    }
    return parsed as Record<string, unknown>;
}

function isSupportedTargetEntity(targetEntityName: string, expectedEntityNames: readonly string[]): boolean {
    const normalized = targetEntityName.trim().toLowerCase();
    return expectedEntityNames.some((expected) => normalized === expected.trim().toLowerCase());
}

/**
 * Controlled error factory (M1): identifies operation, source key, and entity name
 * without echoing raw provider error strings or record payloads into the error message.
 */
function createControlledQueryError(entityName: string, sourceKey: string, cause?: unknown): Error {
    return new Error(
        `Record Digest source '${sourceKey}' failed querying '${entityName}'.`,
        cause !== undefined ? { cause } : undefined,
    );
}

async function executeRunView(
    rv: RunView,
    params: RunViewParams,
    buildUser: UserInfo,
    sourceKey: string,
): Promise<RunViewResult<Record<string, unknown>>> {
    const entityName = params.EntityName ?? 'unknown';
    let res: RunViewResult<Record<string, unknown>>;
    try {
        res = await rv.RunView<Record<string, unknown>>(params, buildUser);
    } catch (err) {
        throw createControlledQueryError(entityName, sourceKey, err);
    }
    if (!res || !res.Success) {
        throw createControlledQueryError(entityName, sourceKey);
    }
    return res;
}

async function executeRunViews(
    rv: RunView,
    paramsList: RunViewParams[],
    buildUser: UserInfo,
    sourceKey: string,
): Promise<RunViewResult<Record<string, unknown>>[]> {
    let results: RunViewResult<Record<string, unknown>>[];
    try {
        results = await rv.RunViews<Record<string, unknown>>(paramsList, buildUser);
    } catch (err) {
        const names = paramsList.map((p) => p.EntityName ?? 'unknown').join(', ');
        throw createControlledQueryError(names, sourceKey, err);
    }
    if (!Array.isArray(results) || results.length !== paramsList.length) {
        const names = paramsList.map((p) => p.EntityName ?? 'unknown').join(', ');
        throw createControlledQueryError(names, sourceKey);
    }
    for (let i = 0; i < results.length; i++) {
        if (!results[i] || !results[i].Success) {
            throw createControlledQueryError(paramsList[i].EntityName ?? 'unknown', sourceKey);
        }
    }
    return results;
}

/**
 * Resolves eligible open and won `DealStatusType` IDs from `SalesEngineBase` semantic flags
 * (`IsOpen === true || IsWon === true`), ensuring paused (`On Hold`) and custom loss statuses
 * are excluded without comparing display names or fixed codes (M-05).
 */
async function resolveEligibleOpenOrWonStatusIds(
    context: RecordDigestCollectionContextLike,
): Promise<EligibleDealStatusResolution> {
    if (isDeadlineExpired(context)) {
        return { Kind: 'TimeLimit' };
    }
    const engine = SalesEngineBase.Instance;
    let loaded: boolean;
    try {
        loaded = await engine.EnsurePropertyLoaded('_DealStatusTypes', context.BuildUser, context.Provider);
    } catch (err) {
        throw createControlledQueryError(ENTITY_DEAL_STATUS_TYPES, context.Source.SourceKey, err);
    }
    if (isDeadlineExpired(context)) {
        return { Kind: 'TimeLimit' };
    }
    if (!loaded) {
        return { Kind: 'Unreadable' };
    }
    const statusIds: string[] = [];
    const statusIdSet = new Set<string>();
    for (const row of engine.DealStatusTypes) {
        if (row.IsOpen === true || row.IsWon === true) {
            const id = nonEmptyString(row.ID);
            if (!id || !IsValidUUID(id)) {
                continue;
            }
            const norm = NormalizeUUID(id);
            if (!statusIdSet.has(norm)) {
                statusIdSet.add(norm);
                statusIds.push(id);
            }
        }
    }
    return { Kind: 'Ready', StatusIds: statusIds, StatusIdSet: statusIdSet };
}

function buildDealTitle(fields: Record<string, unknown>): string {
    const dealNumber = nonEmptyString(fields['DealNumber']);
    const dealName = nonEmptyString(fields['Name']);
    if (dealNumber && dealName) {
        return SanitizeDigestEvidenceText(`${dealNumber} — ${dealName}`, 200);
    }
    return SanitizeDigestEvidenceText(dealName ?? dealNumber ?? 'Sales Deal', 200);
}

function buildDealExcerpt(
    fields: Record<string, unknown>,
    context: RecordDigestCollectionContextLike,
    personRoleNote?: string | null,
): string {
    const dealNumber = nonEmptyString(fields['DealNumber']);
    const dealName = nonEmptyString(fields['Name']);
    const header = dealNumber && dealName
        ? `${dealNumber} (${dealName})`
        : (dealName ?? dealNumber ?? 'Sales Deal');

    const parts: string[] = [header];

    if (personRoleNote) {
        parts.push(`contact role: ${personRoleNote}`);
    }

    const accountLabel = nonEmptyString(fields['Account']);
    const accountId = nonEmptyString(fields['AccountID']);
    if (accountLabel && !isRecordExcluded(accountId, context)) {
        parts.push(`account: ${accountLabel}`);
    }

    const statusLabel = nonEmptyString(fields['DealStatusType']);
    const stageLabel = nonEmptyString(fields['PipelineStage']);
    const pipelineLabel = nonEmptyString(fields['Pipeline']);
    const typeLabel = nonEmptyString(fields['DealType']);
    const forecastLabel = nonEmptyString(fields['ForecastCategoryType']);

    if (statusLabel) parts.push(`status: ${statusLabel}`);
    if (stageLabel) parts.push(`stage: ${stageLabel}`);
    if (pipelineLabel) parts.push(`pipeline: ${pipelineLabel}`);
    if (typeLabel) parts.push(`type: ${typeLabel}`);
    if (forecastLabel) parts.push(`forecast: ${forecastLabel}`);

    const arrDisplay = formatStoredMoney(fields['ARR']);
    const amountDisplay = formatStoredMoney(fields['Amount']);
    const mrrDisplay = formatStoredMoney(fields['MRR']);
    const termMonths = parseFiniteNumber(fields['TermMonths']);
    if (arrDisplay) parts.push(`ARR: ${arrDisplay}`);
    if (amountDisplay) parts.push(`amount: ${amountDisplay}`);
    if (mrrDisplay) parts.push(`MRR: ${mrrDisplay}`);
    if (termMonths !== null) parts.push(`term: ${NUMBER_DISPLAY_FORMATTER.format(termMonths)} months`);

    const probabilityDisplay = formatPercentagePoints(fields['Probability']);
    const predictedWinDisplay = formatFractionalProbability(fields['PredictedWinProbability']);
    const riskBand = nonEmptyString(fields['PredictedWinRiskBand']);
    if (probabilityDisplay) parts.push(`probability: ${probabilityDisplay}`);
    if (predictedWinDisplay) parts.push(`predicted win probability: ${predictedWinDisplay}`);
    if (riskBand) parts.push(`win risk band: ${riskBand}`);

    const expectedClose = formatDateOnly(fields['ExpectedCloseDate']);
    const actualClose = formatDateOnly(fields['ActualCloseDate']);
    const autoRenewFlag = parseBooleanFlag(fields['AutoRenew']);
    const renewsContractId = nonEmptyString(fields['RenewsContractID']);
    const contractId = nonEmptyString(fields['ContractID']);
    if (expectedClose) parts.push(`expected close: ${expectedClose}`);
    if (actualClose) parts.push(`actual close: ${actualClose}`);
    if (autoRenewFlag !== null) parts.push(`auto-renew: ${autoRenewFlag ? 'Yes' : 'No'}`);
    if (renewsContractId && !isRecordExcluded(renewsContractId, context)) {
        parts.push(`renews contract: ${renewsContractId}`);
    }
    if (contractId && !isRecordExcluded(contractId, context)) {
        parts.push(`contract: ${contractId}`);
    }

    const nextStep = nonEmptyString(fields['NextStep']);
    const nextStepDate = formatDateOnly(fields['NextStepDate']);
    if (nextStep) {
        parts.push(`next step: ${nextStep}${nextStepDate ? ` (due ${nextStepDate})` : ''}`);
    } else if (nextStepDate) {
        parts.push(`next step due: ${nextStepDate}`);
    }

    const primaryContact = nonEmptyString(fields['PrimaryContact']);
    const primaryContactId = nonEmptyString(fields['PrimaryContactID']);
    if (primaryContact && !isRecordExcluded(primaryContactId, context)) {
        parts.push(`primary contact: ${primaryContact}`);
    }

    const lossReasonLabel = nonEmptyString(fields['LossReason']);
    if (lossReasonLabel) {
        parts.push(`loss reason: ${lossReasonLabel}`);
    }

    const description = nonEmptyString(fields['Description']);
    if (description) {
        parts.push(`summary: ${description}`);
    }

    return SanitizeDigestEvidenceText(parts.join('; '));
}

function buildPersonDealRoleSummary(
    raw: Record<string, unknown>,
    targetPersonId: string,
    roleMetas?: readonly ContactRoleMetadata[],
): string | null {
    const labels: string[] = [];
    const primaryId = nonEmptyString(raw['PrimaryContactID']);
    const billingId = nonEmptyString(raw['BillingContactID']);
    if (primaryId && UUIDsEqual(primaryId, targetPersonId)) {
        labels.push('Primary Contact');
    }
    if (billingId && UUIDsEqual(billingId, targetPersonId)) {
        labels.push('Billing Contact');
    }
    if (roleMetas && roleMetas.length > 0) {
        for (const roleMeta of roleMetas) {
            if (roleMeta.BuyingRole) {
                const influenceLabel = roleMeta.Influence !== null
                    ? ` (influence: ${NUMBER_DISPLAY_FORMATTER.format(roleMeta.Influence)})`
                    : '';
                labels.push(`${roleMeta.BuyingRole}${influenceLabel}`);
            } else if (roleMeta.Influence !== null) {
                labels.push(`Deal Contact (influence: ${NUMBER_DISPLAY_FORMATTER.format(roleMeta.Influence)})`);
            }
        }
    }
    return labels.length > 0 ? labels.join(', ') : null;
}

/**
 * Collects open and won commercial Deals for a `MJ_BizApps_Common: Organizations`
 * (or `MJ_BizApps_Sales: Sales Accounts`) record under strict RLS/FLS, semantic status
 * flag resolution, cumulative examined-record budgets, and centralized deadline checks.
 */
export class SalesOrgDealsDigestProvider implements RecordDigestSourceProviderContract {
    public readonly ProviderKey = SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS;
    public readonly ProviderVersion = '1.1.0';
    public readonly SupportedKinds = ['Plugin'] as const;

    public ValidateConfiguration(source: RecordDigestTypeSourceLike): RecordDigestSourceValidationResultLike {
        const errors: string[] = [];
        const obj = parsePlainObjectConfig(source.ConfigurationJSON);
        if (!obj) {
            errors.push(`Source '${source.SourceKey}' ConfigurationJSON must be a JSON object.`);
            return { Valid: false, Errors: errors };
        }
        for (const [k, v] of Object.entries(obj)) {
            if (k !== 'includeClosedLost') {
                errors.push(`Source '${source.SourceKey}' has unsupported configuration key '${k}'.`);
            } else if (typeof v !== 'boolean') {
                errors.push(`Source '${source.SourceKey}' configuration 'includeClosedLost' must be a boolean.`);
            }
        }
        return { Valid: errors.length === 0, Errors: errors };
    }

    public async Estimate(context: RecordDigestCollectionContextLike): Promise<RecordDigestSourceEstimateLike> {
        const budget = resolveEffectiveBudget(context);
        return { EstimatedCostUSD: 0, EstimatedRecords: budget.SourceCap, MaxPossibleCostUSD: 0 };
    }

    public async Collect(context: RecordDigestCollectionContextLike): Promise<RecordDigestCollectionResultLike> {
        if (!isSupportedTargetEntity(context.TargetEntityName, [ENTITY_ORGANIZATIONS, ENTITY_SALES_ACCOUNTS])) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        if (!IsValidUUID(context.TargetRecordID) || isRecordExcluded(context.TargetRecordID, context)) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        const budget = resolveEffectiveBudget(context);
        if (budget.LimitHit || budget.SourceCap <= 0) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0, LimitHit: budget.LimitHit };
        }
        if (isEntityExcluded(ENTITY_DEALS, context)) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        const audienceUser = BuildDigestAudiencePrincipal(context.ReaderRoleID, context.Provider);
        if (!audienceUser) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        const rawDealEntity = context.Provider.EntityByName(ENTITY_DEALS) ?? null;
        const dealEntity = resolveAudienceReadableEntity(
            context.Provider,
            ENTITY_DEALS,
            context.BuildUser,
            audienceUser,
            { allowReadRLS: false },
        );
        if (!dealEntity) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                RevocationDependencies: buildRevocationDependencies(context.Source, [rawDealEntity]),
            };
        }

        const config = (parsePlainObjectConfig(context.Source.ConfigurationJSON) ?? {}) as OrgDealsConfig;
        const includeClosedLost = config.includeClosedLost === true;
        const statusEntity = !includeClosedLost
            ? resolveAudienceReadableEntity(
                  context.Provider,
                  ENTITY_DEAL_STATUS_TYPES,
                  context.BuildUser,
                  audienceUser,
                  { allowReadRLS: false },
              )
            : null;
        const revDeps = buildRevocationDependencies(context.Source, [dealEntity, statusEntity]);
        if (!includeClosedLost && !statusEntity) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                RevocationDependencies: revDeps,
            };
        }

        let eligibleStatusIds: string[] | null = null;
        let eligibleStatusIdSet: ReadonlySet<string> | null = null;
        if (!includeClosedLost) {
            const statusResolution = await resolveEligibleOpenOrWonStatusIds(context);
            if (statusResolution.Kind === 'TimeLimit') {
                return {
                    Evidence: [],
                    HeldCandidates: [],
                    CostUSD: 0,
                    RecordsExamined: 0,
                    LimitHit: 'Time Limit',
                    RevocationDependencies: revDeps,
                };
            }
            if (statusResolution.Kind === 'Unreadable' || statusResolution.StatusIds.length === 0) {
                return {
                    Evidence: [],
                    HeldCandidates: [],
                    CostUSD: 0,
                    RecordsExamined: 0,
                    LimitHit: resolvePostCollectionLimitHit(context, false, 0, budget),
                    RevocationDependencies: revDeps,
                };
            }
            eligibleStatusIds = statusResolution.StatusIds;
            eligibleStatusIdSet = statusResolution.StatusIdSet;
        }

        if (isDeadlineExpired(context)) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                LimitHit: 'Time Limit',
                RevocationDependencies: revDeps,
            };
        }

        const rv = RunView.FromMetadataProvider(context.Provider);
        const safeOrgId = EscapeSQLString(context.TargetRecordID);
        const filterClauses: string[] = [`AccountID = '${safeOrgId}'`];
        if (eligibleStatusIds) {
            const inClause = eligibleStatusIds.map((id) => `'${EscapeSQLString(id)}'`).join(',');
            filterClauses.push(`DealStatusTypeID IN (${inClause})`);
        }

        const res = await executeRunView(
            rv,
            {
                EntityName: ENTITY_DEALS,
                Fields: [...DEAL_SELECT_FIELDS],
                ExtraFilter: filterClauses.join(' AND '),
                OrderBy: 'ExpectedCloseDate DESC, __mj_UpdatedAt DESC',
                MaxRows: budget.SourceCap,
                CacheLocal: false,
                ResultType: 'simple',
            },
            context.BuildUser,
            context.Source.SourceKey,
        );
        if (isDeadlineExpired(context)) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                LimitHit: 'Time Limit',
                RevocationDependencies: revDeps,
            };
        }

        const observedAtISO = new Date().toISOString();
        const evidence: RecordDigestEvidenceItemLike[] = [];
        let examined = 0;
        let timeExpired = false;

        for (const raw of res.Results ?? []) {
            if (isDeadlineExpired(context)) {
                timeExpired = true;
                break;
            }
            if (examined >= budget.SourceCap) {
                break;
            }
            examined += 1;
            const dealId = nonEmptyString(raw['ID']);
            if (!dealId || isRecordExcluded(dealId, context)) {
                continue;
            }
            if (eligibleStatusIdSet) {
                const rawStatusId = nonEmptyString(raw['DealStatusTypeID']);
                if (!rawStatusId || !IsValidUUID(rawStatusId) || !eligibleStatusIdSet.has(NormalizeUUID(rawStatusId))) {
                    continue;
                }
            }
            // H-04: Evaluate temporal eligibility independently of presentation AllowedFields.
            const temporalISO = parseDateISO(
                raw['__mj_UpdatedAt'] ?? raw['ActualCloseDate'] ?? raw['CreationDate'],
            );
            if (isExcludedByKnowledgeCutoff(temporalISO, context.Profile.KnowledgeCutoffISO)) {
                continue;
            }
            const fields = projectAllowedFields(
                context.Provider,
                dealEntity,
                raw,
                context.BuildUser,
                audienceUser,
                context.AllowedFields,
            );
            if (!fields) {
                continue;
            }
            const sourceDateISO = parseDateISO(
                fields['__mj_UpdatedAt'] ?? fields['ActualCloseDate'] ?? fields['CreationDate'],
            );
            const excerpt = buildDealExcerpt(fields, context);
            if (!excerpt) {
                continue;
            }
            const stableDealId = normalizeStableId(dealId);
            const locator = `${ENTITY_DEALS}:${stableDealId}`;
            const item: RecordDigestEvidenceItemLike = {
                EvidenceID: `${context.Source.SourceKey}:${stableDealId}`,
                SourceKey: context.Source.SourceKey,
                SourceKind: context.Source.Kind,
                OwnerApp: context.Source.OwnerApp || SALES_DIGEST_OWNER_APP,
                SourceEntityID: dealEntity.ID,
                SourceEntityName: dealEntity.Name,
                SourceRecordID: stableDealId,
                EvidenceLocator: locator,
                Title: buildDealTitle(fields),
                ExcerptText: excerpt,
                SourceDateISO: sourceDateISO,
                ObservedAtISO: observedAtISO,
                TrustTier: context.Source.TrustTier,
                IdentityStatus: 'Internal',
                ConfidenceScore: 1.0,
                AccessRuleLabel: 'Sales deal, visible to all readers',
                ContentFingerprint: computeContentFingerprint(locator, excerpt, sourceDateISO),
            };
            if (isDeadlineExpired(context)) {
                timeExpired = true;
                break;
            }
            evidence.push(item);
        }

        return {
            Evidence: evidence,
            HeldCandidates: [],
            CostUSD: 0,
            RecordsExamined: examined,
            LimitHit: resolvePostCollectionLimitHit(context, timeExpired, examined, budget),
            RevocationDependencies: revDeps,
        };
    }
}

/**
 * Collects commercial Deals associated with a `MJ_BizApps_Common: People`
 * (or `MJ_BizApps_Sales: Sales Contacts`) record — matching PrimaryContactID,
 * BillingContactID, or linked `MJ_BizApps_Sales: Deal Contact Roles` (retaining all
 * distinct buying roles per deal) — under one cumulative examined-record budget, strict
 * RLS/FLS, semantic status flags, and centralized deadline checks.
 */
export class SalesPersonDealsDigestProvider implements RecordDigestSourceProviderContract {
    public readonly ProviderKey = SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS;
    public readonly ProviderVersion = '1.1.0';
    public readonly SupportedKinds = ['Plugin'] as const;

    public ValidateConfiguration(source: RecordDigestTypeSourceLike): RecordDigestSourceValidationResultLike {
        const errors: string[] = [];
        const obj = parsePlainObjectConfig(source.ConfigurationJSON);
        if (!obj) {
            errors.push(`Source '${source.SourceKey}' ConfigurationJSON must be a JSON object.`);
            return { Valid: false, Errors: errors };
        }
        const allowedKeys = new Set(['includeClosedLost', 'includeContactRoles']);
        for (const [k, v] of Object.entries(obj)) {
            if (!allowedKeys.has(k)) {
                errors.push(`Source '${source.SourceKey}' has unsupported configuration key '${k}'.`);
            } else if (typeof v !== 'boolean') {
                errors.push(`Source '${source.SourceKey}' configuration '${k}' must be a boolean.`);
            }
        }
        return { Valid: errors.length === 0, Errors: errors };
    }

    public async Estimate(context: RecordDigestCollectionContextLike): Promise<RecordDigestSourceEstimateLike> {
        const budget = resolveEffectiveBudget(context);
        return { EstimatedCostUSD: 0, EstimatedRecords: budget.SourceCap, MaxPossibleCostUSD: 0 };
    }

    public async Collect(context: RecordDigestCollectionContextLike): Promise<RecordDigestCollectionResultLike> {
        if (!isSupportedTargetEntity(context.TargetEntityName, [ENTITY_PEOPLE, ENTITY_SALES_CONTACTS])) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        if (!IsValidUUID(context.TargetRecordID) || isRecordExcluded(context.TargetRecordID, context)) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        const budget = resolveEffectiveBudget(context);
        if (budget.LimitHit || budget.SourceCap <= 0) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0, LimitHit: budget.LimitHit };
        }
        if (isEntityExcluded(ENTITY_DEALS, context)) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        const audienceUser = BuildDigestAudiencePrincipal(context.ReaderRoleID, context.Provider);
        if (!audienceUser) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        const rawDealEntity = context.Provider.EntityByName(ENTITY_DEALS) ?? null;
        const dealEntity = resolveAudienceReadableEntity(
            context.Provider,
            ENTITY_DEALS,
            context.BuildUser,
            audienceUser,
            { allowReadRLS: false },
        );
        if (!dealEntity) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                RevocationDependencies: buildRevocationDependencies(context.Source, [rawDealEntity]),
            };
        }

        const config = (parsePlainObjectConfig(context.Source.ConfigurationJSON) ?? {}) as PersonDealsConfig;
        const includeClosedLost = config.includeClosedLost === true;
        const statusEntity = !includeClosedLost
            ? resolveAudienceReadableEntity(
                  context.Provider,
                  ENTITY_DEAL_STATUS_TYPES,
                  context.BuildUser,
                  audienceUser,
                  { allowReadRLS: false },
              )
            : null;
        const dcrEntity = config.includeContactRoles !== false && !isEntityExcluded(ENTITY_DEAL_CONTACT_ROLES, context)
            ? resolveAudienceReadableEntity(
                  context.Provider,
                  ENTITY_DEAL_CONTACT_ROLES,
                  context.BuildUser,
                  audienceUser,
                  { allowReadRLS: false },
              )
            : null;

        const revDeps = buildRevocationDependencies(context.Source, [dealEntity, dcrEntity, statusEntity]);
        if (!includeClosedLost && !statusEntity) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                RevocationDependencies: revDeps,
            };
        }

        let eligibleStatusIds: string[] | null = null;
        let eligibleStatusIdSet: ReadonlySet<string> | null = null;
        if (!includeClosedLost) {
            const statusResolution = await resolveEligibleOpenOrWonStatusIds(context);
            if (statusResolution.Kind === 'TimeLimit') {
                return {
                    Evidence: [],
                    HeldCandidates: [],
                    CostUSD: 0,
                    RecordsExamined: 0,
                    LimitHit: 'Time Limit',
                    RevocationDependencies: revDeps,
                };
            }
            if (statusResolution.Kind === 'Unreadable' || statusResolution.StatusIds.length === 0) {
                return {
                    Evidence: [],
                    HeldCandidates: [],
                    CostUSD: 0,
                    RecordsExamined: 0,
                    LimitHit: resolvePostCollectionLimitHit(context, false, 0, budget),
                    RevocationDependencies: revDeps,
                };
            }
            eligibleStatusIds = statusResolution.StatusIds;
            eligibleStatusIdSet = statusResolution.StatusIdSet;
        }

        const rv = RunView.FromMetadataProvider(context.Provider);
        const safePersonId = EscapeSQLString(context.TargetRecordID);
        let examined = 0;
        let timeExpired = false;

        const rolesByDealKey = new Map<string, ContactRoleMetadata[]>();
        const roleDedupeByDealKey = new Map<string, Set<string>>();
        const seenRoleDealKeys = new Set<string>();
        const roleDealIds: string[] = [];

        // H2: Reserve at most half of SourceCap for Deal Contact Roles (only when SourceCap >= 2 so a
        // single-record allowance still queries Deals directly) and track one cumulative examined count.
        if (dcrEntity && budget.SourceCap >= 2) {
            if (isDeadlineExpired(context)) {
                return {
                    Evidence: [],
                    HeldCandidates: [],
                    CostUSD: 0,
                    RecordsExamined: 0,
                    LimitHit: 'Time Limit',
                    RevocationDependencies: revDeps,
                };
            }
            const roleMaxRows = Math.max(1, Math.floor(budget.SourceCap / 2));
            const roleRes = await executeRunView(
                rv,
                {
                    EntityName: ENTITY_DEAL_CONTACT_ROLES,
                    Fields: [...DEAL_CONTACT_ROLE_SELECT_FIELDS],
                    ExtraFilter: `SalesContactID = '${safePersonId}'`,
                    OrderBy: 'Influence DESC, __mj_UpdatedAt DESC',
                    MaxRows: roleMaxRows,
                    CacheLocal: false,
                    ResultType: 'simple',
                },
                context.BuildUser,
                context.Source.SourceKey,
            );
            if (isDeadlineExpired(context)) {
                return {
                    Evidence: [],
                    HeldCandidates: [],
                    CostUSD: 0,
                    RecordsExamined: 0,
                    LimitHit: 'Time Limit',
                    RevocationDependencies: revDeps,
                };
            }

            for (const rawRole of roleRes.Results ?? []) {
                if (isDeadlineExpired(context)) {
                    timeExpired = true;
                    break;
                }
                if (examined >= budget.SourceCap) {
                    break;
                }
                examined += 1;
                const roleRowId = nonEmptyString(rawRole['ID']);
                const dealId = nonEmptyString(rawRole['DealID']);
                if (
                    !roleRowId ||
                    !dealId ||
                    !IsValidUUID(dealId) ||
                    isRecordExcluded(roleRowId, context) ||
                    isRecordExcluded(dealId, context)
                ) {
                    continue;
                }
                const rawRoleDateISO = parseDateISO(rawRole['__mj_UpdatedAt']);
                if (isExcludedByKnowledgeCutoff(rawRoleDateISO, context.Profile.KnowledgeCutoffISO)) {
                    continue;
                }
                const projectedRole = projectAllowedFields(
                    context.Provider,
                    dcrEntity,
                    rawRole,
                    context.BuildUser,
                    audienceUser,
                    DEAL_CONTACT_ROLE_SELECT_FIELDS,
                );
                if (!projectedRole) {
                    continue;
                }
                const normDealId = NormalizeUUID(dealId);
                if (!seenRoleDealKeys.has(normDealId)) {
                    seenRoleDealKeys.add(normDealId);
                    roleDealIds.push(dealId);
                }
                const meta: ContactRoleMetadata = {
                    BuyingRole: nonEmptyString(projectedRole['BuyingRoleType']),
                    Influence: parseFiniteNumber(projectedRole['Influence']),
                };
                if (meta.BuyingRole || meta.Influence !== null) {
                    const dedupeKey = `${(meta.BuyingRole ?? '').toLowerCase()}|${meta.Influence ?? ''}`;
                    let seenSet = roleDedupeByDealKey.get(normDealId);
                    if (!seenSet) {
                        seenSet = new Set<string>();
                        roleDedupeByDealKey.set(normDealId, seenSet);
                    }
                    if (!seenSet.has(dedupeKey)) {
                        seenSet.add(dedupeKey);
                        const existingList = rolesByDealKey.get(normDealId);
                        if (existingList) {
                            existingList.push(meta);
                        } else {
                            rolesByDealKey.set(normDealId, [meta]);
                        }
                    }
                }
            }
        }

        const remainingForDeals = budget.SourceCap - examined;
        if (timeExpired || remainingForDeals <= 0) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: examined,
                LimitHit: resolvePostCollectionLimitHit(context, timeExpired, examined, budget),
                RevocationDependencies: revDeps,
            };
        }

        if (isDeadlineExpired(context)) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: examined,
                LimitHit: 'Time Limit',
                RevocationDependencies: revDeps,
            };
        }

        const matchTerms: string[] = [
            `PrimaryContactID = '${safePersonId}'`,
            `BillingContactID = '${safePersonId}'`,
        ];
        if (roleDealIds.length > 0) {
            const inClause = roleDealIds.map((id) => `'${EscapeSQLString(id)}'`).join(',');
            matchTerms.push(`ID IN (${inClause})`);
        }
        const filterClauses: string[] = [`(${matchTerms.join(' OR ')})`];
        if (eligibleStatusIds) {
            const inClause = eligibleStatusIds.map((id) => `'${EscapeSQLString(id)}'`).join(',');
            filterClauses.push(`DealStatusTypeID IN (${inClause})`);
        }

        const dealRes = await executeRunView(
            rv,
            {
                EntityName: ENTITY_DEALS,
                Fields: [...DEAL_SELECT_FIELDS],
                ExtraFilter: filterClauses.join(' AND '),
                OrderBy: 'ExpectedCloseDate DESC, __mj_UpdatedAt DESC',
                MaxRows: remainingForDeals,
                CacheLocal: false,
                ResultType: 'simple',
            },
            context.BuildUser,
            context.Source.SourceKey,
        );
        if (isDeadlineExpired(context)) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: examined,
                LimitHit: 'Time Limit',
                RevocationDependencies: revDeps,
            };
        }

        const observedAtISO = new Date().toISOString();
        const evidence: RecordDigestEvidenceItemLike[] = [];

        for (const raw of dealRes.Results ?? []) {
            if (isDeadlineExpired(context)) {
                timeExpired = true;
                break;
            }
            if (examined >= budget.SourceCap) {
                break;
            }
            examined += 1;
            const dealId = nonEmptyString(raw['ID']);
            const accountId = nonEmptyString(raw['AccountID']);
            if (!dealId || isRecordExcluded(dealId, context) || isRecordExcluded(accountId, context)) {
                continue;
            }
            if (eligibleStatusIdSet) {
                const rawStatusId = nonEmptyString(raw['DealStatusTypeID']);
                if (!rawStatusId || !IsValidUUID(rawStatusId) || !eligibleStatusIdSet.has(NormalizeUUID(rawStatusId))) {
                    continue;
                }
            }
            // H-04: Evaluate temporal eligibility independently of presentation AllowedFields.
            const temporalISO = parseDateISO(
                raw['__mj_UpdatedAt'] ?? raw['ActualCloseDate'] ?? raw['CreationDate'],
            );
            if (isExcludedByKnowledgeCutoff(temporalISO, context.Profile.KnowledgeCutoffISO)) {
                continue;
            }
            const fields = projectAllowedFields(
                context.Provider,
                dealEntity,
                raw,
                context.BuildUser,
                audienceUser,
                context.AllowedFields,
            );
            if (!fields) {
                continue;
            }
            const sourceDateISO = parseDateISO(
                fields['__mj_UpdatedAt'] ?? fields['ActualCloseDate'] ?? fields['CreationDate'],
            );
            const roleMetas = rolesByDealKey.get(NormalizeUUID(dealId));
            const roleSummary = buildPersonDealRoleSummary(raw, context.TargetRecordID, roleMetas);
            const excerpt = buildDealExcerpt(fields, context, roleSummary);
            if (!excerpt) {
                continue;
            }
            const stableDealId = normalizeStableId(dealId);
            const locator = `${ENTITY_DEALS}:${stableDealId}`;
            const item: RecordDigestEvidenceItemLike = {
                EvidenceID: `${context.Source.SourceKey}:${stableDealId}`,
                SourceKey: context.Source.SourceKey,
                SourceKind: context.Source.Kind,
                OwnerApp: context.Source.OwnerApp || SALES_DIGEST_OWNER_APP,
                SourceEntityID: dealEntity.ID,
                SourceEntityName: dealEntity.Name,
                SourceRecordID: stableDealId,
                EvidenceLocator: locator,
                Title: buildDealTitle(fields),
                ExcerptText: excerpt,
                SourceDateISO: sourceDateISO,
                ObservedAtISO: observedAtISO,
                TrustTier: context.Source.TrustTier,
                IdentityStatus: 'Internal',
                ConfidenceScore: 1.0,
                AccessRuleLabel: 'Sales deal involvement, visible to all readers',
                ContentFingerprint: computeContentFingerprint(locator, excerpt, sourceDateISO),
            };
            if (isDeadlineExpired(context)) {
                timeExpired = true;
                break;
            }
            evidence.push(item);
        }

        return {
            Evidence: evidence,
            HeldCandidates: [],
            CostUSD: 0,
            RecordsExamined: examined,
            LimitHit: resolvePostCollectionLimitHit(context, timeExpired, examined, budget),
            RevocationDependencies: revDeps,
        };
    }
}

/**
 * Hydrates full briefing context for a `MJ_BizApps_Sales: Deals` record: core commercial
 * and renewal posture, buying committee contacts via `MJ_BizApps_Sales: Deal Contact Roles`,
 * stage progression history via `MJ_BizApps_Sales: Deal Stage Events`, and payment schedule
 * milestones via `MJ_BizApps_Sales: Deal Payment Schedules` under strict RLS/FLS, batched
 * `RunViews` execution whenever combined allowances fit, one cumulative examined-record
 * budget, and centralized deadline checks.
 */
export class SalesDealBriefingContextDigestProvider implements RecordDigestSourceProviderContract {
    public readonly ProviderKey = SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT;
    public readonly ProviderVersion = '1.1.0';
    public readonly SupportedKinds = ['Plugin'] as const;

    public ValidateConfiguration(source: RecordDigestTypeSourceLike): RecordDigestSourceValidationResultLike {
        const errors: string[] = [];
        const obj = parsePlainObjectConfig(source.ConfigurationJSON);
        if (!obj) {
            errors.push(`Source '${source.SourceKey}' ConfigurationJSON must be a JSON object.`);
            return { Valid: false, Errors: errors };
        }
        const allowedKeys = new Set([
            'includeContactRoles',
            'includeStageEvents',
            'includePaymentSchedules',
        ]);
        for (const [k, v] of Object.entries(obj)) {
            if (!allowedKeys.has(k)) {
                errors.push(`Source '${source.SourceKey}' has unsupported configuration key '${k}'.`);
            } else if (typeof v !== 'boolean') {
                errors.push(`Source '${source.SourceKey}' configuration '${k}' must be a boolean.`);
            }
        }
        return { Valid: errors.length === 0, Errors: errors };
    }

    public async Estimate(context: RecordDigestCollectionContextLike): Promise<RecordDigestSourceEstimateLike> {
        const budget = resolveEffectiveBudget(context);
        return { EstimatedCostUSD: 0, EstimatedRecords: budget.SourceCap, MaxPossibleCostUSD: 0 };
    }

    public async Collect(context: RecordDigestCollectionContextLike): Promise<RecordDigestCollectionResultLike> {
        if (!isSupportedTargetEntity(context.TargetEntityName, [ENTITY_DEALS])) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        if (!IsValidUUID(context.TargetRecordID) || isRecordExcluded(context.TargetRecordID, context)) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        const budget = resolveEffectiveBudget(context);
        if (budget.LimitHit || budget.SourceCap <= 0) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0, LimitHit: budget.LimitHit };
        }
        // Fail closed when target Deal entity itself is excluded or unreadable — never leak child records.
        if (isEntityExcluded(ENTITY_DEALS, context)) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        const audienceUser = BuildDigestAudiencePrincipal(context.ReaderRoleID, context.Provider);
        if (!audienceUser) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }
        // Root is the Deal itself (checked live on every read via CanReadRootRecord), and the three
        // DealID-scoped child filters (Deal Contact Roles, Deal Stage Events, Deal Payment Schedules)
        // are verified supersets of the Deal RLS predicate, so allowReadRLS: true is safe here while
        // still enforcing BuildUser ∩ ReaderRole CanRead + FLS/Encrypt/Deny projection on every row.
        const dealEntity = resolveAudienceReadableEntity(
            context.Provider,
            ENTITY_DEALS,
            context.BuildUser,
            audienceUser,
            { allowReadRLS: true },
        );
        if (!dealEntity) {
            return { Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 };
        }

        const config = (parsePlainObjectConfig(context.Source.ConfigurationJSON) ?? {}) as DealBriefingContextConfig;
        const dcrEntity = config.includeContactRoles !== false && !isEntityExcluded(ENTITY_DEAL_CONTACT_ROLES, context)
            ? resolveAudienceReadableEntity(
                  context.Provider,
                  ENTITY_DEAL_CONTACT_ROLES,
                  context.BuildUser,
                  audienceUser,
                  { allowReadRLS: true },
              )
            : null;
        const stageEventEntity = config.includeStageEvents !== false && !isEntityExcluded(ENTITY_DEAL_STAGE_EVENTS, context)
            ? resolveAudienceReadableEntity(
                  context.Provider,
                  ENTITY_DEAL_STAGE_EVENTS,
                  context.BuildUser,
                  audienceUser,
                  { allowReadRLS: true },
              )
            : null;
        const paymentEntity = config.includePaymentSchedules !== false && !isEntityExcluded(ENTITY_DEAL_PAYMENT_SCHEDULES, context)
            ? resolveAudienceReadableEntity(
                  context.Provider,
                  ENTITY_DEAL_PAYMENT_SCHEDULES,
                  context.BuildUser,
                  audienceUser,
                  { allowReadRLS: true },
              )
            : null;

        const revDeps = buildRevocationDependencies(context.Source, [
            dealEntity,
            dcrEntity,
            stageEventEntity,
            paymentEntity,
        ]);
        const rv = RunView.FromMetadataProvider(context.Provider);
        const safeDealId = EscapeSQLString(context.TargetRecordID);
        const stableTargetDealId = normalizeStableId(context.TargetRecordID);
        const observedAtISO = new Date().toISOString();
        const evidence: RecordDigestEvidenceItemLike[] = [];
        let examined = 0;
        let timeExpired = false;

        // 1. Core Deal commercial & renewal posture (RLS + FLS authoritative read)
        if (isDeadlineExpired(context)) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                LimitHit: 'Time Limit',
                RevocationDependencies: revDeps,
            };
        }
        const dealRes = await executeRunView(
            rv,
            {
                EntityName: ENTITY_DEALS,
                Fields: [...DEAL_SELECT_FIELDS],
                ExtraFilter: `ID = '${safeDealId}'`,
                MaxRows: 1,
                CacheLocal: false,
                ResultType: 'simple',
            },
            context.BuildUser,
            context.Source.SourceKey,
        );
        if (isDeadlineExpired(context)) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                LimitHit: 'Time Limit',
                RevocationDependencies: revDeps,
            };
        }

        const dealRows = dealRes.Results ?? [];
        if (dealRows.length === 0) {
            // Deal not visible under BuildUser RLS — fail closed without reading child tables.
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: 0,
                LimitHit: resolvePostCollectionLimitHit(context, false, 0, budget),
                RevocationDependencies: revDeps,
            };
        }

        const rawDeal = dealRows[0];
        examined += 1;
        const dealAccountId = nonEmptyString(rawDeal['AccountID']);
        if (isRecordExcluded(dealAccountId, context)) {
            return {
                Evidence: [],
                HeldCandidates: [],
                CostUSD: 0,
                RecordsExamined: examined,
                LimitHit: resolvePostCollectionLimitHit(context, false, examined, budget),
                RevocationDependencies: revDeps,
            };
        }

        // H-04: Evaluate temporal eligibility independently of presentation AllowedFields.
        const rawDealTemporalISO = parseDateISO(
            rawDeal['__mj_UpdatedAt'] ?? rawDeal['ActualCloseDate'] ?? rawDeal['CreationDate'],
        );
        if (!isExcludedByKnowledgeCutoff(rawDealTemporalISO, context.Profile.KnowledgeCutoffISO)) {
            const dealFields = projectAllowedFields(
                context.Provider,
                dealEntity,
                rawDeal,
                context.BuildUser,
                audienceUser,
                context.AllowedFields,
            );
            const dealDateISO = dealFields
                ? parseDateISO(dealFields['__mj_UpdatedAt'] ?? dealFields['ActualCloseDate'] ?? dealFields['CreationDate'])
                : null;
            const dealExcerpt = dealFields ? buildDealExcerpt(dealFields, context) : '';
            if (dealFields && dealExcerpt) {
                const locator = `${ENTITY_DEALS}:${stableTargetDealId}`;
                const item: RecordDigestEvidenceItemLike = {
                    EvidenceID: `${context.Source.SourceKey}:deal:${stableTargetDealId}`,
                    SourceKey: context.Source.SourceKey,
                    SourceKind: context.Source.Kind,
                    OwnerApp: context.Source.OwnerApp || SALES_DIGEST_OWNER_APP,
                    SourceEntityID: dealEntity.ID,
                    SourceEntityName: dealEntity.Name,
                    SourceRecordID: stableTargetDealId,
                    EvidenceLocator: locator,
                    Title: buildDealTitle(dealFields),
                    ExcerptText: dealExcerpt,
                    SourceDateISO: dealDateISO,
                    ObservedAtISO: observedAtISO,
                    TrustTier: context.Source.TrustTier,
                    IdentityStatus: 'Internal',
                    ConfidenceScore: 1.0,
                    AccessRuleLabel: 'Sales deal overview, visible to readers of this deal',
                    ContentFingerprint: computeContentFingerprint(locator, dealExcerpt, dealDateISO),
                };
                if (isDeadlineExpired(context)) {
                    timeExpired = true;
                } else {
                    evidence.push(item);
                }
            }
        }

        // 2–4. Independent child reads (Contact Roles, Stage Events, Payment Schedules)
        // Batch via `RunViews` whenever multiple child allocations fit within `budget.SourceCap - examined`
        // so combined MaxRows NEVER exceeds the remaining cumulative allowance (H2 + M-10).
        const childSpecs: BriefingChildQuerySpec[] = [];
        if (dcrEntity) {
            childSpecs.push({
                Kind: 'ContactRoles',
                Entity: dcrEntity,
                Cap: MAX_DEAL_CONTACT_ROLES,
                BuildParams: (maxRows: number) => ({
                    EntityName: ENTITY_DEAL_CONTACT_ROLES,
                    Fields: [...DEAL_CONTACT_ROLE_SELECT_FIELDS],
                    ExtraFilter: `DealID = '${safeDealId}'`,
                    OrderBy: 'Influence DESC, __mj_UpdatedAt DESC',
                    MaxRows: maxRows,
                    CacheLocal: false,
                    ResultType: 'simple',
                }),
            });
        }
        if (stageEventEntity) {
            childSpecs.push({
                Kind: 'StageEvents',
                Entity: stageEventEntity,
                Cap: MAX_DEAL_STAGE_EVENTS,
                BuildParams: (maxRows: number) => ({
                    EntityName: ENTITY_DEAL_STAGE_EVENTS,
                    Fields: [...DEAL_STAGE_EVENT_SELECT_FIELDS],
                    ExtraFilter: `DealID = '${safeDealId}'`,
                    OrderBy: 'ChangedAt DESC, __mj_UpdatedAt DESC',
                    MaxRows: maxRows,
                    CacheLocal: false,
                    ResultType: 'simple',
                }),
            });
        }
        if (paymentEntity) {
            childSpecs.push({
                Kind: 'PaymentSchedules',
                Entity: paymentEntity,
                Cap: MAX_DEAL_PAYMENT_SCHEDULES,
                BuildParams: (maxRows: number) => ({
                    EntityName: ENTITY_DEAL_PAYMENT_SCHEDULES,
                    Fields: [...DEAL_PAYMENT_SCHEDULE_SELECT_FIELDS],
                    ExtraFilter: `DealID = '${safeDealId}'`,
                    OrderBy: 'DisplayOrder ASC, PaymentDate ASC',
                    MaxRows: maxRows,
                    CacheLocal: false,
                    ResultType: 'simple',
                }),
            });
        }

        const processChildRows = (
            spec: BriefingChildQuerySpec,
            rows: ReadonlyArray<Record<string, unknown>>,
        ): void => {
            for (const raw of rows) {
                if (isDeadlineExpired(context)) {
                    timeExpired = true;
                    break;
                }
                if (examined >= budget.SourceCap) {
                    break;
                }
                examined += 1;
                const rowId = nonEmptyString(raw['ID']);
                if (!rowId || isRecordExcluded(rowId, context)) {
                    continue;
                }
                const stableRowId = normalizeStableId(rowId);

                if (spec.Kind === 'ContactRoles') {
                    const contactId = nonEmptyString(raw['SalesContactID']);
                    if (isRecordExcluded(contactId, context)) {
                        continue;
                    }
                    const rawTemporalISO = parseDateISO(raw['__mj_UpdatedAt']);
                    if (isExcludedByKnowledgeCutoff(rawTemporalISO, context.Profile.KnowledgeCutoffISO)) {
                        continue;
                    }
                    const fields = projectAllowedFields(
                        context.Provider,
                        spec.Entity,
                        raw,
                        context.BuildUser,
                        audienceUser,
                        DEAL_CONTACT_ROLE_SELECT_FIELDS,
                    );
                    if (!fields) {
                        continue;
                    }
                    const sourceDateISO = parseDateISO(fields['__mj_UpdatedAt']);
                    const contactName = nonEmptyString(fields['SalesContact']) ?? 'Deal Contact';
                    const buyingRoleLabel = nonEmptyString(fields['BuyingRoleType']);
                    const influence = parseFiniteNumber(fields['Influence']);
                    const notes = nonEmptyString(fields['Notes']);

                    const parts: string[] = [contactName];
                    if (buyingRoleLabel) parts.push(`buying role: ${buyingRoleLabel}`);
                    if (influence !== null) parts.push(`influence: ${NUMBER_DISPLAY_FORMATTER.format(influence)}`);
                    if (notes) parts.push(`notes: ${notes}`);

                    const excerpt = SanitizeDigestEvidenceText(parts.join('; '));
                    if (!excerpt) {
                        continue;
                    }
                    const locator = `${ENTITY_DEAL_CONTACT_ROLES}:${stableRowId}`;
                    const item: RecordDigestEvidenceItemLike = {
                        EvidenceID: `${context.Source.SourceKey}:contact-role:${stableRowId}`,
                        SourceKey: context.Source.SourceKey,
                        SourceKind: context.Source.Kind,
                        OwnerApp: context.Source.OwnerApp || SALES_DIGEST_OWNER_APP,
                        SourceEntityID: spec.Entity.ID,
                        SourceEntityName: spec.Entity.Name,
                        SourceRecordID: stableRowId,
                        EvidenceLocator: locator,
                        Title: SanitizeDigestEvidenceText(
                            `Buying Committee — ${contactName}${buyingRoleLabel ? ` (${buyingRoleLabel})` : ''}`,
                            200,
                        ),
                        ExcerptText: excerpt,
                        SourceDateISO: sourceDateISO,
                        ObservedAtISO: observedAtISO,
                        TrustTier: context.Source.TrustTier,
                        IdentityStatus: 'Internal',
                        ConfidenceScore: 1.0,
                        AccessRuleLabel: 'Sales deal buying committee, visible to readers of this deal',
                        ContentFingerprint: computeContentFingerprint(locator, excerpt, sourceDateISO),
                    };
                    if (isDeadlineExpired(context)) {
                        timeExpired = true;
                        break;
                    }
                    evidence.push(item);
                } else if (spec.Kind === 'StageEvents') {
                    const rawTemporalISO = parseDateISO(raw['ChangedAt'] ?? raw['__mj_UpdatedAt']);
                    if (isExcludedByKnowledgeCutoff(rawTemporalISO, context.Profile.KnowledgeCutoffISO)) {
                        continue;
                    }
                    const fields = projectAllowedFields(
                        context.Provider,
                        spec.Entity,
                        raw,
                        context.BuildUser,
                        audienceUser,
                        DEAL_STAGE_EVENT_SELECT_FIELDS,
                    );
                    if (!fields) {
                        continue;
                    }
                    const sourceDateISO = parseDateISO(fields['ChangedAt'] ?? fields['__mj_UpdatedAt']);
                    const fromLabel = nonEmptyString(fields['FromStage']);
                    const toLabel = nonEmptyString(fields['ToStage']) ?? 'Updated Stage';
                    const transitionText = fromLabel ? `${fromLabel} -> ${toLabel}` : toLabel;
                    const toStatusLabel = nonEmptyString(fields['ToDealStatusType']);
                    const changedDate = formatDateOnly(fields['ChangedAt']);
                    const daysInPrev = parseFiniteNumber(fields['DaysInPreviousStage']);
                    const transitionVal = formatStoredMoney(fields['AmountAtTransition']);
                    const transitionProb = formatPercentagePoints(fields['ProbabilityAtTransition']);
                    const notes = nonEmptyString(fields['Notes']);

                    const parts: string[] = [`Stage transition: ${transitionText}`];
                    if (changedDate) parts.push(`date: ${changedDate}`);
                    if (toStatusLabel) parts.push(`status: ${toStatusLabel}`);
                    if (daysInPrev !== null) parts.push(`days in prior stage: ${NUMBER_DISPLAY_FORMATTER.format(daysInPrev)}`);
                    if (transitionVal) parts.push(`amount at transition: ${transitionVal}`);
                    if (transitionProb) parts.push(`probability: ${transitionProb}`);
                    if (notes) parts.push(`notes: ${notes}`);

                    const excerpt = SanitizeDigestEvidenceText(parts.join('; '));
                    if (!excerpt) {
                        continue;
                    }
                    const locator = `${ENTITY_DEAL_STAGE_EVENTS}:${stableRowId}`;
                    const item: RecordDigestEvidenceItemLike = {
                        EvidenceID: `${context.Source.SourceKey}:stage-event:${stableRowId}`,
                        SourceKey: context.Source.SourceKey,
                        SourceKind: context.Source.Kind,
                        OwnerApp: context.Source.OwnerApp || SALES_DIGEST_OWNER_APP,
                        SourceEntityID: spec.Entity.ID,
                        SourceEntityName: spec.Entity.Name,
                        SourceRecordID: stableRowId,
                        EvidenceLocator: locator,
                        Title: SanitizeDigestEvidenceText(`Stage Progression — ${transitionText}`, 200),
                        ExcerptText: excerpt,
                        SourceDateISO: sourceDateISO,
                        ObservedAtISO: observedAtISO,
                        TrustTier: context.Source.TrustTier,
                        IdentityStatus: 'Internal',
                        ConfidenceScore: 1.0,
                        AccessRuleLabel: 'Sales deal stage history, visible to readers of this deal',
                        ContentFingerprint: computeContentFingerprint(locator, excerpt, sourceDateISO),
                    };
                    if (isDeadlineExpired(context)) {
                        timeExpired = true;
                        break;
                    }
                    evidence.push(item);
                } else {
                    // PaymentDate is a scheduled future milestone; evaluate knowledge cutoff on __mj_UpdatedAt.
                    const rawTemporalISO = parseDateISO(raw['__mj_UpdatedAt']);
                    if (isExcludedByKnowledgeCutoff(rawTemporalISO, context.Profile.KnowledgeCutoffISO)) {
                        continue;
                    }
                    const fields = projectAllowedFields(
                        context.Provider,
                        spec.Entity,
                        raw,
                        context.BuildUser,
                        audienceUser,
                        DEAL_PAYMENT_SCHEDULE_SELECT_FIELDS,
                    );
                    if (!fields) {
                        continue;
                    }
                    const sourceDateISO = parseDateISO(fields['__mj_UpdatedAt']);
                    const orderNum = parseFiniteNumber(fields['DisplayOrder']);
                    const paymentDate = formatDateOnly(fields['PaymentDate']);
                    const paymentVal = formatStoredMoney(fields['Amount']);
                    const description = nonEmptyString(fields['Description']);

                    const milestoneHeader = orderNum !== null
                        ? `Payment milestone #${NUMBER_DISPLAY_FORMATTER.format(orderNum)}`
                        : 'Payment milestone';
                    const parts: string[] = [milestoneHeader];
                    if (paymentDate) parts.push(`scheduled date: ${paymentDate}`);
                    if (paymentVal) parts.push(`amount: ${paymentVal}`);
                    if (description) parts.push(`description: ${description}`);

                    const excerpt = SanitizeDigestEvidenceText(parts.join('; '));
                    if (!excerpt) {
                        continue;
                    }
                    const locator = `${ENTITY_DEAL_PAYMENT_SCHEDULES}:${stableRowId}`;
                    const item: RecordDigestEvidenceItemLike = {
                        EvidenceID: `${context.Source.SourceKey}:payment:${stableRowId}`,
                        SourceKey: context.Source.SourceKey,
                        SourceKind: context.Source.Kind,
                        OwnerApp: context.Source.OwnerApp || SALES_DIGEST_OWNER_APP,
                        SourceEntityID: spec.Entity.ID,
                        SourceEntityName: spec.Entity.Name,
                        SourceRecordID: stableRowId,
                        EvidenceLocator: locator,
                        Title: SanitizeDigestEvidenceText(
                            `${milestoneHeader}${paymentDate ? ` (${paymentDate})` : ''}`,
                            200,
                        ),
                        ExcerptText: excerpt,
                        SourceDateISO: sourceDateISO,
                        ObservedAtISO: observedAtISO,
                        TrustTier: context.Source.TrustTier,
                        IdentityStatus: 'Internal',
                        ConfidenceScore: 1.0,
                        AccessRuleLabel: 'Sales deal payment schedule, visible to readers of this deal',
                        ContentFingerprint: computeContentFingerprint(locator, excerpt, sourceDateISO),
                    };
                    if (isDeadlineExpired(context)) {
                        timeExpired = true;
                        break;
                    }
                    evidence.push(item);
                }
            }
        };

        let specIndex = 0;
        while (specIndex < childSpecs.length && !timeExpired && examined < budget.SourceCap) {
            if (isDeadlineExpired(context)) {
                timeExpired = true;
                break;
            }
            const remaining = budget.SourceCap - examined;
            // Pack as many consecutive child queries as fit their full caps inside remaining budget.
            const batch: BriefingChildQuerySpec[] = [];
            let batchCapSum = 0;
            for (let j = specIndex; j < childSpecs.length; j++) {
                if (batchCapSum + childSpecs[j].Cap <= remaining) {
                    batch.push(childSpecs[j]);
                    batchCapSum += childSpecs[j].Cap;
                } else {
                    break;
                }
            }

            if (batch.length >= 2 && typeof rv.RunViews === 'function') {
                const paramsBatch = batch.map((s) => s.BuildParams(s.Cap));
                const batchResults = await executeRunViews(
                    rv,
                    paramsBatch,
                    context.BuildUser,
                    context.Source.SourceKey,
                );
                if (isDeadlineExpired(context)) {
                    timeExpired = true;
                    break;
                }
                for (let b = 0; b < batch.length; b++) {
                    if (timeExpired || examined >= budget.SourceCap) {
                        break;
                    }
                    processChildRows(batch[b], batchResults[b].Results ?? []);
                }
                specIndex += batch.length;
            } else {
                const spec = childSpecs[specIndex];
                const allowedRows = Math.min(spec.Cap, remaining);
                const singleRes = await executeRunView(
                    rv,
                    spec.BuildParams(allowedRows),
                    context.BuildUser,
                    context.Source.SourceKey,
                );
                if (isDeadlineExpired(context)) {
                    timeExpired = true;
                    break;
                }
                processChildRows(spec, singleRes.Results ?? []);
                specIndex += 1;
            }
        }

        return {
            Evidence: evidence,
            HeldCandidates: [],
            CostUSD: 0,
            RecordsExamined: examined,
            LimitHit: resolvePostCollectionLimitHit(context, timeExpired, examined, budget),
            RevocationDependencies: revDeps,
        };
    }
}

/** Instantiates all three BizApps Sales Record Digest source providers. */
export function CreateSalesRecordDigestProviders(): readonly RecordDigestSourceProviderContract[] {
    return [
        new SalesOrgDealsDigestProvider(),
        new SalesPersonDealsDigestProvider(),
        new SalesDealBriefingContextDigestProvider(),
    ];
}

function isRegistryLike(candidate: unknown): candidate is RecordDigestSourceProviderRegistryLike {
    return (
        typeof candidate === 'object' &&
        candidate !== null &&
        'Register' in candidate &&
        typeof (candidate as { Register: unknown }).Register === 'function'
    );
}

/**
 * Stricter shape check used when observing minified `BaseSingleton` instances inserted
 * into `___SINGLETON__BY_CTOR__`, ensuring unrelated singletons are never wrapped (M-02).
 */
function isFullRecordDigestRegistryShape(candidate: unknown): candidate is RecordDigestSourceProviderRegistryLike {
    if (!isRegistryLike(candidate)) {
        return false;
    }
    return (
        typeof candidate.Get === 'function' &&
        typeof candidate.Has === 'function' &&
        typeof candidate.List === 'function' &&
        typeof candidate.ResolveForSource === 'function'
    );
}

function getPendingProviderMap(store: Record<string, unknown>): Map<string, RecordDigestSourceProviderContract> {
    const existing = store[PENDING_PROVIDERS_GLOBAL_KEY];
    if (existing instanceof Map) {
        return existing as Map<string, RecordDigestSourceProviderContract>;
    }
    const created = new Map<string, RecordDigestSourceProviderContract>();
    store[PENDING_PROVIDERS_GLOBAL_KEY] = created;
    return created;
}

function drainPendingProviders(
    store: Record<string, unknown>,
    registerFn: (provider: RecordDigestSourceProviderContract) => void,
): void {
    const pending = store[PENDING_PROVIDERS_GLOBAL_KEY];
    if (!(pending instanceof Map) || pending.size === 0) {
        return;
    }
    const snapshot = Array.from(pending.entries());
    // Clear before invoking registerFn so wrapped Register hooks cannot re-drain the same entries.
    pending.clear();
    for (const [, provider] of snapshot) {
        registerFn(provider);
    }
}

/**
 * Installs a transparent, ES2022-class-field-safe hook on a newly constructed registry so
 * OpenApp providers registered BEFORE `RecordDigestSourceProviderRegistry.Instance` is first
 * constructed drain automatically before ANY read or mutation (`Register`, `Unregister`,
 * `Get`, `Has`, `List`, `ResolveForSource`) or on the next microtask (H1 + M-01).
 */
function attachDeferredRegistryDrain(
    store: Record<string, unknown>,
    registry: RecordDigestSourceProviderRegistryLike,
): void {
    store[LIVE_REGISTRY_GLOBAL_KEY] = registry;
    const origRegister = registry.Register.bind(registry);
    const origUnregister = registry.Unregister?.bind(registry);
    const origGet = registry.Get?.bind(registry);
    const origHas = registry.Has?.bind(registry);
    const origList = registry.List?.bind(registry);
    const origResolve = registry.ResolveForSource?.bind(registry);

    let draining = false;
    const drain = (): void => {
        if (draining) {
            return;
        }
        draining = true;
        try {
            drainPendingProviders(store, (provider) => origRegister(provider));
        } finally {
            draining = false;
        }
    };

    registry.Register = (
        provider: RecordDigestSourceProviderContract,
        options?: { IsDefaultForKinds?: boolean },
    ) => {
        drain();
        origRegister(provider, options);
    };
    if (origUnregister) {
        registry.Unregister = (providerKey: string) => {
            drain();
            return origUnregister(providerKey);
        };
    }
    if (origGet) {
        registry.Get = (providerKey: string) => {
            drain();
            return origGet(providerKey);
        };
    }
    if (origHas) {
        registry.Has = (providerKey: string) => {
            drain();
            return origHas(providerKey);
        };
    }
    if (origList) {
        registry.List = () => {
            drain();
            return origList();
        };
    }
    if (origResolve) {
        registry.ResolveForSource = (source: RecordDigestTypeSourceLike) => {
            drain();
            return origResolve(source);
        };
    }
    queueMicrotask(drain);
}

/**
 * Scans `GetGlobalObjectStore()` own singleton keys for an already-constructed
 * `RecordDigestSourceProviderRegistry` even if stored under a renamed/mangled key (M-02).
 */
function findLiveRegistryInGlobalStore(
    store: Record<string, unknown>,
): RecordDigestSourceProviderRegistryLike | null {
    const direct = store[REGISTRY_SINGLETON_GLOBAL_KEY] ?? store[LIVE_REGISTRY_GLOBAL_KEY];
    if (isRegistryLike(direct)) {
        return direct;
    }
    for (const key of Object.keys(store)) {
        if (!key.startsWith('___SINGLETON__')) {
            continue;
        }
        const candidate = store[key];
        if (isFullRecordDigestRegistryShape(candidate)) {
            store[LIVE_REGISTRY_GLOBAL_KEY] = candidate;
            return candidate;
        }
    }
    return null;
}

/**
 * Wraps `BaseSingleton`'s constructor-keyed `WeakMap` (`___SINGLETON__BY_CTOR__`) so minified
 * bundles where `RecordDigestSourceProviderRegistry` has a mangled class name still receive
 * pending OpenApp providers automatically upon construction (M-02).
 */
function installCtorMapRegistryHook(store: Record<string, unknown>): void {
    if (store[CTOR_HOOK_GLOBAL_KEY]) {
        return;
    }
    let ctorMap = store[SINGLETON_BY_CTOR_GLOBAL_KEY];
    if (!(ctorMap instanceof WeakMap)) {
        ctorMap = new WeakMap<object, unknown>();
        store[SINGLETON_BY_CTOR_GLOBAL_KEY] = ctorMap;
    }
    const typedMap = ctorMap as WeakMap<object, unknown>;
    const origSet = typedMap.set.bind(typedMap);
    typedMap.set = (key: object, value: unknown): WeakMap<object, unknown> => {
        const result = origSet(key, value);
        if (isFullRecordDigestRegistryShape(value)) {
            attachDeferredRegistryDrain(store, value);
        }
        return result;
    };
    store[CTOR_HOOK_GLOBAL_KEY] = true;
}

function installLateRegistryHook(store: Record<string, unknown>): void {
    installCtorMapRegistryHook(store);
    // Upgrade even if an earlier OpenApp hook (v1, read-only wrappers) already installed on
    // `REGISTRY_SINGLETON_GLOBAL_KEY` so `Register`/`Unregister` mutation drains always hold (M-01).
    if (store[REGISTRY_HOOK_V2_GLOBAL_KEY]) {
        return;
    }
    const descriptor = Object.getOwnPropertyDescriptor(store, REGISTRY_SINGLETON_GLOBAL_KEY);
    if (descriptor && descriptor.configurable === false) {
        return;
    }
    let currentValue: unknown = store[REGISTRY_SINGLETON_GLOBAL_KEY];
    Object.defineProperty(store, REGISTRY_SINGLETON_GLOBAL_KEY, {
        configurable: true,
        enumerable: true,
        get(): unknown {
            return currentValue;
        },
        set(nextValue: unknown): void {
            currentValue = nextValue;
            if (isRegistryLike(nextValue)) {
                Object.defineProperty(store, REGISTRY_SINGLETON_GLOBAL_KEY, {
                    value: nextValue,
                    writable: true,
                    enumerable: true,
                    configurable: true,
                });
                delete store[REGISTRY_HOOK_GLOBAL_KEY];
                delete store[REGISTRY_HOOK_V2_GLOBAL_KEY];
                attachDeferredRegistryDrain(store, nextValue);
            }
        },
    });
    store[REGISTRY_HOOK_GLOBAL_KEY] = true;
    store[REGISTRY_HOOK_V2_GLOBAL_KEY] = true;
}

// Install constructor-map observer at module load so minified registries instantiated
// after module import (even before LoadBizAppsSalesServer runs) are captured in LIVE_REGISTRY_GLOBAL_KEY (M-02).
const initialGlobalStore = GetGlobalObjectStore();
if (initialGlobalStore) {
    installCtorMapRegistryHook(initialGlobalStore);
}

/**
 * Registers all BizApps Sales Record Digest providers into the provided registry or the live
 * `RecordDigestSourceProviderRegistry` singleton in `GetGlobalObjectStore()`. When invoked
 * before the core registry initializes (including under class-name minification), queues the
 * providers and hooks registry creation so all three providers drain automatically without
 * startup-order sensitivity (H1 + M-01 + M-02).
 */
export function RegisterSalesRecordDigestProviders(
    registry?: RecordDigestSourceProviderRegistryLike,
): readonly RecordDigestSourceProviderContract[] {
    const providers = CreateSalesRecordDigestProviders();
    if (registry) {
        for (const provider of providers) {
            registry.Register(provider);
        }
        return providers;
    }

    const store = GetGlobalObjectStore();
    if (!store) {
        return providers;
    }

    const liveRegistry = findLiveRegistryInGlobalStore(store);
    if (liveRegistry) {
        drainPendingProviders(store, (provider) => liveRegistry.Register(provider));
        for (const provider of providers) {
            liveRegistry.Register(provider);
        }
        return providers;
    }

    const pending = getPendingProviderMap(store);
    for (const provider of providers) {
        pending.set(provider.ProviderKey.trim().toLowerCase(), provider);
    }
    installLateRegistryHook(store);
    return providers;
}

/** Server bootstrap entrypoint invoked by `LoadBizAppsSalesServer()`. */
export function LoadSalesRecordDigestProviders(): void {
    RegisterSalesRecordDigestProviders();
}
