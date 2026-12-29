/**
 * @fileoverview The user Sales' order vetoes read Deals as.
 *
 * Orders asks Sales, through its confirm and line-edit seams, whether a deal stands in the way. Those
 * reads ran as the caller, and a caller who may confirm orders but cannot read Deals (an Orders-only
 * finance role) got a failed read, which the seam turns into a refusal. Every confirm on that host was
 * refused, including orders no deal points at (#423).
 *
 * The question is not the caller's to answer: it is a rule enforced on the server, the same for every
 * caller, so it reads as the system user. The caller is the fallback only when the user cache holds no
 * system user (a host still starting, or a unit test), which keeps the old behaviour there.
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import { Metadata, RunView, type IRunViewProvider, type UserInfo } from '@memberjunction/core';
import { UserCache } from '@memberjunction/generic-database-provider';

/**
 * The caller's provider, as an Orders seam context may carry it.
 *
 * A veto's read has to run on the caller's connection when the caller holds a transaction: on any
 * other connection it waits on that transaction's uncommitted rows (READ_COMMITTED_SNAPSHOT is off in
 * production) until the request times out. Orders adds `Provider` to its seam contexts for that; the
 * orders-entities releases before it do not have the field. Declared here rather than read from
 * Orders' types so this compiles against either, and optional so a context without it means what it
 * always meant: read on the default provider.
 */
export interface SeamCallerProvider {
    Provider?: IRunViewProvider | null;
}

/** A `RunView` on the provider the seam passed, or on the default provider when it passed none. */
export function VetoRunView(context: SeamCallerProvider): RunView {
    return new RunView(context.Provider ?? undefined);
}

/** The system user when the cache has one, else the caller. */
export function VetoReader(contextUser: UserInfo | null | undefined): UserInfo | undefined {
    let system: UserInfo | undefined;
    try {
        system = UserCache.Instance.GetSystemUser() ?? undefined;
    } catch {
        system = undefined;
    }
    return system ?? contextUser ?? undefined;
}

/**
 * Whether the caller may read Deals. The vetoes read as the system user, so a refusal shown to a caller
 * without that grant must not carry what the read found, such as a deal number. No caller (a system
 * context) counts as able to read; an entity or permission that cannot be resolved counts as not.
 */
export function CallerCanReadDeals(contextUser: UserInfo | null | undefined): boolean {
    if (!contextUser) return true;
    try {
        return new Metadata().EntityByName('MJ_BizApps_Sales: Deals')?.GetUserPermisions(contextUser)?.CanRead === true;
    } catch {
        return false;
    }
}
