/**
 * BizApps Sales — server-only entity subclasses.
 *
 * This package is where the app's rules that NEED A DATABASE get enforced, and they are a `Save()`
 * override rather than a UI concern, so that an Action, an agent or a raw `BaseEntity.Save()` all hit
 * the same wall.
 *
 * WHAT IS HERE NOW:
 *   - `DealEntityServer` — `DealNumber` assignment from a locked counter row inside the save's
 *     transaction, and the `Deal.OwnerEmployeeID` stamp DERIVED from the `DealTeamMember` carrying the
 *     owner role (§5.1) rather than a field anyone sets by hand.
 *
 * WHAT USED TO BE HERE AND IS NOW THE FRAMEWORK'S JOB. `DealEntityServer` used to hand-roll the whole
 * deal tree — transient `Lines` / `PaymentSchedule` arrays, a deletion queue, a re-sequencer and an
 * explicit transaction — and `SaveDealOperation` (`Sales.SaveDeal`) existed solely so a browser could
 * reach it, by rehydrating a `DealDraft` payload into that tree server-side.
 *
 * **Related Record Collections replaced both.** `Deal` declares `Lines`, `PaymentSchedule` and `Team`
 * in metadata; CodeGen puts typed collections on the generated entity; the same graph therefore exists
 * in the browser, travels over `MJ.SaveEntityGraph`, and persists through `EntitySavePlan` inside one
 * transaction. Header-before-children and deletions-before-inserts are the framework's orderings now,
 * which is right — they are inherent to the problem rather than specific to this app. See
 * `metadata/entity-relationships/README.md`.
 *
 * The form-shaped rules live on `DealEntity` in `sales-entities`, which `DealEntityServer` extends, so
 * they run on both tiers.
 *
 * WHAT WAS "STILL TO COME" HERE AND IS NOT ANY MORE. All three items this list carried have been
 * settled, two by shipping and one by deletion, and the list had gone on describing them as pending:
 *   - The CLOSE LOCK (L-17, master plan §7.3) is IN `DealEntityServer` — `checkCloseLock()`, and it
 *     covers the child COLLECTIONS as well as the header (`docs/DECISIONS.md` D-CF6), which the original
 *     lock could not have done because the collections did not exist when it was written. `close-deal`'s
 *     CD-series pins it, and `Sales.ReopenDeal` is the only sanctioned exit — now with five refusals,
 *     the fifth being a booked order (DN-20, CD24).
 *   - `DealStageEvent` APPENDS on transition, stamping `AmountAtTransition` and
 *     `ProbabilityAtTransition`, through the single writer `appendStageEvent`. It does land inside the
 *     graph's transaction, which is what the note on `Save()` is about.
 *   - `DealLineEntityServer` WILL NEVER EXIST. `DealLine` was retired with its table — see
 *     `deal-entity.ts:405` — so there are no `Resolved*` columns on a deal line to accept from a
 *     `PreviewOrder` response, and nothing is missing at the entity level. Sales still never computes
 *     money; the rule simply lives on the order rather than on a deal line.
 *
 * Kept as a record rather than deleted, because a "still to come" list that quietly loses an entry reads
 * the same as one that never had it, and two of these were load-bearing rules. The drift gate does not
 * scan this file, which is how the list stayed wrong through the work that settled it.
 */
export * from './DealEntityServer.js';
export * from './DealTeamMemberEntityServer.js';
export * from './team-role-rules.js';
export * from './DealPaymentScheduleEntityServer.js';
export * from './deal-order-schedule-check.js';
export * from './deal-delete.js';
export * from './PipelineStageEntityServer.js';
export * from './PipelineEntityServer.js';
export * from './DealStageEventEntityServer.js';
export * from './DealDigestRecipientEntityServer.js';
export * from './digest/recipients.js';
/** The digest's public surface: the run and its option and result types. The query, sender and render modules stay internal. */
export { RunLapsedCloseDateDigest, type DigestRunOptions, type DigestRunResult, type RenderedEmail } from './digest/run.js';
export * from './CloseDealOperation.js';

/** `Sales.RecordDiscountConcession`: a deal line's raised discount, recorded where orders' rules run (golive#340). */
export * from './RecordDiscountConcessionOperation.js';

/**
 * The REAL orders handoff. Selected automatically when orders' entities are registered; see
 * `resolveSeam` in CloseDealOperation. Exported so a test can install it deliberately.
 */
export * from './orders-availability.js';

/** The REAL contracts handoff — selected automatically when contracts' entities are registered. */
export * from './LiveContractsSeam.js';
export * from './ContractOrderRelink.js';
export * from './transient-retry.js';

/**
 * The finance tasks a won deal raises (S-US2 #34, S-US3 #35).
 *
 * WIRED INTO THE CLOSE as of the closewon-tasks merge -- the comment here said "not called from the
 * close yet, exported so the wiring, when it lands, is an import rather than a move". It landed.
 * `CloseDealOperation` calls this, and its non-fatal warnings share the close's `Issues` array with the
 * order-status writer, tasks first (see the ordering note there).
 */
export * from './CloseWonTaskService.js';

/**
 * ACTIVITIES (S-US9 #119, S-US10 #120).
 *
 * Manual logging and the deal timeline stay here. Ingest is Common's ActivitySyncEngine.
 * Sales' remaining half is `Sales.DealLinker`, invoked in-stream when Common writes.
 */
/**
 * THE VOCABULARY MOVED TO `sales-entities`, and is re-exported here so no consumer changed.
 *
 * It had to move for the deal-activity pane to reach it: an Angular package must not import a SERVER
 * package, and the pane needs the `ActivityTypeCode` values for its own type list. The module is pure
 * union types and string constants -- no provider, no entity, nothing server-only -- so `Entities` is
 * where it always belonged.
 *
 * Re-exported rather than repointed at every call site because `sales-core-entities-server` is the
 * public surface the checks and the operations import from, and moving a file should not be a breaking
 * change for them.
 */
export * from '@mj-biz-apps/sales-entities';
export * from './activities/ActivityWriterService.js';
export * from './activities/ActivityReader.js';
export * from './activities/DealMatcher.js';
export * from './activities/DealLinkerExtension.js';
export * from './activities/OwnedAccountsConsentSource.js';
export {
    ActivitySyncEngine,
    FixtureActivitySyncProvider,
    IdentityResolver,
    LIVE_GRAPH_REFUSAL,
    MSGraphActivitySyncProvider,
    MSGraphCalendarSyncProvider,
} from '@mj-biz-apps/common-activity-sync';
export type {
    IdentityResolution,
    ItemParticipant,
    NormalizedItem,
} from '@mj-biz-apps/common-activity-sync';

/**
 * FORECAST SNAPSHOTS (#40). A seam, a factory whose default reads nothing, and an Action a
 * scheduled job calls.
 */
export * from './DealLockOrderLineVeto.js';
export * from './DealNotWonConfirmVeto.js';
export * from './DealOrderLink.js';
export * from './forecast/ForecastSource.js';
export * from './forecast/FixtureForecastSource.js';
export * from './forecast/QueryForecastSource.js';
export * from './forecast/ForecastSnapshotJob.js';

/**
 * FINANCE EXCEPTIONS (golive #279). Accounting's operations reached by name, and the nightly
 * won-deal detector (type 3) the `Sales.DetectWonDealsWithUnconfirmedOrders` Action calls.
 */
export * from './finance-exceptions/FinanceExceptionBridge.js';
export * from './finance-exceptions/WonDealOrderDetector.js';

/**
 * PER-COMPANY PIPELINES (#327). Links the default pipeline to every company that has no link to it;
 * the `Sales.LinkDefaultPipelineToCompanies` Action calls it.
 */
export * from './pipelines/LinkDefaultPipeline.js';
export * from './SalesArtifactPermissionDelegates.js';

/**
 * OFFBOARDING (golive #297). What a departed user holds in sales and moving it to a successor; the
 * `Sales.ListOffboardingHoldings` and `Sales.ReassignOffboardingHoldings` Actions call these.
 */
export * from './offboarding/OffboardingHoldings.js';

import { LoadActivitySyncEngine } from '@mj-biz-apps/common-activity-sync';
import { DealEntityServer } from './DealEntityServer.js';
import { DealTeamMemberEntityServer } from './DealTeamMemberEntityServer.js';
import { DealPaymentScheduleEntityServer } from './DealPaymentScheduleEntityServer.js';
import { PipelineStageEntityServer } from './PipelineStageEntityServer.js';
import { PipelineEntityServer } from './PipelineEntityServer.js';
import { DealStageEventEntityServer } from './DealStageEventEntityServer.js';
import { DealDigestRecipientEntityServer } from './DealDigestRecipientEntityServer.js';
import { CloseDealOperation, ReopenDealOperation } from './CloseDealOperation.js';
import { RecordDiscountConcessionOperation } from './RecordDiscountConcessionOperation.js';
import { DealLinkerExtension } from './activities/DealLinkerExtension.js';
import { OwnedAccountsConsentSource } from './activities/OwnedAccountsConsentSource.js';
import {
    LoadSalesArtifactPermissionDelegates,
    SalesAccountArtifactPermissionDelegate,
    SalesContactArtifactPermissionDelegate,
} from './SalesArtifactPermissionDelegates.js';

/**
 * Anchor for the server-side entity subclasses, called from the sales-server bootstrap.
 *
 * THIS FUNCTION LOOKS POINTLESS AND IS NOT. `@RegisterClass` registration is a side effect of the
 * module being imported, and nothing in this package is referenced directly by name from the server —
 * so a bundler is entirely correct to tree-shake the imports away, at which point `ClassFactory`
 * silently resolves a less-derived `Deal` class instead of `DealEntityServer` and every rule in it
 * quietly stops applying. Touching the symbols here is what keeps the imports alive.
 */
export function LoadSalesCoreEntitiesServer(): void {
    LoadActivitySyncEngine();
    LoadSalesArtifactPermissionDelegates();
    // Reference each registered class so the imports cannot be elided.
    const anchors: ReadonlyArray<abstract new (...args: never[]) => object> = [DealEntityServer, DealTeamMemberEntityServer, DealPaymentScheduleEntityServer, PipelineStageEntityServer, PipelineEntityServer, DealStageEventEntityServer, DealDigestRecipientEntityServer, CloseDealOperation, ReopenDealOperation, RecordDiscountConcessionOperation, DealLinkerExtension, OwnedAccountsConsentSource, SalesAccountArtifactPermissionDelegate, SalesContactArtifactPermissionDelegate];
    if (anchors.length === 0) {
        throw new Error('LoadSalesCoreEntitiesServer: registration anchors were tree-shaken away.');
    }
}
