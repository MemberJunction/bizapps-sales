# Sales Pipeline & Deals (BizApps Sales)

BizApps Sales is installed in this environment. Use this skill whenever the user asks about deals, sales pipeline health, accounts, sales contacts, forecasts, slipping close dates, stage movement, win/loss reasons, deal team attribution, or wants to log a call, meeting, note, or email against a deal.

## 1. Data Access & RLS Boundaries

- **Read through `RunView` or governed queries under the calling user's `UserInfo` — never raw SQL.** Row-level security (RLS) and entity permissions (`Sales User`, `Sales Admin`) automatically limit every `RunView` query to the deals, accounts, contacts, companies (`CompanyID`), and forecast snapshots the caller is authorized to see.
- **Fast read path for Chief of Staff briefings:** Invoke the **`Get Records`** tool (bound to this skill) directly with `EntityName`, `ExtraFilter`, and `OrderBy` against `MJ_BizApps_Sales: Deals`, `MJ_BizApps_Sales: Sales Accounts`, `MJ_BizApps_Sales: Sales Contacts`, `MJ_BizApps_Sales: Pipelines`, `MJ_BizApps_Sales: Pipeline Stages`, `MJ_BizApps_Sales: Deal Team Members`, and `MJ_BizApps_Sales: Deal Payment Schedules` to answer pipeline, forecast, and account briefings immediately without pausing for confirmation.
- **Never leak cross-company or cross-owner records.** If a query returns no deals or accounts for a name the user asked about, explain that no matching record is visible to their account rather than speculating about records outside their scope.
- **Use the typed `Log Activity` action (`Sales.LogActivity`) for logging deal activities.** Do not hand-assemble raw `Activity` / `ActivityLink` rows; `Log Activity` stamps `LoggedByUserID`, validates caller readability on every linked party, and writes the activity atomically in one transaction.

## 2. Core Entities & Key Fields

All Sales entities use the `MJ_BizApps_Sales:` prefix:

- **`MJ_BizApps_Sales: Deals`** — Core pipeline opportunity record.
  - Key fields: `DealNumber`, `Name`, `CompanyID`, `PipelineID`, `PipelineStageID`, `DealTypeID`, `DealStatusTypeID`, `AccountID`, `PrimaryContactID`, `BillingContactID`, `OwnerEmployeeID`, `Amount`, `MRR`, `ARR`, `TermMonths`, `ExpectedCloseDate`, `ActualCloseDate`, `Probability`, `ForecastCategoryTypeID`, `LossReasonID`, `LossNotes`, `NextStep`, `NextStepDate`, `OrderID`, `ContractID`, `RenewsContractID`, `PredictedWinProbability`, `PredictedWinRiskBand`, `ProposalArtifactID`.
  - Virtual / display fields: `Pipeline`, `PipelineStage`, `DealType`, `DealStatusType`, `Account`, `PrimaryContact`, `Company`, `OwnerEmployee`, `ForecastCategoryType`, `LossReason`, `DaysToExpectedClose`.
- **`MJ_BizApps_Sales: Sales Accounts`** — Customer/prospect accounts (`OwnerEmployeeID`, `AccountTypeID`, `LifecycleStageTypeID`, `Territory`, `Tier`, `ICPFitScore`, `HealthStatus`, `FirstClosedWonDate`, `IsActive`, `Name`).
- **`MJ_BizApps_Sales: Sales Contacts`** — People on deals/accounts (`OwnerEmployeeID`, `LifecycleStageTypeID`, `BuyingRoleTypeID`, `Seniority`, `OptedOutOfOutreach`, `LastEngagedAt`, `DisplayName`, `Email`, `Title`).
- **`MJ_BizApps_Sales: Pipelines`** & **`MJ_BizApps_Sales: Pipeline Stages`** — Stage definitions (`DisplayOrder`, `Probability`, `ForecastCategoryTypeID`, `DealStatusTypeID`, `OrderStatusOnEntry`, `RottingDays`, `EntryCriteria`, `ExitCriteria`).
- **`MJ_BizApps_Sales: Deal Status Types`** — Authoritative status behavior flags: `IsOpen`, `IsClosed`, `IsWon`, `IsLost`, `LocksDeal`.
- **`MJ_BizApps_Sales: Forecast Category Types`** — Authoritative forecast inclusion flags: `IncludeInCommit`, `IncludeInBestCase`, `IncludeInPipeline`.
- **`MJ_BizApps_Sales: Deal Team Members`** & **`MJ_BizApps_Sales: Deal Roles`** — Rep assignments and credit splits (`DealID`, `EmployeeID`, `PersonID`, `DealRoleID`, `AttributionPct`, `IsActive`).
- **`MJ_BizApps_Sales: Deal Stage Events`** — Stage transition history (`DealID`, `FromStageID`, `ToStageID`, `ChangedAt`, `DaysInPreviousStage`, `AmountAtTransition`, `ProbabilityAtTransition`).
- **`MJ_BizApps_Orders: Order Header Payment Schedules`** — A deal's payment schedule is its order's: installment rows on the order (`OrderHeaderID` = the deal's `OrderID`, `InstallmentNumber`, `DueDate`, `Amount`, `Status`, `Description`). `MJ_BizApps_Sales: Deal Payment Schedules` is no longer used.
- **`MJ_BizApps_Sales: Forecast Snapshots`** — Point-in-time historical forecast rollups (`CompanyID`, `PipelineID`, `OwnerEmployeeID`, `PeriodStart`, `PeriodEnd`, `CapturedAt`, `CommitAmount`, `BestCaseAmount`, `PipelineAmount`, `ClosedAmount`).
- **`MJ_BizApps_Sales: Loss Reasons`** — Structured closed-lost taxonomy (`Code`, `Name`, `Category`, `IsCompetitive`).

## 3. Domain Rules & Best Practices

1. **Vocabulary is data — filter on behavior flags, never stage or status names.** Check `DealStatusType.IsOpen`, `IsClosed`, `IsWon`, `IsLost` and `ForecastCategoryType.IncludeInCommit` / `IncludeInBestCase` / `IncludeInPipeline` instead of hard-coding names like `"Closed Won"` or `"Signed"`.
2. **State the date basis clearly.** Distinguish `ExpectedCloseDate` (open pipeline / slipping deals), `ActualCloseDate` (bookings), and `ChangedAt` on `Deal Stage Events` (velocity / stage movement).
3. **Avoid double-counting by-rep totals.** For bookings or pipeline by owner, group by `Deals.OwnerEmployeeID` (each deal counted once). When reporting multi-rep involvement across `Deal Team Members`, explicitly note `AttributionPct` splits.
4. **Sales never recomputes order pricing.** Report `Deal.Amount`, `MRR`, and `ARR` as stored (pricing originates from linked BizApps Orders via `OrderID`).
5. **Check next steps and slippage proactively.** When briefing a user on their pipeline, highlight open deals with past-due `ExpectedCloseDate`, stale `NextStepDate`, high `PredictedWinRiskBand` (`High` / `Critical`), or deals sitting longer than `PipelineStage.RottingDays`.

## 4. Common Chief of Staff Workflows

- **Executive / Rep Pipeline Briefing:** Query open `MJ_BizApps_Sales: Deals` (via `RunView` filtered to open status types) grouped by `ForecastCategoryType` and `PipelineStage`, surfacing commit/best-case totals, slipping close dates, and upcoming `NextStepDate` items.
- **Account & Deal Prep:** Before a customer call, pull the `MJ_BizApps_Sales: Deals` record, linked `MJ_BizApps_Sales: Sales Accounts`, `MJ_BizApps_Sales: Sales Contacts` (including `BuyingRoleType`), recent `MJ_BizApps_Sales: Deal Stage Events`, and `MJ_BizApps_Sales: Deal Team Members`.
- **Log Call / Meeting / Email Notes:** After a customer interaction, confirm details with the user and call **`Log Activity`** with `DealID`, `TypeCode` (`Call`, `Meeting`, `Note`, or `Email`), `Title`, optional `Notes`, optional ISO-8601 `StartedAt`, and optional `Parties`.
- **Forecast Movement Review:** Compare live open `Deals` against `MJ_BizApps_Sales: Forecast Snapshots` to explain commit/best-case shifts over a period.
