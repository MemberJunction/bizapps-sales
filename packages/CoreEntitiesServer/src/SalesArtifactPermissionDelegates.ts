/**
 * @fileoverview Delegated `MJ: Artifacts` permission delegates for BizApps Sales
 * `RecordGrant` host entities (`MJ_BizApps_Sales: Sales Accounts` and
 * `MJ_BizApps_Sales: Sales Contacts`).
 *
 * MJ's governed artifact creation (`ResolveDelegatedRecordPermissions(..., { RequireRegisteredDelegate: true })`)
 * and `MJArtifactEntityServer.Save()` require a registered `BaseArtifactPermissionDelegate`
 * for non-system users whenever an artifact sets `DelegateEntityID` / `DelegateRecordID`.
 *
 * Each concrete delegate extends {@link SalesRecordGrantArtifactPermissionDelegate}, which
 * delegates to `ArtifactPermissionEngine.Instance.EvaluateDefaultEntityFallback(..., isOwner = false)`
 * (entity-level permissions combined with a `RunView` row-visibility check under the caller's
 * `UserInfo` so host `RecordAccessGrant` / RLS rules govern access) and maps the resolved
 * permissions directly to `'Allow'` / `'Deny'` (never `'Defer'`).
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import { LogError, Metadata, type UserInfo } from '@memberjunction/core';
import {
    ArtifactPermissionEngine,
    BaseArtifactPermissionDelegate,
    type ArtifactDelegateContext,
    type DelegatePermissionDecision,
    type ResolvedArtifactPermissions,
} from '@memberjunction/core-entities';
import { RegisterClass } from '@memberjunction/global';

export const SALES_ACCOUNT_ENTITY_NAME = 'MJ_BizApps_Sales: Sales Accounts';
export const SALES_CONTACT_ENTITY_NAME = 'MJ_BizApps_Sales: Sales Contacts';

const GUID_PATTERN = /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/;

/**
 * Shared base for BizApps Sales `RecordGrant`-backed artifact permission delegates.
 *
 * Keeps all host-entity logic generic so any Sales `RecordGrant` entity can register a
 * delegate by supplying only its canonical MJ entity name.
 */
export abstract class SalesRecordGrantArtifactPermissionDelegate extends BaseArtifactPermissionDelegate {
    protected abstract readonly ExpectedEntityName: string;

    private async evaluateHostFallback(
        context: ArtifactDelegateContext,
        user: UserInfo,
    ): Promise<ResolvedArtifactPermissions | null> {
        const userId = user?.ID?.trim();
        const entityId = context?.DelegateEntityID?.trim();
        const recordId = context?.DelegateRecordID?.trim();
        const entityName = context?.DelegateEntityName?.trim();

        if (!userId || !GUID_PATTERN.test(userId)) {
            return null;
        }
        if (!entityId || !GUID_PATTERN.test(entityId)) {
            return null;
        }
        if (!recordId || !GUID_PATTERN.test(recordId)) {
            return null;
        }
        if (entityName !== this.ExpectedEntityName) {
            return null;
        }

        const provider = context.Provider ?? Metadata.Provider;
        if (!provider) {
            return null;
        }

        try {
            return await ArtifactPermissionEngine.Instance.EvaluateDefaultEntityFallback(
                provider,
                entityId,
                recordId,
                user,
                context.ArtifactID ?? '',
                false,
            );
        } catch (err) {
            const detail = err instanceof Error ? err.message : String(err);
            LogError(
                `SalesRecordGrantArtifactPermissionDelegate(${this.ExpectedEntityName}): failed evaluating permissions for record '${recordId}', user '${userId}': ${detail}`,
            );
            return null;
        }
    }

    public override async CanRead(
        context: ArtifactDelegateContext,
        user: UserInfo,
    ): Promise<DelegatePermissionDecision> {
        const resolved = await this.evaluateHostFallback(context, user);
        return resolved?.CanRead ? 'Allow' : 'Deny';
    }

    public override async CanEdit(
        context: ArtifactDelegateContext,
        user: UserInfo,
    ): Promise<DelegatePermissionDecision> {
        const resolved = await this.evaluateHostFallback(context, user);
        return resolved?.CanEdit ? 'Allow' : 'Deny';
    }

    public override async CanDelete(
        context: ArtifactDelegateContext,
        user: UserInfo,
    ): Promise<DelegatePermissionDecision> {
        const resolved = await this.evaluateHostFallback(context, user);
        return resolved?.CanDelete ? 'Allow' : 'Deny';
    }

    public override async CanShare(
        context: ArtifactDelegateContext,
        user: UserInfo,
    ): Promise<DelegatePermissionDecision> {
        const resolved = await this.evaluateHostFallback(context, user);
        return resolved?.CanShare ? 'Allow' : 'Deny';
    }
}

@RegisterClass(BaseArtifactPermissionDelegate, SALES_ACCOUNT_ENTITY_NAME)
export class SalesAccountArtifactPermissionDelegate extends SalesRecordGrantArtifactPermissionDelegate {
    protected override readonly ExpectedEntityName = SALES_ACCOUNT_ENTITY_NAME;
}

@RegisterClass(BaseArtifactPermissionDelegate, SALES_CONTACT_ENTITY_NAME)
export class SalesContactArtifactPermissionDelegate extends SalesRecordGrantArtifactPermissionDelegate {
    protected override readonly ExpectedEntityName = SALES_CONTACT_ENTITY_NAME;
}

/**
 * Tree-shaking retention anchor for the Sales artifact permission delegates.
 */
export function LoadSalesArtifactPermissionDelegates(): void {
    const anchors: ReadonlyArray<abstract new (...args: never[]) => object> = [
        SalesAccountArtifactPermissionDelegate,
        SalesContactArtifactPermissionDelegate,
    ];
    if (anchors.length === 0) {
        throw new Error('LoadSalesArtifactPermissionDelegates: registration anchors were tree-shaken away.');
    }
}
