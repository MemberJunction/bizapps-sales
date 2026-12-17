/**
 * Open-deal lookup helper for a SalesAccount / SalesContact / Person.
 *
 * Visibility: results reflect `contextUser`'s visibility under Sales RLS.
 * Callers that require a tenant-wide check (such as an automated outreach send
 * gate) must pass the System user.
 *
 * Open-ness rule: a deal is **open** unless its `DealStatusType` has
 * `IsClosed === true`.
 * - Null or unrecognized `DealStatusTypeID` is treated as **open** (fail-closed).
 * - `DealStatusType.IsActive` is intentionally **not read** (deactivated
 *   non-closed status types remain open).
 * - Domain vocabulary is data, never code: status `Code` and `Name` are never
 *   compared here.
 */
import type { IMetadataProvider, IRunViewProvider, RunViewParams, RunViewResult, UserInfo } from '@memberjunction/core';
import { EscapeSQLString, NormalizeUUID, UUIDsEqual } from '@memberjunction/global';
import { SalesEngineBase } from './sales-engine-base.js';

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const WAVE2_CHUNK_SIZE = 200;
const DEAL_FIELDS = ['ID', 'Name', 'DealStatusTypeID', 'AccountID', 'PrimaryContactID', 'BillingContactID'];

export interface OpenDealPartyQuery {
    AccountID?: string | null;
    SalesContactID?: string | null;
    /** Optional explicit PersonID for DealTeamMember; falls back to SalesContactID when blank/omitted (strict IS-A). */
    PersonID?: string | null;
}

export type OpenDealMatchReason =
    | 'AccountID'
    | 'PrimaryContactID'
    | 'BillingContactID'
    | 'DealContactRole'
    | 'DealTeamMember';

export interface OpenDealMatch {
    DealID: string;
    Name: string | null;
    DealStatusTypeID: string | null;
    AccountID: string | null;
    PrimaryContactID: string | null;
    BillingContactID: string | null;
    Reasons: OpenDealMatchReason[];
}

export type OpenDealsLookupResult =
    | { Status: 'Ok'; HasOpenDeal: boolean; OpenDeals: OpenDealMatch[] }
    | { Status: 'ReadFailed'; ErrorMessage: string };

interface DealStatusTypeRow {
    ID: string;
    IsClosed: boolean;
}

interface DealRow {
    ID: string;
    Name: string | null;
    DealStatusTypeID: string | null;
    AccountID: string | null;
    PrimaryContactID: string | null;
    BillingContactID: string | null;
}

interface DealContactRoleRow {
    DealID: string;
    SalesContactID: string;
}

interface DealTeamMemberRow {
    DealID: string;
    PersonID: string | null;
    IsActive: boolean;
}

interface ParsedParty {
    accountId: string | null;
    contactId: string | null;
    personId: string | null;
}

interface Wave1Plan {
    queries: RunViewParams[];
    directIdx: number;
    roleIdx: number;
    teamIdx: number;
}

function readFailed(message: string): OpenDealsLookupResult {
    return { Status: 'ReadFailed', ErrorMessage: message };
}

function validateOptionalUuid(value: string | null | undefined, label: string): { value: string | null; error?: string } {
    if (value == null) return { value: null };
    const trimmed = value.trim();
    if (!trimmed) return { value: null };
    if (!UUID_PATTERN.test(trimmed)) {
        return { value: null, error: `${label} is not a valid UUID.` };
    }
    return { value: trimmed };
}

function parsePartyQuery(party: OpenDealPartyQuery): { ok: true; party: ParsedParty } | { ok: false; error: string } {
    const account = validateOptionalUuid(party.AccountID, 'AccountID');
    if (account.error) return { ok: false, error: account.error };
    const contact = validateOptionalUuid(party.SalesContactID, 'SalesContactID');
    if (contact.error) return { ok: false, error: contact.error };
    const rawPerson = party.PersonID && party.PersonID.trim().length > 0 ? party.PersonID : party.SalesContactID;
    const person = validateOptionalUuid(rawPerson, 'PersonID');
    if (person.error) return { ok: false, error: person.error };
    if (!account.value && !contact.value && !person.value) {
        return { ok: false, error: 'At least one of AccountID, SalesContactID, or PersonID is required.' };
    }
    return { ok: true, party: { accountId: account.value, contactId: contact.value, personId: person.value } };
}

function sqlUuidLiteral(uuid: string): string {
    return `'${EscapeSQLString(uuid)}'`;
}

function isDealOpen(dealStatusTypeID: string | null | undefined, statusTypes: ReadonlyArray<DealStatusTypeRow>): boolean {
    if (!dealStatusTypeID) return true;
    const match = statusTypes.find((st) => UUIDsEqual(st.ID, dealStatusTypeID));
    return !match || match.IsClosed !== true;
}

function addReason(map: Map<string, Set<OpenDealMatchReason>>, dealId: string, reason: OpenDealMatchReason): void {
    const key = NormalizeUUID(dealId);
    let set = map.get(key);
    if (!set) {
        set = new Set<OpenDealMatchReason>();
        map.set(key, set);
    }
    set.add(reason);
}

async function loadDealStatusTypes(
    provider: IRunViewProvider,
    contextUser: UserInfo,
): Promise<{ ok: true; rows: ReadonlyArray<DealStatusTypeRow>; closedIds: string[] } | { ok: false; error: string }> {
    try {
        const engine = SalesEngineBase.Instance;
        const ready = await engine.EnsurePropertyLoaded(
            '_DealStatusTypes',
            contextUser,
            provider as unknown as IMetadataProvider,
        );
        if (!ready) {
            return { ok: false, error: 'Failed to load Deal Status Types from SalesEngineBase.' };
        }
        const rows: ReadonlyArray<DealStatusTypeRow> = engine.DealStatusTypes;
        const closedIds = rows.filter((s) => s.IsClosed === true).map((s) => String(s.ID));
        return { ok: true, rows, closedIds };
    } catch (err) {
        return { ok: false, error: `Failed to load Deal Status Types: ${err instanceof Error ? err.message : String(err)}` };
    }
}

function buildWave1Plan(party: ParsedParty, closedStatusIds: readonly string[]): Wave1Plan {
    const queries: RunViewParams[] = [];
    const directClauses: string[] = [];
    if (party.accountId) directClauses.push(`AccountID = ${sqlUuidLiteral(party.accountId)}`);
    if (party.contactId) {
        directClauses.push(`PrimaryContactID = ${sqlUuidLiteral(party.contactId)}`);
        directClauses.push(`BillingContactID = ${sqlUuidLiteral(party.contactId)}`);
    }

    let directIdx = -1;
    if (directClauses.length > 0) {
        directIdx = queries.length;
        const partyFilter = `(${directClauses.join(' OR ')})`;
        const statusFilter =
            closedStatusIds.length > 0
                ? ` AND (DealStatusTypeID IS NULL OR DealStatusTypeID NOT IN (${closedStatusIds.map(sqlUuidLiteral).join(', ')}))`
                : '';
        queries.push({
            EntityName: 'MJ_BizApps_Sales: Deals',
            ExtraFilter: `${partyFilter}${statusFilter}`,
            Fields: DEAL_FIELDS,
            IgnoreMaxRows: true,
            ResultType: 'simple',
        });
    }

    let roleIdx = -1;
    if (party.contactId) {
        roleIdx = queries.length;
        queries.push({
            EntityName: 'MJ_BizApps_Sales: Deal Contact Roles',
            ExtraFilter: `SalesContactID = ${sqlUuidLiteral(party.contactId)}`,
            Fields: ['DealID', 'SalesContactID'],
            IgnoreMaxRows: true,
            ResultType: 'simple',
        });
    }

    let teamIdx = -1;
    if (party.personId) {
        teamIdx = queries.length;
        queries.push({
            EntityName: 'MJ_BizApps_Sales: Deal Team Members',
            ExtraFilter: `PersonID = ${sqlUuidLiteral(party.personId)} AND IsActive = 1`,
            Fields: ['DealID', 'PersonID', 'IsActive'],
            IgnoreMaxRows: true,
            ResultType: 'simple',
        });
    }

    return { queries, directIdx, roleIdx, teamIdx };
}

async function executeBatch(
    provider: IRunViewProvider,
    queries: RunViewParams[],
    contextUser: UserInfo,
    label: string,
): Promise<{ ok: true; results: RunViewResult[] } | { ok: false; error: string }> {
    let results: RunViewResult[];
    try {
        results = await provider.RunViews(queries, contextUser);
    } catch (err) {
        return { ok: false, error: `${label} threw: ${err instanceof Error ? err.message : String(err)}` };
    }
    if (!Array.isArray(results) || results.length !== queries.length) {
        return { ok: false, error: `${label} returned an incomplete batch.` };
    }
    for (let i = 0; i < results.length; i++) {
        const res = results[i];
        if (!res || !res.Success) {
            return { ok: false, error: `${label} query "${queries[i].EntityName}" failed: ${res?.ErrorMessage ?? 'unknown error'}` };
        }
    }
    return { ok: true, results };
}

function collectWave1Matches(
    party: ParsedParty,
    plan: Wave1Plan,
    results: RunViewResult[],
): {
    dealsByKey: Map<string, DealRow>;
    reasonsByKey: Map<string, Set<OpenDealMatchReason>>;
    extraDealIds: Map<string, string>;
} {
    const dealsByKey = new Map<string, DealRow>();
    const reasonsByKey = new Map<string, Set<OpenDealMatchReason>>();
    const extraDealIds = new Map<string, string>();

    if (plan.directIdx >= 0) {
        for (const d of (results[plan.directIdx].Results ?? []) as DealRow[]) {
            dealsByKey.set(NormalizeUUID(d.ID), d);
            if (party.accountId && d.AccountID && UUIDsEqual(d.AccountID, party.accountId)) {
                addReason(reasonsByKey, d.ID, 'AccountID');
            }
            if (party.contactId && d.PrimaryContactID && UUIDsEqual(d.PrimaryContactID, party.contactId)) {
                addReason(reasonsByKey, d.ID, 'PrimaryContactID');
            }
            if (party.contactId && d.BillingContactID && UUIDsEqual(d.BillingContactID, party.contactId)) {
                addReason(reasonsByKey, d.ID, 'BillingContactID');
            }
        }
    }

    if (plan.roleIdx >= 0) {
        for (const r of (results[plan.roleIdx].Results ?? []) as DealContactRoleRow[]) {
            if (!r.DealID) continue;
            addReason(reasonsByKey, r.DealID, 'DealContactRole');
            const key = NormalizeUUID(r.DealID);
            if (!dealsByKey.has(key)) extraDealIds.set(key, r.DealID);
        }
    }

    if (plan.teamIdx >= 0) {
        for (const t of (results[plan.teamIdx].Results ?? []) as DealTeamMemberRow[]) {
            if (!t.DealID || t.IsActive !== true) continue;
            addReason(reasonsByKey, t.DealID, 'DealTeamMember');
            const key = NormalizeUUID(t.DealID);
            if (!dealsByKey.has(key)) extraDealIds.set(key, t.DealID);
        }
    }

    return { dealsByKey, reasonsByKey, extraDealIds };
}

async function fetchExtraDeals(
    extraDealIds: Map<string, string>,
    dealsByKey: Map<string, DealRow>,
    provider: IRunViewProvider,
    contextUser: UserInfo,
): Promise<string | null> {
    if (extraDealIds.size === 0) return null;
    const ids = [...extraDealIds.values()];
    for (const id of ids) {
        if (!UUID_PATTERN.test(id)) {
            return `Referenced DealID "${id}" is not a valid UUID.`;
        }
    }

    // Fetch without a status filter so every requested ID can be accounted for;
    // any missing ID indicates RLS omission or truncation and fails closed.
    const queries: RunViewParams[] = [];
    for (let i = 0; i < ids.length; i += WAVE2_CHUNK_SIZE) {
        const chunk = ids.slice(i, i + WAVE2_CHUNK_SIZE);
        queries.push({
            EntityName: 'MJ_BizApps_Sales: Deals',
            ExtraFilter: `ID IN (${chunk.map(sqlUuidLiteral).join(', ')})`,
            Fields: DEAL_FIELDS,
            IgnoreMaxRows: true,
            ResultType: 'simple',
        });
    }

    const batch = await executeBatch(provider, queries, contextUser, 'Open-deal RunViews wave 2');
    if ('error' in batch) return batch.error;

    for (const res of batch.results) {
        for (const d of (res.Results ?? []) as DealRow[]) {
            dealsByKey.set(NormalizeUUID(d.ID), d);
        }
    }
    for (const key of extraDealIds.keys()) {
        if (!dealsByKey.has(key)) {
            return `Open-deal wave 2 did not return referenced deal ${extraDealIds.get(key)}; failing closed.`;
        }
    }
    return null;
}

function buildOpenDealMatches(
    dealsByKey: Map<string, DealRow>,
    reasonsByKey: Map<string, Set<OpenDealMatchReason>>,
    statusTypes: ReadonlyArray<DealStatusTypeRow>,
): OpenDealMatch[] {
    const openDeals: OpenDealMatch[] = [];
    for (const [key, deal] of dealsByKey.entries()) {
        if (!isDealOpen(deal.DealStatusTypeID, statusTypes)) continue;
        openDeals.push({
            DealID: deal.ID,
            Name: deal.Name ?? null,
            DealStatusTypeID: deal.DealStatusTypeID ?? null,
            AccountID: deal.AccountID ?? null,
            PrimaryContactID: deal.PrimaryContactID ?? null,
            BillingContactID: deal.BillingContactID ?? null,
            Reasons: [...(reasonsByKey.get(key) ?? [])],
        });
    }
    return openDeals;
}

/**
 * Finds all open deals referencing the given account, sales contact, or person
 * across `Deal.AccountID`, `Deal.PrimaryContactID`, `Deal.BillingContactID`,
 * `DealContactRole.SalesContactID`, and active `DealTeamMember.PersonID`
 * (`IsActive = 1`).
 *
 * Results reflect `contextUser`'s visibility under Sales RLS.
 * Fails closed (`Status: 'ReadFailed'`) on missing contextUser, invalid UUIDs,
 * empty/blank party input, missing wave-2 deal IDs, or any failed/partial batch.
 */
export async function FindOpenDealsForParty(
    party: OpenDealPartyQuery,
    provider: IRunViewProvider,
    contextUser: UserInfo,
): Promise<OpenDealsLookupResult> {
    if (!provider || typeof provider.RunViews !== 'function') {
        return readFailed('A valid IRunViewProvider with RunViews is required.');
    }
    if (!contextUser) {
        return readFailed('A valid contextUser is required.');
    }

    const parsed = parsePartyQuery(party);
    if ('error' in parsed) return readFailed(parsed.error);

    const statuses = await loadDealStatusTypes(provider, contextUser);
    if ('error' in statuses) return readFailed(statuses.error);

    const plan = buildWave1Plan(parsed.party, statuses.closedIds);
    const wave1 = await executeBatch(provider, plan.queries, contextUser, 'Open-deal RunViews wave 1');
    if ('error' in wave1) return readFailed(wave1.error);

    const { dealsByKey, reasonsByKey, extraDealIds } = collectWave1Matches(parsed.party, plan, wave1.results);
    const wave2Error = await fetchExtraDeals(extraDealIds, dealsByKey, provider, contextUser);
    if (wave2Error) return readFailed(wave2Error);

    const openDeals = buildOpenDealMatches(dealsByKey, reasonsByKey, statuses.rows);
    return { Status: 'Ok', HasOpenDeal: openDeals.length > 0, OpenDeals: openDeals };
}
