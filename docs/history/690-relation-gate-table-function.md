# #690: MJ 6.3's relation gate refused three Sales queries that read a table function

Investigation notes for bizapps-sales#690, kept as the record of what was measured and what was not.

## The bug

On MJ 6.3.0-edge.4, `Sales: Deal Roster`, `Sales: Dashboard Summary` and
`Sales: Won Deals With Unconfirmed Orders` were refused for every user who is neither Owner nor
System: "Query '…' does not exist or you do not have permission to run it". Sales > Dashboard showed
"figures unavailable" and Sales > Board "The deals could not be loaded".

## Root cause

MJ 6.3 added a relation gate for saved queries (MemberJunction/MJ#7624).
`GenericDatabaseProvider.findUnrecognizedRelationError` calls
`ClientClauseScreen.ResolveStatementEntities` on the rendered SQL. Every non-CTE relation in FROM or
JOIN must resolve to a registered entity's base view, alternate view or base table. A relation with
no table name (a table function) is refused unless it is an unqualified built-in from
`ARGUMENT_ONLY_TABLE_FUNCTIONS` (`string_split`, `openjson`, …). Read in MJ `origin/next`,
`packages/GenericDatabaseProvider/src/clientClauseScreen.ts` (`ResolveStatementEntities`), and
`GenericDatabaseProvider.ts` (`findUnrecognizedRelationError`).

The three queries joined `CROSS JOIN [__mj_BizAppsCommon].[fnBusinessToday]() AS bt` for "today"
on the business day (bc-aidp-next-golive#168). That is a schema-qualified table function, so the
gate refused them.

A scalar function call in SELECT or WHERE is not a relation, so the gate does not screen it. The
four queries that call `fnBusinessDayOf()` (`deal-cycle-time`, `slippage`,
`stage-conversion-and-dwell`, `forecast-history`) pass.

## Evidence

- Reproduced with the published gate (`@memberjunction/generic-database-provider@6.3.0-edge.4`), on
  all 23 query files, each rendered the way `QueryParameterProcessor` renders it: exactly these three
  are refused, each with "query may read only registered entities, not the table function
  '__mj_BizAppsCommon.fnBusinessToday'". The other 20 pass.
- The same gate on three candidate shapes: the inline scalar, a CTE and a one-row derived table all
  pass. The table function is refused.

## The fix

`CROSS JOIN (SELECT [__mj_BizAppsCommon].[fnBusinessDayOf](SYSDATETIMEOFFSET()) AS Today) AS bt`.
Every `bt.Today` reference stays as it was.

- **Same day.** `fnBusinessDayOf(@At)` is `CAST(@At AT TIME ZONE bt.SqlZone AS date) FROM
  fnBusinessToday() bt`, and `fnBusinessToday().Today` is `CAST(SYSDATETIMEOFFSET() AT TIME ZONE
  SqlZone AS date)` (bizapps-common migrations `V202609160900` and `V202610062305`). Same zone, same
  instant, same day.
- **Reused, not invented.** bizapps-common fixed the same refusal in
  `metadata/queries/SQL/directory-people-per-day.sql` (common#542) with this exact derived table.
- **Cost.** `fnBusinessDayOf` is a scalar UDF that SQL Server cannot inline, so a statement that
  calls it runs serially. `won-deals-order-not-confirmed` already called it per row. The roster and
  the summary now call it once, in the one-row derived table. This has not been measured on a large
  data set.
- **Parser.** MJ's SQL parser still reads the same columns from all three queries
  (`query-parses-with-mj-parser.test.ts`), so the recorded Query Fields do not change. Its table pins
  changed only for the two queries moved to `vwDeals` (below).

## Why nothing caught it

- `test-harnesses/integration.mjs` runs every check as the Owner user, and the gate exempts Owner
  and System. Every integration check that ran these queries ran them past the gate.
- `query-business-today.test.ts` pinned the `CROSS JOIN fnBusinessToday()` shape as correct.
- aidp-next's local sign-in user (`scripts/dev/sql/dev-user.sql`) is created as Owner, so a local
  Explorer session never meets the gate either.
- The gate runs only when the server has registered a protected entity
  (`hasAnyRunQueryProtectedEntityRegistered`, for example `MJ: Record Changes`). MJAPI does that at
  startup; a script that builds a bare SQL Server provider does not. Measured on 2026-12-13: through
  a bare provider, a non-Owner user ran all three unfixed queries without a refusal. Only a run
  through MJAPI shows the bug.

## The missing check, now added

`packages/CoreEntitiesServer/src/__tests__/saved-queries-pass-relation-gate.test.ts` runs every file
in `metadata/queries/SQL/` through MJ's own `ClientClauseScreen.ResolveStatementEntities`, rendered
with no parameters and with every parameter set. A future query that reads a table function or
another row source the gate cannot identify fails CI. An MJ upgrade that tightens the gate fails it
first.

**Limit.** The test registers every named relation it finds, because whether a view is registered
as an entity is a fact of the host database. A query that reads an unregistered view passes this
test and is still refused on a host. Only a run as a non-Owner user finds that.

## Spread

- bizapps-sales: only the three queries. Raw-SQL uses of `fnBusinessToday()` in
  `scripts/seed-demo-data.sh`, `scripts/capture-forecast-snapshot.sql` and the test harnesses run
  through `sqlcmd`, not through MJ's RunQuery, so the gate does not see them.
- bizapps-orders: `party-order-lifetime.sql` and `party-orders-overview.sql` have the same join.
  Tracked in MemberJunction/bizapps-orders#1225.
- bizapps-common: already fixed (`directory-people-per-day.sql`).
- bizapps-contracts, accounting, tasks, forms: no `fnBusinessToday` in `metadata/`.
- MJ itself: nine AI queries read the unregistered `vwAIUsageFacts`. That is MJ#7624's other half,
  out of this repo's reach.

## Found in the live smoke test (2026-12-13)

Run on a throwaway database (`aidp_local_sales690`, aidp-next stage `f4bd8bf9`, MJ 6.3.0-edge.4)
through MJAPI and Explorer, signed in as a non-Owner user with the Sales User and UI roles and linked
to an employee who holds grants on 3 of the 8 deals.

### Fixed in this change

- **"Stalled in stage" was always 0.** `DealWorkspaceService.LoadStageEntries` filtered stage events
  with a subquery over `vwDeals`. MJ 6.3's ExtraFilter screen refuses a subquery over an entity that
  is row-filtered for the caller (`ClientClauseScreen.AssertUnscopedRead`), and the section only
  logged the failure. It now reads the open deals, then their events by ID in chunks of 500, and
  throws on a failed or truncated read. Live: the count is 1, the expected deal.
- **The Product company filter on the deal lists** was a subquery over Order Lines, refused the same
  way. The deal IDs now come from `Sales: Deal Roster` with `ProductCompanyIDs`, and the lists filter
  Deals on them. Live as Sales User + UI + Account Director: one deal with a Blue Cypress line, and
  the filter lists exactly that deal with no console error.
- **Two queries read the `Deal` base table** (`dashboard-summary`, `stage-conversion-and-dwell`).
  With Deals put under native row-level security by host config
  (`rlsEnforcement.entityOverrides`), MJ refused Dashboard Summary for every caller: "caller SQL may
  not reference __mj_BizAppsSales.Deal". Both now read `vwDeals`. Live: the Dashboard loads with 0
  errors.

### Not fixed here

- **Saved queries ignore record access (open, MemberJunction/MJ#7528 §8).** A saved query gets no row
  filter. A rep whose Deals RunView returns 3 deals sees all 5 open deals on the Board and every deal
  in the dashboard figures; All deals (a RunView) shows only the 3. The leak is older than this change
  (Forecast by Owner, Win Rate and the contact lookup leaked before it); this change makes the Board
  and Dashboard reachable, so it shows there too. A filter in the query's own SQL is not possible: the
  gate refuses `__mj.vwUserEffectivePrincipals`, which the record-access filters need. Putting Deals
  under native row-level security (host config) closes it for Deals: live, a rep with no grants then
  sees an empty Board. Occurrence posted on MJ#7528.
- **14 of the 23 queries still read row-filtered base tables** (accounts, contacts, team members,
  stage events, forecast snapshots, order lines), the two moved to `vwDeals` among them. They work today and would be refused once a host puts
  those entities under native row-level security. Some cannot simply move to the view: the
  "promotable" party lookups and the "has lines" checks would give wrong answers through a filtered
  view.

### Review round 1 (PR 691, 2026-12-13)

The review blocked the PR: once the three queries pass the gate, MJ runs them for every user, and a
saved query gets no row filter, so a rep would read every deal through the Board and the dashboard
figures. The choice made (option (a), as bizapps-orders#1227 did):

- **The three queries carry `MJ: Query Permissions` for Developer and Integration only.** Those are
  the only roles that read every entity the queries touch unfiltered: on the smoke host, Order Lines
  and Order Headers are filtered for every other role that reads them, and Sales Admin has no read
  of either, so it is left out too.
- **A rep gets a plain reason, not MJ's refusal.** `DealWorkspaceService` checks the role list first
  (`assertCallerCanRun`, MJ's `UserHasRunPermissions`) and throws "The Board and dashboard figures
  are not available for your roles yet (bizapps-sales#692)", or the Product company version.
  - The first version read `Metadata.Queries`. The unit tests passed, but the live run showed the
    list is empty on MJ 6.3 ("query metadata is not loaded into the metadata object. Use
    QueryEngine"), so the check never ran. It now reads `QueryEngine`.
- **`saved-queries-respect-record-access.test.ts`** fails any query that reads a filtered entity
  without such a role list. All 23 queries read one; the 20 that shipped that way are listed and
  tracked in bizapps-sales#692.
- **The relation-gate test now checks against real registrations**: this app's entities from its
  migrations plus a listed set of other apps' entities (each checked on the smoke host). Pointing
  `deal-roster.sql` at `vwDealsGenerated` now fails it.
- **The Product company `IN` list stays unchunked.** MJ sets no length cap on ExtraFilter, and
  splitting it into OR'd `IN` lists would not make it shorter. Since the roster is now Developer and
  Integration only, the lookup runs only for them; the filtered-user design is #692.

Live, on the smoke host (`mj sync push` refused as `dbo` while RLS policies are active, so the six
permission rows were inserted with the IDs in `metadata/queries/`, then MJAPI was restarted):

| As | Check | Result |
|---|---|---|
| Sales User + UI (grants on 4 of 8 deals) | Dashboard | "The Board and dashboard figures are not available for your roles yet (bizapps-sales#692)"; figures read "figures unavailable"; the roster is not sent |
| Same | Board | "The deals could not be loaded." with the same reason |
| Same | All deals + Product company | "The deal list could not be loaded." with the Product company reason, and Retry |
| Same, 390 px | All deals, no filter | 4 records, the 4 granted deals; lays out correctly |
| Sales User + UI + Developer | Dashboard, Board, Product company | load with 0 console errors; the filter lists 1 record, the right deal |

### Seen, outside this change

- The aidp-next baseline creates `DealSequence`, `OrderSequence`, `PaymentSequence` and
  `SubscriptionSequence` without their `(1, 1)` rows, so no deal can be created on a database built
  from it. Not checked on stage.
- A user with only Sales User + UI cannot create a deal: the UI role has no create on Order Headers,
  and the deal's order is created as the caller.
- After a new deal is put in edit mode, "What's being sold" rendered empty. Not investigated.
- The All deals grid shows a new deal's `CurrencyID` as a GUID in the Currency column.
