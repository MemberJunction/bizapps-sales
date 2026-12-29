import { afterEach, describe, expect, it, vi } from 'vitest';
import type { EntityInfo, IMetadataProvider, IRunViewProvider, RunViewParams, RunViewResult, UserInfo } from '@memberjunction/core';
import {
    ArtifactPermissionEngine,
    BaseArtifactPermissionDelegate,
    type ArtifactDelegateContext,
} from '@memberjunction/core-entities';
import { MJGlobal } from '@memberjunction/global';
import {
    LoadSalesArtifactPermissionDelegates,
    LoadSalesCoreEntitiesServer,
    SALES_ACCOUNT_ENTITY_NAME,
    SALES_CONTACT_ENTITY_NAME,
    SalesAccountArtifactPermissionDelegate,
    SalesContactArtifactPermissionDelegate,
} from '../index.js';

const ACCOUNT_ENTITY_ID = '11111111-1111-4111-8111-111111111111';
const CONTACT_ENTITY_ID = '22222222-2222-4222-8222-222222222222';
const ACCOUNT_RECORD_ID = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const CONTACT_RECORD_ID = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const ARTIFACT_ID = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc';
const USER_REP_A_ID = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd';
const USER_REP_B_ID = 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee';

interface MockPerms {
    CanRead: boolean;
    CanUpdate: boolean;
    CanDelete: boolean;
}

function makeUser(id: string, name: string): UserInfo {
    return {
        ID: id,
        Name: name,
        Email: `${name.toLowerCase().replace(/\s+/g, '.')}@example.test`,
        Type: 'User',
        IsActive: true,
        UserRoles: [],
    } as unknown as UserInfo;
}

function makeEntityInfo(id: string, name: string, permsByUser: Map<string, MockPerms>): EntityInfo {
    const pk = { Name: 'ID', NeedsQuotes: true };
    return {
        ID: id,
        Name: name,
        PrimaryKeys: [pk],
        FirstPrimaryKey: pk,
        GetUserPermisions(user: UserInfo) {
            return permsByUser.get(user.ID) ?? { CanRead: false, CanUpdate: false, CanDelete: false };
        },
    } as unknown as EntityInfo;
}

function makeProvider(
    entities: EntityInfo[],
    visibleRecordsByUserAndEntity: Map<string, Set<string>>,
    artifactsById: Map<string, Record<string, unknown>> = new Map(),
): IMetadataProvider & IRunViewProvider {
    const byId = new Map(entities.map((e) => [e.ID.toLowerCase(), e]));
    const byName = new Map(entities.map((e) => [e.Name, e]));

    return {
        Entities: entities,
        EntityByID(id: string) {
            return byId.get(id.toLowerCase());
        },
        EntityByName(name: string) {
            return byName.get(name);
        },
        async RunView<T>(params: RunViewParams, contextUser?: UserInfo): Promise<RunViewResult<T>> {
            const filter = params.ExtraFilter ?? '';
            const paramValues = Object.values(params.Parameters ?? {}).map((v) => String(v).toLowerCase());
            const matchesId = (id: string): boolean => {
                const lower = id.toLowerCase();
                return filter.toLowerCase().includes(lower) || paramValues.includes(lower);
            };

            if (params.EntityName === 'MJ: Artifacts') {
                const rows = Array.from(artifactsById.values()).filter((a) => matchesId(String(a['ID'] ?? '')));
                return {
                    Success: true,
                    Results: rows as T[],
                    RowCount: rows.length,
                    TotalRowCount: rows.length,
                    ExecutionTime: 1,
                    ErrorMessage: '',
                } as RunViewResult<T>;
            }

            const key = `${contextUser?.ID ?? ''}::${params.EntityName ?? ''}`;
            const visible = visibleRecordsByUserAndEntity.get(key) ?? new Set<string>();
            const results: Record<string, unknown>[] = [];
            for (const recId of visible) {
                if (matchesId(recId)) {
                    results.push({ ID: recId });
                }
            }
            return {
                Success: true,
                Results: results as T[],
                RowCount: results.length,
                TotalRowCount: results.length,
                ExecutionTime: 1,
                ErrorMessage: '',
            } as RunViewResult<T>;
        },
        async RunViews(params: RunViewParams[], contextUser?: UserInfo): Promise<RunViewResult[]> {
            return Promise.all(params.map((p) => this.RunView(p, contextUser)));
        },
    } as unknown as IMetadataProvider & IRunViewProvider;
}

function makeContext(
    provider: IMetadataProvider,
    overrides: Partial<ArtifactDelegateContext> = {},
): ArtifactDelegateContext {
    return {
        ArtifactID: ARTIFACT_ID,
        ArtifactOwnerUserID: USER_REP_A_ID,
        DelegateEntityID: ACCOUNT_ENTITY_ID,
        DelegateEntityName: SALES_ACCOUNT_ENTITY_NAME,
        DelegateRecordID: ACCOUNT_RECORD_ID,
        Provider: provider,
        ...overrides,
    };
}

describe('SalesArtifactPermissionDelegates', () => {
    afterEach(() => {
        vi.restoreAllMocks();
    });

    it('registers Sales Accounts and Sales Contacts delegates via ClassFactory without re-registering Deals', () => {
        LoadSalesCoreEntitiesServer();
        LoadSalesArtifactPermissionDelegates();

        const accountDelegate = MJGlobal.Instance.ClassFactory.CreateInstance<BaseArtifactPermissionDelegate>(
            BaseArtifactPermissionDelegate,
            SALES_ACCOUNT_ENTITY_NAME,
        );
        const contactDelegate = MJGlobal.Instance.ClassFactory.CreateInstance<BaseArtifactPermissionDelegate>(
            BaseArtifactPermissionDelegate,
            SALES_CONTACT_ENTITY_NAME,
        );
        const dealRegistration = MJGlobal.Instance.ClassFactory.GetRegistration(
            BaseArtifactPermissionDelegate,
            'MJ_BizApps_Sales: Deals',
        );

        expect(accountDelegate).toBeInstanceOf(SalesAccountArtifactPermissionDelegate);
        expect(contactDelegate).toBeInstanceOf(SalesContactArtifactPermissionDelegate);
        expect(dealRegistration).toBeNull();
    });

    it('allows Read/Edit/Share/Delete for an authorized Sales Account owner and denies an unauthorized rep', async () => {
        const repA = makeUser(USER_REP_A_ID, 'Rep A');
        const repB = makeUser(USER_REP_B_ID, 'Rep B');
        const perms = new Map<string, MockPerms>([
            [USER_REP_A_ID, { CanRead: true, CanUpdate: true, CanDelete: true }],
            [USER_REP_B_ID, { CanRead: true, CanUpdate: true, CanDelete: true }],
        ]);
        const visible = new Map<string, Set<string>>([
            [`${USER_REP_A_ID}::${SALES_ACCOUNT_ENTITY_NAME}`, new Set([ACCOUNT_RECORD_ID])],
            [`${USER_REP_B_ID}::${SALES_ACCOUNT_ENTITY_NAME}`, new Set()],
        ]);
        const provider = makeProvider([makeEntityInfo(ACCOUNT_ENTITY_ID, SALES_ACCOUNT_ENTITY_NAME, perms)], visible);
        const delegate = new SalesAccountArtifactPermissionDelegate();
        const ctx = makeContext(provider);

        expect(await delegate.CanRead(ctx, repA)).toBe('Allow');
        expect(await delegate.CanEdit(ctx, repA)).toBe('Allow');
        expect(await delegate.CanShare(ctx, repA)).toBe('Allow');
        expect(await delegate.CanDelete(ctx, repA)).toBe('Allow');

        expect(await delegate.CanRead(ctx, repB)).toBe('Deny');
        expect(await delegate.CanEdit(ctx, repB)).toBe('Deny');
        expect(await delegate.CanShare(ctx, repB)).toBe('Deny');
        expect(await delegate.CanDelete(ctx, repB)).toBe('Deny');
    });

    it('resolves delegated permissions through ArtifactPermissionEngine.ResolvePermissions for Accounts and Contacts', async () => {
        LoadSalesCoreEntitiesServer();
        const repA = makeUser(USER_REP_A_ID, 'Rep A');
        const repB = makeUser(USER_REP_B_ID, 'Rep B');
        const perms = new Map<string, MockPerms>([
            [USER_REP_A_ID, { CanRead: true, CanUpdate: true, CanDelete: false }],
            [USER_REP_B_ID, { CanRead: true, CanUpdate: true, CanDelete: false }],
        ]);
        const visible = new Map<string, Set<string>>([
            [`${USER_REP_A_ID}::${SALES_ACCOUNT_ENTITY_NAME}`, new Set([ACCOUNT_RECORD_ID])],
            [`${USER_REP_A_ID}::${SALES_CONTACT_ENTITY_NAME}`, new Set([CONTACT_RECORD_ID])],
        ]);
        const contactArtifactId = 'ffffffff-ffff-4fff-8fff-ffffffffffff';
        const artifacts = new Map<string, Record<string, unknown>>([
            [
                ARTIFACT_ID,
                {
                    ID: ARTIFACT_ID,
                    UserID: USER_REP_A_ID,
                    DelegateEntityID: ACCOUNT_ENTITY_ID,
                    DelegateRecordID: ACCOUNT_RECORD_ID,
                },
            ],
            [
                contactArtifactId,
                {
                    ID: contactArtifactId,
                    UserID: USER_REP_A_ID,
                    DelegateEntityID: CONTACT_ENTITY_ID,
                    DelegateRecordID: CONTACT_RECORD_ID,
                },
            ],
        ]);
        const provider = makeProvider(
            [
                makeEntityInfo(ACCOUNT_ENTITY_ID, SALES_ACCOUNT_ENTITY_NAME, perms),
                makeEntityInfo(CONTACT_ENTITY_ID, SALES_CONTACT_ENTITY_NAME, perms),
            ],
            visible,
            artifacts,
        );

        const acctAllowed = await ArtifactPermissionEngine.Instance.ResolvePermissions(provider, ARTIFACT_ID, repA);
        expect(acctAllowed.CanRead).toBe(true);
        expect(acctAllowed.CanEdit).toBe(true);
        expect(acctAllowed.CanShare).toBe(true);
        expect(acctAllowed.CanDelete).toBe(false);
        expect(acctAllowed.Source).toBe('Delegate');

        const contactAllowed = await ArtifactPermissionEngine.Instance.ResolvePermissions(
            provider,
            contactArtifactId,
            repA,
        );
        expect(contactAllowed.CanRead).toBe(true);
        expect(contactAllowed.CanEdit).toBe(true);
        expect(contactAllowed.CanDelete).toBe(false);
        expect(contactAllowed.Source).toBe('Delegate');

        const acctDenied = await ArtifactPermissionEngine.Instance.ResolvePermissions(provider, ARTIFACT_ID, repB);
        expect(acctDenied.CanRead).toBe(false);
        expect(acctDenied.CanEdit).toBe(false);
        expect(acctDenied.Source).toBe('Denied');
    });

    it('pins the read-only via-Deal-Owner grant semantics: entity-level CanUpdate + visible row grants Read/Edit/Share and denies Delete', async () => {
        const dealOwner = makeUser(USER_REP_B_ID, 'Deal Owner');
        const perms = new Map<string, MockPerms>([
            [USER_REP_B_ID, { CanRead: true, CanUpdate: true, CanDelete: false }],
        ]);
        const visible = new Map<string, Set<string>>([
            [`${USER_REP_B_ID}::${SALES_ACCOUNT_ENTITY_NAME}`, new Set([ACCOUNT_RECORD_ID])],
        ]);
        const provider = makeProvider([makeEntityInfo(ACCOUNT_ENTITY_ID, SALES_ACCOUNT_ENTITY_NAME, perms)], visible);
        const delegate = new SalesAccountArtifactPermissionDelegate();
        const ctx = makeContext(provider, { ArtifactOwnerUserID: USER_REP_A_ID });

        expect(await delegate.CanRead(ctx, dealOwner)).toBe('Allow');
        expect(await delegate.CanEdit(ctx, dealOwner)).toBe('Allow');
        expect(await delegate.CanShare(ctx, dealOwner)).toBe('Allow');
        expect(await delegate.CanDelete(ctx, dealOwner)).toBe('Deny');
    });

    it('denies the artifact creator once they lose access to the host account (isOwner = false)', async () => {
        const creator = makeUser(USER_REP_A_ID, 'Former Account Owner');
        const perms = new Map<string, MockPerms>([
            [USER_REP_A_ID, { CanRead: true, CanUpdate: true, CanDelete: true }],
        ]);
        const visible = new Map<string, Set<string>>([
            [`${USER_REP_A_ID}::${SALES_ACCOUNT_ENTITY_NAME}`, new Set()],
        ]);
        const provider = makeProvider([makeEntityInfo(ACCOUNT_ENTITY_ID, SALES_ACCOUNT_ENTITY_NAME, perms)], visible);
        const delegate = new SalesAccountArtifactPermissionDelegate();
        const ctx = makeContext(provider, { ArtifactOwnerUserID: USER_REP_A_ID });

        expect(await delegate.CanRead(ctx, creator)).toBe('Deny');
        expect(await delegate.CanEdit(ctx, creator)).toBe('Deny');
        expect(await delegate.CanShare(ctx, creator)).toBe('Deny');
        expect(await delegate.CanDelete(ctx, creator)).toBe('Deny');
    });

    it('grants Read only when caller has entity-level CanRead without CanUpdate or CanDelete', async () => {
        const viewer = makeUser(USER_REP_A_ID, 'Read Only Viewer');
        const perms = new Map<string, MockPerms>([
            [USER_REP_A_ID, { CanRead: true, CanUpdate: false, CanDelete: false }],
        ]);
        const visible = new Map<string, Set<string>>([
            [`${USER_REP_A_ID}::${SALES_CONTACT_ENTITY_NAME}`, new Set([CONTACT_RECORD_ID])],
        ]);
        const provider = makeProvider([makeEntityInfo(CONTACT_ENTITY_ID, SALES_CONTACT_ENTITY_NAME, perms)], visible);
        const delegate = new SalesContactArtifactPermissionDelegate();
        const ctx = makeContext(provider, {
            DelegateEntityID: CONTACT_ENTITY_ID,
            DelegateEntityName: SALES_CONTACT_ENTITY_NAME,
            DelegateRecordID: CONTACT_RECORD_ID,
        });

        expect(await delegate.CanRead(ctx, viewer)).toBe('Allow');
        expect(await delegate.CanEdit(ctx, viewer)).toBe('Deny');
        expect(await delegate.CanShare(ctx, viewer)).toBe('Deny');
        expect(await delegate.CanDelete(ctx, viewer)).toBe('Deny');
    });

    it('fails closed on mismatched DelegateEntityName, invalid UUIDs, or fallback errors', async () => {
        const repA = makeUser(USER_REP_A_ID, 'Rep A');
        const perms = new Map<string, MockPerms>([
            [USER_REP_A_ID, { CanRead: true, CanUpdate: true, CanDelete: true }],
        ]);
        const visible = new Map<string, Set<string>>([
            [`${USER_REP_A_ID}::${SALES_ACCOUNT_ENTITY_NAME}`, new Set([ACCOUNT_RECORD_ID])],
            [`${USER_REP_A_ID}::${SALES_CONTACT_ENTITY_NAME}`, new Set([CONTACT_RECORD_ID])],
        ]);
        const provider = makeProvider(
            [
                makeEntityInfo(ACCOUNT_ENTITY_ID, SALES_ACCOUNT_ENTITY_NAME, perms),
                makeEntityInfo(CONTACT_ENTITY_ID, SALES_CONTACT_ENTITY_NAME, perms),
            ],
            visible,
        );
        const accountDelegate = new SalesAccountArtifactPermissionDelegate();

        // Mismatched entity name
        expect(
            await accountDelegate.CanRead(
                makeContext(provider, { DelegateEntityName: SALES_CONTACT_ENTITY_NAME }),
                repA,
            ),
        ).toBe('Deny');

        // Invalid record ID
        expect(
            await accountDelegate.CanRead(makeContext(provider, { DelegateRecordID: 'not-a-uuid' }), repA),
        ).toBe('Deny');

        // Invalid entity ID
        expect(
            await accountDelegate.CanEdit(makeContext(provider, { DelegateEntityID: '' }), repA),
        ).toBe('Deny');

        // Invalid user ID
        expect(
            await accountDelegate.CanRead(makeContext(provider), makeUser('bad-id', 'Bad')),
        ).toBe('Deny');

        // Thrown error from EvaluateDefaultEntityFallback fails closed
        vi.spyOn(ArtifactPermissionEngine.Instance, 'EvaluateDefaultEntityFallback').mockRejectedValueOnce(
            new Error('simulated db error'),
        );
        expect(await accountDelegate.CanEdit(makeContext(provider), repA)).toBe('Deny');
    });
});
