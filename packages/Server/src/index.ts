/**
 * BizApps Sales Server Bootstrap
 *
 * Server-side bootstrap package for the BizApps Sales Open App. Ensures the
 * entity subclasses, action subclasses, and GraphQL resolvers are registered
 * with the MJ class factory.
 */

// Import entity and action packages to trigger @RegisterClass decorators
import '@mj-biz-apps/sales-entities';
import '@mj-biz-apps/sales-actions';
import { LoadSalesDealEntities, LoadSalesEngineBase } from '@mj-biz-apps/sales-entities';

// Server-side entity subclasses — MUST come after sales-entities so @RegisterClass auto-increment gives
// these higher priority. This carries DealEntityServer: deal numbering inside the save's transaction and
// the OwnerEmployeeID stamp derived from the team roster. The deal's own child collections are Related
// Record Collections now, so no hand-rolled tree lives here any more. The close lock lands at S4.
import '@mj-biz-apps/sales-core-entities-server';
import {
    LoadDealLockOrderLineVeto,
    LoadDealNotWonConfirmVeto,
    LoadDealOrderLink,
    LoadSalesCoreEntitiesServer,
} from '@mj-biz-apps/sales-core-entities-server';
import { LoadCaptureForecastSnapshotAction } from './custom/forecast-snapshot.action.js';
import { LoadLogActivityAction } from './custom/log-activity.action.js';
import { LoadDetectWonDealsWithUnconfirmedOrdersAction } from './custom/won-deal-order-detector.action.js';
import { LoadRelinkWonDealOrdersToContractsAction } from './custom/contract-order-relink.action.js';
import { LoadLinkDefaultPipelineToCompaniesAction } from './custom/link-default-pipeline.action.js';
import { LoadLapsedCloseDateDigestAgent } from './custom/lapsed-close-date-digest.agent.js';
import { LoadBindMessageToOpenDealAction } from './custom/bind-message-to-open-deal.action.js';
import { LoadSalesRecordDigestProviders } from './custom/record-digest-providers.js';

// Import generated GraphQL resolvers
import './generated/generated.js';

// Import generated class registrations manifest
import { CLASS_REGISTRATIONS } from './generated/class-registrations-manifest.js';

// Re-export for consumers
export { CLASS_REGISTRATIONS } from './generated/class-registrations-manifest.js';

import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = fileURLToPath(new URL('.', import.meta.url));

/**
 * Absolute paths to the resolver files (generated + custom), for use with createMJServer().
 * Globbed rather than listed so a new custom resolver needs no edit here.
 */
export const RESOLVER_PATHS = [
    resolve(__dirname, 'generated/generated.{js,ts}'),
    resolve(__dirname, 'resolvers/*Resolver.{js,ts}'),
];

/**
 * Bootstrap function called by DynamicPackageLoader during MJAPI startup.
 * The static imports above handle all registration; this function is the
 * startupExport entry point named in mj-app.json.
 */
export function LoadBizAppsSalesServer(): void {
    // The SHARED subclasses (DealEntity / DealLineEntity / DealPaymentScheduleEntity) carry the
    // validation rules that must hold on both tiers. Anchored explicitly, and BEFORE the server-only
    // anchor below, because DealEntityServer extends DealEntity — dropping this import would leave the
    // server enforcing nothing but the database's own constraints.
    LoadSalesDealEntities();
    LoadSalesEngineBase();

    // Static imports above ensure the generated classes are registered; this anchors the
    // server-only subclasses against tree-shaking. Load-bearing: without it a bundler is right to drop
    // the imports, ClassFactory then resolves a less-derived Deal class instead of DealEntityServer,
    // and deal numbering plus the owner stamp silently stop applying.
    LoadSalesCoreEntitiesServer();

    /**
     * ANSWER ORDERS' QUESTION ABOUT ORDER LINES (golive#206 item 1).
     *
     * `orders-entities` asks whether a line may be edited and refuses nothing until something
     * registers. This is the app with the stake: a deal that has closed is locked, and the order's
     * lines are what its contract was derived from.
     *
     * The registration itself lives in `sales-core-entities-server`, which is the package that
     * DECLARES `@mj-biz-apps/orders-entities`. This one does not, and resolves it transitively to
     * whatever is published — so reaching for the seam from here compiles only by accident of
     * hoisting, and not at all until orders ships the version carrying it.
     */
    LoadDealLockOrderLineVeto();

    /**
     * And the other direction (bc-aidp-next-golive#323): an order whose deal is NOT Won may not be
     * confirmed. A deal closed Won, reopened, and its order confirmed anyway booked against a deal
     * sitting Open. Same seam shape, same package reasoning as the note above.
     */
    LoadDealNotWonConfirmVeto();

    /**
     * And which deal created an order (bc-aidp-next-golive#320 §5), so orders' review-by-trigger can
     * let a deal order confirm without the review a hand-entered one gets. The seam ships in
     * orders-entities 5.36.0; on an older orders this registers nothing and logs that it did not.
     */
    LoadDealOrderLink();

    LoadCaptureForecastSnapshotAction();
    LoadLogActivityAction();
    LoadDetectWonDealsWithUnconfirmedOrdersAction();
    LoadRelinkWonDealOrdersToContractsAction();
    LoadLinkDefaultPipelineToCompaniesAction();
    LoadLapsedCloseDateDigestAgent();
    LoadBindMessageToOpenDealAction();
    LoadSalesRecordDigestProviders();

    // Referenced so the manifest import is not elided; MJ reads it during registration.
    void CLASS_REGISTRATIONS;
}

export {
    CaptureForecastSnapshotAction,
    LoadCaptureForecastSnapshotAction,
} from './custom/forecast-snapshot.action.js';
export { LogActivityAction, LoadLogActivityAction } from './custom/log-activity.action.js';
export {
    DetectWonDealsWithUnconfirmedOrdersAction,
    LoadDetectWonDealsWithUnconfirmedOrdersAction,
} from './custom/won-deal-order-detector.action.js';
export {
    RelinkWonDealOrdersToContractsAction,
    LoadRelinkWonDealOrdersToContractsAction,
} from './custom/contract-order-relink.action.js';
export {
    LinkDefaultPipelineToCompaniesAction,
    LoadLinkDefaultPipelineToCompaniesAction,
} from './custom/link-default-pipeline.action.js';
export {
    BindMessageToOpenDealAction,
    LoadBindMessageToOpenDealAction,
} from './custom/bind-message-to-open-deal.action.js';
export {
    SALES_DIGEST_OWNER_APP,
    SALES_DIGEST_TYPE_KEYS,
    SALES_DIGEST_PROVIDER_KEYS,
    SanitizeDigestEvidenceText,
    SalesOrgDealsDigestProvider,
    SalesPersonDealsDigestProvider,
    SalesDealBriefingContextDigestProvider,
    CreateSalesRecordDigestProviders,
    RegisterSalesRecordDigestProviders,
    LoadSalesRecordDigestProviders,
    type RecordDigestSourceKindLike,
    type RecordDigestTrustTierLike,
    type RecordDigestIdentityStatusLike,
    type RecordDigestLimitReasonLike,
    type RecordDigestEpochScopeKindLike,
    type RecordDigestBuildLimitsLike,
    type RecordDigestProfileInputLike,
    type RecordDigestTypeSourceLike,
    type RecordDigestTypeLike,
    type RecordDigestEvidenceItemLike,
    type RecordDigestDisambiguationCandidateLike,
    type RecordDigestRevocationDependencyLike,
    type RecordDigestSourceEstimateLike,
    type RecordDigestSourceValidationResultLike,
    type RecordDigestCollectionContextLike,
    type RecordDigestCollectionResultLike,
    type RecordDigestSourceProviderContract,
    type RecordDigestSourceProviderRegistryLike,
} from './custom/record-digest-providers.js';
