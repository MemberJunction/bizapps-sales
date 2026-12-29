import { createHash } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import { UUIDsEqual } from '@memberjunction/global';
import * as coreServerExports from '../index.js';

const REPO_ROOT = resolve(import.meta.dirname, '..', '..', '..', '..');
const POLICIES_PATH = join(REPO_ROOT, 'metadata', 'entity-access-policies', '.sales-entity-access-policies.json');
const RLS_FILTERS_PATH = join(REPO_ROOT, 'metadata', 'row-level-security-filters', '.sales-rls-filters.json');
const ENTITY_PERMS_PATH = join(REPO_ROOT, 'metadata', 'entity-permissions', '.entity-permissions.json');
const ACCOUNT_DOC_PERMS_PATH = join(REPO_ROOT, 'metadata', 'entity-permissions', '.account-documents.json');
const SYNC_CONFIG_PATH = join(REPO_ROOT, 'metadata', '.mj-sync.json');
const SQL_MIGRATION_PATH = join(REPO_ROOT, 'migrations', 'V202612170000__v7.0.x__MJ_6_3_Consolidated_Edge.sql');
const PG_MIGRATION_PATH = join(REPO_ROOT, 'migrations-pg', 'V202612170000__v7.0.x__MJ_6_3_Consolidated_Edge.pg.sql');

const VALID_UUID_REGEX = /^[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}$/i;
const VALID_POLICY_KINDS = new Set(['Owner', 'Company', 'Organization', 'TeamJoin', 'ParentInherit', 'CustomProjector']);
const VALID_PRINCIPAL_TYPES = new Set(['User', 'Role', 'Employee', 'Person', 'Company', 'Organization', 'Space', 'Committee', 'OrgSeat', 'Queue', 'Forum', 'Public']);
const VALID_OPS = new Set(['=', '<>', 'IN', 'NOT IN', 'IS NULL', 'IS NOT NULL']);

interface ConditionRule {
    Field: string;
    Op: string;
    Values?: Array<string | number | boolean>;
}

interface PolicyRecord {
    primaryKey: { ID: string };
    fields: {
        EntityID: string;
        Name: string;
        Description: string;
        PolicyKind: string;
        SourceEntityID?: string;
        TargetRecordField: string;
        PrincipalSourceType?: string;
        PrincipalIDField?: string;
        VisibilityField?: string;
        VisibilityTierMapJSON?: string;
        DefaultMaxVisibilityTier: number;
        InheritUpHierarchy: boolean;
        PropagatesToLinked: boolean;
        CanRead: boolean;
        CanUpdate: boolean;
        CanDelete: boolean;
        CanShare: boolean;
        ParentEntityField?: string;
        ConditionRulesJSON?: string;
        IsActive: boolean;
        Sequence: number;
    };
}

interface RlsFilterRecord {
    primaryKey: { ID: string };
    fields: {
        Name: string;
        Description: string;
        FilterText: string;
        PlatformVariants: string;
    };
}

interface ParsedPlatformVariants {
    FilterText: {
        postgresql: string;
    };
    _meta: {
        translatedBy: string;
        sourceDialect: string;
        verified: boolean;
    };
}

interface EntityPermissionRecord {
    primaryKey: { ID: string };
    fields: {
        EntityID: string;
        RoleID: string;
        CanRead: boolean;
        ReadRLSFilterID?: string;
    };
}

interface SyncConfig {
    directoryOrder: string[];
}

interface SimulatedGrant {
    EntityName: string;
    RecordID: string;
    PrincipalType: 'Employee' | 'Person' | 'Company' | 'User';
    PrincipalID: string;
    MaxVisibilityTier: 0 | 1 | 2 | 3;
    InheritUpHierarchy: boolean;
    PropagatesToLinked: boolean;
    CanRead: boolean;
}

interface SimulatedEffectivePrincipal {
    PrincipalType: 'Employee' | 'Person' | 'Company' | 'User';
    PrincipalID: string;
    MaxVisibilityTier: 0 | 1 | 2 | 3;
    ViaHierarchy: boolean;
}

/** Pure in-memory evaluator matching Section 5.2 / Example A predicate semantics. */
function canActorReadRecord(
    actorPrincipals: readonly SimulatedEffectivePrincipal[],
    grants: readonly SimulatedGrant[],
    entityName: string,
    recordId: string,
): boolean {
    return grants.some((rag) => {
        if (rag.EntityName !== entityName || !UUIDsEqual(rag.RecordID, recordId) || !rag.CanRead) {
            return false;
        }
        return actorPrincipals.some(
            (uep) =>
                uep.PrincipalType === rag.PrincipalType &&
                UUIDsEqual(uep.PrincipalID, rag.PrincipalID) &&
                uep.MaxVisibilityTier <= rag.MaxVisibilityTier &&
                (rag.InheritUpHierarchy || !uep.ViaHierarchy),
        );
    });
}

describe('BizApps Sales — Record Access Slice 6A', () => {
    it('retires DealArtifactPermissionDelegate cleanly from source, exports, and tests', () => {
        expect(existsSync(join(REPO_ROOT, 'packages', 'CoreEntitiesServer', 'src', 'DealArtifactPermissionDelegate.ts'))).toBe(false);
        expect(existsSync(join(REPO_ROOT, 'packages', 'CoreEntitiesServer', 'src', '__tests__', 'DealArtifactPermissionDelegate.test.ts'))).toBe(false);
        expect('DealArtifactPermissionDelegate' in coreServerExports).toBe(false);
    });

    it('declares valid Slice 3 EntityAccessPolicy metadata across all scoped Sales entities', () => {
        const policies = JSON.parse(readFileSync(POLICIES_PATH, 'utf8')) as PolicyRecord[];
        const syncCfg = JSON.parse(readFileSync(SYNC_CONFIG_PATH, 'utf8')) as SyncConfig;

        expect(policies.length).toBeGreaterThanOrEqual(13);
        const policyIdx = syncCfg.directoryOrder.indexOf('entity-access-policies');
        const rlsIdx = syncCfg.directoryOrder.indexOf('row-level-security-filters');
        const permIdx = syncCfg.directoryOrder.indexOf('entity-permissions');
        expect(policyIdx).toBeGreaterThan(-1);
        expect(rlsIdx).toBeGreaterThan(-1);
        expect(rlsIdx).toBeLessThan(permIdx);

        const seenIds = new Set<string>();
        const entityNames = new Set<string>();

        for (const p of policies) {
            expect(VALID_UUID_REGEX.test(p.primaryKey.ID)).toBe(true);
            expect(seenIds.has(p.primaryKey.ID.toLowerCase())).toBe(false);
            seenIds.add(p.primaryKey.ID.toLowerCase());

            const f = p.fields;
            entityNames.add(f.EntityID);
            expect(VALID_POLICY_KINDS.has(f.PolicyKind)).toBe(true);
            expect([0, 1, 2, 3]).toContain(f.DefaultMaxVisibilityTier);
            expect(f.CanRead || f.CanUpdate || f.CanDelete || f.CanShare).toBe(true);
            expect('ConditionSQL' in f).toBe(false);

            if (f.PolicyKind === 'ParentInherit') {
                expect(typeof f.ParentEntityField).toBe('string');
                expect(f.PrincipalIDField).toBeUndefined();
                expect(f.VisibilityField).toBeUndefined();
            } else {
                expect(f.ParentEntityField).toBeUndefined();
                expect(f.PrincipalSourceType).toBeDefined();
                expect(VALID_PRINCIPAL_TYPES.has(f.PrincipalSourceType ?? '')).toBe(true);
                expect(typeof f.PrincipalIDField).toBe('string');
            }

            if (f.ConditionRulesJSON) {
                const rules = JSON.parse(f.ConditionRulesJSON) as ConditionRule[];
                expect(Array.isArray(rules)).toBe(true);
                for (const r of rules) {
                    expect(typeof r.Field).toBe('string');
                    expect(VALID_OPS.has(r.Op)).toBe(true);
                    if (r.Op === 'IS NULL' || r.Op === 'IS NOT NULL') {
                        expect(r.Values).toBeUndefined();
                    } else {
                        expect(Array.isArray(r.Values) && r.Values.length > 0).toBe(true);
                    }
                }
            }
        }

        // Verify all required scoped Sales entities are covered
        expect(entityNames.has('@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Deals')).toBe(true);
        expect(entityNames.has('@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Deal Team Members')).toBe(true);
        expect(entityNames.has('@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Deal Payment Schedules')).toBe(true);
        expect(entityNames.has('@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Sales Accounts')).toBe(true);
        expect(entityNames.has('@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Sales Contacts')).toBe(true);
        expect(entityNames.has('@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Forecast Snapshots')).toBe(true);

        // Verify no blanket Company policy exists on Deals (Section 5.2 Colleague Q denial)
        const dealCompanyPolicies = policies.filter(
            (p) =>
                p.fields.EntityID === '@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Deals' &&
                p.fields.PolicyKind === 'Company',
        );
        expect(dealCompanyPolicies).toHaveLength(0);
    });

    it('emits Native / Native dual-dialect RLS filters with EntityPermission bindings', () => {
        const filters = JSON.parse(readFileSync(RLS_FILTERS_PATH, 'utf8')) as RlsFilterRecord[];
        const perms = JSON.parse(readFileSync(ENTITY_PERMS_PATH, 'utf8')) as EntityPermissionRecord[];

        expect(filters).toHaveLength(9);
        for (const r of filters) {
            expect(VALID_UUID_REGEX.test(r.primaryKey.ID)).toBe(true);
            expect(r.fields.FilterText).toContain('[__mj].[RecordAccessGrant]');
            expect(r.fields.FilterText).toContain('[__mj].[vwUserEffectivePrincipals]');
            expect(r.fields.FilterText).toContain("'{{IsAnonymous}}' <> '1'");
            expect(r.fields.FilterText).not.toMatch(/fn[A-Z]\w+\s*\(/);

            const parsed = JSON.parse(r.fields.PlatformVariants) as ParsedPlatformVariants;
            expect(parsed._meta.verified).toBe(true);
            expect(parsed.FilterText.postgresql).toContain('"__mj"."RecordAccessGrant"');
            expect(parsed.FilterText.postgresql).toContain('"__mj"."vwUserEffectivePrincipals"');
            expect(parsed.FilterText.postgresql).toContain("'{{IsAnonymous}}' <> '1'");
            expect(parsed.FilterText.postgresql).toContain('NOW()');
            expect(parsed.FilterText.postgresql).not.toContain('GETUTCDATE()');
        }

        const salesAdminDealPerm = perms.find(
            (p) =>
                p.fields.EntityID === '@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Deals' &&
                p.fields.RoleID === '@lookup:MJ: Roles.Name=Sales Admin',
        );
        expect(salesAdminDealPerm?.fields.ReadRLSFilterID).toBeUndefined();

        const salesUserDealPerm = perms.find(
            (p) =>
                p.fields.EntityID === '@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Deals' &&
                p.fields.RoleID === '@lookup:MJ: Roles.Name=Sales User',
        );
        expect(salesUserDealPerm?.fields.ReadRLSFilterID).toBe(
            '@lookup:MJ: Row Level Security Filters.Name=Sales: Record Access - Deals',
        );

        const docPerms = JSON.parse(readFileSync(ACCOUNT_DOC_PERMS_PATH, 'utf8')) as EntityPermissionRecord[];
        const docAdmin = docPerms.find(
            (p) =>
                p.fields.EntityID === '@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Sales Account Documents' &&
                p.fields.RoleID === '@lookup:MJ: Roles.Name=Sales Admin',
        );
        expect(docAdmin?.fields.ReadRLSFilterID).toBeUndefined();
        for (const role of ['Sales User', 'UI']) {
            const docPerm = docPerms.find(
                (p) =>
                    p.fields.EntityID === '@lookup:MJ: Entities.Name=MJ_BizApps_Sales: Sales Account Documents' &&
                    p.fields.RoleID === `@lookup:MJ: Roles.Name=${role}`,
            );
            expect(docPerm?.fields.ReadRLSFilterID).toBe(
                '@lookup:MJ: Row Level Security Filters.Name=Sales: Record Access - Sales Account Documents',
            );
        }
        const uiDocPerms = docPerms.filter((p) => p.fields.RoleID === '@lookup:MJ: Roles.Name=UI');
        expect(uiDocPerms).toHaveLength(2);
        for (const uiPerm of uiDocPerms) {
            expect(uiPerm.primaryKey.ID).toMatch(/^@lookup:MJ: Entity Permissions\.EntityID=.*&RoleID=@lookup:MJ: Roles\.Name=UI&Type=Allow\?create$/);
        }
    });

    it('satisfies the Section 5.2 reporting-chain and deal-peer matrix', () => {
        const EMP_BOB = '10000000-0000-4000-8000-000000000001';
        const EMP_MGR = '10000000-0000-4000-8000-000000000002';
        const EMP_PEER = '10000000-0000-4000-8000-000000000003';
        const EMP_COLL_Q = '10000000-0000-4000-8000-000000000004';
        const COMPANY_1 = '20000000-0000-4000-8000-000000000001';
        const DEAL_D1 = '30000000-0000-4000-8000-000000000001';
        const DEAL_D2 = '30000000-0000-4000-8000-000000000002';

        const grants: SimulatedGrant[] = [
            // D1: Bob & Peer P are active DealTeamMembers (Tier 1, InheritUpHierarchy=true, PropagatesToLinked=true)
            { EntityName: 'Deals', RecordID: DEAL_D1, PrincipalType: 'Employee', PrincipalID: EMP_BOB, MaxVisibilityTier: 1, InheritUpHierarchy: true, PropagatesToLinked: true, CanRead: true },
            { EntityName: 'Deals', RecordID: DEAL_D1, PrincipalType: 'Employee', PrincipalID: EMP_PEER, MaxVisibilityTier: 1, InheritUpHierarchy: true, PropagatesToLinked: true, CanRead: true },
            // D2: Bob is OwnerEmployeeID (Tier 0, InheritUpHierarchy=true, PropagatesToLinked=true)
            { EntityName: 'Deals', RecordID: DEAL_D2, PrincipalType: 'Employee', PrincipalID: EMP_BOB, MaxVisibilityTier: 0, InheritUpHierarchy: true, PropagatesToLinked: true, CanRead: true },
        ];

        const bobPrincipals: SimulatedEffectivePrincipal[] = [
            { PrincipalType: 'Employee', PrincipalID: EMP_BOB, MaxVisibilityTier: 0, ViaHierarchy: false },
            { PrincipalType: 'Company', PrincipalID: COMPANY_1, MaxVisibilityTier: 1, ViaHierarchy: false },
        ];
        const mgrPrincipals: SimulatedEffectivePrincipal[] = [
            { PrincipalType: 'Employee', PrincipalID: EMP_MGR, MaxVisibilityTier: 0, ViaHierarchy: false },
            { PrincipalType: 'Employee', PrincipalID: EMP_BOB, MaxVisibilityTier: 0, ViaHierarchy: true },
            { PrincipalType: 'Company', PrincipalID: COMPANY_1, MaxVisibilityTier: 1, ViaHierarchy: false },
        ];
        const peerPrincipals: SimulatedEffectivePrincipal[] = [
            { PrincipalType: 'Employee', PrincipalID: EMP_PEER, MaxVisibilityTier: 0, ViaHierarchy: false },
            { PrincipalType: 'Company', PrincipalID: COMPANY_1, MaxVisibilityTier: 1, ViaHierarchy: false },
        ];
        const colleagueQPrincipals: SimulatedEffectivePrincipal[] = [
            { PrincipalType: 'Employee', PrincipalID: EMP_COLL_Q, MaxVisibilityTier: 0, ViaHierarchy: false },
            { PrincipalType: 'Company', PrincipalID: COMPANY_1, MaxVisibilityTier: 1, ViaHierarchy: false },
        ];

        // Bob: Allow D1, Allow D2
        expect(canActorReadRecord(bobPrincipals, grants, 'Deals', DEAL_D1)).toBe(true);
        expect(canActorReadRecord(bobPrincipals, grants, 'Deals', DEAL_D2)).toBe(true);
        // Manager M: Allow D1 (ViaHierarchy), Allow D2 (ViaHierarchy)
        expect(canActorReadRecord(mgrPrincipals, grants, 'Deals', DEAL_D1)).toBe(true);
        expect(canActorReadRecord(mgrPrincipals, grants, 'Deals', DEAL_D2)).toBe(true);
        // Peer P: Allow D1, Deny D2
        expect(canActorReadRecord(peerPrincipals, grants, 'Deals', DEAL_D1)).toBe(true);
        expect(canActorReadRecord(peerPrincipals, grants, 'Deals', DEAL_D2)).toBe(false);
        // Colleague Q (same company, not on D1 or D2): Deny D1, Deny D2
        expect(canActorReadRecord(colleagueQPrincipals, grants, 'Deals', DEAL_D1)).toBe(false);
        expect(canActorReadRecord(colleagueQPrincipals, grants, 'Deals', DEAL_D2)).toBe(false);
    });

    it('maintains SQL Server and PostgreSQL dual-DB migration parity with atomic backfill-before-flip', () => {
        expect(existsSync(SQL_MIGRATION_PATH)).toBe(true);
        expect(existsSync(PG_MIGRATION_PATH)).toBe(true);

        const sql = readFileSync(SQL_MIGRATION_PATH, 'utf8');
        const pg = readFileSync(PG_MIGRATION_PATH, 'utf8');

        const expectedTriggers = [
            'trgDeal_ProjectEntityAccessPolicy',
            'trgDealTeamMember_ProjectEntityAccessPolicy',
            'trgSalesAccount_ProjectEntityAccessPolicy',
            'trgSalesContact_ProjectEntityAccessPolicy',
            'trgForecastSnapshot_ProjectEntityAccessPolicy',
        ];
        for (const trig of expectedTriggers) {
            expect(sql).toContain(trig);
            expect(pg).toContain(`${trig}_func`);
            expect(pg).toContain(`${trig}_ins`);
            expect(pg).toContain(`${trig}_upd`);
            expect(pg).toContain(`${trig}_del`);
        }

        // Security execution context
        expect(sql).toContain("WITH EXECUTE AS N'mj_rls_trigger_exec'");
        expect(pg).toContain('SECURITY DEFINER');
        expect(pg).toContain('OWNER TO mj_rls_bypass');

        // Atomic backfill-before-flip ordering in BOTH dialects
        const sqlBackfillPos = sql.indexOf('-- Backfill 5: ForecastSnapshot');
        const sqlFlipPos = sql.indexOf("SET [RecordAccessModel] = N'RecordGrant'");
        expect(sqlBackfillPos).toBeGreaterThan(0);
        expect(sqlFlipPos).toBeGreaterThan(sqlBackfillPos);

        const pgBackfillPos = pg.indexOf('-- Backfill 5: ForecastSnapshot');
        const pgFlipPos = pg.indexOf(`SET "RecordAccessModel" = 'RecordGrant'`);
        expect(pgBackfillPos).toBeGreaterThan(0);
        expect(pgFlipPos).toBeGreaterThan(pgBackfillPos);

        // PG lowercase schema & split-bake v1 provenance header
        const sqlSha = createHash('sha256').update(readFileSync(SQL_MIGRATION_PATH)).digest('hex');
        const firstLine = pg.split('\n', 1)[0];
        expect(firstLine).toBe(
            `-- @mj-pg-provenance: split-bake v1 source=V202612170000__v7.0.x__MJ_6_3_Consolidated_Edge.sql source-sha256=${sqlSha} mode=baked`,
        );
        expect(pg).toContain('__mj_bizappssales');
        expect(pg).not.toContain('"__mj_BizAppsSales"');
    });
});
