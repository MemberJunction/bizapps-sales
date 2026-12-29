export * from './generated/entity_subclasses';

/**
 * The typed, CLIENT-SAFE contract for every `Sales.*` remote operation, plus the input/output shapes.
 * Exported from here deliberately: the browser must be able to import an operation and call it without
 * pulling the server engine in behind it.
 */
export * from './generated/remote_operations';

/**
 * The shared `Deal` / `DealLine` / `DealPaymentSchedule` subclasses — the rules a form can check
 * without a database, on the entity itself so they run in the browser AND on the server.
 *
 * These replaced `DealDraft` and `Sales.SaveDeal`. A deal now carries `Lines`, `PaymentSchedule` and
 * `Team` as Related Record Collections, so the object graph is the same on both tiers and persists
 * atomically over `MJ.SaveEntityGraph` — which is precisely what the draft and the operation existed
 * to work around. Read `deal-entity.ts`'s header, and
 * `metadata/entity-relationships/README.md` for the collection shapes.
 */
export * from './deal-entity';

/**
 * The shared `DealTeamMember` subclass: a team member is an employee or a person, never both. Runs in
 * the browser and on the server; `DealTeamMemberEntityServer` extends it.
 */
export * from './deal-team-member-entity';

/**
 * The typed seams the close flow calls downstream, plus the stub that stands in while neither sibling
 * is reachable. Read the file header before wiring anything: the blockers are recorded there, and the
 * `IsLive` flag is what tells a caller whether a routing result means "created" or only "planned".
 */
export * from './downstream-seams';

/**
 * The rule deciding which of orders' products a deal line may reference — company, sellable status and
 * availability window. Framework-free so the UI, the integration suite and (later) the close-won handoff
 * all apply the same one.
 */
export * from './product-filter';
export * from './inherited-subscription-type';
export * from './term-start';

/**
 * The close lock's field rule, shared by `DealEntityServer.Save()` and the Explorer Deal form so the
 * form cannot offer a field the server will refuse. Pinned by integration check CD14.
 */
export * from './close-lock';

/**
 * Whether `Deal.Amount` still matches the order it was cached from — shared by the Deal form and the
 * deal hero so the two surfaces cannot answer the same question differently. A comparison of two
 * stored figures, never a computation. See the file header for why it is no longer a timestamp test.
 */
export * from './amount-freshness';

/**
 * Which deal money fields (Amount, MRR, ARR) are copied from the order once the deal has products, and
 * the refusal for typing one then (golive #485). Shared by the Deal form and `DealEntityServer.Save()`.
 */
export * from './order-priced-fields';

/**
 * The refusal a stage event edit or delete gets, shared by `DealStageEventEntityServer` and the Explorer
 * form so both say the same thing (#348).
 */
export * from './stage-event-append-only';

/**
 * Forces the generated entity subclasses to be loaded. Without an explicit
 * import + call, tree-shaking drops the generated entities because they are not
 * directly referenced. Import and call this from the app bootstrap so the
 * @RegisterClass decorators fire and MJ's class factory can resolve them.
 */
export function LoadGeneratedEntities(): void {
}
export * from './discount-conversion.js';

// A deal line's discount as the Price concession orders' confirm gate holds on (golive#305).
export * from './discount-concession.js';

/** Activity vocabulary — shared, because the deal-activity pane needs the codes too. */
export * from './activities/activity-vocabulary.js';

/**
 * Which companies a deal must list: its billing company and every line's company (golive #484).
 * Shared by `DealEntityServer`, which adds the missing ones on save, and the deal form's Companies panel.
 */
export * from './deal-companies.js';

/** Shared bounded reference & taxonomy engine (`BaseSingleton` + `@RegisterForStartup()`). */
export * from './sales-engine-base.js';

/** Open-deal lookup helper for a SalesAccount / SalesContact / Person. */
export * from './open-deals.js';
