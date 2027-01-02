import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
    EntityInfo,
    RunView,
    UserInfo,
    type IMetadataProvider,
    type RunViewParams,
    type RunViewResult,
} from '@memberjunction/core';
import { BaseSingleton, GetGlobalObjectStore, IsValidUUID, NormalizeUUID, UUIDsEqual } from '@memberjunction/global';
import { SalesEngineBase, type mjBizAppsSalesDealStatusTypeEntity } from '@mj-biz-apps/sales-entities';
import {
    BuildDigestAudiencePrincipal,
    CreateSalesRecordDigestProviders,
    EntityHasReadRLSOrUnloadedPermissions,
    ProjectDigestRowForBuildAndAudience,
    RegisterSalesRecordDigestProviders,
    SALES_DIGEST_OWNER_APP,
    SALES_DIGEST_PROVIDER_KEYS,
    SALES_DIGEST_TYPE_KEYS,
    SalesDealBriefingContextDigestProvider,
    SalesOrgDealsDigestProvider,
    SalesPersonDealsDigestProvider,
    SanitizeDigestEvidenceText,
    type RecordDigestCollectionContextLike,
    type RecordDigestSourceProviderContract,
    type RecordDigestTypeSourceLike,
} from '../custom/record-digest-providers.js';

const __dirname = dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = join(__dirname, '..', '..', '..', '..');

// Synthetic ICF (International Cheese Federation) fixtures from more-cheese
const ORG_ALPINE_VAT_ID = 'B2608766-48B5-5EBB-9832-DDEF8D204B45';
const PERSON_LUKAS_ID = '18E19D9B-159C-5906-BCF8-EE2E568787E3';
const PERSON_OTHER_ID = 'ABA4D9FC-9BC5-5FE0-8BBE-DD7E145BB478';
const DEAL_ICF_001_ID = '285E6EB2-405D-5D6B-9DF9-5A19B5ED7059';
const DEAL_ICF_008_ID = '24EE1CF4-6676-5ADB-AC07-E2920C19E4F6';
const DEAL_ICF_016_LOST_ID = 'D4C01F30-4650-5B88-A814-5D4FF7BDFA6D';
const DEAL_ON_HOLD_ID = 'AA001122-3344-4555-8666-778899AABBCC';
const DEAL_INDIRECT_ID = '5FFF562F-8FA1-5432-A570-55EAA77A5988';
const CONTRACT_001_ID = '4D26AD58-F0AF-5160-99EF-8DDDA5DC82B6';
const DCR_001_ID = '9147B477-A631-5C5F-9D97-E521E2E5D08B';
const DCR_001_SECOND_ROLE_ID = '9147B477-A631-5C5F-9D97-E521E2E5D099';
const DCR_INDIRECT_ID = '66CF4316-759C-5C9B-8DB7-C0099FBA1933';
const STAGE_EVENT_001_ID = 'A1FED7E3-51D6-59FC-BEFC-53BD86A1BFD9';
const PAY_001_1_ID = '3DC7CC38-9569-59DD-A5F5-DFD29FCC1422';
const PAY_001_2_ID = '2BCB06BD-9809-5850-97DD-F38DAED27B19';

const STATUS_OPEN_ID = '1A7C4E20-0001-4B10-9E31-5C8A7D2F6011';
const STATUS_WON_ID = '1A7C4E20-0002-4B10-9E31-5C8A7D2F6011';
const STATUS_LOST_ID = '1A7C4E20-0003-4B10-9E31-5C8A7D2F6011';
const STATUS_ON_HOLD_ID = '1A7C4E20-0005-4B10-9E31-5C8A7D2F6011';
const STATUS_CUSTOM_LOSS_ID = '1A7C4E20-0099-4B10-9E31-5C8A7D2F6011';

const COMMON_ORG_DIGEST_TYPE_ID = '15E94300-9094-4DAF-9A46-7EA3B260782C';
const COMMON_PERSON_DIGEST_TYPE_ID = '49A96E4D-F633-41F8-A0C3-ACA8FD58D679';
const SALES_DEAL_BRIEFING_TYPE_ID = '51D13EC4-7DBF-48EB-98EA-850EDB2FDA32';

const ENTITY_IDS: Record<string, string> = {
    'MJ_BizApps_Common: People': 'E2000000-0000-4000-8000-000000000001',
    'MJ_BizApps_Common: Organizations': 'E2000000-0000-4000-8000-000000000002',
    'MJ_BizApps_Sales: Sales Accounts': 'E2000000-0000-4000-8000-000000000003',
    'MJ_BizApps_Sales: Sales Contacts': 'E2000000-0000-4000-8000-000000000004',
    'MJ_BizApps_Sales: Deals': 'E2000000-0000-4000-8000-000000000005',
    'MJ_BizApps_Sales: Deal Contact Roles': 'E2000000-0000-4000-8000-000000000006',
    'MJ_BizApps_Sales: Deal Stage Events': 'E2000000-0000-4000-8000-000000000007',
    'MJ_BizApps_Sales: Deal Payment Schedules': 'E2000000-0000-4000-8000-000000000008',
    'MJ_BizApps_Sales: Deal Status Types': 'E2000000-0000-4000-8000-000000000009',
};

type DealStatusStub = Pick<
    mjBizAppsSalesDealStatusTypeEntity,
    'ID' | 'Code' | 'Name' | 'IsOpen' | 'IsClosed' | 'IsWon' | 'IsLost' | 'IsActive'
>;

const DEFAULT_DEAL_STATUS_TYPES: readonly DealStatusStub[] = [
    { ID: STATUS_OPEN_ID, Code: 'OPEN', Name: 'Open', IsOpen: true, IsClosed: false, IsWon: false, IsLost: false, IsActive: true },
    { ID: STATUS_WON_ID, Code: 'WON', Name: 'Signed', IsOpen: false, IsClosed: true, IsWon: true, IsLost: false, IsActive: true },
    { ID: STATUS_LOST_ID, Code: 'LOST', Name: 'Lost', IsOpen: false, IsClosed: true, IsWon: false, IsLost: true, IsActive: true },
    { ID: STATUS_ON_HOLD_ID, Code: 'ONHOLD', Name: 'On Hold', IsOpen: false, IsClosed: false, IsWon: false, IsLost: false, IsActive: true },
    { ID: STATUS_CUSTOM_LOSS_ID, Code: 'WALKED', Name: 'Walked Away', IsOpen: false, IsClosed: true, IsWon: false, IsLost: true, IsActive: true },
];

function makeMockUser(id = 'U2000000-0000-4000-8000-000000000001'): UserInfo {
    const user = new UserInfo(undefined, {
        ID: id,
        Name: 'ICF Revenue Analyst',
        Email: 'revenue.analyst@morecheese.example',
        Type: 'User',
        IsActive: true,
        UserRoles: [{ RoleID: 'R2000000-0000-4000-8000-000000000001', Role: 'UI' }],
    });
    return user;
}

const UI_ROLE_ID = 'R2000000-0000-4000-8000-000000000001';

/**
 * Faithful EntityInfo fixture implementing the FLS & permissions hooks consumed by
 * `@memberjunction/core`'s `ProjectEntityValuesForUser` and the digest audience checks.
 */
function makeMockEntity(
    name: string,
    opts?: {
        canRead?: boolean;
        canReadForUser?: (user: UserInfo) => boolean;
        deniedReadFields?: string[];
        readRLSFilterID?: string | null;
        permissions?: Array<{ RoleID: string; CanRead: boolean; ReadRLSFilterID?: string | null }>;
    },
): EntityInfo {
    const canRead = opts?.canRead ?? true;
    const deniedSet = new Set((opts?.deniedReadFields ?? []).map((f) => f.toLowerCase()));
    const perms = opts?.permissions ?? [{ RoleID: UI_ROLE_ID, CanRead: canRead, ReadRLSFilterID: opts?.readRLSFilterID ?? null }];
    const entity = new EntityInfo({
        ID: ENTITY_IDS[name] ?? 'E9999999-0000-4000-8000-000000000000',
        Name: name,
    });
    Object.defineProperty(entity, 'Permissions', {
        get: () => perms,
        configurable: true,
    });
    Object.defineProperty(entity, 'FieldLevelSecurityApplies', {
        get: () => deniedSet.size > 0,
        configurable: true,
    });
    Object.defineProperty(entity, 'EffectiveReadFieldSecurityApplies', {
        get: () => deniedSet.size > 0,
        configurable: true,
    });
    entity.GetDeniedReadFields = () => deniedSet;
    (entity as unknown as { GetEffectiveDeniedReadFields: () => Set<string> }).GetEffectiveDeniedReadFields = () => deniedSet;
    entity.GetUserPermisions = (u: UserInfo) => ({
        CanRead: opts?.canReadForUser ? opts.canReadForUser(u) : canRead,
        CanCreate: false,
        CanUpdate: false,
        CanDelete: false,
    });
    return entity;
}

function makeMockProvider(
    entities: Record<string, EntityInfo>,
    roles: Array<{ ID: string; Name: string }> = [{ ID: UI_ROLE_ID, Name: 'UI' }],
): IMetadataProvider {
    const list = Object.values(entities);
    const byName = new Map(Object.entries(entities).map(([k, v]) => [k.toLowerCase(), v]));
    const provider: Partial<IMetadataProvider> = {
        Entities: list,
        Roles: roles as unknown as IMetadataProvider['Roles'],
        EntityByName: (name: string) => byName.get(name.toLowerCase()),
        EntityByID: (id: string) => list.find((e) => UUIDsEqual(e.ID, id)),
    };
    return provider as IMetadataProvider;
}

function makeContext(overrides: Partial<RecordDigestCollectionContextLike> & {
    Source: RecordDigestTypeSourceLike;
    Provider: IMetadataProvider;
}): RecordDigestCollectionContextLike {
    const targetEntityName = overrides.TargetEntityName ?? 'MJ_BizApps_Common: Organizations';
    return {
        DigestType: {
            ID: COMMON_ORG_DIGEST_TYPE_ID,
            TypeKey: 'common.organization.profile',
            Name: 'Organization Profile Dossier',
            Purpose: 'ICF organization commercial dossier',
            OwnerApp: SALES_DIGEST_OWNER_APP,
        },
        TargetEntityID: ENTITY_IDS[targetEntityName] ?? ENTITY_IDS['MJ_BizApps_Common: Organizations'],
        TargetEntityName: targetEntityName,
        TargetRecordID: ORG_ALPINE_VAT_ID,
        TargetRecordFields: { Name: 'Alpine Vat & Curd Systems' },
        BuildUser: makeMockUser(),
        ReaderRoleID: 'R2000000-0000-4000-8000-000000000001',
        Limits: {
            MaxCostUSD: 0.35,
            MaxDurationSeconds: 45,
            MaxDepth: 2,
            MaxRecords: 50,
            IdentityMatchThreshold: 0.85,
        },
        RemainingCostUSD: 0.35,
        RemainingRecords: 50,
        DeadlineEpochMs: Date.now() + 30_000,
        Profile: {
            Purpose: 'ICF organization commercial dossier',
            ReaderRoleID: 'R2000000-0000-4000-8000-000000000001',
        },
        AllowedFields: [],
        ...overrides,
    };
}

/**
 * Mirrors MJ core's ES2022 `RecordDigestSourceProviderRegistry extends BaseSingleton` where
 * `super()` publishes `this` to `GetGlobalObjectStore()` BEFORE `private readonly providersByKey`
 * field initializers execute.
 */
class RecordDigestSourceProviderRegistry extends BaseSingleton<RecordDigestSourceProviderRegistry> {
    private readonly providersByKey = new Map<string, RecordDigestSourceProviderContract>();

    protected constructor() {
        super();
    }

    public static get Instance(): RecordDigestSourceProviderRegistry {
        return super.getInstance<RecordDigestSourceProviderRegistry>();
    }

    public Register(provider: RecordDigestSourceProviderContract): void {
        this.providersByKey.set(provider.ProviderKey.trim().toLowerCase(), provider);
    }

    public Unregister(providerKey: string): boolean {
        return this.providersByKey.delete(providerKey.trim().toLowerCase());
    }

    public Get(providerKey: string): RecordDigestSourceProviderContract | undefined {
        return this.providersByKey.get(providerKey.trim().toLowerCase());
    }

    public Has(providerKey: string): boolean {
        return this.providersByKey.has(providerKey.trim().toLowerCase());
    }

    public List(): RecordDigestSourceProviderContract[] {
        return Array.from(this.providersByKey.values()).sort((a, b) => a.ProviderKey.localeCompare(b.ProviderKey));
    }

    public ResolveForSource(source: RecordDigestTypeSourceLike): RecordDigestSourceProviderContract | undefined {
        const key = source.ProviderKey?.trim();
        return key ? this.Get(key) : undefined;
    }

    /** Test-only direct map accessors bypassing wrapped getters/listers (L-06). */
    public RawSize(): number {
        return this.providersByKey.size;
    }

    public RawGet(providerKey: string): RecordDigestSourceProviderContract | undefined {
        return this.providersByKey.get(providerKey.trim().toLowerCase());
    }
}

function clearGlobalRegistryState(): void {
    const store = GetGlobalObjectStore();
    if (store) {
        delete store['___SINGLETON__RecordDigestSourceProviderRegistry'];
        delete store['___SINGLETON__mangled_a'];
        delete store['___SINGLETON__BY_CTOR__'];
        delete store['___MJ_RECORD_DIGEST_PENDING_PROVIDERS__'];
        delete store['___MJ_RECORD_DIGEST_REGISTRY_HOOK_INSTALLED__'];
        delete store['___MJ_RECORD_DIGEST_REGISTRY_HOOK_V2_INSTALLED__'];
        delete store['___MJ_RECORD_DIGEST_CTOR_HOOK_INSTALLED__'];
        delete store['___MJ_RECORD_DIGEST_LIVE_REGISTRY__'];
    }
}

describe('BizApps Sales Record Digest metadata & source providers', () => {
    let runViewMock: ReturnType<typeof vi.fn<(params: RunViewParams, user?: UserInfo) => Promise<RunViewResult<Record<string, unknown>>>>>;
    let runViewsMock: ReturnType<typeof vi.fn<(paramsList: RunViewParams[], user?: UserInfo) => Promise<RunViewResult<Record<string, unknown>>[]>>>;

    beforeEach(() => {
        runViewMock = vi.fn();
        runViewsMock = vi.fn(async (paramsList: RunViewParams[], user?: UserInfo) => {
            const results: RunViewResult<Record<string, unknown>>[] = [];
            for (const params of paramsList) {
                results.push(await runViewMock(params, user));
            }
            return results;
        });

        const runViewStub = new RunView();
        runViewStub.RunView = runViewMock as typeof runViewStub.RunView;
        runViewStub.RunViews = runViewsMock as typeof runViewStub.RunViews;
        vi.spyOn(RunView, 'FromMetadataProvider').mockReturnValue(runViewStub);

        vi.spyOn(SalesEngineBase.Instance, 'EnsurePropertyLoaded').mockResolvedValue(true);
        vi.spyOn(SalesEngineBase.Instance, 'DealStatusTypes', 'get').mockReturnValue(
            DEFAULT_DEAL_STATUS_TYPES as readonly mjBizAppsSalesDealStatusTypeEntity[],
        );
    });

    afterEach(() => {
        vi.useRealTimers();
        vi.restoreAllMocks();
        clearGlobalRegistryState();
    });

    it('declares valid Sales Digest Type and Source metadata with unique UUIDs, explicit type IDs, teardown roots, and sync ordering', () => {
        const syncConfig = JSON.parse(readFileSync(join(REPO_ROOT, 'metadata', '.mj-sync.json'), 'utf8')) as {
            directoryOrder: string[];
        };
        const typesIdx = syncConfig.directoryOrder.indexOf('record-digest-types');
        const sourcesIdx = syncConfig.directoryOrder.indexOf('record-digest-type-sources');
        expect(typesIdx).toBeGreaterThan(-1);
        expect(sourcesIdx).toBeGreaterThan(typesIdx);

        const types = JSON.parse(
            readFileSync(join(REPO_ROOT, 'metadata', 'record-digest-types', '.sales-record-digest-types.json'), 'utf8'),
        ) as Array<{ fields: Record<string, unknown>; primaryKey: { ID: string } }>;
        expect(types).toHaveLength(1);
        expect(types[0].fields['TypeKey']).toBe(SALES_DIGEST_TYPE_KEYS.DEAL_BRIEFING);
        expect(types[0].fields['OwnerApp']).toBe(SALES_DIGEST_OWNER_APP);
        expect(types[0].fields['EntityID']).toBe('@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Deals');
        expect(types[0].fields['MaxCostUSD']).toBe(0.35);
        expect(types[0].fields['MaxDurationSeconds']).toBe(45);
        expect(types[0].fields['MaxDepth']).toBe(2);
        expect(types[0].fields['MaxRecords']).toBe(50);
        expect(types[0].fields['IdentityMatchThreshold']).toBe(0.85);
        expect(types[0].fields['TargetWords']).toBe(500);
        expect(UUIDsEqual(types[0].primaryKey.ID, SALES_DEAL_BRIEFING_TYPE_ID)).toBe(true);

        const sources = JSON.parse(
            readFileSync(join(REPO_ROOT, 'metadata', 'record-digest-type-sources', '.sales-record-digest-sources.json'), 'utf8'),
        ) as Array<{ fields: Record<string, unknown>; primaryKey: { ID: string } }>;
        expect(sources).toHaveLength(3);

        const teardownSql = readFileSync(
            join(REPO_ROOT, 'migrations-teardown', 'V001__Retire_Sales_Core_Rows.sql'),
            'utf8',
        );
        const normalizedIds = [...types, ...sources].map((r) => NormalizeUUID(r.primaryKey.ID));
        expect(new Set(normalizedIds).size).toBe(normalizedIds.length);
        for (const row of [...types, ...sources]) {
            expect(IsValidUUID(row.primaryKey.ID)).toBe(true);
            expect(teardownSql).toContain(row.primaryKey.ID);
        }

        const expectedTypeLinks = new Map<string, string>([
            [SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS, COMMON_ORG_DIGEST_TYPE_ID],
            [SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS, COMMON_PERSON_DIGEST_TYPE_ID],
            [SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT, types[0].primaryKey.ID],
        ]);

        const providersByKey = new Map(
            CreateSalesRecordDigestProviders().map((p) => [p.ProviderKey, p]),
        );

        for (const row of sources) {
            const sourceKey = String(row.fields['SourceKey']);
            const typeId = String(row.fields['RecordDigestTypeID']);
            expect(IsValidUUID(typeId)).toBe(true);
            expect(UUIDsEqual(typeId, expectedTypeLinks.get(sourceKey) ?? '')).toBe(true);
            expect(row.fields['OwnerApp']).toBe(SALES_DIGEST_OWNER_APP);
            expect(row.fields['Kind']).toBe('Plugin');

            const allowedFields = JSON.parse(String(row.fields['AllowedFieldsJSON'])) as unknown;
            expect(Array.isArray(allowedFields) && allowedFields.length > 0).toBe(true);

            const pKey = String(row.fields['ProviderKey']);
            const provider = providersByKey.get(pKey);
            expect(provider, `Missing provider for ${pKey}`).toBeDefined();
            const validation = provider!.ValidateConfiguration({
                SourceKey: sourceKey,
                OwnerApp: String(row.fields['OwnerApp']),
                Kind: row.fields['Kind'] as 'Plugin',
                ProviderKey: pKey,
                TrustTier: row.fields['TrustTier'] as 'High',
                ConfigurationJSON: String(row.fields['ConfigurationJSON'] ?? '{}'),
                Enabled: Boolean(row.fields['Enabled']),
            });
            expect(validation.Valid, validation.Errors.join('; ')).toBe(true);
        }
    });

    it('rejects malformed or unsupported configuration shapes in ValidateConfiguration across all 3 providers', () => {
        const orgProv = new SalesOrgDealsDigestProvider();
        expect(orgProv.ValidateConfiguration({
            SourceKey: 's1', OwnerApp: SALES_DIGEST_OWNER_APP, Kind: 'Plugin', TrustTier: 'High', Enabled: true,
            ConfigurationJSON: '{"includeClosedLost":"no"}',
        }).Valid).toBe(false);
        expect(orgProv.ValidateConfiguration({
            SourceKey: 's1', OwnerApp: SALES_DIGEST_OWNER_APP, Kind: 'Plugin', TrustTier: 'High', Enabled: true,
            ConfigurationJSON: '["not-an-object"]',
        }).Valid).toBe(false);

        const personProv = new SalesPersonDealsDigestProvider();
        expect(personProv.ValidateConfiguration({
            SourceKey: 's2', OwnerApp: SALES_DIGEST_OWNER_APP, Kind: 'Plugin', TrustTier: 'High', Enabled: true,
            ConfigurationJSON: '{"unknownFlag":true}',
        }).Valid).toBe(false);

        const briefingProv = new SalesDealBriefingContextDigestProvider();
        expect(briefingProv.ValidateConfiguration({
            SourceKey: 's3', OwnerApp: SALES_DIGEST_OWNER_APP, Kind: 'Plugin', TrustTier: 'High', Enabled: true,
            ConfigurationJSON: '{"includeStageEvents":1}',
        }).Valid).toBe(false);
    });

    it('M-05 / M-04 / M-07 / L-01: selects Open/Won deals semantically via DealStatusType flags, excludes On Hold and custom loss, preserves decimal(19,4) money and probability units, and enforces real FLS', async () => {
        const provider = makeMockProvider({
            'MJ_BizApps_Common: Organizations': makeMockEntity('MJ_BizApps_Common: Organizations'),
            'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
            // FLS denies reading `NextStep` for this restricted user
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals', {
                deniedReadFields: ['NextStep'],
            }),
        });

        runViewMock.mockImplementation(async (params: RunViewParams) => {
            expect(params.CacheLocal).toBe(false);
            expect(Array.isArray(params.Fields) && params.Fields.length > 0).toBe(true);
            expect(params.ExtraFilter).toContain(`DealStatusTypeID IN ('${STATUS_OPEN_ID}','${STATUS_WON_ID}')`);
            expect(params.ExtraFilter).not.toContain(STATUS_ON_HOLD_ID);
            expect(params.ExtraFilter).not.toContain(STATUS_LOST_ID);
            expect(params.ExtraFilter).not.toContain(STATUS_CUSTOM_LOSS_ID);
            return {
                Success: true,
                Results: [
                    {
                        ID: DEAL_ICF_008_ID,
                        DealNumber: 'ICF-SPN-2026-008',
                        Name: '2027 World Cheese Congress — Early-Bird Double Pavilion Expansion',
                        AccountID: ORG_ALPINE_VAT_ID,
                        Account: 'Alpine Vat & Curd Systems',
                        PrimaryContactID: PERSON_LUKAS_ID,
                        PrimaryContact: 'Lukas Brenner',
                        Pipeline: 'ICF Sponsorships',
                        PipelineStage: 'Contract & Pavilion Review',
                        DealType: 'Upsell',
                        DealStatusTypeID: STATUS_OPEN_ID,
                        DealStatusType: 'Open',
                        ForecastCategoryType: 'Commit',
                        Amount: '1000000000000.0003',
                        ARR: 110000.0045,
                        MRR: 9166.67,
                        TermMonths: 12,
                        Probability: 1,
                        PredictedWinProbability: 0.84,
                        PredictedWinRiskBand: 'Low',
                        ExpectedCloseDate: '2026-11-30',
                        AutoRenew: false,
                        NextStep: 'RESTRICTED_FLS_NEXT_STEP',
                        Description: 'ICF sponsorship & exhibitor opportunity <script>alert(1)</script> with Alpine Vat & Curd Systems.',
                        InternalSecretNote: 'UNALLOWED_FIELD_VALUE',
                        CreationDate: '2026-02-01T12:00:00Z',
                        __mj_UpdatedAt: '2026-10-15T14:00:00Z',
                    },
                    {
                        ID: DEAL_ICF_001_ID,
                        DealNumber: 'ICF-SPN-2026-001',
                        Name: '2026 World Cheese Congress — Platinum Equipment Pavilion',
                        AccountID: ORG_ALPINE_VAT_ID,
                        Account: 'Alpine Vat & Curd Systems',
                        PrimaryContactID: PERSON_LUKAS_ID,
                        PrimaryContact: 'Lukas Brenner',
                        Pipeline: 'ICF Sponsorships',
                        PipelineStage: 'Signed & Booked',
                        DealType: 'Renewal',
                        DealStatusTypeID: STATUS_WON_ID,
                        DealStatusType: 'Signed',
                        ForecastCategoryType: 'Closed',
                        Amount: 85000,
                        ARR: 85000,
                        TermMonths: 12,
                        Probability: 100,
                        ExpectedCloseDate: '2026-04-15',
                        ActualCloseDate: '2026-04-12',
                        AutoRenew: true,
                        ContractID: CONTRACT_001_ID,
                        NextStep: 'RESTRICTED_FLS_NEXT_STEP',
                        CreationDate: '2026-02-01T12:00:00Z',
                        __mj_UpdatedAt: '2026-04-12T16:30:00Z',
                    },
                    {
                        ID: DEAL_ON_HOLD_ID,
                        DealNumber: 'ICF-SPN-2026-099',
                        Name: 'Paused Sponsorship',
                        AccountID: ORG_ALPINE_VAT_ID,
                        DealStatusTypeID: STATUS_ON_HOLD_ID,
                        DealStatusType: 'On Hold',
                        __mj_UpdatedAt: '2026-06-01T12:00:00Z',
                    },
                    {
                        ID: DEAL_ICF_016_LOST_ID,
                        DealNumber: 'ICF-SPN-2026-016',
                        Name: 'Custom Loss Sponsorship',
                        AccountID: ORG_ALPINE_VAT_ID,
                        DealStatusTypeID: STATUS_CUSTOM_LOSS_ID,
                        DealStatusType: 'Walked Away',
                        __mj_UpdatedAt: '2026-06-24T16:30:00Z',
                    },
                ],
                RowCount: 4,
                TotalRowCount: 4,
                ExecutionTime: 1,
                ErrorMessage: '',
            };
        });

        const srcProvider = new SalesOrgDealsDigestProvider();
        const result = await srcProvider.Collect(makeContext({
            Provider: provider,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                TrustTier: 'High',
                MaxRecords: 15,
                MaxDepth: 1,
                MaxCostUSD: 0,
                ConfigurationJSON: '{"includeClosedLost":false}',
                Enabled: true,
            },
            AllowedFields: [
                'ID', 'DealNumber', 'Name', 'Account', 'PipelineStage', 'DealStatusType',
                'Amount', 'ARR', 'Probability', 'PredictedWinProbability', 'PredictedWinRiskBand',
                'ExpectedCloseDate', 'ActualCloseDate', 'AutoRenew', 'ContractID', 'NextStep',
                'Description', '__mj_UpdatedAt',
            ],
        }));

        expect(result.CostUSD).toBe(0);
        expect(result.LimitHit).toBeNull();
        expect(result.RecordsExamined).toBe(4);
        // Both On Hold (IsOpen=false, IsWon=false) and custom loss status excluded!
        expect(result.Evidence).toHaveLength(2);
        // M-07 & L-01: Both ARR (number) and Amount (exact high-precision decimal string) emitted without rounding!
        expect(result.Evidence[0].ExcerptText).toContain('ARR: 110,000.0045');
        expect(result.Evidence[0].ExcerptText).toContain('amount: 1,000,000,000,000.0003');
        // M-04: Probability = 1 -> 1% (NOT 100%), PredictedWinProbability = 0.84 -> 84%!
        expect(result.Evidence[0].ExcerptText).toContain('probability: 1%');
        expect(result.Evidence[0].ExcerptText).toContain('predicted win probability: 84%');
        expect(result.Evidence[0].ExcerptText).toContain('win risk band: Low');
        expect(result.Evidence[0].ExcerptText).not.toContain('RESTRICTED_FLS_NEXT_STEP');
        expect(result.Evidence[0].ExcerptText).not.toContain('UNALLOWED_FIELD_VALUE');
        expect(result.Evidence[0].ExcerptText).not.toContain('<script>');
        // L-01: Equal ARR and Amount both emitted on Deal 001 as well
        expect(result.Evidence[1].ExcerptText).toContain('ARR: 85,000');
        expect(result.Evidence[1].ExcerptText).toContain('amount: 85,000');
        expect(result.Evidence[1].ExcerptText).toContain('auto-renew: Yes');
        expect(result.Evidence[1].ExcerptText).toContain('actual close: 2026-04-12');
    });

    it('M-06: SalesPersonDealsDigestProvider retains ALL distinct buying roles on the same deal plus indirect Deal Contact Roles under one cumulative budget', async () => {
        const provider = makeMockProvider({
            'MJ_BizApps_Common: People': makeMockEntity('MJ_BizApps_Common: People'),
            'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals'),
            'MJ_BizApps_Sales: Deal Contact Roles': makeMockEntity('MJ_BizApps_Sales: Deal Contact Roles'),
        });

        runViewMock.mockImplementation(async (params: RunViewParams) => {
            expect(params.CacheLocal).toBe(false);
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Contact Roles') {
                expect(params.MaxRows).toBe(7); // floor(15 / 2)
                return {
                    Success: true,
                    Results: [
                        {
                            ID: DCR_001_ID,
                            DealID: DEAL_ICF_001_ID,
                            SalesContactID: PERSON_LUKAS_ID,
                            BuyingRoleType: 'Economic Buyer',
                            Influence: 90,
                            __mj_UpdatedAt: '2026-04-12T16:00:00Z',
                        },
                        {
                            ID: DCR_001_SECOND_ROLE_ID,
                            DealID: DEAL_ICF_001_ID,
                            SalesContactID: PERSON_LUKAS_ID,
                            BuyingRoleType: 'Technical Approver',
                            Influence: 85,
                            __mj_UpdatedAt: '2026-04-12T16:15:00Z',
                        },
                        {
                            ID: DCR_INDIRECT_ID,
                            DealID: DEAL_INDIRECT_ID,
                            SalesContactID: PERSON_LUKAS_ID,
                            BuyingRoleType: 'Champion',
                            Influence: 75,
                            __mj_UpdatedAt: '2026-04-20T12:00:00Z',
                        },
                    ],
                    RowCount: 3,
                    TotalRowCount: 3,
                    ExecutionTime: 1,
                    ErrorMessage: '',
                };
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deals') {
                expect(params.MaxRows).toBe(12); // 15 - 3 examined contact roles
                expect(params.ExtraFilter).toContain(`PrimaryContactID = '${PERSON_LUKAS_ID}'`);
                expect(params.ExtraFilter).toContain(`BillingContactID = '${PERSON_LUKAS_ID}'`);
                expect(params.ExtraFilter).toContain(DEAL_INDIRECT_ID);
                return {
                    Success: true,
                    Results: [
                        {
                            ID: DEAL_ICF_001_ID,
                            DealNumber: 'ICF-SPN-2026-001',
                            Name: '2026 World Cheese Congress — Platinum Equipment Pavilion',
                            AccountID: ORG_ALPINE_VAT_ID,
                            Account: 'Alpine Vat & Curd Systems',
                            PrimaryContactID: PERSON_LUKAS_ID,
                            BillingContactID: PERSON_LUKAS_ID,
                            PipelineStage: 'Signed & Booked',
                            DealStatusTypeID: STATUS_WON_ID,
                            DealStatusType: 'Signed',
                            ARR: 85000,
                            Amount: 85000,
                            Probability: 100,
                            AutoRenew: true,
                            ExpectedCloseDate: '2026-04-15',
                            __mj_UpdatedAt: '2026-04-12T16:30:00Z',
                        },
                        {
                            ID: DEAL_INDIRECT_ID,
                            DealNumber: 'ICF-SPN-2026-002',
                            Name: '2026–27 Annual Culture Innovation Title Sponsorship',
                            AccountID: '1819076D-F1A9-5B04-9C43-83113B304F13',
                            Account: 'Normandie Starter Culture Labs',
                            PrimaryContactID: PERSON_OTHER_ID,
                            BillingContactID: PERSON_OTHER_ID,
                            PipelineStage: 'Signed & Booked',
                            DealStatusTypeID: STATUS_WON_ID,
                            DealStatusType: 'Signed',
                            ARR: 65000,
                            Amount: 65000,
                            Probability: 100,
                            AutoRenew: true,
                            ExpectedCloseDate: '2026-05-01',
                            __mj_UpdatedAt: '2026-04-28T16:30:00Z',
                        },
                    ],
                    RowCount: 2,
                    TotalRowCount: 2,
                    ExecutionTime: 1,
                    ErrorMessage: '',
                };
            }
            return { Success: true, Results: [], RowCount: 0, TotalRowCount: 0, ExecutionTime: 0, ErrorMessage: '' };
        });

        const personProv = new SalesPersonDealsDigestProvider();
        const result = await personProv.Collect(makeContext({
            Provider: provider,
            TargetEntityName: 'MJ_BizApps_Common: People',
            TargetRecordID: PERSON_LUKAS_ID,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
                TrustTier: 'High',
                MaxRecords: 15,
                MaxDepth: 1,
                ConfigurationJSON: '{"includeClosedLost":false,"includeContactRoles":true}',
                Enabled: true,
            },
        }));

        expect(result.Evidence).toHaveLength(2);
        expect(result.RecordsExamined).toBe(5); // 3 Deal Contact Roles + 2 Deals
        expect(result.LimitHit).toBeNull();
        // Both distinct buying roles preserved on ICF-SPN-2026-001!
        expect(result.Evidence[0].ExcerptText).toContain(
            'Primary Contact, Billing Contact, Economic Buyer (influence: 90), Technical Approver (influence: 85)',
        );
        expect(result.Evidence[1].ExcerptText).toContain('Champion (influence: 75)');
    });

    it('M-10 / M-04: SalesDealBriefingContextDigestProvider batches independent child reads via RunViews, preserves ProbabilityAtTransition fractional points, and respects FLS + KnowledgeCutoffISO', async () => {
        const provider = makeMockProvider({
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals'),
            'MJ_BizApps_Sales: Deal Contact Roles': makeMockEntity('MJ_BizApps_Sales: Deal Contact Roles', {
                deniedReadFields: ['Notes'],
            }),
            'MJ_BizApps_Sales: Deal Stage Events': makeMockEntity('MJ_BizApps_Sales: Deal Stage Events'),
            'MJ_BizApps_Sales: Deal Payment Schedules': makeMockEntity('MJ_BizApps_Sales: Deal Payment Schedules'),
        });

        runViewMock.mockImplementation(async (params: RunViewParams) => {
            expect(params.CacheLocal).toBe(false);
            expect(Array.isArray(params.Fields) && params.Fields.length > 0).toBe(true);
            if (params.EntityName === 'MJ_BizApps_Sales: Deals') {
                expect(params.MaxRows).toBe(1);
                return {
                    Success: true,
                    Results: [{
                        ID: DEAL_ICF_001_ID,
                        DealNumber: 'ICF-SPN-2026-001',
                        Name: '2026 World Cheese Congress — Platinum Equipment Pavilion',
                        AccountID: ORG_ALPINE_VAT_ID,
                        Account: 'Alpine Vat & Curd Systems',
                        PrimaryContactID: PERSON_LUKAS_ID,
                        PrimaryContact: 'Lukas Brenner',
                        Pipeline: 'ICF Sponsorships',
                        PipelineStage: 'Signed & Booked',
                        DealType: 'Renewal',
                        DealStatusType: 'Signed',
                        ForecastCategoryType: 'Closed',
                        Amount: 85000,
                        ARR: 85000,
                        MRR: 7083.33,
                        TermMonths: 12,
                        Probability: 100,
                        ExpectedCloseDate: '2026-04-15',
                        AutoRenew: true,
                        ContractID: CONTRACT_001_ID,
                        NextStep: 'Deliver Congress exhibitor welcome kit',
                        CreationDate: '2026-02-01T12:00:00Z',
                        __mj_UpdatedAt: '2026-04-12T16:30:00Z',
                    }],
                    RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
                };
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Contact Roles') {
                expect(params.MaxRows).toBe(6);
                return {
                    Success: true,
                    Results: [{
                        ID: DCR_001_ID,
                        DealID: DEAL_ICF_001_ID,
                        SalesContactID: PERSON_LUKAS_ID,
                        SalesContact: 'Lukas Brenner',
                        BuyingRoleType: 'Economic Buyer',
                        Influence: 90,
                        Notes: 'RESTRICTED_DCR_NOTE',
                        __mj_UpdatedAt: '2026-04-12T16:00:00Z',
                    }],
                    RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
                };
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Stage Events') {
                expect(params.MaxRows).toBe(6);
                return {
                    Success: true,
                    Results: [{
                        ID: STAGE_EVENT_001_ID,
                        DealID: DEAL_ICF_001_ID,
                        FromStage: 'Qualification',
                        ToStage: 'Signed & Booked',
                        ToDealStatusType: 'Signed',
                        ChangedAt: '2026-04-12T16:30:00Z',
                        DaysInPreviousStage: 18,
                        AmountAtTransition: 85000.125,
                        ProbabilityAtTransition: 0.5,
                        Notes: 'Advanced to Signed & Booked.',
                        __mj_UpdatedAt: '2026-04-12T16:30:00Z',
                    }],
                    RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
                };
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Payment Schedules') {
                expect(params.MaxRows).toBe(6);
                return {
                    Success: true,
                    Results: [
                        {
                            ID: PAY_001_1_ID,
                            DealID: DEAL_ICF_001_ID,
                            PaymentDate: '2026-04-15',
                            Amount: 42500,
                            Description: '50% Sponsorship Execution Deposit',
                            DisplayOrder: 1,
                            __mj_UpdatedAt: '2026-04-12T16:30:00Z',
                        },
                        {
                            ID: PAY_001_2_ID,
                            DealID: DEAL_ICF_001_ID,
                            PaymentDate: '2027-03-01',
                            Amount: 42500.0025,
                            Description: '50% Pre-Congress Pavilion Balance',
                            DisplayOrder: 2,
                            __mj_UpdatedAt: '2026-04-12T16:30:00Z',
                        },
                    ],
                    RowCount: 2, TotalRowCount: 2, ExecutionTime: 1, ErrorMessage: '',
                };
            }
            return { Success: true, Results: [], RowCount: 0, TotalRowCount: 0, ExecutionTime: 0, ErrorMessage: '' };
        });

        const briefingProv = new SalesDealBriefingContextDigestProvider();
        const result = await briefingProv.Collect(makeContext({
            Provider: provider,
            TargetEntityName: 'MJ_BizApps_Sales: Deals',
            TargetRecordID: DEAL_ICF_001_ID,
            Profile: {
                Purpose: 'Executive deal briefing',
                ReaderRoleID: 'R2000000-0000-4000-8000-000000000001',
                KnowledgeCutoffISO: '2026-11-01T00:00:00Z',
            },
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                TrustTier: 'High',
                MaxRecords: 20,
                MaxDepth: 1,
                ConfigurationJSON: '{"includeContactRoles":true,"includeStageEvents":true,"includePaymentSchedules":true}',
                Enabled: true,
            },
        }));

        // M-10: All 3 child queries batched in ONE RunViews call (6 + 6 + 6 = 18 <= 19 remaining)!
        expect(runViewsMock).toHaveBeenCalledTimes(1);
        expect(runViewsMock.mock.calls[0][0]).toHaveLength(3);
        expect(result.Evidence).toHaveLength(5);
        expect(result.RecordsExamined).toBe(5);
        expect(result.LimitHit).toBeNull();
        expect(result.RevocationDependencies?.filter((d) => d.ScopeKind === 'Entity')).toHaveLength(4);
        // FLS stripped Notes on Deal Contact Roles
        const contactEvidence = result.Evidence.find((e) => e.EvidenceID.includes(':contact-role:'));
        expect(contactEvidence?.ExcerptText).toContain('Economic Buyer');
        expect(contactEvidence?.ExcerptText).not.toContain('RESTRICTED_DCR_NOTE');
        // M-04 & M-07: Stage progression preserves 0.5% and 85,000.125
        const stageEvidence = result.Evidence.find((e) => e.EvidenceID.includes(':stage-event:'));
        expect(stageEvidence?.ExcerptText).toContain('Qualification -> Signed & Booked');
        expect(stageEvidence?.ExcerptText).toContain('probability: 0.5%');
        expect(stageEvidence?.ExcerptText).toContain('amount at transition: 85,000.125');
        // Future scheduled payment milestone preserved with full 4-decimal precision
        const payment2 = result.Evidence.find((e) => e.SourceRecordID === NormalizeUUID(PAY_001_2_ID));
        expect(payment2?.ExcerptText).toContain('2027-03-01');
        expect(payment2?.ExcerptText).toContain('42,500.0025');
    });

    it('H-04: enforces KnowledgeCutoffISO independently of AllowedFields presentation projection and fails closed on malformed cutoffs or undated rows', async () => {
        const provider = makeMockProvider({
            'MJ_BizApps_Common: Organizations': makeMockEntity('MJ_BizApps_Common: Organizations'),
            'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals'),
        });

        runViewMock.mockResolvedValue({
            Success: true,
            Results: [
                {
                    ID: DEAL_ICF_008_ID,
                    Name: 'December Updated Deal',
                    DealStatusTypeID: STATUS_OPEN_ID,
                    Probability: 80,
                    __mj_UpdatedAt: '2026-12-15T12:00:00Z',
                },
                {
                    ID: DEAL_ICF_001_ID,
                    Name: 'Undated Deal',
                    DealStatusTypeID: STATUS_OPEN_ID,
                    Probability: 50,
                },
            ],
            RowCount: 2, TotalRowCount: 2, ExecutionTime: 1, ErrorMessage: '',
        });

        const orgProv = new SalesOrgDealsDigestProvider();
        const restrictedFieldsResult = await orgProv.Collect(makeContext({
            Provider: provider,
            // Presentation fields omit all timestamp columns!
            AllowedFields: ['Name', 'Probability'],
            Profile: {
                Purpose: 'Historical snapshot',
                ReaderRoleID: 'R2000000-0000-4000-8000-000000000001',
                KnowledgeCutoffISO: '2026-01-31T00:00:00Z',
            },
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                TrustTier: 'High',
                MaxRecords: 15,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        // Both December deal AND undated deal excluded despite AllowedFields hiding __mj_UpdatedAt!
        expect(restrictedFieldsResult.Evidence).toHaveLength(0);

        // Malformed, non-calendar (2026-02-31), and whitespace cutoffs all fail closed
        for (const badCutoff of ['not-a-valid-iso-date', '2026-02-31T00:00:00Z', '   ']) {
            runViewMock.mockResolvedValueOnce({
                Success: true,
                Results: [{
                    ID: DEAL_ICF_001_ID,
                    Name: 'Early Deal',
                    DealStatusTypeID: STATUS_OPEN_ID,
                    __mj_UpdatedAt: '2025-01-01T00:00:00Z',
                }],
                RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
            });
            const badCutoffResult = await orgProv.Collect(makeContext({
                Provider: provider,
                Profile: {
                    Purpose: 'Historical snapshot',
                    ReaderRoleID: 'R2000000-0000-4000-8000-000000000001',
                    KnowledgeCutoffISO: badCutoff,
                },
                Source: {
                    SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                    OwnerApp: SALES_DIGEST_OWNER_APP,
                    Kind: 'Plugin',
                    ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                    TrustTier: 'High',
                    MaxRecords: 15,
                    MaxDepth: 1,
                    Enabled: true,
                },
            }));
            expect(badCutoffResult.Evidence, `Expected cutoff '${badCutoff}' to fail closed`).toHaveLength(0);
        }
    });

    it('H2 / H4 / L-04 / L-05: asserts exact MaxRows allocations, enforces cumulative budget, handles local-vs-global caps and non-finite allowances', async () => {
        const provider = makeMockProvider({
            'MJ_BizApps_Common: People': makeMockEntity('MJ_BizApps_Common: People'),
            'MJ_BizApps_Common: Organizations': makeMockEntity('MJ_BizApps_Common: Organizations'),
            'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals'),
            'MJ_BizApps_Sales: Deal Contact Roles': makeMockEntity('MJ_BizApps_Sales: Deal Contact Roles'),
            'MJ_BizApps_Sales: Deal Stage Events': makeMockEntity('MJ_BizApps_Sales: Deal Stage Events'),
            'MJ_BizApps_Sales: Deal Payment Schedules': makeMockEntity('MJ_BizApps_Sales: Deal Payment Schedules'),
        });

        // H2 on SalesPersonDeals: RemainingRecords = 1 skips Deal Contact Roles, queries Deals with MaxRows: 1
        runViewMock.mockResolvedValueOnce({
            Success: true,
            Results: [{ ID: DEAL_ICF_001_ID, DealNumber: 'ICF-SPN-2026-001', Name: 'Excluded Deal', DealStatusTypeID: STATUS_OPEN_ID }],
            RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
        });
        const personProv = new SalesPersonDealsDigestProvider();
        const h2PersonRes = await personProv.Collect(makeContext({
            Provider: provider,
            TargetEntityName: 'MJ_BizApps_Common: People',
            TargetRecordID: PERSON_LUKAS_ID,
            RemainingRecords: 1,
            Profile: {
                Purpose: 'ICF dossier',
                ReaderRoleID: 'R2000000-0000-4000-8000-000000000001',
                ExcludedRecordIDs: [DEAL_ICF_001_ID.toLowerCase()],
            },
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
                TrustTier: 'High',
                MaxRecords: 15,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        expect(runViewMock).toHaveBeenCalledTimes(1);
        expect(runViewMock.mock.calls[0][0].EntityName).toBe('MJ_BizApps_Sales: Deals');
        expect(runViewMock.mock.calls[0][0].MaxRows).toBe(1);
        expect(h2PersonRes.RecordsExamined).toBe(1);
        expect(h2PersonRes.Evidence).toHaveLength(0);
        expect(h2PersonRes.LimitHit).toBe('Record Limit');

        // H4 + L-05 on SalesDealBriefingContext: Local Source.MaxRecords = 2 with Global RemainingRecords = 50
        runViewMock.mockReset();
        runViewsMock.mockClear();
        runViewMock
            .mockResolvedValueOnce({
                Success: true,
                Results: [{ ID: DEAL_ICF_001_ID, DealNumber: 'ICF-SPN-2026-001', Name: 'Pavilion Deal' }],
                RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
            })
            .mockResolvedValueOnce({
                Success: true,
                Results: [{ ID: DCR_001_ID, DealID: DEAL_ICF_001_ID, SalesContactID: PERSON_LUKAS_ID, SalesContact: 'Lukas Brenner', BuyingRoleType: 'Economic Buyer' }],
                RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
            });
        const briefingProv = new SalesDealBriefingContextDigestProvider();
        const h4Res = await briefingProv.Collect(makeContext({
            Provider: provider,
            TargetEntityName: 'MJ_BizApps_Sales: Deals',
            TargetRecordID: DEAL_ICF_001_ID,
            RemainingRecords: 50,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                TrustTier: 'High',
                MaxRecords: 2,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        expect(runViewsMock).not.toHaveBeenCalled(); // Remaining budget 1 < 6+6, so sequential with exact MaxRows: 1!
        expect(runViewMock).toHaveBeenCalledTimes(2);
        expect(runViewMock.mock.calls[0][0].MaxRows).toBe(1);
        expect(runViewMock.mock.calls[1][0].MaxRows).toBe(1);
        expect(h4Res.RecordsExamined).toBe(2);
        expect(h4Res.Evidence).toHaveLength(2);
        expect(h4Res.LimitHit).toBeNull();

        // L-04: Non-finite allowances fail cleanly without issuing queries
        runViewMock.mockReset();
        const orgProv = new SalesOrgDealsDigestProvider();
        const nanSourceCap = await orgProv.Collect(makeContext({
            Provider: provider,
            RemainingRecords: 50,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                TrustTier: 'High',
                MaxRecords: Number.NaN,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        expect(runViewMock).not.toHaveBeenCalled();
        expect(nanSourceCap.LimitHit).toBeNull();

        const nanGlobalCap = await orgProv.Collect(makeContext({
            Provider: provider,
            RemainingRecords: Number.NaN,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                TrustTier: 'High',
                MaxRecords: 10,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        expect(nanGlobalCap.LimitHit).toBe('Record Limit');
    });

    it('H-03: detects deadline expiration exactly AT DeadlineEpochMs AND during final-record processing across all 3 providers', async () => {
        vi.useFakeTimers();
        vi.setSystemTime(new Date('2026-10-20T12:00:00.000Z'));

        const makeAdvancingEntity = (name: string) => {
            const entity = makeMockEntity(name);
            Object.defineProperty(entity, 'FieldLevelSecurityApplies', {
                get: () => {
                    // Simulate clock advancing past deadline DURING final-record FLS projection!
                    vi.advanceTimersByTime(1_000);
                    return false;
                },
                configurable: true,
            });
            return entity;
        };

        const provider = makeMockProvider({
            'MJ_BizApps_Common: Organizations': makeMockEntity('MJ_BizApps_Common: Organizations'),
            'MJ_BizApps_Common: People': makeMockEntity('MJ_BizApps_Common: People'),
            'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
            'MJ_BizApps_Sales: Deals': makeAdvancingEntity('MJ_BizApps_Sales: Deals'),
        });

        // 1. Exact-deadline boundary (Date.now() === DeadlineEpochMs)
        const orgProv = new SalesOrgDealsDigestProvider();
        const atExactDeadline = await orgProv.Collect(makeContext({
            Provider: provider,
            DeadlineEpochMs: Date.now(),
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                TrustTier: 'High',
                MaxRecords: 1,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        expect(atExactDeadline.LimitHit).toBe('Time Limit');
        expect(runViewMock).not.toHaveBeenCalled();

        // 2. Final-record expiry on SalesOrgDealsDigestProvider
        runViewMock.mockResolvedValueOnce({
            Success: true,
            Results: [{ ID: DEAL_ICF_001_ID, Name: 'Deal 1', DealStatusTypeID: STATUS_OPEN_ID }],
            RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
        });
        const orgFinalRes = await orgProv.Collect(makeContext({
            Provider: provider,
            DeadlineEpochMs: Date.now() + 500,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                TrustTier: 'High',
                MaxRecords: 1,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        expect(orgFinalRes.LimitHit).toBe('Time Limit');
        expect(orgFinalRes.Evidence).toHaveLength(0);

        // 3. Final-record expiry on SalesPersonDealsDigestProvider
        runViewMock.mockResolvedValueOnce({
            Success: true,
            Results: [{ ID: DEAL_ICF_001_ID, Name: 'Deal 1', DealStatusTypeID: STATUS_OPEN_ID }],
            RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
        });
        const personProv = new SalesPersonDealsDigestProvider();
        const personFinalRes = await personProv.Collect(makeContext({
            Provider: provider,
            TargetEntityName: 'MJ_BizApps_Common: People',
            TargetRecordID: PERSON_LUKAS_ID,
            DeadlineEpochMs: Date.now() + 500,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
                TrustTier: 'High',
                MaxRecords: 1,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        expect(personFinalRes.LimitHit).toBe('Time Limit');
        expect(personFinalRes.Evidence).toHaveLength(0);

        // 4. Final-record expiry on SalesDealBriefingContextDigestProvider
        runViewMock.mockResolvedValueOnce({
            Success: true,
            Results: [{ ID: DEAL_ICF_001_ID, Name: 'Deal 1' }],
            RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
        });
        const briefingProv = new SalesDealBriefingContextDigestProvider();
        const briefingFinalRes = await briefingProv.Collect(makeContext({
            Provider: provider,
            TargetEntityName: 'MJ_BizApps_Sales: Deals',
            TargetRecordID: DEAL_ICF_001_ID,
            DeadlineEpochMs: Date.now() + 500,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                TrustTier: 'High',
                MaxRecords: 1,
                MaxDepth: 1,
                Enabled: true,
            },
        }));
        expect(briefingFinalRes.LimitHit).toBe('Time Limit');
        expect(briefingFinalRes.Evidence).toHaveLength(0);
    });

    it('M-03: enforces controlled error contract on unsuccessful RunView and rejected promises without echoing raw provider error text', async () => {
        const provider = makeMockProvider({
            'MJ_BizApps_Common: Organizations': makeMockEntity('MJ_BizApps_Common: Organizations'),
            'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals'),
        });
        const orgProv = new SalesOrgDealsDigestProvider();
        const source: RecordDigestTypeSourceLike = {
            SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
            OwnerApp: SALES_DIGEST_OWNER_APP,
            Kind: 'Plugin',
            ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
            TrustTier: 'High',
            Enabled: true,
        };

        // Case 1: RunView returns { Success: false } with sensitive payload in ErrorMessage
        runViewMock.mockResolvedValueOnce({
            Success: false,
            Results: [],
            RowCount: 0,
            TotalRowCount: 0,
            ExecutionTime: 1,
            ErrorMessage: 'SQL error leaking SENSITIVE_CUSTOMER_PAYLOAD',
        });
        try {
            await orgProv.Collect(makeContext({ Provider: provider, Source: source }));
            expect.fail('Expected controlled error to be thrown');
        } catch (err) {
            expect(err).toBeInstanceOf(Error);
            const msg = (err as Error).message;
            expect(msg).toContain(SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS);
            expect(msg).toContain('MJ_BizApps_Sales: Deals');
            expect(msg).not.toContain('SENSITIVE_CUSTOMER_PAYLOAD');
        }

        // Case 2: RunView rejects with a raw exception
        runViewMock.mockRejectedValueOnce(new Error('Raw socket error SENSITIVE_SECRET_TOKEN'));
        try {
            await orgProv.Collect(makeContext({ Provider: provider, Source: source }));
            expect.fail('Expected controlled error on rejection');
        } catch (err) {
            expect(err).toBeInstanceOf(Error);
            const msg = (err as Error).message;
            expect(msg).toContain(SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS);
            expect(msg).toContain('MJ_BizApps_Sales: Deals');
            expect(msg).not.toContain('SENSITIVE_SECRET_TOKEN');
        }
    });

    it('fails closed on CanRead=false, RLS-invisible target Deal, malformed IDs, and zero depth', async () => {
        const restrictedProvider = makeMockProvider({
            'MJ_BizApps_Common: Organizations': makeMockEntity('MJ_BizApps_Common: Organizations'),
            'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals', { canRead: false }),
            'MJ_BizApps_Sales: Deal Contact Roles': makeMockEntity('MJ_BizApps_Sales: Deal Contact Roles'),
        });

        const orgProv = new SalesOrgDealsDigestProvider();
        const orgSource: RecordDigestTypeSourceLike = {
            SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
            OwnerApp: SALES_DIGEST_OWNER_APP,
            Kind: 'Plugin',
            ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
            TrustTier: 'High',
            Enabled: true,
        };

        const denied = await orgProv.Collect(makeContext({ Provider: restrictedProvider, Source: orgSource }));
        expect(denied.Evidence).toHaveLength(0);
        expect(runViewMock).not.toHaveBeenCalled();

        const badId = await orgProv.Collect(makeContext({
            Provider: restrictedProvider,
            TargetRecordID: "' OR 1=1 --",
            Source: orgSource,
        }));
        expect(badId.Evidence).toHaveLength(0);

        const zeroDepth = await orgProv.Collect(makeContext({
            Provider: restrictedProvider,
            Source: { ...orgSource, MaxDepth: 0 },
        }));
        expect(zeroDepth.LimitHit).toBe('Depth Limit');

        // RLS-invisible Deal returns 0 rows -> must NOT query Deal Contact Roles / Stage Events / Payment Schedules
        const readableProvider = makeMockProvider({
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals'),
            'MJ_BizApps_Sales: Deal Contact Roles': makeMockEntity('MJ_BizApps_Sales: Deal Contact Roles'),
            'MJ_BizApps_Sales: Deal Stage Events': makeMockEntity('MJ_BizApps_Sales: Deal Stage Events'),
            'MJ_BizApps_Sales: Deal Payment Schedules': makeMockEntity('MJ_BizApps_Sales: Deal Payment Schedules'),
        });
        runViewMock.mockResolvedValueOnce({
            Success: true, Results: [], RowCount: 0, TotalRowCount: 0, ExecutionTime: 1, ErrorMessage: '',
        });
        const briefingProv = new SalesDealBriefingContextDigestProvider();
        const hiddenDeal = await briefingProv.Collect(makeContext({
            Provider: readableProvider,
            TargetEntityName: 'MJ_BizApps_Sales: Deals',
            TargetRecordID: DEAL_ICF_001_ID,
            Source: {
                SourceKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                OwnerApp: SALES_DIGEST_OWNER_APP,
                Kind: 'Plugin',
                ProviderKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                TrustTier: 'High',
                Enabled: true,
            },
        }));
        expect(runViewMock).toHaveBeenCalledTimes(1);
        expect(hiddenDeal.Evidence).toHaveLength(0);
    });

    it('L-03: normalizes UUID casing so uppercase and lowercase Deal IDs produce identical EvidenceID, EvidenceLocator, and ContentFingerprint', async () => {
        const provider = makeMockProvider({
            'MJ_BizApps_Common: Organizations': makeMockEntity('MJ_BizApps_Common: Organizations'),
            'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
            'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals'),
        });
        const orgProv = new SalesOrgDealsDigestProvider();
        const source: RecordDigestTypeSourceLike = {
            SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
            OwnerApp: SALES_DIGEST_OWNER_APP,
            Kind: 'Plugin',
            ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
            TrustTier: 'High',
            Enabled: true,
        };

        runViewMock.mockResolvedValueOnce({
            Success: true,
            Results: [{ ID: DEAL_ICF_001_ID.toUpperCase(), Name: 'Pavilion', DealStatusTypeID: STATUS_WON_ID, __mj_UpdatedAt: '2026-04-12T16:30:00Z' }],
            RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
        });
        const upperRes = await orgProv.Collect(makeContext({ Provider: provider, Source: source }));

        runViewMock.mockResolvedValueOnce({
            Success: true,
            Results: [{ ID: DEAL_ICF_001_ID.toLowerCase(), Name: 'Pavilion', DealStatusTypeID: STATUS_WON_ID, __mj_UpdatedAt: '2026-04-12T16:30:00Z' }],
            RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
        });
        const lowerRes = await orgProv.Collect(makeContext({ Provider: provider, Source: source }));

        expect(upperRes.Evidence[0].EvidenceID).toBe(lowerRes.Evidence[0].EvidenceID);
        expect(upperRes.Evidence[0].EvidenceLocator).toBe(lowerRes.Evidence[0].EvidenceLocator);
        expect(upperRes.Evidence[0].ContentFingerprint).toBe(lowerRes.Evidence[0].ContentFingerprint);
    });

    it('H1 / M-01 / M-02 / L-06: independently proves microtask drain, immediate Unregister/Register, Common-first v1 hook upgrade, and minified singletons', async () => {
        const makeCustomProvider = (key: string, version: string): RecordDigestSourceProviderContract => ({
            ProviderKey: key,
            ProviderVersion: version,
            SupportedKinds: ['Plugin'],
            ValidateConfiguration: () => ({ Valid: true, Errors: [] }),
            Collect: async () => ({ Evidence: [], HeldCandidates: [], CostUSD: 0, RecordsExamined: 0 }),
        });

        // 1. Independent microtask-only drain (verified via RawSize without triggering wrapped List/Get)
        clearGlobalRegistryState();
        RegisterSalesRecordDigestProviders();
        const microtaskRegistry = RecordDigestSourceProviderRegistry.Instance;
        expect(microtaskRegistry.RawSize()).toBe(0);
        await Promise.resolve();
        expect(microtaskRegistry.RawSize()).toBe(3);

        // 2. Independent immediate replacement Register BEFORE microtask (NO preceding Unregister)
        clearGlobalRegistryState();
        RegisterSalesRecordDigestProviders();
        const replaceRegistry = RecordDigestSourceProviderRegistry.Instance;
        replaceRegistry.Register(makeCustomProvider(SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS, '9.9.9'));
        await Promise.resolve();
        expect(replaceRegistry.RawSize()).toBe(3);
        expect(replaceRegistry.RawGet(SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS)?.ProviderVersion).toBe('9.9.9');

        // 3. Common-first v1 read-only hook installed BEFORE Sales -> Sales upgrades hook so Unregister & Register still drain first (M-01)
        clearGlobalRegistryState();
        const store = GetGlobalObjectStore()!;
        store['___MJ_RECORD_DIGEST_PENDING_PROVIDERS__'] = new Map<string, RecordDigestSourceProviderContract>([
            ['common.org.people', makeCustomProvider('common.org.people', '1.0.0')],
        ]);
        let v1Val: unknown = undefined;
        Object.defineProperty(store, '___SINGLETON__RecordDigestSourceProviderRegistry', {
            configurable: true,
            enumerable: true,
            get: () => v1Val,
            set: (v: unknown) => { v1Val = v; },
        });
        store['___MJ_RECORD_DIGEST_REGISTRY_HOOK_INSTALLED__'] = true;

        RegisterSalesRecordDigestProviders();
        const upgradedRegistry = RecordDigestSourceProviderRegistry.Instance;
        expect(upgradedRegistry.Unregister(SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS)).toBe(true);
        await Promise.resolve();
        expect(upgradedRegistry.RawGet(SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS)).toBeUndefined();
        expect(upgradedRegistry.RawGet('common.org.people')).toBeDefined();
        expect(upgradedRegistry.RawSize()).toBe(3); // common.org.people + person.deals + deal.briefing.context

        // 4. Registry constructed FIRST (including under a mangled global key), Sales registers SECOND (M-02)
        clearGlobalRegistryState();
        const earlyRegistry = RecordDigestSourceProviderRegistry.Instance;
        expect(earlyRegistry.RawSize()).toBe(0);
        RegisterSalesRecordDigestProviders();
        expect(earlyRegistry.RawSize()).toBe(3);

        // 5. Minified constructor-keyed singleton stored ONLY in `___SINGLETON__BY_CTOR__` (both orders)
        clearGlobalRegistryState();
        RegisterSalesRecordDigestProviders();
        const ctorMap = GetGlobalObjectStore()!['___SINGLETON__BY_CTOR__'] as WeakMap<object, unknown>;
        class MangledRegistry {
            private readonly map = new Map<string, RecordDigestSourceProviderContract>();
            public Register(p: RecordDigestSourceProviderContract): void {
                this.map.set(p.ProviderKey.trim().toLowerCase(), p);
            }
            public Unregister(k: string): boolean { return this.map.delete(k.trim().toLowerCase()); }
            public Get(k: string): RecordDigestSourceProviderContract | undefined { return this.map.get(k.trim().toLowerCase()); }
            public Has(k: string): boolean { return this.map.has(k.trim().toLowerCase()); }
            public List(): RecordDigestSourceProviderContract[] { return Array.from(this.map.values()); }
            public ResolveForSource(s: RecordDigestTypeSourceLike): RecordDigestSourceProviderContract | undefined {
                return s.ProviderKey ? this.Get(s.ProviderKey) : undefined;
            }
        }
        const minifiedInstance = new MangledRegistry();
        ctorMap.set(MangledRegistry, minifiedInstance);
        expect(minifiedInstance.List().map((p) => p.ProviderKey).sort()).toEqual([
            SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
            SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
            SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
        ]);

        // Pre-existing mangled-key singleton on global store -> Sales registers directly into it (M-02)
        clearGlobalRegistryState();
        const preExistingRenamed = new MangledRegistry();
        GetGlobalObjectStore()!['___SINGLETON__mangled_a'] = preExistingRenamed;
        RegisterSalesRecordDigestProviders();
        expect(preExistingRenamed.List().map((p) => p.ProviderKey).sort()).toEqual([
            SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
            SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
            SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
        ]);
    });

    it('M-09: strips scripts, styles, iframes, and control chars linearly while preserving ordinary comparisons and Unicode/Turkish İ offsets', () => {
        const dirty = 'Deal <script type="text/javascript">evil()</script><style>body{}</style><iframe src="x">bad</iframe><b>ICF</b>\u0007 briefing';
        expect(SanitizeDigestEvidenceText(dirty)).toBe('Deal ICF briefing');

        // Ordinary mathematical comparison must NOT be truncated!
        expect(SanitizeDigestEvidenceText('Tier A < B contract; threshold 5 < 10')).toBe('Tier A < B contract; threshold 5 < 10');

        // Turkish dotted İ expands under String.toLowerCase(); ASCII folding preserves exact offsets!
        expect(SanitizeDigestEvidenceText('İstanbul <b>Pavilion</b> <script>bad()</script> İZMİR')).toBe('İstanbul Pavilion İZMİR');
    });

    describe('MJ shared-digest audience rule parity, RLS-before-query gate, and Deal briefing filter invariant', () => {
        it('mirrors MJ RecordDigestSecurityService helper parity (BuildAudiencePrincipal, EntityHasReadRLS fail-closed, Deny-wins, Encrypt, IS-A ParentEntityInfo walk)', () => {
            const salesRoleId = '11111111-1111-4111-8111-111111111111';
            const denyRoleId = '22222222-2222-4222-8222-222222222222';
            const mockProvider = {
                Roles: [
                    { ID: salesRoleId, Name: 'Sales' },
                    { ID: denyRoleId, Name: 'RestrictedSales' },
                ],
            } as unknown as IMetadataProvider;

            // Unknown / blank ReaderRoleID fails closed
            expect(BuildDigestAudiencePrincipal('', mockProvider)).toBeNull();
            expect(BuildDigestAudiencePrincipal('99999999-9999-4999-8999-999999999999', mockProvider)).toBeNull();
            const audienceUser = BuildDigestAudiencePrincipal(salesRoleId, mockProvider);
            expect(audienceUser).not.toBeNull();
            expect(audienceUser?.Type).toBe('User');
            expect(audienceUser?.UserRoles?.length).toBe(1);

            // Missing entity or unloaded/empty Permissions fails closed as "has read RLS"
            expect(EntityHasReadRLSOrUnloadedPermissions(null)).toBe(true);
            expect(EntityHasReadRLSOrUnloadedPermissions(makeMockEntity('MJ_BizApps_Sales: Deals', { permissions: [] }))).toBe(true);
            expect(EntityHasReadRLSOrUnloadedPermissions(makeMockEntity('MJ_BizApps_Sales: Deals', { readRLSFilterID: null }))).toBe(false);
            expect(EntityHasReadRLSOrUnloadedPermissions(makeMockEntity('MJ_BizApps_Sales: Deals', { readRLSFilterID: '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B' }))).toBe(true);

            // Audience lacks CanRead even when BuildUser is Owner -> returns null
            const ownerUser = { ID: 'owner-1', Type: 'Owner', UserRoles: [] } as unknown as UserInfo;
            const ownerOnlyEntity = makeMockEntity('MJ_BizApps_Sales: Deals', {
                canReadForUser: (u) => u.Type === 'Owner',
            });
            expect(
                ProjectDigestRowForBuildAndAudience(mockProvider, ownerOnlyEntity, { ID: 'd-1', Name: 'Secret' }, ownerUser, audienceUser),
            ).toBeNull();

            // Multi-role Deny-wins (case-insensitive 'deny'), Encrypt: true, and IS-A ParentEntityInfo walk (cycle-guarded)
            const multiRoleBuildUser = {
                ID: 'user-multi',
                Type: 'User',
                UserRoles: [
                    { RoleID: salesRoleId, Role: 'Sales' },
                    { RoleID: denyRoleId, Role: 'RestrictedSales' },
                ],
            } as unknown as UserInfo;

            const parentEntity: Record<string, unknown> = {
                ID: 'E0000000-0000-4000-8000-000000000001',
                Name: 'ParentContacts',
                Fields: [
                    { Name: 'ParentTaxID', CodeName: 'ParentTaxID', Encrypt: true, FieldPermissions: [] },
                    {
                        Name: 'ParentSecretNote',
                        CodeName: 'ParentSecretNote',
                        Encrypt: false,
                        FieldPermissions: [{ RoleID: denyRoleId, ReadAccess: 'DENY' }],
                    },
                ],
                ParentEntityInfo: null,
            };
            const childEntity = {
                ID: 'E0000000-0000-4000-8000-000000000002',
                Name: 'Contacts',
                EnableFieldLevelSecurity: true,
                Fields: [
                    { Name: 'ID', CodeName: 'ID', Encrypt: false, FieldPermissions: [] },
                    { Name: 'FullName', CodeName: 'FullName', Encrypt: false, FieldPermissions: [] },
                    { Name: 'SSN', CodeName: 'SSN', Encrypt: true, FieldPermissions: [] },
                    {
                        Name: 'Compensation',
                        CodeName: 'Compensation',
                        Encrypt: false,
                        FieldPermissions: [
                            { RoleID: salesRoleId, ReadAccess: 'Allow' },
                            { RoleID: denyRoleId, ReadAccess: 'deny' },
                        ],
                    },
                ],
                ParentEntityInfo: parentEntity,
                GetUserPermisions: () => ({ CanRead: true }),
            } as unknown as EntityInfo;
            // Introduce a cycle to prove visitedEntities guards cleanly
            parentEntity['ParentEntityInfo'] = childEntity;

            const projected = ProjectDigestRowForBuildAndAudience(
                mockProvider,
                childEntity,
                {
                    ID: 'c-1',
                    FullName: 'Amelie Laurent',
                    SSN: '123-45-6789',
                    Compensation: 250000,
                    ParentTaxID: 'TAX-99',
                    ParentSecretNote: 'Private parent note',
                },
                multiRoleBuildUser,
                audienceUser,
            );
            expect(projected).not.toBeNull();
            expect(projected?.['FullName']).toBe('Amelie Laurent');
            expect(projected).not.toHaveProperty('SSN');
            expect(projected).not.toHaveProperty('Compensation');
            expect(projected).not.toHaveProperty('ParentTaxID');
            expect(projected).not.toHaveProperty('ParentSecretNote');
        });

        it('skips Deals before issuing any RunView query on sales.org.deals and sales.person.deals when Deals has ReadRLSFilterID or unloaded permissions', async () => {
            for (const dealsEntity of [
                makeMockEntity('MJ_BizApps_Sales: Deals', { readRLSFilterID: '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B' }),
                makeMockEntity('MJ_BizApps_Sales: Deals', { permissions: [] }),
            ]) {
                runViewMock.mockClear();
                const provider = makeMockProvider({
                    'MJ_BizApps_Common: Organizations': makeMockEntity('MJ_BizApps_Common: Organizations'),
                    'MJ_BizApps_Common: People': makeMockEntity('MJ_BizApps_Common: People'),
                    'MJ_BizApps_Sales: Deal Status Types': makeMockEntity('MJ_BizApps_Sales: Deal Status Types'),
                    'MJ_BizApps_Sales: Deals': dealsEntity,
                    'MJ_BizApps_Sales: Deal Contact Roles': makeMockEntity('MJ_BizApps_Sales: Deal Contact Roles', {
                        readRLSFilterID: 'F870D02B-8B53-4C77-B5FF-60FB0ACD17FA',
                    }),
                });

                const orgRes = await new SalesOrgDealsDigestProvider().Collect(
                    makeContext({
                        Provider: provider,
                        Source: {
                            SourceKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                            OwnerApp: SALES_DIGEST_OWNER_APP,
                            Kind: 'Plugin',
                            ProviderKey: SALES_DIGEST_PROVIDER_KEYS.ORG_DEALS,
                            TrustTier: 'High',
                            Enabled: true,
                        },
                    }),
                );
                expect(orgRes.Evidence).toEqual([]);
                expect(orgRes.RecordsExamined).toBe(0);
                expect(runViewMock).not.toHaveBeenCalled();

                const personRes = await new SalesPersonDealsDigestProvider().Collect(
                    makeContext({
                        TargetEntityName: 'MJ_BizApps_Common: People',
                        TargetRecordID: PERSON_LUKAS_ID,
                        Provider: provider,
                        Source: {
                            SourceKey: SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
                            OwnerApp: SALES_DIGEST_OWNER_APP,
                            Kind: 'Plugin',
                            ProviderKey: SALES_DIGEST_PROVIDER_KEYS.PERSON_DEALS,
                            TrustTier: 'High',
                            Enabled: true,
                        },
                    }),
                );
                expect(personRes.Evidence).toEqual([]);
                expect(personRes.RecordsExamined).toBe(0);
                expect(runViewMock).not.toHaveBeenCalled();
            }
        });

        it('preserves sales.deal.briefing.context under Deals/child ReadRLSFilterID with plain labels while enforcing BuildUser ∩ ReaderRole FLS', async () => {
            const provider = makeMockProvider({
                'MJ_BizApps_Sales: Deals': makeMockEntity('MJ_BizApps_Sales: Deals', {
                    readRLSFilterID: '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B',
                    deniedReadFields: ['Description'],
                }),
                'MJ_BizApps_Sales: Deal Contact Roles': makeMockEntity('MJ_BizApps_Sales: Deal Contact Roles', {
                    readRLSFilterID: 'F870D02B-8B53-4C77-B5FF-60FB0ACD17FA',
                }),
                'MJ_BizApps_Sales: Deal Stage Events': makeMockEntity('MJ_BizApps_Sales: Deal Stage Events', {
                    readRLSFilterID: 'D58D8F44-01EB-4872-97F3-56697E19911F',
                }),
                'MJ_BizApps_Sales: Deal Payment Schedules': makeMockEntity('MJ_BizApps_Sales: Deal Payment Schedules', {
                    readRLSFilterID: 'E5D6D495-AD49-41EF-A508-82B67D1E0689',
                }),
            });

            runViewMock.mockResolvedValueOnce({
                Success: true,
                Results: [{
                    ID: DEAL_ICF_001_ID,
                    DealNumber: 'DEAL-000001',
                    Name: 'Alpine Expansion',
                    AccountID: ORG_ALPINE_VAT_ID,
                    Account: 'Alpine Vat',
                    DealStatusType: 'Open',
                    Description: 'FLS_DENIED_DEAL_DESCRIPTION',
                    __mj_UpdatedAt: '2026-04-12T16:30:00Z',
                }],
                RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
            });
            runViewsMock.mockResolvedValueOnce([
                {
                    Success: true,
                    Results: [{ ID: DCR_001_ID, DealID: DEAL_ICF_001_ID, SalesContactID: PERSON_LUKAS_ID, SalesContact: 'Lukas', BuyingRoleType: 'Champion', __mj_UpdatedAt: '2026-04-12T16:30:00Z' }],
                    RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
                },
                {
                    Success: true,
                    Results: [{ ID: STAGE_EVENT_001_ID, DealID: DEAL_ICF_001_ID, FromStage: 'Discovery', ToStage: 'Proposal', ChangedAt: '2026-04-12T16:30:00Z' }],
                    RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
                },
                {
                    Success: true,
                    Results: [{ ID: PAY_001_1_ID, DealID: DEAL_ICF_001_ID, PaymentDate: '2026-06-01T00:00:00Z', Amount: 25000, DisplayOrder: 1, __mj_UpdatedAt: '2026-04-12T16:30:00Z' }],
                    RowCount: 1, TotalRowCount: 1, ExecutionTime: 1, ErrorMessage: '',
                },
            ]);

            const res = await new SalesDealBriefingContextDigestProvider().Collect(
                makeContext({
                    TargetEntityName: 'MJ_BizApps_Sales: Deals',
                    TargetRecordID: DEAL_ICF_001_ID,
                    Provider: provider,
                    Source: {
                        SourceKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                        OwnerApp: SALES_DIGEST_OWNER_APP,
                        Kind: 'Plugin',
                        ProviderKey: SALES_DIGEST_PROVIDER_KEYS.DEAL_BRIEFING_CONTEXT,
                        TrustTier: 'High',
                        Enabled: true,
                    },
                }),
            );

            expect(res.Evidence).toHaveLength(4);
            expect(res.Evidence[0].ExcerptText).not.toContain('FLS_DENIED_DEAL_DESCRIPTION');
            expect(res.Evidence.map((e) => e.AccessRuleLabel)).toEqual([
                'Sales deal overview, visible to readers of this deal',
                'Sales deal buying committee, visible to readers of this deal',
                'Sales deal stage history, visible to readers of this deal',
                'Sales deal payment schedule, visible to readers of this deal',
            ]);
        });

        it('enforces shipped RLS filter invariant: all three Deal briefing child filters remain exact supersets of Deals RLS on SQL Server and PostgreSQL', () => {
            const splitTopLevelOr = (expr: string): string[] => {
                const inner = expr.startsWith('(') && expr.endsWith(')') ? expr.slice(1, -1) : expr;
                const parts: string[] = [];
                let depth = 0;
                let start = 0;
                for (let i = 0; i < inner.length; i++) {
                    const ch = inner[i];
                    if (ch === '(') depth++;
                    else if (ch === ')') depth--;
                    else if (depth === 0 && inner.slice(i, i + 4) === ' OR ') {
                        parts.push(inner.slice(start, i));
                        start = i + 4;
                        i += 3;
                    }
                }
                parts.push(inner.slice(start));
                return parts;
            };

            const filtersPath = join(REPO_ROOT, 'metadata', 'row-level-security-filters', '.sales-rls-filters.json');
            const filters = JSON.parse(readFileSync(filtersPath, 'utf8')) as Array<{
                fields: { Name: string; FilterText: string; PlatformVariants: string };
            }>;
            const byName = new Map(filters.map((f) => [f.fields.Name, f.fields]));
            const dealsFilter = byName.get('Sales: Record Access - Deals');
            expect(dealsFilter).toBeDefined();

            const dealsSqlParts = splitTopLevelOr(dealsFilter!.FilterText);
            expect(dealsSqlParts).toHaveLength(2);
            const dealsPgText = (JSON.parse(dealsFilter!.PlatformVariants) as { FilterText: { postgresql: string } }).FilterText.postgresql;
            const dealsPgParts = splitTopLevelOr(dealsPgText);
            expect(dealsPgParts).toHaveLength(2);

            for (const childName of [
                'Sales: Record Access - Deal Contact Roles',
                'Sales: Record Access - Deal Stage Events',
                'Sales: Record Access - Deal Payment Schedules',
            ]) {
                const child = byName.get(childName);
                expect(child, `Missing shipped RLS filter ${childName}`).toBeDefined();
                const childPgText = (JSON.parse(child!.PlatformVariants) as { FilterText: { postgresql: string } }).FilterText.postgresql;
                for (const part of dealsSqlParts) {
                    const expectedChildClause = part.replace(/^\[ID\] IN /, '[DealID] IN ');
                    expect(child!.FilterText).toContain(`([DealID] IS NOT NULL AND ${expectedChildClause})`);
                }
                for (const part of dealsPgParts) {
                    const expectedChildClause = part.replace(/^"ID" IN /, '"DealID" IN ');
                    expect(childPgText).toContain(`("DealID" IS NOT NULL AND ${expectedChildClause})`);
                }
            }
        });
    });
});
