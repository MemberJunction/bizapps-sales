# @mj-biz-apps/sales-server

## 7.4.0

### Minor Changes

- ccd6e51: Wave 4A Unified Inbox notifications for BizApps Sales:
  - Seed 3 `MJ: User Notification Types` metadata entries (`Sales: Lapsed Close-Date Digest`, `Sales: Deal Assigned / Closed`, `Sales: Won Deal Missing Order`) in `metadata/notification-types/` with Unified Inbox defaults (`DefaultPriority`, `DefaultNeedsAction`, `WrapInBrandKit`, icons, colors, expiry).
  - Bridge internal MJ-user `DealDigestRecipient` recipients in `RunLapsedCloseDateDigest` through `NotificationEngine` (`Sales: Lapsed Close-Date Digest`) while keeping external-only email recipients (and `recipientOverride` rehearsals) on `CommunicationEngine`.
  - Wire `Sales: Deal Assigned / Closed` through `NotificationEngine` in `DealTeamMemberEntityServer` (excluding self-assignment) and `DealEntityServer` / `CloseDealOperation` (on Closed Won and Closed Lost transitions without duplicating `CloseWonTaskService` tasks).
  - Wire `Sales: Won Deal Missing Order` through `NotificationEngine` in `DetectWonDealsWithUnconfirmedOrdersAction` to alert the deal owner and Sales Ops on newly raised missing/unconfirmed order exceptions.
  - Pass forward-compatible `ExtendedSendNotificationParams` (`priority`, `needsAction`, `sourceApplicationId`, `resourceEntityName`, `resourceRecordId`, `resourceConfiguration`) compatible with MJ `6.3.0-edge.7` and `6.3.0-edge.10`.
- d5ed48d: Add BizApps Sales Record Digest declarative metadata (`sales.deal.briefing` type and `sales.org.deals`, `sales.person.deals`, `sales.deal.briefing.context` sources), teardown roots, and server-side source providers with strict RLS/FLS projection, semantic status filtering via `SalesEngineBase`, cumulative examined-record budgets, centralized deadline checks, and startup-order-independent registry wiring.

### Patch Changes

- Updated dependencies [ccd6e51]
  - @mj-biz-apps/sales-core-entities-server@7.4.0
  - @mj-biz-apps/sales-actions@7.4.0
  - @mj-biz-apps/sales-entities@7.4.0

## 7.3.0

### Patch Changes

- 4333140: Add Axis 5 `BindMessageToOpenDealAction` (`Sales.BindMessageToOpenDeal`) registered via `LoadBizAppsSalesServer()` so MJ Inbox automatically surfaces 1-click (1–3 deals) or picker (>3 deals) actions to bind threads linked to People/Organizations to caller-readable open deals (`DealStatusType.IsOpen = 1`).
- Updated dependencies [922b519]
- Updated dependencies [80f624f]
- Updated dependencies [b624ad8]
- Updated dependencies [9246097]
- Updated dependencies [a8c7405]
- Updated dependencies [df78588]
- Updated dependencies [e1a4aff]
- Updated dependencies [eea6173]
- Updated dependencies [cc3452f]
  - @mj-biz-apps/sales-entities@7.3.0
  - @mj-biz-apps/sales-core-entities-server@7.3.0
  - @mj-biz-apps/sales-actions@7.3.0

## 7.2.0

### Patch Changes

- Updated dependencies [01663a6]
- Updated dependencies [7cbcb1f]
- Updated dependencies [423e5f2]
  - @mj-biz-apps/sales-core-entities-server@7.2.0
  - @mj-biz-apps/sales-entities@7.2.0
  - @mj-biz-apps/sales-actions@7.2.0

## 7.1.0

### Patch Changes

- Updated dependencies [3b7aa72]
- Updated dependencies [16e576f]
  - @mj-biz-apps/sales-entities@7.1.0
  - @mj-biz-apps/sales-actions@7.1.0
  - @mj-biz-apps/sales-core-entities-server@7.1.0

## 7.0.0

### Major Changes

- 16b8c08: Release BizApps Sales `v7.0.0` for MemberJunction `6.3` (`>=6.3.0-edge.4 <6.4.0`), aligning with upstream BizApps `7.0.0` (`common`, `tasks`, `accounting`, `orders`, and `contracts`), direct-from-`next` release-line configuration, and consolidated MJ 6.3 / PostgreSQL parity migrations and metadata sync.

### Minor Changes

- 58670e0: Add nullable `Deal.ProposalArtifactID` FK to MJ Docs (`MJ: Artifacts`) with filtered index `IX_Deal_ProposalArtifactID`, deterministic split-bake v1 PostgreSQL parity migration, entity/GraphQL/form CodeGen regeneration, `DealArtifactPermissionDelegate` for delegated artifact authorization, dual-DBMS seeded integration verification, and the optional `@memberjunction/ng-artifacts` `DealProposalPreviewComponent` / `MJSDealProposalPanel` UI preview with OpenApp v3 readiness and unit/Playwright verification.
- 497d45b: Implement Record Access Slice 6A for BizApps Sales: declare `MJ: Entity Access Policies` on Deals, Deal Team Members, Deal Payment Schedules, Deal Contact Roles, Deal Stage Events, Sales Accounts, Sales Contacts, and Forecast Snapshots; emit dual-DB (SQL Server + PostgreSQL) projection triggers, atomic backfill-before-flip (`RecordAccessModel = 'RecordGrant'`), and `Native / Native` RLS filters satisfying the Section 5.2 reporting-chain and deal-peer matrix; retire `DealArtifactPermissionDelegate`.

### Patch Changes

- c3ced4d: Add `SalesEngineBase` (`@RegisterForStartup()`, `BaseEngine` / `BaseSingleton`) in `@mj-biz-apps/sales-entities` to cache all 13 bounded non-RLS sales reference and taxonomy tables (`Pipelines`, `Pipeline Stages`, `Pipeline Companies`, `Deal Status Types`, `Deal Types`, `Forecast Category Types`, `Loss Reasons`, `Deal Roles`, `Account Types`, `Buying Role Types`, `Lead Source Types`, `Lifecycle Stage Types`, `Deal Digest Audience Types`) with active `ProviderToUse` override, `CanRead` gating, user-switch eviction, `InvalidateCache()`, and O(1) lookup helpers. Wire `SalesEngineBase` across forms, panels, workspace lookups, entity servers, remote operations, and digest runs, and collapse multi-query `RunView` waterfalls into single `RunViews` batches in `MJSDealHeroPanel`, `MJSDealLineCardsComponent`, `ActivityWriterService`, `LogActivityAction`, `SendDealScheduleToOrder`, and `LoadLapsedDeals`. Document the Canonical 5-Rule BizApps Performance & Caching Standard in `CLAUDE.md` and `AGENTS.md`.
- Updated dependencies [1cbf5a3]
- Updated dependencies [a905198]
- Updated dependencies [670d8ec]
- Updated dependencies [3d1863c]
- Updated dependencies [cde4c0d]
- Updated dependencies [c30d83e]
- Updated dependencies [567dd67]
- Updated dependencies [16b8c08]
- Updated dependencies [58670e0]
- Updated dependencies [2487fec]
- Updated dependencies [497d45b]
- Updated dependencies [c3ced4d]
- Updated dependencies [5919dcf]
  - @mj-biz-apps/sales-core-entities-server@7.0.0
  - @mj-biz-apps/sales-entities@7.0.0
  - @mj-biz-apps/sales-actions@7.0.0

## 6.35.0

### Patch Changes

- Updated dependencies [4152e32]
- Updated dependencies [b88f687]
  - @mj-biz-apps/sales-core-entities-server@6.35.0
  - @mj-biz-apps/sales-entities@6.35.0
  - @mj-biz-apps/sales-actions@6.35.0

## 6.34.3

### Patch Changes

- @mj-biz-apps/sales-actions@6.34.3
- @mj-biz-apps/sales-core-entities-server@6.34.3
- @mj-biz-apps/sales-entities@6.34.3

## 6.34.2

### Patch Changes

- @mj-biz-apps/sales-actions@6.34.2
- @mj-biz-apps/sales-core-entities-server@6.34.2
- @mj-biz-apps/sales-entities@6.34.2

## 6.34.1

### Patch Changes

- Updated dependencies [6116bc5]
- Updated dependencies [da7a6b0]
  - @mj-biz-apps/sales-core-entities-server@6.34.1
  - @mj-biz-apps/sales-actions@6.34.1
  - @mj-biz-apps/sales-entities@6.34.1

## 6.34.0

### Patch Changes

- Updated dependencies [7846ada]
  - @mj-biz-apps/sales-entities@6.34.0
  - @mj-biz-apps/sales-actions@6.34.0
  - @mj-biz-apps/sales-core-entities-server@6.34.0

## 6.33.0

### Minor Changes

- 92683d6: A weekly Lapsed Close Date Digest emails each audience the open deals whose expected close date has passed or was never set. Who receives it, and how each email reads, is data: Company Leader, CEO, CFO and CTO audiences carry their own rules (portfolio-wide or per company, a minimum number of days lapsed, whether deals with no close date are listed, whether to send when nothing is lapsed), and recipients are chosen per audience and company. Adds the Deal Digest Audience Types and Deal Digest Recipients entities.

  Emails are sent as the company's default Mailbox identity, display name included, falling back to the `DigestFromAddress` setting. The job's `StartingPayload` fails closed: an absent field takes its default, but a field that is present and unreadable — `{"dryRun": "true"}`, say — ends the run `Failed` without sending, rather than being ignored and mailing the real roster.

### Patch Changes

- Updated dependencies [af98090]
- Updated dependencies [bd7548c]
- Updated dependencies [92683d6]
- Updated dependencies [ec48344]
  - @mj-biz-apps/sales-entities@6.33.0
  - @mj-biz-apps/sales-core-entities-server@6.33.0
  - @mj-biz-apps/sales-actions@6.33.0

## 6.32.0

### Minor Changes

- b582eea: Post-go-live sales consolidation:
  - Enforce single-holder (`AllowsMultiplePerDeal = 0`) and employee-only owner (`IsOwnerRole = 1`) rules on `DealTeamMember` saves, and clear `Deal.OwnerEmployeeID` when the owner row is deactivated.
  - Record deal close and reopen transitions in the activity timeline, verify `DealID` existence in `ActivityWriterService.LogActivity`, and refusal-check `PeriodEnd < PeriodStart` in `RunSalesForecastSnapshotAction`.
  - Show `WeightedAmount` on open deals and hide it on closed deals, differentiate close-stamp refusal hints (`ActualCloseDate` vs `ClosedAt`/`ClosedByUserID`), preserve the current inactive closing status in the status dropdown, and lock non-carve-out fields across all form panels when a deal is closed.
  - Align dashboard, win-rate, bookings, forecast, involvement, and unconfirmed-won-order queries on `CalendarDayIn` (`BusinessTimeZone()`) and `DealStatusType` flags, format pipeline view `Amount` as currency, and compare board idle days by calendar day.
  - Auto-number `DealPaymentSchedule.DisplayOrder` on insert, guard `MJSDealSchedulePanel.readRows` against out-of-order replies, and flag discounted line cards as `Discount not covered` when an earlier approval covers less than orders' current priced discount.

### Patch Changes

- Updated dependencies [2565036]
- Updated dependencies [50d2b85]
- Updated dependencies [483cb76]
- Updated dependencies [b582eea]
  - @mj-biz-apps/sales-entities@6.32.0
  - @mj-biz-apps/sales-core-entities-server@6.32.0
  - @mj-biz-apps/sales-actions@6.32.0

## 6.31.1

### Patch Changes

- Updated dependencies [b8bc9c4]
- Updated dependencies [05f18b5]
  - @mj-biz-apps/sales-core-entities-server@6.31.1
  - @mj-biz-apps/sales-actions@6.31.1
  - @mj-biz-apps/sales-entities@6.31.1

## 6.31.0

### Patch Changes

- Updated dependencies [99e202b]
- Updated dependencies [4cb29a0]
- Updated dependencies [37983bb]
  - @mj-biz-apps/sales-entities@6.31.0
  - @mj-biz-apps/sales-actions@6.31.0
  - @mj-biz-apps/sales-core-entities-server@6.31.0

## 6.30.0

### Patch Changes

- Updated dependencies [11e699f]
  - @mj-biz-apps/sales-entities@6.30.0
  - @mj-biz-apps/sales-actions@6.30.0
  - @mj-biz-apps/sales-core-entities-server@6.30.0

## 6.29.0

### Patch Changes

- Updated dependencies [00c22d3]
  - @mj-biz-apps/sales-entities@6.29.0
  - @mj-biz-apps/sales-actions@6.29.0
  - @mj-biz-apps/sales-core-entities-server@6.29.0

## 6.28.0

### Patch Changes

- Updated dependencies [8be0442]
- Updated dependencies [acb1c0a]
  - @mj-biz-apps/sales-entities@6.28.0
  - @mj-biz-apps/sales-actions@6.28.0
  - @mj-biz-apps/sales-core-entities-server@6.28.0

## 6.27.0

### Patch Changes

- Updated dependencies [edf5a94]
  - @mj-biz-apps/sales-entities@6.27.0
  - @mj-biz-apps/sales-actions@6.27.0
  - @mj-biz-apps/sales-core-entities-server@6.27.0

## 6.26.0

### Patch Changes

- Updated dependencies [a7aff3d]
- Updated dependencies [ede0517]
- Updated dependencies [24c0b46]
  - @mj-biz-apps/sales-core-entities-server@6.26.0
  - @mj-biz-apps/sales-entities@6.26.0
  - @mj-biz-apps/sales-actions@6.26.0

## 6.25.0

### Patch Changes

- Updated dependencies [dde07ee]
- Updated dependencies [73e4527]
- Updated dependencies [c983e92]
  - @mj-biz-apps/sales-core-entities-server@6.25.0
  - @mj-biz-apps/sales-entities@6.25.0
  - @mj-biz-apps/sales-actions@6.25.0

## 6.24.1

### Patch Changes

- b4fca8a: Restore the Acronym field on Sales Accounts. Sales Accounts inherit it from Organization (Common 5.57+), and the 6.24.0 generated code dropped it, so every Sales Account form failed to load with "Cannot query field Acronym". Common is now required at 5.60.0 or later, the version AIDP Next runs, so CodeGen in this repo keeps the field.
- Updated dependencies [b4fca8a]
  - @mj-biz-apps/sales-entities@6.24.1
  - @mj-biz-apps/sales-actions@6.24.1
  - @mj-biz-apps/sales-core-entities-server@6.24.1

## 6.24.0

### Minor Changes

- 1ceea58: Logging an activity from a deal now lets the rep choose who it is linked to: the deal's account and primary contact start ticked and can be unticked, the billing contact and buying team can be ticked, and any other person or organization can be searched for and added. The Activity panel shows who the selected activity is linked to. `Log Activity` gains an optional `Parties` input (metadata); without it the action behaves as before. (golive #408)

### Patch Changes

- Updated dependencies [da41816]
- Updated dependencies [4a3226a]
- Updated dependencies [c4808fa]
- Updated dependencies [c96a138]
  - @mj-biz-apps/sales-entities@6.24.0
  - @mj-biz-apps/sales-core-entities-server@6.24.0
  - @mj-biz-apps/sales-actions@6.24.0

## 6.23.4

### Patch Changes

- Updated dependencies [3c7b6da]
  - @mj-biz-apps/sales-core-entities-server@6.23.4
  - @mj-biz-apps/sales-actions@6.23.4
  - @mj-biz-apps/sales-entities@6.23.4

## 6.23.3

### Patch Changes

- @mj-biz-apps/sales-actions@6.23.3
- @mj-biz-apps/sales-core-entities-server@6.23.3
- @mj-biz-apps/sales-entities@6.23.3

## 6.23.2

### Patch Changes

- @mj-biz-apps/sales-actions@6.23.2
- @mj-biz-apps/sales-core-entities-server@6.23.2
- @mj-biz-apps/sales-entities@6.23.2

## 6.23.1

### Patch Changes

- f616af3: Logging an activity on a deal works again for users who are not Owners. MJ 6.1.6 runs an action through `RunAction` for Owners only unless the action authorizes its caller, so Log Activity now does: it refuses a deal the caller cannot read, and saves the activity with the caller's own permissions.
  - @mj-biz-apps/sales-actions@6.23.1
  - @mj-biz-apps/sales-core-entities-server@6.23.1
  - @mj-biz-apps/sales-entities@6.23.1

## 6.23.0

### Patch Changes

- Updated dependencies [62e89d6]
  - @mj-biz-apps/sales-entities@6.23.0
  - @mj-biz-apps/sales-actions@6.23.0
  - @mj-biz-apps/sales-core-entities-server@6.23.0

## 6.22.1

### Patch Changes

- Updated dependencies [9e6d67e]
  - @mj-biz-apps/sales-entities@6.22.1
  - @mj-biz-apps/sales-core-entities-server@6.22.1
  - @mj-biz-apps/sales-actions@6.22.1

## 6.22.0

### Patch Changes

- Updated dependencies [f5dbce2]
- Updated dependencies [a279840]
- Updated dependencies [7761d34]
- Updated dependencies [df7d0bb]
  - @mj-biz-apps/sales-core-entities-server@6.22.0
  - @mj-biz-apps/sales-entities@6.22.0
  - @mj-biz-apps/sales-actions@6.22.0

## 6.21.0

### Minor Changes

- f5aacda: Sales bug fixes:

  - Close lock: a permitted edit on a closed deal no longer rewrites its Amount (#351); order lines lock when the deal's status row is missing, as the header does (#401); a save that reopens a deal and changes a frozen field says to save the status change first (#390); a Lost close takes its loss reason and notes from the caller, not from values left on the deal (#400).
  - Close routing: the Contract Processing task follows the close's effective policy, overrides included. `CloseWonTaskInput.PipelineID` is replaced by `CreateContract` (#354).
  - Order vetoes read Deals as the system user, so a role that may confirm orders but not read Deals is no longer refused; its refusals do not name the deal (#423).
  - A stage that confirms the order holds it back with a warning while a line for a product the customer already holds has no next-term answer (#426).
  - Deal form: no duplicate order-total read (#386); saving clears the stale-amount notice when only the order changed (#399); Amount, MRR, ARR and Weighted honour field-level read security (#403); an empty Pipeline shows the required underline (#416); a deal whose status row is gone can be set to an open status (#402); the closed-deal notice names Status and Forecast Category as the form labels them (#387).
  - Deal lines: a term start is cleared when the product changes to a non-subscription (#374); a failed product catalogue load is shown, not an empty picker (#380); the product select explains an overridden price to reps without the price grant (#408).
  - Team and contacts: picking an Employee clears the old Person's name on the row (#437); the Sales Contact form lists the accounts the contact works at (#442); the default contact fields are labelled without "ID" (#435); a new query lists owner-role rows held by a Person (#438).
  - Queries: Deal Type Mix leaves out open deals of pipelines flagged out of the forecast (#404); Bookings by Period parses with MJ's SQL parser (#417); Slipped Deals takes the first and last move by when each was made (#353); the No owner queue says no employee holds the owner role (#438).

### Patch Changes

- Updated dependencies [f2ed582]
- Updated dependencies [a3400af]
- Updated dependencies [9daffcf]
- Updated dependencies [f5aacda]
- Updated dependencies [d716be7]
  - @mj-biz-apps/sales-entities@6.21.0
  - @mj-biz-apps/sales-core-entities-server@6.21.0
  - @mj-biz-apps/sales-actions@6.21.0

## 6.20.0

### Patch Changes

- Updated dependencies [4f5fddd]
- Updated dependencies [849236d]
  - @mj-biz-apps/sales-core-entities-server@6.20.0
  - @mj-biz-apps/sales-entities@6.20.0
  - @mj-biz-apps/sales-actions@6.20.0

## 6.19.0

### Patch Changes

- Updated dependencies [9510fd9]
- Updated dependencies [de98c6f]
- Updated dependencies [c80645a]
- Updated dependencies [3717a22]
- Updated dependencies [6c2a165]
  - @mj-biz-apps/sales-core-entities-server@6.19.0
  - @mj-biz-apps/sales-entities@6.19.0
  - @mj-biz-apps/sales-actions@6.19.0

## 6.18.0

### Minor Changes

- 6e77e8f: Order review by trigger support (bc-aidp-next-golive#320 §5). Sales now registers `DealOrderLink` with orders' `RegisterOrderDealLink` seam at bootstrap, answering which deal created an order from `Deal.OrderID`, so orders can let a deal order confirm without review. The seam ships in `@mj-biz-apps/orders-entities` 5.36.0; with an older orders the registration is skipped and logged. A pipeline's `CloseWonPolicy.CloseWonTasks.RaiseOrderReviewTask: false` stops a won deal raising the `ORDER_REVIEW` task; absent or `true` keeps it, so existing installs are unchanged.
- 20e1899: MemberJunction floor raised to 6.1.6, and a batch of non-UX fixes:

  - Breaking for direct importers of `@mj-biz-apps/sales-ng`: the unmounted `DealWorkspaceComponent` and the validation helpers only it used (`DiscountRefusalIssues`, `ShouldRefuseLineRemoval`, `LineRemovalRefusedIssues`, `UnlinkedLineIssues`, `MergeValidation`) are removed (#291). `IDownstreamSeam` gains `UpdateContractFromDeal` (#278).
  - Closing a reopened Won deal Won again reuses its contract, refreshing unsigned terms, instead of creating a second one (#278).
  - Changing a deal's contact or account moves its order's bill-to while the order is Draft or Quoted and still bills the previous party (#319).
  - Deal stage events refuse updates and deletes on the server, and the API no longer offers them (#348).
  - Slipped Deals, Stage Conversion and Forecast History count whole business days at both period bounds; Slipped Deals no longer fails on audit rows that are not JSON (#289).
  - The Deal form's inline-create key workaround is removed now that MJ 6.1.6 sends the written key (#207).
  - CodeGen no longer writes recurring reconcilers, including the field prune, into migrations (#345).

### Patch Changes

- Updated dependencies [7041a49]
- Updated dependencies [769158a]
- Updated dependencies [6e77e8f]
- Updated dependencies [0cd81c5]
- Updated dependencies [20e1899]
- Updated dependencies [7c5daa9]
  - @mj-biz-apps/sales-actions@6.18.0
  - @mj-biz-apps/sales-entities@6.18.0
  - @mj-biz-apps/sales-core-entities-server@6.18.0

## 6.17.0

### Patch Changes

- Updated dependencies [2018641]
- Updated dependencies [7b134f9]
  - @mj-biz-apps/sales-entities@6.17.0
  - @mj-biz-apps/sales-actions@6.17.0
  - @mj-biz-apps/sales-core-entities-server@6.17.0

## 6.16.0

### Minor Changes

- 5623093: Every company can have its own pipeline, and the pipeline pickers filter by company.

  A deal sells as its pipeline's company, and the app seeds its pipelines on one placeholder company, so a deal for any other company had no pipeline with the current stages. The new `Sales.CopyDefaultPipelineToCompanies` Action copies the default pipeline (the one marked `IsDefault`) and all of its stages onto every company that has no pipeline with the same Code. Each company's copy saves in one transaction, the copies are not marked default, and a second run skips companies that already have the pipeline, so it can run again after a company is added.

  The deal form, the deal workspace and the board gain a Company control that narrows the pipeline list to that company, with the default pipeline's company first. Choosing a company moves the deal to that company's first pipeline. Each pipeline option names its company, for example "B2B (Acme)". Within a company, its copy of the default pipeline comes first and legacy pipelines follow. The control is hidden when one company owns every pipeline.

  The seeded stages now look up their pipeline by ID instead of by Code, because the copies share the Code and MetadataSync resolves a lookup to the first matching row.

  `PipelineOption` (deal form) and `PipelineLookup` (workspace) now carry `Code`, `IsDefault` and `DisplayRank`.

### Patch Changes

- 2cc414f: A daily job links each won deal's order to its contract where the link is missing.

  `Sales.RelinkWonDealOrdersToContracts` covers deals closed while the installed bizapps-contracts had no order links, and links refused at close time; the close itself never retries them. It skips, successfully, until contracts has the `Contract Orders` entity, then links every won deal that names both a contract and an order. The scheduled job ships Active at 01:00 UTC, ahead of contracts' renewal-terms sweep, and runs once on first start so an upgrade is picked up without waiting a night.

- Updated dependencies [17ff470]
- Updated dependencies [966e18b]
- Updated dependencies [fc1f0aa]
- Updated dependencies [c8c11b3]
- Updated dependencies [3d02df4]
- Updated dependencies [1738cb0]
- Updated dependencies [2925963]
- Updated dependencies [e475d61]
- Updated dependencies [3929ba8]
- Updated dependencies [5623093]
- Updated dependencies [0b93b39]
- Updated dependencies [bcc41d7]
- Updated dependencies [91e3f43]
- Updated dependencies [a43114c]
  - @mj-biz-apps/sales-entities@6.16.0
  - @mj-biz-apps/sales-core-entities-server@6.16.0
  - @mj-biz-apps/sales-actions@6.16.0

## 6.15.2

### Patch Changes

- @mj-biz-apps/sales-actions@6.15.2
- @mj-biz-apps/sales-core-entities-server@6.15.2
- @mj-biz-apps/sales-entities@6.15.2

## 6.15.1

### Patch Changes

- 19ecdc2: The packages' dependencies on each other are caret ranges (`^6.15.0`) instead of exact versions. A host that pins or overrides one package of this app at a later compatible version no longer forces an exact-match copy of its siblings. Changesets keeps the caret and moves its floor on each release.
- Updated dependencies [19ecdc2]
  - @mj-biz-apps/sales-actions@6.15.1
  - @mj-biz-apps/sales-core-entities-server@6.15.1
  - @mj-biz-apps/sales-entities@6.15.1

## 6.15.0

### Minor Changes

- dbacb4c: An order whose deal is not Won can no longer be confirmed.

  A deal closed Won mints an order. Reopening the deal puts it back to Open — and the order could still be confirmed from the order screen, booking a journal entry, a subscription and twelve recognition entries against a deal sitting Open at 75%. Sales already refuses the reverse: `Sales.ReopenDeal` will not reopen a deal whose order has booked, because the ledger has moved.

  Orders cannot enforce this alone. It does not depend on Sales, and there is no link to follow — `Deal.OrderID` points at the order, while `OrderHeader` carries no `DealID`. So Orders asks through `RegisterOrderConfirmVeto` and this answers, the same shape as the existing line-edit veto.

  Decided by the `IsWon` flag, never by the status name, so a deployment that renames or adds a winning status stays covered. An order no deal points at is allowed without comment: orders are created directly too, and refusing those would make installing Sales break ordinary ordering.

### Patch Changes

- Updated dependencies [dbacb4c]
  - @mj-biz-apps/sales-core-entities-server@6.15.0
  - @mj-biz-apps/sales-actions@6.15.0
  - @mj-biz-apps/sales-entities@6.15.0

## 6.14.0

### Patch Changes

- bb6025d: The daily forecast snapshot now writes rows. The forecast source factory defaulted to none and nothing replaced it outside tests, so every scheduled `Sales.CaptureForecastSnapshot` run reported success and wrote no `ForecastSnapshot` rows. The default now reads the `Sales: Forecast by Owner` query (exported as `DEFAULT_FORECAST_QUERY`), so each run writes one row per company, pipeline and owner for the current month. The no-source messages now say the default was replaced rather than that the queries do not exist.
- b3691c6: Requires bizapps-orders 5.30.0 or later (`@mj-biz-apps/orders-entities` and `orders-ng` `^5.30.0`, `mj-app.json` `>=5.30.0`). That release exports `FindUnansweredHeldLines` and `HoldingSubscriberFor`, which the Close Won check uses. orders 5.30.0 needs MemberJunction 6.1.5, so the `@memberjunction/*` ranges and `mjVersionRange` floor at 6.1.5. The lockfile resolves bizapps-accounting 0.22.0, which orders-ng 5.30.0 requires.
- Updated dependencies [ed649bb]
- Updated dependencies [089e4d7]
- Updated dependencies [65ae0b7]
- Updated dependencies [900cdb0]
- Updated dependencies [bb6025d]
- Updated dependencies [ced96e0]
- Updated dependencies [b3691c6]
- Updated dependencies [c5d7b0b]
- Updated dependencies [9a57950]
- Updated dependencies [5d4c5f3]
  - @mj-biz-apps/sales-core-entities-server@6.14.0
  - @mj-biz-apps/sales-entities@6.14.0
  - @mj-biz-apps/sales-actions@6.14.0

## 6.13.0

### Patch Changes

- 2e66781: MemberJunction and other BizApps packages are peer dependencies with caret ranges (nothing in `dependencies`), so a host keeps one copy of each. The common, orders and tasks packages moved from `dependencies` to `peerDependencies`; every such peer has an exact `devDependencies` anchor for local builds. Adds `check-dependency-model` to CI.
- Updated dependencies [29675ee]
- Updated dependencies [2e66781]
- Updated dependencies [86030e7]
  - @mj-biz-apps/sales-core-entities-server@6.13.0
  - @mj-biz-apps/sales-actions@6.13.0
  - @mj-biz-apps/sales-entities@6.13.0

## 6.12.3

### Patch Changes

- @mj-biz-apps/sales-actions@6.12.3
- @mj-biz-apps/sales-core-entities-server@6.12.3
- @mj-biz-apps/sales-entities@6.12.3

## 6.12.2

### Patch Changes

- 01fa1e0: Requires MemberJunction 6.1.5, the 6.1 LTS release AIDP Next runs. Every `@memberjunction/*` range is `^6.1.5` and `mj-app.json` declares `>=6.1.5 <7.0.0`. 6.1.5 carries the CodeGen fix for MemberJunction/MJ#4603. Generated code regenerated on 6.1.5 from a database built from migrations is unchanged.
- Updated dependencies [01fa1e0]
- Updated dependencies [a316f32]
  - @mj-biz-apps/sales-entities@6.12.2
  - @mj-biz-apps/sales-core-entities-server@6.12.2
  - @mj-biz-apps/sales-actions@6.12.2

## 6.12.1

### Patch Changes

- 016a740: Raise the MemberJunction floor to the 6.1 LTS release (`^6.1.4`, `mjVersionRange >=6.1.4 <7.0.0`) and move bizapps-common to `^5.50.1`. The accounting packages sales depends on require MJ core 6.1.0-edge.7 or later; with the old `^6.1.0-edge.5` override the lockfile installed an edge.5 core under them and the first accounting read during a deal save failed. Common 5.50.1 carries the Tags metadata that pushes to an MJ v6 host.
- Updated dependencies [016a740]
  - @mj-biz-apps/sales-entities@6.12.1
  - @mj-biz-apps/sales-core-entities-server@6.12.1
  - @mj-biz-apps/sales-actions@6.12.1

## 6.12.0

### Patch Changes

- Updated dependencies [58259d2]
  - @mj-biz-apps/sales-core-entities-server@6.12.0
  - @mj-biz-apps/sales-actions@6.12.0
  - @mj-biz-apps/sales-entities@6.12.0

## 6.11.0

### Patch Changes

- Updated dependencies [364871c]
  - @mj-biz-apps/sales-entities@6.11.0
  - @mj-biz-apps/sales-core-entities-server@6.11.0
  - @mj-biz-apps/sales-actions@6.11.0

## 6.10.0

### Patch Changes

- Updated dependencies [117f74e]
- Updated dependencies [c5b7825]
- Updated dependencies [c91feda]
  - @mj-biz-apps/sales-core-entities-server@6.10.0
  - @mj-biz-apps/sales-entities@6.10.0
  - @mj-biz-apps/sales-actions@6.10.0

## 6.9.3

### Patch Changes

- Updated dependencies [f8dc2f1]
  - @mj-biz-apps/sales-core-entities-server@6.9.3
  - @mj-biz-apps/sales-actions@6.9.3
  - @mj-biz-apps/sales-entities@6.9.3

## 6.9.2

### Patch Changes

- Updated dependencies [bead3d7]
  - @mj-biz-apps/sales-core-entities-server@6.9.2
  - @mj-biz-apps/sales-actions@6.9.2
  - @mj-biz-apps/sales-entities@6.9.2

## 6.9.1

### Patch Changes

- ec5d62b: Add the nightly `Sales.DetectWonDealsWithUnconfirmedOrders` Action and its scheduled job (golive #279,
  type 3). It reads `MinDaysSinceClose` from accounting's `WON_DEAL_ORDER_NOT_CONFIRMED` exception type,
  runs `Sales: Won Deals With Unconfirmed Orders`, and raises one finance exception per deal through
  `Accounting.RaiseFinanceExceptions`, with the deal owner's linked login as creator. Skips when the type
  is missing or inactive; a refused raise fails the run. When the owner's login cannot be resolved the
  summary names the owner, since accounting shows it when refusing to clear the row. The job ships
  Disabled; the new query `Sales: Deal Owners Without a Linked Login` lists owners to link before
  enabling it. New exports only; no schema change.
- Updated dependencies [ec5d62b]
  - @mj-biz-apps/sales-core-entities-server@6.9.1
  - @mj-biz-apps/sales-actions@6.9.1
  - @mj-biz-apps/sales-entities@6.9.1

## 6.9.0

### Patch Changes

- Updated dependencies [92dc321]
- Updated dependencies [8182daa]
  - @mj-biz-apps/sales-entities@6.9.0
  - @mj-biz-apps/sales-core-entities-server@6.9.0
  - @mj-biz-apps/sales-actions@6.9.0

## 6.8.2

### Patch Changes

- @mj-biz-apps/sales-actions@6.8.2
- @mj-biz-apps/sales-core-entities-server@6.8.2
- @mj-biz-apps/sales-entities@6.8.2

## 6.8.1

### Patch Changes

- Updated dependencies [024fb67]
  - @mj-biz-apps/sales-core-entities-server@6.8.1
  - @mj-biz-apps/sales-entities@6.8.1
  - @mj-biz-apps/sales-actions@6.8.1

## 6.8.0

### Patch Changes

- Updated dependencies [17bd633]
- Updated dependencies [9852aae]
- Updated dependencies [a8716f3]
- Updated dependencies [35092cf]
  - @mj-biz-apps/sales-entities@6.8.0
  - @mj-biz-apps/sales-core-entities-server@6.8.0
  - @mj-biz-apps/sales-actions@6.8.0

## 6.7.1

### Patch Changes

- Updated dependencies [52c10a4]
- Updated dependencies [cc8452e]
  - @mj-biz-apps/sales-core-entities-server@6.7.1
  - @mj-biz-apps/sales-entities@6.7.1
  - @mj-biz-apps/sales-actions@6.7.1

## 6.7.0

### Patch Changes

- Updated dependencies [77278d7]
  - @mj-biz-apps/sales-entities@6.7.0
  - @mj-biz-apps/sales-core-entities-server@6.7.0
  - @mj-biz-apps/sales-actions@6.7.0

## 6.6.0

### Minor Changes

- ad9191c: Regenerated code: `vwDeals` and `vwDealContactRoles` now carry the contact name columns.

  Giving `Sales Contacts` a name field (`DisplayNameAndEmail`) means every view with a foreign key to it gains a name column — `PrimaryContact` and `BillingContact` on Deals, `SalesContact` on Deal Contact Roles. This is the CodeGen output that registers them, so metadata and the views agree.

  **CodeGen lags by exactly one pass when a new FK-name column appears, and the second pass repairs it.** Measured:

  |        | Deals                      | Deal Contact Roles | Result                        |
  | ------ | -------------------------- | ------------------ | ----------------------------- |
  | Pass 1 | 59 fields / **61** columns | 10 / **11**        | `success: false`              |
  | Pass 2 | **61 / 61**                | **11 / 11**        | `success: true`, 0 mismatches |

  `createNewEntityFieldsFromSchema` builds `EntityField` rows by reading the base view's columns, so on the pass that CREATES those columns they are not yet visible to it. The next pass sees them, registers them and fixes the sequences.

  **This contradicts the warning in `CLAUDE.md`**, which says a full second pass corrupts the database. In this case the second pass is what repaired it; the first pass left the corruption. The documented incident is the same lag seen from the other side — whichever pass introduces a new virtual column leaves metadata one behind. The safe rule is _run until it reports success and field/column parity is clean_, verified per entity, not _never run twice_.

  **Why the intermediate state is dangerous, stated precisely.** The `Deal` TABLE never changes. `spCreateDeal` ends in `SELECT * FROM vwDeals`, and the client-side provider declares a `@ResultTable` with one column per `EntityField`, filled by a POSITIONAL `INSERT ... EXEC`. A 61-column result into a 59-column table fails with _"Column name or number of supplied values does not match table definition"_ — so it is the save-capture width that breaks, not anything about the table.

  CodeGen also moved the generated entities to a per-schema layout: `entity_subclasses.ts` is now a barrel re-exporting `entities/__mj_BizAppsSales.ts`, with the GraphQL schema split the same way.

  Also converts the one dynamic `await import()` in the test suite to a static import. That test failed twice in full runs and could not be reproduced in twelve attempts afterwards; the cause was never identified, so this is not a fix presented as one — it removes the single construct that made the test different from its neighbours.

### Patch Changes

- b15ec15: Sales answers Orders' question about order lines, so a closed deal's lines are actually frozen.

  `orders-entities` asks whether an order line may be edited — `RegisterOrderLineEditVeto` — and refuses
  nothing until something registers. Nothing ever has. The seam shipped inert on purpose, because Sales
  resolves `orders-entities` from npm and could not call a function that had not been published yet.
  This is the app with the stake answering, and it is what closes golive#206 item 1.

  **By flag, never by name.** The lock is `DealStatusType.LocksDeal`, the same flag the board, the deal
  form and `DealEntityServer` already read. Won, Lost and Abandoned all lock, a deployment may add
  another, and a rule matching status names would quietly stop covering it. `vwDeals` exposes
  `DealStatusType` as a string and it is deliberately unused.

  **The refusal names the gesture**, because the seam passes create/update/delete: _"before adding a
  product"_, _"before removing a product"_, _"before changing what was sold"_. Each opens with the
  sentence golive#207 settled and the deal form and workspace already use, so a rep meets one voice
  across three screens rather than three descriptions of one rule.

  **A lookup that cannot answer is not an approval.** A failed read throws, and
  `ResolveOrderLineEditRefusal` turns that into a refusal naming the fault. Returning null would let a
  frozen line change because the thing guarding it was briefly unreachable — the same trade
  `DealEntityServer.readStatusLockFlags` already makes for the close lock.

  **Nothing is cached, and the cost is two reads per line.** Orders asks once per line, so a fifty-line
  order graph save costs a hundred round trips. A memo of the verdict would be wrong: the registry holds
  one instance for the life of the process, so it outlives the truth — a deal reopened a moment ago
  would keep refusing, and a deal just closed would keep allowing. An earlier draft memoed only the
  order-to-deal mapping, which cannot go stale that way; it also saved nothing, because the deal row
  still has to be re-read for its current status. **The test asserting the cost is what caught that.**
  If the cost ever bites, the fix belongs in the seam — asking once per save — not in a cache here that
  has to be right about when a deal changed.

  **Where the registration lives matters.** It is called from `sales-core-entities-server`, which
  DECLARES `@mj-biz-apps/orders-entities`. `sales-server` does not, and resolves that name transitively
  to whatever is published — measured locally, it resolves to the npm build while the declaring package
  resolves to the workspace. Putting the import in the package that owns the dependency is what lets
  the version requirement be stated at all.

  **And it is now stated exactly.** orders#206 merged and published `orders-entities@5.13.0`, which
  carries the seam; every `@mj-biz-apps/orders-entities` declaration in this repo -- the four packages
  and the root -- is pinned at **`5.13.0`**, and the lockfile resolves a single copy.

  **Exact, not a caret, and that is the load-bearing part.** The registry is a module-scoped
  `let hostVeto` in `orders-entities`, so it is per-COPY rather than per-process: if Sales ever
  resolved a different version than the `orders-core-entities-server` that reads it, the registration
  would land in one copy and the lookup in the other, and the veto would refuse nothing while every
  test here still passed. Every orders package pins `5.13.0` exactly; matching that is what keeps it
  to one copy. A caret would compile and then silently do nothing, which is strictly worse than the
  honest build failure this replaced. It was two copies for a moment during this change -- the four
  package declarations moved first and the ROOT one was still `^5.2.1`, which the lockfile duly
  resolved alongside 5.13.0 -- so this is measured rather than theoretical.

  13 tests, 7 mutations all killed: the flag never locking (the defect), every status locking, an
  order with no deal falling through, each of the two failed reads allowing instead of refusing, a
  hostile id reaching the filter, and the create gesture getting the wrong words.

  Driven end to end against a real database as well: a real deal and the order it owns, open then
  closed, with the registered vetoer — the grid path refused, the order-graph path refused, a delete
  refused, Orders' own writes still allowed, and a `ContextUser` on every call.

- Updated dependencies [40d8f7d]
- Updated dependencies [f1ecd20]
- Updated dependencies [ad9191c]
- Updated dependencies [91ba029]
- Updated dependencies [926ac7a]
- Updated dependencies [2f1a3ea]
- Updated dependencies [c3b23cc]
- Updated dependencies [b15ec15]
  - @mj-biz-apps/sales-entities@6.6.0
  - @mj-biz-apps/sales-core-entities-server@6.6.0
  - @mj-biz-apps/sales-actions@6.6.0

## 6.5.0

### Patch Changes

- Updated dependencies [079111d]
- Updated dependencies [9404cfc]
- Updated dependencies [dd4a8d4]
- Updated dependencies [aaf9189]
- Updated dependencies [83ca517]
- Updated dependencies [8f82990]
- Updated dependencies [fe8d94a]
  - @mj-biz-apps/sales-core-entities-server@6.5.0
  - @mj-biz-apps/sales-entities@6.5.0
  - @mj-biz-apps/sales-actions@6.5.0

## 6.4.0

### Patch Changes

- Updated dependencies [8e041da]
  - @mj-biz-apps/sales-core-entities-server@6.4.0
  - @mj-biz-apps/sales-actions@6.4.0
  - @mj-biz-apps/sales-entities@6.4.0

## 6.3.3

### Patch Changes

- @mj-biz-apps/sales-actions@6.3.3
- @mj-biz-apps/sales-core-entities-server@6.3.3
- @mj-biz-apps/sales-entities@6.3.3

## 6.3.2

### Patch Changes

- @mj-biz-apps/sales-actions@6.3.2
- @mj-biz-apps/sales-core-entities-server@6.3.2
- @mj-biz-apps/sales-entities@6.3.2

## 6.3.1

### Patch Changes

- d40fd69: License declarations now agree on BUSL-1.1 everywhere.

  The Open App manifest (`mj-app.json`) declared `"license": "ISC"` and the README badge
  advertised ISC, while `LICENSE` and every `package.json` declared BUSL-1.1. The manifest is
  what an MJ deployment reads on install and the badge is the first thing a reader sees, so
  between them they were the repo's loudest license statement — and the wrong one. The badge
  now links to `LICENSE`.

- Updated dependencies [d40fd69]
  - @mj-biz-apps/sales-actions@6.3.1
  - @mj-biz-apps/sales-core-entities-server@6.3.1
  - @mj-biz-apps/sales-entities@6.3.1

## 6.3.0

### Patch Changes

- Updated dependencies [11b3613]
  - @mj-biz-apps/sales-entities@6.3.0
  - @mj-biz-apps/sales-core-entities-server@6.3.0
  - @mj-biz-apps/sales-actions@6.3.0

## 6.2.0

### Patch Changes

- Updated dependencies [4fc8b40]
  - @mj-biz-apps/sales-entities@6.2.0
  - @mj-biz-apps/sales-core-entities-server@6.2.0
  - @mj-biz-apps/sales-actions@6.2.0

## 6.1.0

### Patch Changes

- Updated dependencies [0e6b1a3]
- Updated dependencies [f76f9c9]
  - @mj-biz-apps/sales-entities@6.1.0
  - @mj-biz-apps/sales-core-entities-server@6.1.0
  - @mj-biz-apps/sales-actions@6.1.0

## 6.0.0

### Patch Changes

- Updated dependencies [2b6c4ca]
- Updated dependencies [6d46c4a]
- Updated dependencies [c2d8e5a]
  - @mj-biz-apps/sales-core-entities-server@6.0.0
  - @mj-biz-apps/sales-entities@6.0.0
  - @mj-biz-apps/sales-actions@6.0.0

## 5.2.0

### Minor Changes

- 1fa15da: Ship BizApps Sales as an installable Open App.

  The npm packages have been published since 5.1.0, but the app itself could not be installed: there
  was no release workflow, no `vX.Y.Z` tag for the Open App resolver to find, two dependency ranges
  that no published version could satisfy, and — the substantive one — no metadata seed.

  - **`migrations/V202608251930__v5.2.x__Metadata_Sync.sql`.** MJ never reads `mj-app.json`'s
    `metadata.directory` at install; seeding happens exclusively through `migrations/`. Until this
    file, all 22 directories under `metadata/` shipped nowhere, so a clean `mj app install` produced
    every table, view and CRUD proc and no deal status types, no pipelines, no stages, no queries, no
    actions, no remote operations and no application. Every install step reported success. 424
    creates, all with hardcoded UUIDs; 50 updates, every one keyed to an ID the baseline pins.
  - **`migrations-teardown/V001__Retire_Sales_Core_Rows.sql`** retires that payload from the shared
    core schema on `mj app remove`, so a reinstall does not collide on the same fixed UUIDs. The
    seeded placeholder `Company` is deliberately excluded — 30 NOT NULL keys point at `Company`
    across core, accounting and orders — and the seed's one `spCreateCompany` is guarded instead.
  - **`scripts/check-distribution-seed.mjs`** (+ self-test, + `Distribution Gate` workflow) fails the
    build when metadata changes without the seed being regenerated, and when shipped SQL carries a
    placeholder `mj app install` cannot resolve.
  - **Dependency ranges corrected.** `mj-bizapps-common` asked for `>=1.0.0 <2.0.0` and
    `mj-bizapps-orders` for `>=0.1.0 <1.0.0`; the only published versions are `5.x` in both cases, so
    install would have failed at resolution. `mj-bizapps-tasks` is raised to `>=1.2.0` because the
    seed writes `TaskType.Code`, which arrives in 1.2.x.
  - **`fixed` versioning + `publish.yml`**, so a release cuts one `vX.Y.Z` tag — the form the Open App
    version resolver reads — instead of five per-package tags.

### Patch Changes

- Updated dependencies [1fa15da]
  - @mj-biz-apps/sales-entities@5.2.0
  - @mj-biz-apps/sales-actions@5.2.0
  - @mj-biz-apps/sales-core-entities-server@5.2.0

## 5.1.0

### Minor Changes

- b309a07: A deal and its children are Related Record Collections. `DealDraft` and `Sales.SaveDeal` are retired.

  `Deal` now declares **`Lines`**, **`PaymentSchedule`** and **`Team`** in `EntityRelationship` metadata, so
  CodeGen puts typed, writable collections on the generated entity. The same object graph therefore exists in
  the browser and on the server, travels over `MJ.SaveEntityGraph`, and persists through `EntitySavePlan`
  inside one transaction — header first, then removals, then children.

  **Two things existed only to work around the absence of that, and are gone.** `DealDraft` was a UI-side
  model with its own line and instalment arrays; `Sales.SaveDeal` was a remote operation whose whole job was
  to rehydrate the draft's payload into a server-side entity tree, because the entity a browser held had no
  child collections to save. `DealEntityServer` no longer hand-rolls collections, a deletion queue, a
  re-sequencer or an explicit transaction either.

  **BREAKING for anyone importing `DealDraft` or `SalesSaveDealOperation`** from
  `@mj-biz-apps/sales-entities`, and for any caller of `Sales.SaveDeal`: build a `DealEntity`, add children
  through `deal.Lines` / `deal.PaymentSchedule` / `deal.Team`, and call `deal.Save()`.

  **Removal is now EXPLICIT, and this is the one behaviour change rather than a refactor.** `Sales.SaveDeal`
  treated a submitted `Lines` array as the complete desired set and deleted anything missing from it. A
  collection deletes only what was explicitly `Remove()`d — so a header-only save (an Action renaming a deal,
  an agent nudging `NextStep`) can no longer destroy children by not mentioning them, which under the old
  contract was silent data loss. Integration checks SD6 and SD13 pin both halves.

  `DisplayOrder` sequences **contiguously from 1** rather than 10/20/30: the collection's sequencer has no
  increment option, and the old step was cosmetic because every add and remove re-sequenced the whole
  collection anyway.

  **The validation rules moved onto the entities** — `DealEntity`, `DealLineEntity`,
  `DealPaymentScheduleEntity` — so they run in the browser _and_ on the server, on the one path every write
  takes, instead of in a model an Action or an agent bypassed. `DealEntity.SetOwner` is shared for the same
  reason. What still needs a database stays server-only: deal numbering, and the `CompanyID` and
  `OwnerEmployeeID` stamps — two rules that turned out to be enforced _only_ by the retired operation.

- The §9 read models, the ForecastSnapshot daily job, and a cancelled meeting that was being stored as
  Completed.

  Two branch heads had moved past what the previous integration captured, and between them they carried
  both halves of #40. The 13 MJ Queries now ship as metadata under `metadata/queries/` with their SQL, and
  the ForecastSnapshot daily job runs behind a query seam with FS1–FS10 covering it.

  **The D-25 fix is a live bug, not a refinement.** A cancelled Outlook meeting was being ingested with
  `Status: 'Completed'` — so a meeting that did not happen appeared in the activity history as one that did,
  and any measure counting completed meetings counted it. `CK_Activity_Status` already allowed `'Cancelled'`,
  so the fix needed no new vocabulary. `activities.AC18` asserts it.

  92 checks across 9 bundles, 0 failed, 0 skipped.

- 9f9fa15: MemberJunction v6 and pnpm.

  Every `@memberjunction/*` dependency moves to **6.1.0-edge.2** and the repo moves from npm to
  **pnpm 10.33.0** (`packageManager`, `pnpm-workspace.yaml`, `pnpm-lock.yaml`; `package-lock.json` deleted,
  npm's `overrides` moved to `pnpm.overrides`). `@mj-biz-apps/common-*` goes to `^5.33.2` — the 5.x version
  number is misleading, that build's published peers already require MJ `^6.1.0-edge.0`. `mj-app.json`'s
  `mjVersionRange` is now `>=6.0.0 <7.0.0`, and CI runs under pnpm.

  **`apps/` is retired.** Sales no longer ships its own MJAPI and MJExplorer, because an Open App runs
  _inside_ an MJ host — and because those shells were named `mj_api`/`mj_explorer`, colliding with the host's
  own in a linked workspace. Consumers who ran `pnpm run start:api` / `start:explorer` must now start the
  host's servers instead; see `docs/QA-GUIDE.md`.

  **Three v6 behaviour fixes**, all one root cause: v6 hands back `Date` objects where v5 handed back ISO
  strings. `.slice()` on a date threw and took the dashboard down; `toDateInput` returned a `Date` an
  `<input type="date">` renders blank; and the roster's `date` pipe formatted UTC-midnight values in local
  time, showing the wrong day. Date handling now accepts either shape with UTC getters throughout, and the
  row types say `string | Date | null` because that is what actually arrives.

- 9cbd3e1: Phase 1 — the fields a deal needs to become a contract, and the first hand-authored surface

  An account director can now compose a complete deal — party info, product lines, a negotiated payment
  schedule and contract terms — through a custom form, and it persists as one transaction.

  **Schema.** `Deal` gains nine columns (`BillingContactID`, `ExecutionDate`, `StartDate`,
  `EstimatedProjectWeeks`, `AutoRenew`, `AnnualIncreasePctOverride`, `CancellationNoticeDaysOverride`,
  `PaymentMethod`, `ContractVariances`). `DealLine` gains `ProductName`, `DealLineTypeID`,
  `AnnualGrossFees`, `DiscountAmount` and `Total`, and loses the free-text `LineType`. Two new tables:
  `DealLineType` (a type table whose `IsRecurring` flag is what code branches on) and
  `DealPaymentSchedule` (the exception schedule — no rows means standard terms).

  The three signed figures are **transcribed inputs, never derived**. Nothing in the app computes `Total`
  from `AnnualGrossFees - DiscountAmount`, or checks that they agree, or sums the payment schedule: the
  arithmetic on a signed order form belongs to the customer, not to this app.

  **Vocabulary re-seeded to master plan §4.2** — `DealType` is now `New` / `Upsell` / `Renewal` and the
  pipelines are `B2B` / `D2C`. Pure metadata edits with no code impact, which is the vocabulary rule
  paying for itself.

  **`Sales.SaveDeal`.** A browser holds the generated `DealEntity`, not the server subclass, so a deal
  and its children cannot cross the entity-save boundary together. `DealDraft` (framework-free, in the
  entities package) plus this remote operation is how they do: one transactional call, all-or-none, with
  structured `Section`/`Field`/`Severity` issues so a tab can badge itself and a field can mark itself.
  `DealEntityServer` composes header, lines and schedule inside one transaction and derives
  `Deal.OwnerEmployeeID` from the `DealTeamMember` row rather than accepting it as a field.

  **The deal workspace** (`@mj-biz-apps/sales-ng`) is one surface for viewing, editing and creating —
  a deal being created is just a draft whose ID is null. Reached from a new hand-authored **Sales**
  application; the generated entity browser is untouched. Deliberately basic.

  **Three latent schema bugs fixed.** `UNIQUE` over a nullable column allows exactly one NULL on SQL
  Server and unlimited on PostgreSQL, so the schema was enforcing a stricter rule in dev than in
  production. In practice: only one unnumbered deal could exist at a time, a second Sales Engineer could
  not be added to a deal despite `AllowsMultiplePerDeal`, and the D-6 partner-rep path was blocked. All
  four such constraints are now filtered unique indexes, which state the real invariant and make both
  databases agree.

- 55088ad: S0 bootstrap + S1 baseline schema — 19 tables, CRUD-verified end to end

  First code in this repo: it goes from a README-only spec to a working CRUD-level Sales app on MJ
  Explorer. Schema and CodeGen only — no business logic.

  **S0.** `mj-app.json` (schema `__mj_BizAppsSales`, entity prefix `MJ_BizApps_Sales:`, ports 4141/4341),
  `mj.config.cjs`, `codegen-schema-info.json`, and the house 6-package layout plus `apps/MJAPI` +
  `apps/MJExplorer`. `.mj-links.json` is deliberately empty — `bizapps-common` is published, and the
  unpublished siblings are not needed until the S2 pricing bridge.

  **S1.** 19 tables, type tables first: nine vocabulary type tables carrying the behaviour flags the engine
  branches on; `SalesAccount`/`SalesContact` as IsA extensions of common's `Organization`/`Person` (shared
  UUID, the primary key _is_ the foreign key); `Pipeline`/`PipelineStage`; `Deal`/`DealLine`/
  `DealStageEvent`/`DealContactRole`; `DealTeamMember`; `ForecastSnapshot`. 47 foreign keys and 19 CHECK
  constraints — structural invariants only, never domain vocabulary. 51 seeded vocabulary rows ship as
  metadata with hardcoded UUIDs rather than SQL `INSERT`s.

  `Deal.Amount` carries its three provenance columns (`AmountIsComputed`, `AmountComputedAt`,
  `AmountSourceHash`) and `DealLine`'s four `Resolved*` columns are write-only from an
  `Orders.PreviewOrder` response, so the "sales never computes money" guarantee is structural from the
  first migration rather than retrofitted.

  Cross-app references are soft wherever the target app may be absent (DG-6), which is what lets this
  baseline stand up with only `bizapps-common` present.

  **Enforcement.** `scripts/assert-no-vocabulary-comparisons.mjs` is the CI grep master plan §3 asks for,
  added before any server logic exists so it starts green and stays green: no server file may compare a
  status or stage _name_.

  Verified at three layers — generated stored procedures (including both `DealTeamMember` D-6 arms and
  CHECK constraints refusing bad rows), GraphQL create/read/update/delete, and the real Explorer UI via a
  Playwright harness that creates a Pipeline and a Deal through generated forms, reads them back with
  foreign keys resolved to display names, updates, and deletes both.

### Patch Changes

- Updated dependencies [07dc10e]
- Updated dependencies [0691454]
- Updated dependencies [1da61e1]
- Updated dependencies [57d29f0]
- Updated dependencies [c31077b]
- Updated dependencies [b309a07]
- Updated dependencies [a2abcfd]
- Updated dependencies [be23e16]
- Updated dependencies [da0f69f]
- Updated dependencies [b054bb3]
- Updated dependencies
- Updated dependencies [7f84812]
- Updated dependencies [9f9fa15]
- Updated dependencies [36ef1a4]
- Updated dependencies [9cbd3e1]
- Updated dependencies [38bc458]
- Updated dependencies [03a5fcc]
- Updated dependencies [7f92b70]
- Updated dependencies [55088ad]
- Updated dependencies [838188f]
- Updated dependencies [070bfb8]
- Updated dependencies [7744ea8]
- Updated dependencies [f5c95d9]
- Updated dependencies [b85293a]
- Updated dependencies [0ffb950]
  - @mj-biz-apps/sales-core-entities-server@5.1.0
  - @mj-biz-apps/sales-entities@5.1.0
  - @mj-biz-apps/sales-actions@5.1.0
