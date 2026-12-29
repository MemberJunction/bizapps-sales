try { require('dotenv').config({ quiet: true }); } catch {}

/** @type {import('@memberjunction/config').MJConfig} */
module.exports = {
  /**
   * Database connection for the CLI tools that DON'T go through MJServer's config merging —
   * `mj test` and `mj sync` read these keys directly and fail with "Database configuration
   * missing" without them. Values come from .env, which stays the single place credentials live.
   */
  dbHost: process.env.DB_HOST || 'localhost',
  dbPort: process.env.DB_PORT ? parseInt(process.env.DB_PORT, 10) : 1433,
  dbDatabase: process.env.DB_DATABASE,
  dbUsername: process.env.DB_USERNAME,
  dbPassword: process.env.DB_PASSWORD,
  dbTrustServerCertificate:
    process.env.DB_TRUST_SERVER_CERTIFICATE === '1' || process.env.DB_TRUST_SERVER_CERTIFICATE === 'true',
  coreSchema: process.env.MJ_CORE_SCHEMA || '__mj',

  /**
   * MemberJunction CodeGen + server configuration for BizApps Sales.
   *
   * Minimal-distribution style: most settings come from package defaults
   * (@memberjunction/codegen-lib DEFAULT_CODEGEN_CONFIG, @memberjunction/server
   * DEFAULT_SERVER_CONFIG). Only deployment-specific settings live here.
   * Database/auth come from .env.
   */

  // ============================================================================
  // DEPLOYMENT-SPECIFIC CONFIGURATION (Required)
  // ============================================================================

  /**
   * Single-package (string) form: CodeGen generates THIS app's entity subclasses
   * into packages/Entities and everything imports them as
   * '@mj-biz-apps/sales-entities'.
   *
   * We intentionally do NOT use the schema->package MAP form that `mj app install`
   * writes. The map treats every listed schema as "external, skip local
   * generation" (CodeGenLib getExternalEntitySchemas), which is for pure OpenApp
   * consumers. This repo is the app under DEVELOPMENT: it generates the
   * __mj_BizAppsSales schema locally and pulls its dependencies (common, and later
   * orders/contracts) from their installed npm packages / soft UUID refs. Those
   * dependency schemas are kept out of CodeGen via excludeSchemas below.
   */
  entityPackageName: '@mj-biz-apps/sales-entities',

  /**
   * Additional schema info CodeGen can't infer from the DB. Declares the IsA
   * (Table-Per-Type) inheritance pairs (SalesAccount IS-A Organization,
   * SalesContact IS-A Person) so CodeGen sets Entity.ParentID, mirrors parent
   * fields as virtual fields on the child, and JOINs the parent in the child's
   * base view.
   */
  additionalSchemaInfo: 'codegen-schema-info.json',

  /**
   * Output paths for code generation (specific to this repo's layout).
   */
  output: [
    { type: 'SQL', directory: './SQL Scripts/generated', appendOutputCode: true },
    {
      type: 'Angular',
      directory: './packages/Angular/src/lib/generated',
      options: [{ name: 'maxComponentsPerModule', value: 20 }],
    },
    { type: 'GraphQLServer', directory: './packages/Server/src/generated' },
    { type: 'ActionSubclasses', directory: './packages/Actions/src/generated' },
    { type: 'EntitySubclasses', directory: './packages/Entities/src/generated' },
    /**
     * Remote operations — the typed, browser-safe CONTRACT for every Sales.* call,
     * emitted from the rows in metadata/remote-operations/. It lands in the Entities
     * package deliberately: the client must be able to import the operation and its
     * input/output types WITHOUT pulling the server engine in behind it.
     *
     * KNOWN NOISE, and the same noise orders documents. Remote operations carry no
     * schema, so CodeGen has no core/non-core partition for them the way it does for
     * entities (which key on SchemaName). Every configured target therefore receives
     * the FULL operation set, so this file also picks up MJ's own core operations.
     * Harmless here: they are all GenerationType=Manual, which emits an unregistered
     * type shell — dead exported interfaces, no `@RegisterClass`, no runtime effect
     * and no duplicate ClassFactory registration. Upstream names a per-operation
     * core/non-core marker as the open decision that would remove it.
     */
    { type: 'RemoteOperations', directory: './packages/Entities/src/generated' },
    { type: 'DBSchemaJSON', directory: './Schema Files' },
  ],

  /**
   * Build commands to run after code generation. Left EMPTY for the initial
   * scaffold: the first CodeGen run only needs to generate + persist entity
   * metadata. Package builds are run explicitly via `pnpm run build` once the
   * generated code exists.
   */
  commands: [],

  // ============================================================================
  // CodeGen Overrides
  // ============================================================================

  /**
   * Canonical CodeGen mode (#436): AI advanced generation is OFF so generated
   * output is deterministic across machines without an LLM API key. Both the
   * master switch and the feature allow-list are emptied so a local `.mjrc.cjs`
   * overlay that sets `enableAdvancedGeneration: true` still runs zero AI steps.
   * Any check-constraint validators or custom form groupings are authored
   * explicitly in entity subclasses and `metadata/entity-fields/`.
   */
  advancedGeneration: {
    enableAdvancedGeneration: false,
    features: [],
  },

  newEntityDefaults: {
    NameRulesBySchema: [
      { SchemaName: '${mj_core_schema}', EntityNamePrefix: 'MJ: ' },
      // BizApps family convention (matches published bizapps-common /
      // bizapps-accounting / bizapps-orders). Prefixes this app's entities so
      // their MJ entity names are globally unambiguous, e.g.
      // 'MJ_BizApps_Sales: Deals'.
      { SchemaName: '__mj_BizAppsSales', EntityNamePrefix: 'MJ_BizApps_Sales: ', EntityNameSuffix: '' },
    ],
  },

  /**
   * Allow-list: CodeGen this app's schema only. Unnamed schemas — core, UP deps,
   * siblings, never-seen client schemas — are excluded. Do not photograph
   * consumers into this list. Common/orders/contracts stay out of generation
   * because they are not named here; their entity classes come from npm.
   */
  includeSchemas: ['__mj_BizAppsSales'],
  excludeSchemas: [],
  /**
   * Schema → npm for peer entity classes this emit does NOT generate.
   * Core (__mj) always comes from @memberjunction/core-entities.
   */
  entityImportPackages: {
    '__mj_BizAppsCommon': '@mj-biz-apps/common-entities',
    '__mj_BizAppsTasks': '@mj-biz-apps/tasks-entities',
    '__mj_BizAppsAccounting': '@mj-biz-apps/accounting-entities',
    '__mj_BizAppsOrders': '@mj-biz-apps/orders-entities',
  },

  /**
   * Integration testing. `mj test` loads these modules before resolving a
   * `MJ: Tests` record's check bundles, which is the extension seam MJ's testing
   * framework exposes for external adopters. Our package registers its bundles on
   * `IntegrationCheckRegistry` as an import side effect.
   *
   * NOTE the module must be resolvable from the CLI's location — run the WORKSPACE
   * cli (`./node_modules/.bin/mj`), never a globally installed one, which ships its
   * own published testing packages and cannot see this private package.
   *
   * REMINDER: RUN_MUTATION_TESTS=1 is mandatory or the suites run ZERO checks and
   * pass vacuously.
   */
  testing: {
    checkModules: ['@mj-biz-apps/sales-integration-tests'],
  },

  SQLOutput: {
    enabled: true,
    folderPath: './migrations/codegen/',
    appendToFile: false,
    convertCoreSchemaToFlywayMigrationFile: true,
    // Leave out the reconcilers CodeGen runs on every pass (field prunes, schema
    // syncs, column widths), matching MJ's default and the sibling apps. Captured,
    // they ran schema-wide in shipped migrations and pruned fields of entities the
    // migration never touched (#345). A migration that alters an existing column
    // adds its own scoped field sync instead; see CLAUDE.md "Migrations".
    omitRecurringScriptsFromLog: true,
    schemaPlaceholders: [
      // Order matters: the more-specific schema must come first because
      // substitution runs sequentially with a greedy regex. If '__mj' were
      // first it would also match the '__mj' prefix of '__mj_BizAppsSales'.
      { schema: '__mj_BizAppsSales', placeholder: '${flyway:defaultSchema}' },
      { schema: '__mj', placeholder: '${mjSchema}' },
    ],
  },
};
