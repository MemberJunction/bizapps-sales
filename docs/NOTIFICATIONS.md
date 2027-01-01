# BizApps Sales — Unified Inbox Notifications

## 1. Overview & Architecture

BizApps Sales integrates with MemberJunction's **Unified Inbox** through `@memberjunction/notifications` (`NotificationEngine.Instance.SendNotification`) across three Sales notification workflows, while preserving `@memberjunction/communication-engine` (`CommunicationEngine.Instance.SendSingleMessage`) for external-only email digest recipients and delegating Close-Won operational handoff tasks to [`bizapps-tasks`](https://github.com/MemberJunction/bizapps-tasks).

Key architectural properties:

1. **Metadata-Driven Notification Types**: All three Sales `MJ: User Notification Types` records ship in [`metadata/notification-types/.sales-notification-types.json`](../metadata/notification-types/.sales-notification-types.json), synced via [`metadata/notification-types/.mj-sync.json`](../metadata/notification-types/.mj-sync.json).
2. **Centralized Notification Module**: `packages/CoreEntitiesServer/src/notifications/sales-notifications.ts` centralizes notification type constants (`SALES_NOTIFICATION_TYPES`), forward-compatible `ExtendedSendNotificationParams` (`priority`, `needsAction`, `sourceApplicationId`), batched employee-to-MJ-user resolution (`ResolveActiveUsersByEmployeeIDs` + `PickUserForEmployee`), and the three emitter functions (`SendSalesNotification`, `NotifyDealAssigned`, `NotifyDealClosed`, `NotifyWonDealsMissingOrders`).
3. **Application Tagging & Forward Compatibility**: Every Sales notification stamps `sourceApplicationId` via `ResolveSalesApplicationID()` (resolving `Sales` from metadata or falling back to its seeded UUID `D4F8A162-A001-4E71-B0A8-3F17C5E2D803`). `ExtendedSendNotificationParams` compiles cleanly against MJ `6.3.0-edge.7` while populating Edge 10+ Unified Inbox columns (`priority`, `needsAction`, `sourceApplicationId`).
4. **Post-Commit, Best-Effort Delivery**: Every notification call runs *after* database commits (deal save, team-member save, `CloseDealOperation` commit, or `DetectWonDealsWithUnconfirmedOrders` exception raise). Errors are logged via `LogError` and never fail a deal save, deal close, or nightly detector run.

```mermaid
flowchart LR
    DTM["DealTeamMemberEntityServer.Save()"] -->|"New / reassigned team member"| SN["sales-notifications.ts"]
    CLOSE["CloseDealOperation / DealEntityServer.Save()"] -->|"Closed Won / Closed Lost"| SN
    DET["DetectWonDealsWithUnconfirmedOrdersAction"] -->|"Newly raised missing-order deals"| SN
    SN --> NE["MJ NotificationEngine"] --> INBOX["MJ Unified Inbox"]

    DIGEST["RunLapsedCloseDateDigest (digest/run.ts)"] -->|"Internal MJ user (UserID present)"| NE
    DIGEST -->|"External-only recipient / recipientOverride"| CE["MJ CommunicationEngine (Email)"]

    CLOSE -->|"CloseWonTaskService (Order Review / Contract Processing)"| TASKS["bizapps-tasks (Task Assignment)"]
    TASKS --> INBOX
```

---

## 2. Notification Types

| Type Name | Trigger | Recipients | Priority | NeedsAction | Default Channels | Card Driver | Code Location |
|---|---|---|---|---|---|---|---|
| **Sales: Lapsed Close-Date Digest** | Weekly `RunLapsedCloseDateDigest` run (scheduled job `Sales — Lapsed Close Date Digest (weekly)`) for each active audience & deduplicated recipient whose employee links to an active MJ User (unless `dryRun` or `recipientOverride` is active). | Internal MJ users listed in `MJ_BizApps_Sales: Deal Digest Recipients` whose active `Employee` links to an active `MJ: Users` record (`LoadDigestRecipients` → `ResolveActiveUsersByEmployeeIDs` + `PickUserForEmployee`). | `Normal` | `true` in metadata (`dealsShown > 0` at runtime — `false` for all-clear empty digests) | In-App, Email (`DefaultInApp: true`, `DefaultEmail: true`, `DefaultSMS: false`) | Standard Unified Inbox card (deep-links to `MJ_BizApps_Sales: Deals`; includes `resourceRecordId` when exactly 1 deal is shown, and full `dealIds[]` + audience metadata in `resourceConfiguration`) | `packages/CoreEntitiesServer/src/digest/run.ts`, `packages/CoreEntitiesServer/src/digest/recipients.ts`, `packages/CoreEntitiesServer/src/notifications/sales-notifications.ts` |
| **Sales: Deal Assigned / Closed** | 1. **Assigned**: `DealTeamMemberEntityServer.Save()` adds a new active team member, swaps `EmployeeID`, moves a row onto a deal, or reactivates an inactive row.<br>2. **Closed**: `CloseDealOperation` (locking Won/Lost close, post-commit) or `DealEntityServer.Save()` (direct non-locking Won/Lost status transition) moves a deal into a Won or Lost status. | **Assigned**: The newly assigned employee's active MJ User (excluding self-assignment where `recipientUserId === contextUser.ID`).<br>**Closed**: Active deal team members + deal owner (`OwnerEmployeeID`) resolved to active MJ Users (excluding the acting user `contextUser.ID`). | `Normal` | `false` | In-App only (`DefaultInApp: true`, `DefaultEmail: false`, `DefaultSMS: false`) | Standard Unified Inbox card (deep-links to `MJ_BizApps_Sales: Deals` via `resourceEntityName` + `resourceRecordId`) | `packages/CoreEntitiesServer/src/notifications/sales-notifications.ts`, `packages/CoreEntitiesServer/src/DealTeamMemberEntityServer.ts`, `packages/CoreEntitiesServer/src/DealEntityServer.ts`, `packages/CoreEntitiesServer/src/CloseDealOperation.ts` |
| **Sales: Won Deal Missing Order** | Nightly `Sales.DetectWonDealsWithUnconfirmedOrders` action (`Sales — Won Deals With Unconfirmed Orders (nightly)`) creates one or more **new** `WON_DEAL_ORDER_NOT_CONFIRMED` finance exceptions in Accounting (`NewlyRaisedDeals`). | Deal owner (`OwnerUserID`, when uniquely linked to an MJ User) **plus** all users in the `Sales Ops` and `Sales Admin` roles (deduplicated per deal). | `High` | `true` | In-App, Email (`DefaultInApp: true`, `DefaultEmail: true`, `DefaultSMS: false`) | Standard Unified Inbox card (deep-links to `MJ_BizApps_Sales: Deals` via `resourceEntityName` + `resourceRecordId`) | `packages/CoreEntitiesServer/src/notifications/sales-notifications.ts`, `packages/CoreEntitiesServer/src/finance-exceptions/WonDealOrderDetector.ts`, `packages/Server/src/custom/won-deal-order-detector.action.ts` |

### Metadata Details (`metadata/notification-types/.sales-notification-types.json`)

| Type Name | Seeded Primary Key (`ID`) | `AllowUserPreference` | `AutoExpireDays` | `WrapInBrandKit` | `Icon` / `Color` | Sort `Priority` |
|---|---|---|---|---|---|---|
| **Sales: Lapsed Close-Date Digest** | `ACF6247D-9553-4414-AFAE-CE064043E5CF` | `true` | `14` | `true` | `fa-calendar-xmark` / `#D97706` | `20` |
| **Sales: Deal Assigned / Closed** | `CEE60ED2-AB40-4C21-9FCB-A58A8FFE36FC` | `true` | `30` | `true` | `fa-handshake` / `#2E7D32` | `25` |
| **Sales: Won Deal Missing Order** | `2EDCD8E9-9713-4C78-8B22-F2958DBA1690` | `true` | `30` | `true` | `fa-file-circle-exclamation` / `#B45309` | `10` |

> **Note on AI Record Digests vs. Lapsed Close-Date Digest**: BizApps Sales also ships an AI **Record Digest** definition (`sales.deal.briefing` / `Sales Deal Briefing` in `metadata/record-digest-types/.sales-record-digest-types.json` and `packages/Server/src/custom/record-digest-providers.ts`). Record Digests generate on-demand/briefing deal summaries for MJ's Record Digest subsystem and are separate from the weekly **Lapsed Close-Date Digest** notification flow.

---

## 3. App-Specific Deep Dives

### 3.1 `Sales: Deal Assigned / Closed`

Two distinct lifecycle triggers share the `Sales: Deal Assigned / Closed` notification type (distinguished in `resourceConfiguration.event` as `'deal-assigned'`, `'deal-closed-won'`, or `'deal-closed-lost'`):

- **Deal Team Assignment (`DealTeamMemberEntityServer.ts` → `NotifyDealAssigned`)**:
  - `DealTeamMemberEntityServer.Save()` computes `isNewAssignment` before `super.Save()`: true when the row is active and either newly created, assigned a different `EmployeeID`, moved from another `DealID`, or reactivated (`!before.isActive`).
  - After committing and restamping the parent deal(s), it calls `NotifyDealAssigned()`, which resolves the employee's active MJ User via `ResolveActiveUsersByEmployeeIDs` + `PickUserForEmployee`.
  - Title adapts to whether the role is the owner seat: `Assigned as deal owner: <DealLabel>` (`isOwnerRole: true`) vs. `Added to deal team: <DealLabel>`.
  - Self-assignments (`UUIDsEqual(recipientUserId, contextUser.ID)`) are suppressed so a rep adding themselves to a deal gets no redundant alert.
- **Deal Closed Won / Closed Lost (`CloseDealOperation.ts` & `DealEntityServer.ts` → `NotifyDealClosed`)**:
  - **Locking closes**: `DealEntityServer.Save()` routes locking status transitions through `CloseDealOperation`. Immediately after `db.CommitTransaction()` succeeds, `CloseDealOperation` invokes `deal.NotifyDealClosed({ isWon: target.IsWon, isLost: target.IsLost })`.
  - **Non-locking direct closes**: If a host configures a non-locking Won or Lost `DealStatusType`, `DealEntityServer.planDirectCloseNotification()` detects the transition from a non-Won/Lost prior status to a Won/Lost target status and fires `this.NotifyDealClosed(directCloseOutcome)` after saving. (Transitions that were already Won or Lost do not re-fire.)
  - **Recipients**: Gathers `ownerEmployeeId` plus every active (`IsActive = 1`) `MJ_BizApps_Sales: Deal Team Members` row on the deal, resolves each employee to an active MJ User, deduplicates by normalized UUID, and excludes the acting user (`contextUser.ID`).
  - **No Close-Won Task Duplication**: Operational Close-Won follow-up tasks (order review, contract processing) created by `CloseWonTaskService` (`packages/CoreEntitiesServer/src/CloseWonTaskService.ts`) notify their assignees via `bizapps-tasks` and are never duplicated by `NotifyDealClosed`.

### 3.2 `Sales: Won Deal Missing Order`

- **Detector (`WonDealOrderDetector.ts`)**: `DetectWonDealsWithUnconfirmedOrders()` reads the `WON_DEAL_ORDER_NOT_CONFIRMED` finance exception type configuration (`MinDaysSinceClose`) from Accounting, runs the saved query `Sales: Won Deals With Unconfirmed Orders`, resolves each owner's linked login(s), and raises finance exceptions in Accounting via `RaiseFinanceExceptions` with monthly deduplication key `${DealID}:${YYYY-MM}`.
- **Newly-Raised Handoff**: `applyRaiseOutput()` collects only deals where Accounting returned `Created === true` into `result.NewlyRaisedDeals` (`WonDealMissingOrderAlert[]`). Deals already raised earlier in the same month (`AlreadyRaised`) or skipped by Accounting (`SkippedByAccounting`) are **excluded** from `NewlyRaisedDeals`.
- **Action-Level Dispatch (`won-deal-order-detector.action.ts`)**: After `DetectWonDealsWithUnconfirmedOrders` succeeds, `DetectWonDealsWithUnconfirmedOrdersAction.detect()` calls `NotifyWonDealsMissingOrders(result.NewlyRaisedDeals, params.ContextUser)` in a non-fatal `try/catch`.
- **Recipients & Copy**: For each newly raised deal, `NotifyWonDealsMissingOrders` combines `alert.OwnerUserID` (when uniquely resolved) with all users holding the `Sales Ops` or `Sales Admin` roles (`resolveSalesOpsUserIDs`), deduplicated per deal. Titles distinguish missing orders (`Won deal missing order: Deal <num>`) from unconfirmed orders (`Won deal order not confirmed: Deal <num>`).
- **Complementary Audience with Accounting**: When `WON_DEAL_ORDER_NOT_CONFIRMED` is created in Accounting, Accounting notifies **non-creator Finance reviewers** via `Accounting: Finance Exception Raised` (excluding the deal owner per SoD). Sales complements this by notifying the **deal owner and Sales Ops** via `Sales: Won Deal Missing Order` so Sales can actually create or confirm the missing order.

### 3.3 The Internal MJ Digest Bridge (`digest/recipients.ts` & `digest/run.ts`)

The weekly **Lapsed Close-Date Digest** serves both internal MemberJunction users and external-only email recipients (for example, executives or board advisors who have an `Employee` row but no MJ login). Wave 4 bridges internal users onto `NotificationEngine` while preserving `CommunicationEngine` for external-only recipients:

1. **Recipient Loading & User Linking (`packages/CoreEntitiesServer/src/digest/recipients.ts`)**:
   - `LoadDigestRecipients(contextUser, portfolioWideAudienceIDs)` reads active `Deal Digest Recipients` joined to active `Employees` with non-blank email addresses.
   - For portfolio-wide audiences (`IsPortfolioWide = true`), `CompanyID` is cleared to `null` before calling `DedupeByEmail` (keyed on `AudienceTypeID | CompanyID | lower(Email)`), preventing duplicate deliveries when a person has multiple company rows under a portfolio-wide audience.
   - After deduplication, `LoadDigestRecipients` runs one batched query via `ResolveActiveUsersByEmployeeIDs(employeeIds)` (`MJ: Users` where `IsActive = 1 AND EmployeeID IN (...)`) and assigns each recipient `UserID = PickUserForEmployee(users, r.Email)` (preferring an exact email match when an employee has multiple active logins). If the user lookup fails, it logs the error and degrades cleanly to `UserID = null` (external email fallback).
2. **Per-Recipient Routing (`packages/CoreEntitiesServer/src/digest/run.ts`)**:
   - In `deliverOne()`, `const target = withOverride(recipient, options.recipientOverride)` and `const routeThroughNotifications = Boolean(target.UserID)`.
   - **Internal MJ Users (`UserID` present)**:
     - Delivered via `deliverViaNotificationEngine()` → `SendSalesNotification()` as `Sales: Lapsed Close-Date Digest`.
     - Populates `title` = rendered `Subject`, `message` = `BodyText.trim()`, `needsAction = dealsShown > 0` (so an all-clear empty digest with `SendWhenEmpty = true` lands with `needsAction: false`), `resourceEntityName = 'MJ_BizApps_Sales: Deals'`, `resourceRecordId` (when `dealIds.length === 1`), `resourceConfiguration` (audience, company, `dealsShown`, `truncated`, `today`, `dealIds[]`), and `templateData` (including rendered `BodyHtml` and `BodyText` so Brand Kit email delivery works if the user enables email).
     - **Zero `CommunicationEngine` prerequisites**: Internal deliveries do **not** require `DigestProvider` or `DigestFromAddress` (or company `Company Sender Identities`). `RunLapsedCloseDateDigest` only fails up front for an empty `DigestProvider` when `hasExternalRecipients && !hasInternalRecipients`.
   - **External-Only Recipients (`UserID` is `null`)**:
     - Resolves the sender identity via `ResolveSender()` (`packages/CoreEntitiesServer/src/digest/sender.ts`: company's default Mailbox in `MJ_BizApps_Common: Company Sender Identities`, falling back to the `DigestFromAddress` Sales Application Setting).
     - Sends a multipart (`HTMLBody` + `Body` text) email directly via `CommunicationEngine.Instance.SendSingleMessage` using the provider named in `DigestProvider`.
   - **Safe Rehearsals (`recipientOverride` & `dryRun`)**:
     - `withOverride()` explicitly sets `UserID: null` when `recipientOverride` is passed so rehearsal runs always deliver to the override address via `CommunicationEngine` and **never** push test alerts into a real executive's Unified Inbox.
     - `dryRun: true` renders all emails into `result.RenderedEmails` and calls neither `NotificationEngine` nor `CommunicationEngine`.

---

## 4. Deduplication Rules & Internal vs. External Boundary

### Deduplication & Idempotency Rules

| Mechanism | Rule / Invariant | Enforcement Point |
|---|---|---|
| **Lapsed Digest recipient dedup** | `DedupeByEmail` keys on `NormalizeUUID(AudienceTypeID) \| NormalizeUUID(CompanyID) \| lower(Email)`, with `CompanyID` cleared to `null` for portfolio-wide audiences so one person cannot receive the same portfolio digest twice while still receiving separate company-scoped digests per company. | `LoadDigestRecipients()` / `DedupeByEmail()` in `packages/CoreEntitiesServer/src/digest/recipients.ts` |
| **Digest scheduling concurrency** | Scheduled job `Sales — Lapsed Close Date Digest (weekly)` sets `ConcurrencyMode: "Skip"` and `MissedRunPolicy: "RunOnce"` so overlapping or delayed runs never double-deliver. | `metadata/scheduled-jobs/.sales-lapsed-close-date-scheduled-jobs.json` |
| **Won-deal missing order monthly dedup** | `WonDealOrderDetector` keys each finance exception on `${DealID}:${YYYY-MM}`. Only exceptions where Accounting returns `Created: true` enter `NewlyRaisedDeals`, so repeat nightly passes within the same month emit **zero** duplicate `Sales: Won Deal Missing Order` alerts (while an unresolved deal in a later month alerts again). | `buildException()` & `applyRaiseOutput()` in `packages/CoreEntitiesServer/src/finance-exceptions/WonDealOrderDetector.ts` |
| **Won-deal recipient dedup** | Deal owner and `Sales Ops` / `Sales Admin` role members are merged into a `Map` keyed by `NormalizeUUID(userId)`, so a Sales Ops user who also owns the deal gets one alert. | `NotifyWonDealsMissingOrders()` in `packages/CoreEntitiesServer/src/notifications/sales-notifications.ts` |
| **Deal team self-action suppression** | `NotifyDealAssigned` skips when `UUIDsEqual(recipientUserId, contextUser.ID)`; `NotifyDealClosed` skips the acting closer (`contextUser.ID`) and deduplicates overlapping owner + team rows by normalized `userId`. | `NotifyDealAssigned()` & `NotifyDealClosed()` in `packages/CoreEntitiesServer/src/notifications/sales-notifications.ts` |
| **Single-path deal close emission** | Locking closes notify once post-commit in `CloseDealOperation`; non-locking direct writes notify once in `DealEntityServer.Save()` only when transitioning *from* a non-Won/Lost status. | `CloseDealOperation.ts`, `DealEntityServer.ts` |
| **Zero Close-Won task duplication** | `CloseWonTaskService` tasks notify assignees through `bizapps-tasks`; `NotifyDealClosed` does not emit duplicate task notifications. | `CloseWonTaskService.ts`, `sales-notifications.ts` |

### Internal (`NotificationEngine`) vs. External (`CommunicationEngine`) Boundary

| Flow | Audience | Engine / Transport | Audit Trail & Preferences |
|---|---|---|---|
| `Sales: Deal Assigned / Closed` | Internal deal team members & owner (active MJ Users) | `NotificationEngine` (`SendNotification`) | `MJ: User Notifications` + user preferences (In-App default) |
| `Sales: Won Deal Missing Order` | Internal deal owner + `Sales Ops` / `Sales Admin` (active MJ Users) | `NotificationEngine` (`SendNotification`) | `MJ: User Notifications` + user preferences (In-App + Email default) |
| `Sales: Lapsed Close-Date Digest` (Internal) | Digest recipients with an active linked `MJ: Users` record (`UserID != null`, no `recipientOverride`) | `NotificationEngine` (`SendNotification`) | `MJ: User Notifications` + user preferences + Brand Kit email |
| Lapsed Close-Date Digest (External / Override) | Digest recipients without a linked MJ User (`UserID == null`) or any `recipientOverride` rehearsal | `CommunicationEngine.SendSingleMessage` (`DigestProvider` + `Company Sender Identities` / `DigestFromAddress`) | `MJ: Communication Logs` (multipart HTML + plain text) |
| Close-Won Order Review & Contract Processing Tasks | Internal Finance / Legal task assignees | `bizapps-tasks` (`CloseWonTaskService`) | `MJ_BizApps_Tasks: Tasks` + `MJ: User Notifications` |

---

## 5. Testing & Verification in MJ Explorer

### 5.1 Sync & Verify Notification Type Metadata

Push the notification type metadata to your MJ database:

```bash
mj sync push --dir metadata/notification-types
```

In **MJ Explorer**, open **Admin → User Notification Types** (`MJ: User Notification Types`) and confirm all three rows exist:
- **`Sales: Lapsed Close-Date Digest`** (`ACF6247D-9553-4414-AFAE-CE064043E5CF`): `DefaultPriority = Normal`, `DefaultNeedsAction = true`, `DefaultInApp = true`, `DefaultEmail = true`, `Icon = fa-calendar-xmark`, `Color = #D97706`, `AutoExpireDays = 14`.
- **`Sales: Deal Assigned / Closed`** (`CEE60ED2-AB40-4C21-9FCB-A58A8FFE36FC`): `DefaultPriority = Normal`, `DefaultNeedsAction = false`, `DefaultInApp = true`, `DefaultEmail = false`, `Icon = fa-handshake`, `Color = #2E7D32`, `AutoExpireDays = 30`.
- **`Sales: Won Deal Missing Order`** (`2EDCD8E9-9713-4C78-8B22-F2958DBA1690`): `DefaultPriority = High`, `DefaultNeedsAction = true`, `DefaultInApp = true`, `DefaultEmail = true`, `Icon = fa-file-circle-exclamation`, `Color = #B45309`, `AutoExpireDays = 30`.

### 5.2 Manual End-to-End Verification in MJ Explorer

1. **`Sales: Deal Assigned / Closed`**:
   - As **User A**, open any Deal and add **User B** (an `Employee` linked to an active `MJ: Users` row) on the **Internal team** grid. Sign in as **User B** and verify a **Normal** priority `Added to deal team: <Deal>` (or `Assigned as deal owner: <Deal>`) notification appears in the Unified Inbox linking directly to the Deal.
   - As **User A**, close the Deal as **Closed Won** or **Closed Lost**. Confirm **User B** receives `Deal closed Won: <Deal>` (or `Deal closed Lost: <Deal>`) while **User A** (the actor) does not receive a self-notification.
2. **`Sales: Lapsed Close-Date Digest` (Internal Bridge vs. External Fallback)**:
   - Configure one `Deal Digest Recipient` whose `Employee` is linked to an active MJ User (internal) and optionally one whose `Employee` has no MJ User (external, with `DigestProvider` & `DigestFromAddress` configured in `Sales` Application Settings).
   - First invoke the Lapsed Close-Date Digest agent/run with `{"dryRun": true}` to preview `RenderedEmails` without sending.
   - Run live without `recipientOverride`: confirm the internal user receives `Sales: Lapsed Close-Date Digest` in the Unified Inbox (`Needs you` when `dealsShown > 0`, non-actionable when `dealsShown === 0`), while the external-only recipient receives the HTML+text email logged in `MJ: Communication Logs`.
   - Re-run with `recipientOverride` and confirm the internal user's Unified Inbox is **not** notified.
3. **`Sales: Won Deal Missing Order`**:
   - Ensure the `WON_DEAL_ORDER_NOT_CONFIRMED` finance exception type is active in Accounting with `MinDaysSinceClose` configured, and have a Closed Won deal past the threshold whose order is missing or not `Confirmed`.
   - Run the `Sales.DetectWonDealsWithUnconfirmedOrders` action: confirm the deal owner and `Sales Ops` / `Sales Admin` users receive a **High** priority, **Needs you** notification (`Won deal missing order: Deal <num>` or `Won deal order not confirmed: Deal <num>`).
   - Re-run the action on the same day/month and verify **no duplicate notification** fires (Accounting reports `AlreadyRaised`).

### 5.3 Local Unit Test Commands

Run the Sales notification, digest bridge, and won-deal detector unit suites from the repository root:

```bash
# Run all Sales notification & digest bridge specs (146 tests across 5 files)
npx vitest run \
  packages/CoreEntitiesServer/src/__tests__/SalesNotifications.test.ts \
  packages/CoreEntitiesServer/src/__tests__/DigestRecipients.test.ts \
  packages/CoreEntitiesServer/src/__tests__/DigestRun.test.ts \
  packages/CoreEntitiesServer/src/__tests__/WonDealOrderDetector.test.ts \
  packages/Server/src/__tests__/won-deal-order-detector.action.test.ts

# Or run the full repository unit suite
pnpm run test:unit
```
