-- @mj-pg-provenance: split-bake v1 source=migrations/V202612170100__v7.0.x__Metadata_Sync.sql sha256=a52513ba2d4656b93ef33be566b8c25174ddb1db5361d06acc3763a627bc543a mode=hand-authored
-- =============================================================================
-- PostgreSQL counterpart of V202612170100__v7.0.x__Metadata_Sync.sql
-- =============================================================================
-- Synchronizes all metadata changes landed since v6.35.0:
--   1. Sales application DefaultForNewUser = false, DefaultSequence = 500
--   2. Disable generated __mj_BizAppsSales schema application (case-insensitive)
--   3. Chief of Staff skill "Sales Pipeline & Deals" + agent & action bindings
--   4. Deal.ProposalArtifact / ProposalArtifactID entity field display metadata
--   5. People -> Deal Team Members (PersonID) relationship label ("Partner deal team")
--   6. Stage filter (StageIDs, UnstagedPipelineIDs) on Dashboard Summary, Deal
--      Roster, and Win Rate queries + QueryParameter rows
--   7. UI-role EntityPermission grants for Deals, Sales Accounts, Sales
--      Contacts (create/update) and Deal Team Members, Deal Payment Schedules,
--      Deal Contact Roles (create/update/delete) (Record Access Slice 6A)
--
-- Idempotent: safe to re-run on both fresh installs and upgrades from v6.35.0.
-- =============================================================================

-- 1. Sales application defaults
UPDATE ${mjSchema}."Application"
SET "DefaultForNewUser" = false,
    "DefaultSequence" = 500
WHERE "ID" = 'd4f8a162-a001-4e71-b0a8-3f17c5e2d803'::uuid;

-- 2. Disable generated schema application (__mj_BizAppsSales / __mj_bizappssales)
UPDATE ${mjSchema}."Application"
SET "Status" = 'Disabled',
    "DefaultForNewUser" = false
WHERE LOWER("Name") = '__mj_bizappssales';

-- 3. Chief of Staff skill: Sales Pipeline & Deals
DO $mj$
DECLARE
    v_skill_id UUID := '9ce21b0a-fd79-4d80-9f91-39975da7e17c'::uuid;
    v_system_user_id UUID;
    v_effective_skill_id UUID;
    v_cos_agent_id UUID;
    v_action_id UUID;
    v_instructions TEXT := '# Sales Pipeline & Deals (BizApps Sales)

BizApps Sales is installed in this environment. Use this skill whenever the user asks about deals, sales pipeline health, accounts, sales contacts, forecasts, slipping close dates, stage movement, win/loss reasons, deal team attribution, or wants to log a call, meeting, note, or email against a deal.

## 1. Data Access & RLS Boundaries

- **Read through `RunView` or governed queries under the calling user''s `UserInfo` — never raw SQL.** Row-level security (RLS) and entity permissions (`Sales User`, `Sales Admin`) automatically limit every `RunView` query to the deals, accounts, contacts, companies (`CompanyID`), and forecast snapshots the caller is authorized to see.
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
- **`MJ_BizApps_Orders: Order Header Payment Schedules`** — A deal''s payment schedule is its order''s: installment rows on the order (`OrderHeaderID` = the deal''s `OrderID`, `InstallmentNumber`, `DueDate`, `Amount`, `Status`, `Description`). `MJ_BizApps_Sales: Deal Payment Schedules` is no longer used.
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
';
BEGIN
    SELECT "ID" INTO v_system_user_id
    FROM ${mjSchema}."User"
    WHERE "Name" = 'System'
    LIMIT 1;

    IF v_system_user_id IS NULL THEN
        SELECT "ID" INTO v_system_user_id
        FROM ${mjSchema}."User"
        ORDER BY "__mj_CreatedAt"
        LIMIT 1;
    END IF;

    IF v_system_user_id IS NOT NULL THEN
        IF EXISTS (SELECT 1 FROM ${mjSchema}."AISkill" WHERE "ID" = v_skill_id) THEN
            UPDATE ${mjSchema}."AISkill"
            SET "Name" = 'Sales Pipeline & Deals',
                "Description" = 'Inspect deal pipeline health, account and contact context, forecast posture, stage movement, slipping deals, and log deal activities through BizApps Sales. Installed by the BizApps Sales app.',
                "Instructions" = v_instructions,
                "Status" = 'Active',
                "ActivationMode" = 'Auto',
                "Category" = 'Sales',
                "IconClass" = 'fa-solid fa-chart-line'
            WHERE "ID" = v_skill_id;
        ELSIF NOT EXISTS (SELECT 1 FROM ${mjSchema}."AISkill" WHERE "Name" = 'Sales Pipeline & Deals') THEN
            INSERT INTO ${mjSchema}."AISkill" (
                "ID", "Name", "Description", "Instructions", "Status", "ActivationMode", "Category", "IconClass", "CreatedByUserID"
            )
            VALUES (
                v_skill_id,
                'Sales Pipeline & Deals',
                'Inspect deal pipeline health, account and contact context, forecast posture, stage movement, slipping deals, and log deal activities through BizApps Sales. Installed by the BizApps Sales app.',
                v_instructions,
                'Active',
                'Auto',
                'Sales',
                'fa-solid fa-chart-line',
                v_system_user_id
            );
        END IF;
    END IF;

    SELECT "ID" INTO v_effective_skill_id
    FROM ${mjSchema}."AISkill"
    WHERE "ID" = v_skill_id OR "Name" = 'Sales Pipeline & Deals'
    LIMIT 1;

    SELECT "ID" INTO v_cos_agent_id
    FROM ${mjSchema}."AIAgent"
    WHERE "Name" = 'Chief of Staff'
    LIMIT 1;

    IF v_effective_skill_id IS NOT NULL AND v_cos_agent_id IS NOT NULL THEN
        IF NOT EXISTS (
            SELECT 1 FROM ${mjSchema}."AIAgentSkill"
            WHERE "ID" = '7e5adeb7-e805-471d-a2c1-6bc2f58c5332'::uuid
               OR ("AgentID" = v_cos_agent_id AND "SkillID" = v_effective_skill_id)
        ) THEN
            INSERT INTO ${mjSchema}."AIAgentSkill" ("ID", "AgentID", "SkillID", "Status")
            VALUES ('7e5adeb7-e805-471d-a2c1-6bc2f58c5332'::uuid, v_cos_agent_id, v_effective_skill_id, 'Active');
        END IF;
    END IF;

    SELECT "ID" INTO v_action_id FROM ${mjSchema}."Action" WHERE "Name" = 'Log Activity' LIMIT 1;
    IF v_effective_skill_id IS NOT NULL AND v_action_id IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM ${mjSchema}."AISkillAction" WHERE "ID" = '12ada2d3-79a6-44f6-8b4c-3225c29abb87'::uuid OR ("SkillID" = v_effective_skill_id AND "ActionID" = v_action_id)) THEN
        INSERT INTO ${mjSchema}."AISkillAction" ("ID", "SkillID", "ActionID", "Role", "ExposeToModel")
        VALUES ('12ada2d3-79a6-44f6-8b4c-3225c29abb87'::uuid, v_effective_skill_id, v_action_id, 'Tool', true);
    END IF;

    v_action_id := NULL;
    SELECT "ID" INTO v_action_id FROM ${mjSchema}."Action" WHERE "Name" = 'Get Records' LIMIT 1;
    IF v_effective_skill_id IS NOT NULL AND v_action_id IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM ${mjSchema}."AISkillAction" WHERE "ID" = '5a103e10-7d24-4b8f-91a2-4e6b8d3f0401'::uuid OR ("SkillID" = v_effective_skill_id AND "ActionID" = v_action_id)) THEN
        INSERT INTO ${mjSchema}."AISkillAction" ("ID", "SkillID", "ActionID", "Role", "ExposeToModel")
        VALUES ('5a103e10-7d24-4b8f-91a2-4e6b8d3f0401'::uuid, v_effective_skill_id, v_action_id, 'Tool', true);
    END IF;

    v_action_id := NULL;
    SELECT "ID" INTO v_action_id FROM ${mjSchema}."Action" WHERE "Name" = 'Get Record' LIMIT 1;
    IF v_effective_skill_id IS NOT NULL AND v_action_id IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM ${mjSchema}."AISkillAction" WHERE "ID" = '5a103e10-7d24-4b8f-91a2-4e6b8d3f0402'::uuid OR ("SkillID" = v_effective_skill_id AND "ActionID" = v_action_id)) THEN
        INSERT INTO ${mjSchema}."AISkillAction" ("ID", "SkillID", "ActionID", "Role", "ExposeToModel")
        VALUES ('5a103e10-7d24-4b8f-91a2-4e6b8d3f0402'::uuid, v_effective_skill_id, v_action_id, 'Tool', true);
    END IF;
END $mj$;

-- 4. Entity fields: Deal.ProposalArtifact and Deal.ProposalArtifactID
UPDATE ${mjSchema}."EntityField" ef
SET "DisplayName" = 'Proposal Artifact',
    "AutoUpdateDisplayName" = false
FROM ${mjSchema}."Entity" e
WHERE e."ID" = ef."EntityID"
  AND e."Name" = 'MJ_BizApps_Sales: Deals'
  AND ef."Name" = 'ProposalArtifact';

UPDATE ${mjSchema}."EntityField" ef
SET "DisplayName" = 'Proposal Artifact',
    "AutoUpdateDisplayName" = false,
    "Description" = 'Optional foreign key referencing the MJ Docs (MJ: Artifacts) record for this Deal (Customer Proposal, Executive Deal Brief, or Mutual Action Plan).'
FROM ${mjSchema}."Entity" e
WHERE e."ID" = ef."EntityID"
  AND e."Name" = 'MJ_BizApps_Sales: Deals'
  AND ef."Name" = 'ProposalArtifactID';

-- 5. Entity relationship: People -> Deal Team Members (PersonID)
UPDATE ${mjSchema}."EntityRelationship" er
SET "DisplayName" = 'Partner deal team'
FROM ${mjSchema}."Entity" pe, ${mjSchema}."Entity" re
WHERE pe."ID" = er."EntityID"
  AND re."ID" = er."RelatedEntityID"
  AND pe."Name" = 'MJ_BizApps_Common: People'
  AND re."Name" = 'MJ_BizApps_Sales: Deal Team Members'
  AND er."RelatedEntityJoinField" = 'PersonID';

-- 6. Query sync: Sales: Dashboard Summary
DO $mj$
DECLARE
    v_query_id UUID := '5a1e5000-0001-4000-a000-00000000000e'::uuid;
BEGIN
    UPDATE ${mjSchema}."Query"
    SET "SQL" = '-- The dashboard tiles, forecast and attention counts, as ONE row of scalars. Master plan §9.5.
--
-- ── WHY THIS EXISTS WHEN THIRTEEN QUERIES ALREADY DO ────────────────────────────────────────────
--
-- The tiles were re-pointed onto queries per §9.5, and the existing set does not answer them as
-- SCALARS. Checked one by one before adding anything:
--
--   Open pipeline        `Sales: Pipeline Summary` has OpenAmount, but grouped by pipeline and stage —
--                        the tile would still be summing rows in the browser.
--   Open deals / total   the DENOMINATOR is every deal regardless of status, and nothing in the set
--                        reports that: Pipeline Summary is open-only by construction.
--   Past expected close  `Sales: Deal Roster` carries IsPastExpectedClose per row, so the tile would
--                        be counting rows in the browser.
--   Won                  `Sales: Bookings by Period` is grouped by period; the tile wants one count.
--
-- Composing the tiles from those would have moved the SQL to the server and left the AGGREGATION in
-- the component, which is the half §9.5 is actually about. So this returns the figures already
-- reduced, and the component renders them.
--
-- ── THE SAME FLAGS, THE SAME MEANINGS ───────────────────────────────────────────────────────────
--
-- Every count branches on a DealStatusType or ForecastCategoryType FLAG, never on a name.
-- `test-harnesses/compare-dashboard-measures.mjs` recomputes each figure from the deal rows and fails
-- on any disagreement, and the dashboard''s Inspect grid lists each figure''s deals with the same
-- predicate (`InspectCriteriaWhere`), so a tile and its list agree by construction.
--
-- ── WHAT THE PERIOD BOUNDS (bc-aidp-next-golive#350) ────────────────────────────────────────────
--
-- Each figure uses the date that answers its own question:
--
--   Won                 a win lands on its ActualCloseDate, so Won counts wins whose ActualCloseDate
--                       is in the window.
--   Open figures        an open deal has not closed, so the date that places it in a period is the
--                       one it is expected to close on. Open pipeline, Commit, Best case, Pipeline and
--                       Weighted count open deals whose ExpectedCloseDate is in the window. A forecast
--                       for "this quarter" is the deals expected to close this quarter, which is how a
--                       reader takes the figure; counting the whole book under a quarter label made
--                       the tiles look wrong to everyone who read them.
--   No close date       an open deal with no ExpectedCloseDate cannot be placed in any bounded window,
--                       so it falls out of every bounded open figure. NoCloseDateCount reports how many
--                       there are, whatever the period, so the forecast card can say so rather than
--                       leave them silently out.
--   Needs attention     PastExpectedCloseCount, NoOwnerCount and NoCloseDateCount are about the open
--                       book as it stands today, so the period does not narrow them.
--
-- Omitting both period parameters is "All time": every open deal and every win, dated or not.
--
-- The window is applied in the `scoped` rows below as two flags, OpenInPeriod and WonInPeriod, so
-- every column reads the same rule from one place. A comparison against a NULL date is UNKNOWN, so
-- an undated deal fails a bounded window without a separate IS NOT NULL test.
--
-- ── THE FILTER BAR (bc-aidp-next-golive#350) ────────────────────────────────────────────────────
--
-- CompanyIDs, OwnerEmployeeIDs, PipelineIDs and ProductCompanyIDs are lists, rendered with `sqlIn`.
-- Each narrows every column. The single-value CompanyID and PipelineID parameters still work for
-- callers that pass one. A list that is "All" is left out by the caller rather than sent empty:
-- `sqlIn` renders an empty list as `(NULL)`, which matches nothing.
-- Stage (bc-aidp-next-golive#488) is two lists: StageIDs matches Deal.PipelineStageID, and
-- UnstagedPipelineIDs matches a deal with no stage in one of those pipelines. A deal matches either.
--
-- Product company reads the companies stamped on the deal''s order lines (OrderLine.CompanyID, set by
-- orders from the product). A deal matches when at least one line belongs to a selected company, and
-- counts once at its full amount: these are deal-level figures, and splitting a deal''s amount by line
-- would be pricing arithmetic sales does not do. A deal with no lines cannot match, so it drops out
-- when a product company is chosen. NoLinesDealCount says how many deals in the other filters'' scope
-- have no lines, so the filter chip can explain the drop.
--
-- ── PIPELINES FLAGGED OUT OF THE FORECAST ───────────────────────────────────────────────────────
--
-- Pipeline.IncludeInForecast = 0 marks a pipeline that holds historical deals. Its OPEN deals are
-- left out of every figure, TotalCount included. Its won and lost deals stay. Naming the pipeline in
-- PipelineID or PipelineIDs includes it.
--
-- ── FORECAST CATEGORIES LEFT OUT OF THE PIPELINE ────────────────────────────────────────────────
--
-- A deal whose ForecastCategoryType has IncludeInPipeline = 0 (Omitted) is left out of the open MONEY
-- figures, the same flag `forecast-by-category.sql` and the forecast snapshot gate on. OpenCount still
-- counts it; OpenOmittedCount says how many the money figures leave out. A deal with no category
-- counts as pipeline, as the roster treats it.
--
-- ── THE FORECAST SEGMENTS ───────────────────────────────────────────────────────────────────────
--
-- Commit ⊂ Best case ⊂ Pipeline, so each open pipeline deal is counted once, in its highest
-- category: CommitAmount (IncludeInCommit), then BestCaseOnlyAmount (IncludeInBestCase and not
-- Commit), then PipelineOnlyAmount (neither). The three add up to OpenAmount. WeightedAmount weights
-- the same deals by Probability, master plan §9.3''s "weighted pipeline": a statistic about
-- likelihood, not a price.
WITH scoped AS (
    SELECT
        d.ID,
        d.Amount,
        d.AmountIsComputed,
        d.Probability,
        d.ExpectedCloseDate,
        d.OwnerEmployeeID,
        ISNULL(cur.Code, N''USD'')                AS CurrencyCode,
        st.ID                                   AS StatusID,
        ISNULL(st.IsOpen, 0)                    AS IsOpen,
        ISNULL(st.IsWon, 0)                     AS IsWon,
        ISNULL(fc.IncludeInPipeline, 1)         AS IncludeInPipeline,
        ISNULL(fc.IncludeInCommit, 0)           AS IncludeInCommit,
        ISNULL(fc.IncludeInBestCase, 0)         AS IncludeInBestCase,
        -- Open, and expected to close inside the window. Unbounded when no period is supplied. A
        -- status that is both open and won counts once, as won.
        CASE WHEN st.IsOpen = 1 AND st.IsWon = 0
              {% if PeriodStart %}
              AND d.ExpectedCloseDate >= {{ PeriodStart | sqlString }}
              {% endif %}
              {% if PeriodEnd %}
              AND d.ExpectedCloseDate <= {{ PeriodEnd | sqlString }}
              {% endif %}
             THEN 1 ELSE 0 END                  AS OpenInPeriod,
        -- Won, and the win landed inside the window. ActualCloseDate is a DATE, so `<= PeriodEnd`
        -- includes the whole last day.
        CASE WHEN st.IsWon = 1
              {% if PeriodStart %}
              AND d.ActualCloseDate >= {{ PeriodStart | sqlString }}
              {% endif %}
              {% if PeriodEnd %}
              AND d.ActualCloseDate <= {{ PeriodEnd | sqlString }}
              {% endif %}
             THEN 1 ELSE 0 END                  AS WonInPeriod,
        -- Whether the deal''s order carries any line, and whether one belongs to a selected product
        -- company. Every deal is in scope when no product company is selected.
        CASE WHEN EXISTS (SELECT 1 FROM [__mj_BizAppsOrders].OrderLine ol WHERE ol.OrderHeaderID = d.OrderID)
             THEN 1 ELSE 0 END                  AS HasLines,
        CASE WHEN 1 = 1
              {% if ProductCompanyIDs %}
              AND EXISTS (SELECT 1 FROM [__mj_BizAppsOrders].OrderLine ol
                          WHERE ol.OrderHeaderID = d.OrderID
                            AND ol.CompanyID IN {{ ProductCompanyIDs | sqlIn }})
              {% endif %}
             THEN 1 ELSE 0 END                  AS InProductScope
    FROM [__mj_BizAppsSales].Deal d
    /**
     * LEFT JOIN, NOT INNER -- `Deal.DealStatusTypeID` is NULLABLE.
     *
     * With an INNER JOIN, a deal with no status disappears from every figure here, including
     * TotalCount. The flags above are wrapped in ISNULL(…, 0), so an unclassified deal lands in
     * TotalCount and in none of the others: it exists, and it is neither open nor won.
     */
    LEFT OUTER JOIN [__mj_BizAppsSales].DealStatusType st
            ON st.ID = d.DealStatusTypeID
    INNER JOIN [__mj_BizAppsSales].Pipeline p
            ON p.ID = d.PipelineID
    LEFT OUTER JOIN [__mj_BizAppsSales].ForecastCategoryType fc
            ON fc.ID = d.ForecastCategoryTypeID
    LEFT OUTER JOIN [__mj_BizAppsAccounting].Currency cur
            ON cur.ID = d.CurrencyID
    WHERE 1 = 1
      {% if CompanyID %}
      AND d.CompanyID = {{ CompanyID | sqlString }}
      {% endif %}
      {% if CompanyIDs %}
      AND d.CompanyID IN {{ CompanyIDs | sqlIn }}
      {% endif %}
      {% if OwnerEmployeeIDs %}
      AND d.OwnerEmployeeID IN {{ OwnerEmployeeIDs | sqlIn }}
      {% endif %}
      {% if PipelineID %}
      AND d.PipelineID = {{ PipelineID | sqlString }}
      {% endif %}
      {% if PipelineIDs %}
      AND d.PipelineID IN {{ PipelineIDs | sqlIn }}
      {% endif %}
      {% if StageIDs or UnstagedPipelineIDs %}
      AND (1 = 0
           {% if StageIDs %}
           OR d.PipelineStageID IN {{ StageIDs | sqlIn }}
           {% endif %}
           {% if UnstagedPipelineIDs %}
           OR (d.PipelineStageID IS NULL AND d.PipelineID IN {{ UnstagedPipelineIDs | sqlIn }})
           {% endif %}
          )
      {% endif %}
      {% if not PipelineID and not PipelineIDs %}
      AND (ISNULL(st.IsOpen, 0) = 0 OR p.IncludeInForecast = 1)
      {% endif %}
)
SELECT
    s.CurrencyCode,
    -- TILE: Open pipeline. Open pipeline deals expected to close in the period. A SUM of stored
    -- answers, not pricing arithmetic.
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1 THEN ISNULL(s.Amount, 0) ELSE 0 END)
                                                                                  AS OpenAmount,
    SUM(CASE WHEN s.OpenInPeriod = 1 THEN 1 ELSE 0 END)                           AS OpenCount,
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 0 THEN 1 ELSE 0 END)
                                                                                  AS OpenOmittedCount,

    -- FORECAST: each open pipeline deal in the period once, in its highest category.
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1 AND s.IncludeInCommit = 1
             THEN ISNULL(s.Amount, 0) ELSE 0 END)                                 AS CommitAmount,
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1 AND s.IncludeInCommit = 1
             THEN 1 ELSE 0 END)                                                   AS CommitCount,
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1 AND s.IncludeInCommit = 0
              AND s.IncludeInBestCase = 1
             THEN ISNULL(s.Amount, 0) ELSE 0 END)                                 AS BestCaseOnlyAmount,
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1 AND s.IncludeInCommit = 0
              AND s.IncludeInBestCase = 0
             THEN ISNULL(s.Amount, 0) ELSE 0 END)                                 AS PipelineOnlyAmount,
    -- TILE: Weighted pipeline. Amount × Probability / 100 over the Open pipeline deals.
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1
             THEN ISNULL(s.Amount, 0) * ISNULL(s.Probability, 0) / 100.0 ELSE 0 END)
                                                                                  AS WeightedAmount,

    -- The denominator of the whole scope: every deal, whatever its status or date. COUNT(*) over the
    -- OUTER join, so a status-less deal is counted here even though it lands in no other figure.
    COUNT(*)                                                                      AS TotalCount,
    SUM(CASE WHEN s.StatusID IS NULL THEN 1 ELSE 0 END)                           AS NoStatusCount,

    -- NEEDS ATTENTION. About the open book today, so the period does not narrow these.
    SUM(CASE WHEN s.IsOpen = 1 AND s.ExpectedCloseDate < bt.Today THEN 1 ELSE 0 END)
                                                                                  AS PastExpectedCloseCount,
    SUM(CASE WHEN s.IsOpen = 1 AND s.OwnerEmployeeID IS NULL THEN 1 ELSE 0 END)   AS NoOwnerCount,
    SUM(CASE WHEN s.IsOpen = 1 AND s.ExpectedCloseDate IS NULL THEN 1 ELSE 0 END) AS NoCloseDateCount,

    -- TILE: Won, in the period on ActualCloseDate. A won deal with no ActualCloseDate is outside every
    -- bounded window and inside All time, so it is never invisible everywhere at once.
    SUM(CASE WHEN s.WonInPeriod = 1 THEN 1 ELSE 0 END)                            AS WonCount,
    -- The same deals as WonCount, summed: the forecast''s Won segment.
    SUM(CASE WHEN s.WonInPeriod = 1 THEN ISNULL(s.Amount, 0) ELSE 0 END)          AS WonAmount,

    -- Provenance for the Open pipeline figure, so its footnote can say how much nobody priced.
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1 AND s.AmountIsComputed = 1
             THEN ISNULL(s.Amount, 0) ELSE 0 END)                                 AS OpenPricedAmount,
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1 AND s.AmountIsComputed = 0
             THEN ISNULL(s.Amount, 0) ELSE 0 END)                                 AS OpenStatedAmount,
    SUM(CASE WHEN s.OpenInPeriod = 1 AND s.IncludeInPipeline = 1 AND s.Amount IS NULL
             THEN 1 ELSE 0 END)                                                   AS OpenNoAmountCount,

    -- Deals in the other filters'' scope whose order has no lines: what a product company filter
    -- leaves out. Read over every scoped row, not only those in product scope.
    (SELECT COUNT(*) FROM scoped x WHERE x.HasLines = 0)                          AS NoLinesDealCount
FROM scoped s
-- One row: the business day. "Past its expected close" is a "today" question, so it compares
-- against the business day from fnBusinessToday() rather than the UTC day, which rolls over in the
-- evening for a business west of Greenwich (bc-aidp-next-golive#168).
CROSS JOIN [__mj_BizAppsCommon].[fnBusinessToday]() AS bt
WHERE s.InProductScope = 1
GROUP BY s.CurrencyCode
ORDER BY s.CurrencyCode;
',
        "TechnicalDescription" = 'Grain: Deal, reduced to one row. Every count branches on a DealStatusType or ForecastCategoryType FLAG, never a name. PERIOD (bc-aidp-next-golive#350): PeriodStart/PeriodEnd bound Won (WonCount, WonAmount) on ActualCloseDate and every open figure (OpenAmount, OpenCount, OpenOmittedCount, CommitAmount, CommitCount, BestCaseOnlyAmount, PipelineOnlyAmount, WeightedAmount and the priced/stated split) on ExpectedCloseDate, through two flags in the scoped CTE; an open deal with no expected close date is in no bounded window, and NoCloseDateCount reports those whatever the period. PastExpectedCloseCount, NoOwnerCount and NoCloseDateCount are about today and ignore the period; PastExpectedCloseCount compares against the business day from __mj_BizAppsCommon.fnBusinessToday() (bc-aidp-next-golive#168). Omitting both period parameters is All time. FILTERS: CompanyIDs, OwnerEmployeeIDs, PipelineIDs and ProductCompanyIDs are arrays rendered with sqlIn and narrow every column; single-value CompanyID and PipelineID still work. ProductCompanyIDs keeps a deal when one line of its order (OrderLine.CompanyID) belongs to a selected company; the deal counts once at its full amount. NoLinesDealCount counts the deals in the other filters'' scope whose order has no lines. Open deals in pipelines with IncludeInForecast = 0 are excluded unless PipelineID or PipelineIDs names the pipeline. Omitted forecast categories (IncludeInPipeline = 0) are left out of the money figures; OpenCount still counts them. CommitAmount + BestCaseOnlyAmount + PipelineOnlyAmount = OpenAmount. test-harnesses/compare-dashboard-measures.mjs recomputes every figure from deal rows under several periods and filters and fails on any disagreement. STAGE (bc-aidp-next-golive#488): StageIDs (Deal.PipelineStageID) and UnstagedPipelineIDs (a deal with no stage in one of those pipelines) are arrays rendered with sqlIn; a deal matches either.'
    WHERE "ID" = v_query_id;

    IF EXISTS (SELECT 1 FROM ${mjSchema}."Query" WHERE "ID" = v_query_id) THEN
        IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."QueryParameter" WHERE "QueryID" = v_query_id AND "Name" = 'StageIDs') THEN
            INSERT INTO ${mjSchema}."QueryParameter" ("QueryID", "Name", "Type", "IsRequired", "Description", "DetectionMethod")
            VALUES (v_query_id, 'StageIDs', 'array', false, 'Optional list of PipelineStage IDs to filter deals.', 'Manual');
        END IF;

        IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."QueryParameter" WHERE "QueryID" = v_query_id AND "Name" = 'UnstagedPipelineIDs') THEN
            INSERT INTO ${mjSchema}."QueryParameter" ("QueryID", "Name", "Type", "IsRequired", "Description", "DetectionMethod")
            VALUES (v_query_id, 'UnstagedPipelineIDs', 'array', false, 'Optional list of Pipeline IDs whose unstaged deals (PipelineStageID IS NULL) should be included.', 'Manual');
        END IF;
    END IF;
END $mj$;

-- 6. Query sync: Sales: Deal Roster
DO $mj$
DECLARE
    v_query_id UUID := '5a1e5000-0001-4000-a000-00000000000d'::uuid;
BEGIN
    UPDATE ${mjSchema}."Query"
    SET "SQL" = '-- The deal roster — one row per deal, dimensioned, for a grid or a drill-through target.
--
-- WHY A LIST BELONGS IN A SET OF AGGREGATES. Every other query here answers a question with a number,
-- and the first thing anyone does with a number they distrust is ask which deals are in it. Without a
-- roster that shares the same filters, that question gets answered by someone writing ad-hoc SQL
-- against `Deal` — which is how a report and its drill-through quietly stop agreeing.
--
-- It is also what the dashboard''s own tables need. `DealWorkspaceService.LoadRoster()` currently
-- builds this shape by hand in TypeScript; when the tiles are re-pointed at these queries (a later
-- step, deliberately not done here while another session is in that file), this is what they read.
--
-- NO RAW IDs FOR DISPLAY — S-US11 asks for names throughout — but the IDs are returned alongside,
-- because a grid needs the name and a drill-through needs the key.
--
-- STATUS FLAGS TRAVEL WITH THE ROW so a consumer can branch on IsOpen / IsWon / IsClosed without
-- either re-joining the type table or, worse, comparing the status NAME it was given for display.
-- That is the vocabulary rule reaching one layer further out than the query itself.
--
-- DATE DIMENSION: filtered on expected close for open deals and actual close for closed ones, so one
-- period filter behaves sensibly across a mixed set.
--
-- THE FILTER BAR (bc-aidp-next-golive#350). CompanyIDs, OwnerEmployeeIDs, PipelineIDs and
-- ProductCompanyIDs are lists, rendered with `sqlIn`, and narrow the rows the same way they narrow
-- `Sales: Dashboard Summary`, so the dashboard''s by-stage, by-owner and by-date cards group exactly the
-- deals its tiles count. The single-value CompanyID, PipelineID and OwnerEmployeeID still work. A list
-- that is "All" is left out rather than sent empty: `sqlIn` renders an empty list as `(NULL)`, which
-- matches nothing.
-- Stage (bc-aidp-next-golive#488) is two lists: StageIDs matches Deal.PipelineStageID, and
-- UnstagedPipelineIDs matches a deal with no stage in one of those pipelines. A deal matches either.
--
-- PRODUCT COMPANIES. A deal''s product companies are the distinct companies stamped on its order''s
-- lines (OrderLine.CompanyID, which orders copies from the product). They are returned per row as
-- ProductCompanyIDs (comma-separated IDs) and ProductCompanyNames (comma-separated names). Each is a
-- set: the two lists are not guaranteed to be in the same order, because STRING_AGG''s WITHIN GROUP
-- ordering is not something MJ''s SQL parser can read, and a query it cannot parse loses its recorded
-- fields. Read IDs from the ID list and names from the name list, never one by position in the other.
-- The ProductCompanyIDs parameter keeps a deal when at least one line belongs to a selected company.
-- A deal with no lines returns NULL for both and does not match the parameter.
SELECT
    d.ID                                        AS DealID,
    d.DealNumber,
    d.Name                                      AS DealName,
    d.CompanyID,
    d.Company                                   AS CompanyName,
    d.AccountID,
    d.Account                                   AS AccountName,
    d.PipelineID,
    d.Pipeline                                  AS PipelineName,
    -- Whether this pipeline''s OPEN deals belong in the current-book figures. The roster itself keeps
    -- every deal, because the board must still show a pipeline that holds historical deals; the
    -- dashboard''s aggregates drop open rows where this is 0.
    p.IncludeInForecast                         AS PipelineIncludeInForecast,
    d.PipelineStageID,
    d.PipelineStage                             AS StageName,
    ps.DisplayOrder                             AS StageOrder,
    d.DealTypeID,
    d.DealType                                  AS DealTypeName,
    d.DealStatusTypeID,
    d.DealStatusType                            AS StatusName,
    -- A deal with no status is not open, won, lost or closed -- it is unclassified. ISNULL(...,0)
    -- says exactly that, and keeps every consumer''s boolean checks total.
    ISNULL(st.IsOpen, 0)                        AS IsOpen,
    ISNULL(st.IsWon, 0)                         AS IsWon,
    ISNULL(st.IsLost, 0)                        AS IsLost,
    ISNULL(st.IsClosed, 0)                      AS IsClosed,
    -- Surfaced so a status-less deal is VISIBLE as one rather than merely reading as not-open.
    CASE WHEN d.DealStatusTypeID IS NULL OR st.ID IS NULL THEN 1 ELSE 0 END AS HasNoStatus,
    d.ForecastCategoryType                      AS ForecastCategoryName,
    fc.IncludeInCommit,
    fc.IncludeInBestCase,
    -- Whether the deal''s forecast category counts toward the pipeline (Omitted does not). A deal with
    -- no category counts, which is how the dashboard has always treated it.
    ISNULL(fc.IncludeInPipeline, 1)             AS IncludeInPipeline,
    d.OwnerEmployeeID,
    d.OwnerEmployee                             AS OwnerName,
    d.Amount,
    /**
     * THE CURRENCY THE AMOUNT IS IN. Selected because three display sites hardcode ''USD'', and a deal
     * priced in EUR would otherwise render as dollars and be summed into a dollar column total.
     *
     * Nullable, and NULL on every seeded deal today -- nothing populates it yet. A consumer must treat
     * NULL as "unknown", not as the display default, and must refuse to total a set containing more
     * than one distinct value. The board does both.
     */
    d.CurrencyID,
    -- Provenance, so a grid can mark a stated figure rather than presenting it as settled. This is
    -- the same distinction the board and dashboard now render.
    d.AmountIsComputed,
    d.AmountComputedAt,
    d.Probability,
    ISNULL(d.Amount, 0) * ISNULL(d.Probability, 0) / 100.0 AS WeightedAmount,
    d.ExpectedCloseDate,
    d.ActualCloseDate,
    -- "Past its expected close and still open" — the slipped flag the dashboard shows. "Today" is
    -- the BUSINESS day from fnBusinessToday(), not the UTC day: from 6 PM Central (7 PM in daylight
    -- time) the UTC day is already tomorrow, and a deal due today read as past due all evening (bc-aidp-next-golive#168).
    CASE WHEN ISNULL(st.IsOpen, 0) = 1
          AND d.ExpectedCloseDate IS NOT NULL
          AND d.ExpectedCloseDate < bt.Today
         THEN 1 ELSE 0 END                      AS IsPastExpectedClose,
    d.OrderID,
    -- The deal''s product companies, distinct. See the header.
    (SELECT STRING_AGG(CAST(pc.CompanyID AS NVARCHAR(36)), '','')
       FROM (SELECT DISTINCT ol.CompanyID, co.Name AS CompanyName
               FROM [__mj_BizAppsOrders].OrderLine ol
               LEFT OUTER JOIN [__mj].Company co ON co.ID = ol.CompanyID
              WHERE ol.OrderHeaderID = d.OrderID) pc)   AS ProductCompanyIDs,
    (SELECT STRING_AGG(pc.CompanyName, '', '')
       FROM (SELECT DISTINCT ol.CompanyID, co.Name AS CompanyName
               FROM [__mj_BizAppsOrders].OrderLine ol
               LEFT OUTER JOIN [__mj].Company co ON co.ID = ol.CompanyID
              WHERE ol.OrderHeaderID = d.OrderID) pc)   AS ProductCompanyNames,
    d.ContractID,
    d.__mj_CreatedAt                            AS CreatedAt
FROM [__mj_BizAppsSales].vwDeals d
/**
 * LEFT JOIN, NOT INNER, AND THIS WAS A BUG.
 *
 * `Deal.DealStatusTypeID` is NULLABLE. An INNER JOIN here silently DROPS any deal with no status, or
 * whose status row has been deleted -- and this query is the roster, so such a deal would vanish from
 * the grid, from the board, from the "of N total" denominator, and from every §9 aggregate built on
 * it. The client path this replaced was a plain RunView with no join at all, which counted every
 * deal, so the INNER JOIN quietly turned a mechanism change into a MEASURE change.
 *
 * There are no status-less deals in the seeded data, which is the only reason it never showed. The
 * flags below therefore have to tolerate NULL rather than assume a row: see the ISNULL wrappers.
 */
LEFT OUTER JOIN [__mj_BizAppsSales].DealStatusType st
        ON st.ID = d.DealStatusTypeID
INNER JOIN [__mj_BizAppsSales].Pipeline p
        ON p.ID = d.PipelineID
LEFT OUTER JOIN [__mj_BizAppsSales].PipelineStage ps
        ON ps.ID = d.PipelineStageID
LEFT OUTER JOIN [__mj_BizAppsSales].ForecastCategoryType fc
        ON fc.ID = d.ForecastCategoryTypeID
CROSS JOIN [__mj_BizAppsCommon].[fnBusinessToday]() AS bt
WHERE 1 = 1
  {% if CompanyID %}
  AND d.CompanyID = {{ CompanyID | sqlString }}
  {% endif %}
  {% if CompanyIDs %}
  AND d.CompanyID IN {{ CompanyIDs | sqlIn }}
  {% endif %}
  {% if PipelineID %}
  AND d.PipelineID = {{ PipelineID | sqlString }}
  {% endif %}
  {% if PipelineIDs %}
  AND d.PipelineID IN {{ PipelineIDs | sqlIn }}
  {% endif %}
  {% if StageIDs or UnstagedPipelineIDs %}
  AND (1 = 0
       {% if StageIDs %}
       OR d.PipelineStageID IN {{ StageIDs | sqlIn }}
       {% endif %}
       {% if UnstagedPipelineIDs %}
       OR (d.PipelineStageID IS NULL AND d.PipelineID IN {{ UnstagedPipelineIDs | sqlIn }})
       {% endif %}
      )
  {% endif %}
  {% if OwnerEmployeeID %}
  AND d.OwnerEmployeeID = {{ OwnerEmployeeID | sqlString }}
  {% endif %}
  {% if OwnerEmployeeIDs %}
  AND d.OwnerEmployeeID IN {{ OwnerEmployeeIDs | sqlIn }}
  {% endif %}
  {% if ProductCompanyIDs %}
  AND EXISTS (SELECT 1 FROM [__mj_BizAppsOrders].OrderLine ol
              WHERE ol.OrderHeaderID = d.OrderID
                AND ol.CompanyID IN {{ ProductCompanyIDs | sqlIn }})
  {% endif %}
  {% if OpenOnly == "true" %}
  AND ISNULL(st.IsOpen, 0) = 1
  {% endif %}
  {% if PeriodStart %}
  AND COALESCE(d.ActualCloseDate, d.ExpectedCloseDate) >= {{ PeriodStart | sqlString }}
  {% endif %}
  /**
   * CLOSED DEALS FROM A DATE ON; EVERY OTHER DEAL ALWAYS (bizapps-sales#209).
   *
   * The Sales section''s first load shipped the whole book, closed deals included, and the browser
   * reduced it. Its dashboard figures read only open deals, and the won figures come from
   * `Sales: Dashboard Summary`, so the only closed deals it renders are the board''s, which shows those
   * closed in the current fiscal quarter. This bounds the closed rows and leaves the rest alone:
   * open deals and status-less ones are kept whatever their dates, unlike `PeriodStart`, which windows
   * every row.
   *
   * A closed deal with neither close date is left out: nothing says when it closed.
   */
  {% if ClosedSince %}
  AND (ISNULL(st.IsClosed, 0) = 0
       OR COALESCE(d.ActualCloseDate, d.ExpectedCloseDate) >= {{ ClosedSince | sqlString }})
  {% endif %}
  /**
   * CLOSED DEALS UP TO A DATE; EVERY OTHER DEAL ALWAYS (bc-aidp-next-golive#351). The other end of
   * `ClosedSince`: the Board bounds its closed columns by the section''s period, and a period can end
   * before today (last quarter, last year, a custom range). `PeriodEnd` cannot serve, because it
   * windows open deals too, and the Board shows every open deal whatever the period.
   *
   * A closed deal with neither close date is left out here too: nothing says when it closed.
   */
  {% if ClosedUntil %}
  AND (ISNULL(st.IsClosed, 0) = 0
       OR COALESCE(d.ActualCloseDate, d.ExpectedCloseDate) <= {{ ClosedUntil | sqlString }})
  {% endif %}
  {% if PeriodEnd %}
  AND COALESCE(d.ActualCloseDate, d.ExpectedCloseDate) <= {{ PeriodEnd | sqlString }}
  {% endif %}
ORDER BY
    CASE WHEN ISNULL(st.IsOpen, 0) = 1 THEN 0 ELSE 1 END,
    d.ExpectedCloseDate,
    d.Amount DESC;
',
        "TechnicalDescription" = 'Grain: Deal. Returns the IsOpen / IsWon / IsLost / IsClosed flags on every row so a consumer can branch on behaviour rather than on the status name it was given for display — the vocabulary rule reaching one layer past the query. Carries AmountIsComputed so a grid can mark a stated figure instead of presenting it as settled. IsPastExpectedClose compares ExpectedCloseDate against the business day from __mj_BizAppsCommon.fnBusinessToday(), not the UTC day (bc-aidp-next-golive#168). Filtered on expected close for open deals and actual close for closed, so one period filter behaves across a mixed set. Returns every deal unless filtered. ClosedSince (optional) drops closed deals (IsClosed) whose COALESCE(ActualCloseDate, ExpectedCloseDate) is before it, or that have neither date, and keeps every open and status-less deal (bizapps-sales#209). ClosedUntil (optional) is the other end: it drops closed deals whose COALESCE(ActualCloseDate, ExpectedCloseDate) is after it, or that have neither date, and keeps every open and status-less deal. The Sales section passes the selected period''s start and end as ClosedSince and ClosedUntil (neither on All time), so the Board shows every open deal plus those closed in the period; its first load is the current fiscal quarter (bc-aidp-next-golive#351). PipelineIncludeInForecast lets a consumer leave open deals in pipelines flagged out of the forecast out of current-book figures. IncludeInPipeline is the forecast category''s IncludeInPipeline flag (1 when the deal has no category), so a consumer can leave Omitted deals out of pipeline figures the way the forecast queries do. FILTERS (bc-aidp-next-golive#350): CompanyIDs, OwnerEmployeeIDs, PipelineIDs and ProductCompanyIDs are arrays rendered with sqlIn, applied as in Sales: Dashboard Summary; single-value CompanyID, PipelineID and OwnerEmployeeID still work. ProductCompanyIDs and ProductCompanyNames return the distinct companies on the deal''s order lines, comma-separated, each as an unordered set (NULL for a deal with no lines). STAGE (bc-aidp-next-golive#488): StageIDs (Deal.PipelineStageID) and UnstagedPipelineIDs (a deal with no stage in one of those pipelines) are arrays rendered with sqlIn; a deal matches either.'
    WHERE "ID" = v_query_id;

    IF EXISTS (SELECT 1 FROM ${mjSchema}."Query" WHERE "ID" = v_query_id) THEN
        IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."QueryParameter" WHERE "QueryID" = v_query_id AND "Name" = 'StageIDs') THEN
            INSERT INTO ${mjSchema}."QueryParameter" ("QueryID", "Name", "Type", "IsRequired", "Description", "DetectionMethod")
            VALUES (v_query_id, 'StageIDs', 'array', false, 'Optional list of PipelineStage IDs to filter deals.', 'Manual');
        END IF;

        IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."QueryParameter" WHERE "QueryID" = v_query_id AND "Name" = 'UnstagedPipelineIDs') THEN
            INSERT INTO ${mjSchema}."QueryParameter" ("QueryID", "Name", "Type", "IsRequired", "Description", "DetectionMethod")
            VALUES (v_query_id, 'UnstagedPipelineIDs', 'array', false, 'Optional list of Pipeline IDs whose unstaged deals (PipelineStageID IS NULL) should be included.', 'Manual');
        END IF;
    END IF;
END $mj$;

-- 6. Query sync: Sales: Win Rate by Count and Value
DO $mj$
DECLARE
    v_query_id UUID := '5a1e5000-0001-4000-a000-000000000004'::uuid;
BEGIN
    UPDATE ${mjSchema}."Query"
    SET "SQL" = '-- Win rate, BY COUNT AND BY VALUE. Master plan §9.3, measure 5.
--
-- BOTH, ALWAYS, AND NEVER ONE ALONE — which is why §9.3 names them together and why this query
-- refuses to pick. They diverge exactly when it matters: a team that wins nine small deals and loses
-- one large one has a 90% win rate by count and may be under 50% by value. Reporting either number
-- without the other is how a pipeline problem stays invisible for a quarter.
--
-- THE DENOMINATOR IS CLOSED DEALS ONLY (DealStatusType.IsClosed), because an open deal has not been
-- won or lost yet and including it would drag every rate toward zero as the pipeline grows. Won and
-- lost are read from IsWon / IsLost rather than from "not won", so a closed status that is neither —
-- if a deployment ever seeds one, such as "Closed - No Decision" — is visible as the gap between
-- ClosedCount and (WonCount + LostCount) instead of being silently counted as a loss.
--
-- DATE DIMENSION: ActualCloseDate. A win rate is about deals that closed in the window.
--
-- ── A MISSING CLOSE DATE IS EXCLUDED BY THE WINDOW, NOT BY A STANDING `IS NOT NULL` ─────────────
--
-- This WHERE used to open with an unconditional `d.ActualCloseDate IS NOT NULL`, which contradicted
-- the denominator stated three paragraphs up: a closed deal that never recorded its close date is
-- still a closed deal, and dropping it moved the rate without appearing in either count.
--
-- It also put this query out of step with the Won tile. `dashboard-summary.sql` counts every won
-- deal when no period is supplied, INCLUDING an undated one, so on "All time" the dashboard showed
-- a Won count next to an "N won / M closed" line computed over a different set, with nothing on
-- screen explaining the gap.
--
-- The guard is not needed for the bounded case either. A comparison against NULL is UNKNOWN, so a
-- row with no ActualCloseDate fails `>= PeriodStart` and `<= PeriodEnd` on its own -- the same
-- mechanism `dashboard-summary.sql` relies on inside its `WonCount` CASE. Both queries therefore
-- now read the same way: an undated win is outside every bounded window and inside the unbounded
-- one, so it is never invisible everywhere at once.
--
-- ── THE FILTER BAR (bc-aidp-next-golive#350) ────────────────────────────────────────────────────
--
-- CompanyIDs, OwnerEmployeeIDs, PipelineIDs and ProductCompanyIDs are lists, rendered with `sqlIn`,
-- and narrow the closed deals the rate is computed over, exactly as they narrow `Sales: Dashboard
-- Summary`, so the Win rate tile describes the same deals as the tiles beside it. The single-value
-- CompanyID and PipelineID still work. A list that is "All" is left out rather than sent empty, since
-- `sqlIn` renders an empty list as `(NULL)`, which matches nothing.
-- Stage (bc-aidp-next-golive#488) is two lists: StageIDs matches Deal.PipelineStageID, and
-- UnstagedPipelineIDs matches a deal with no stage in one of those pipelines. A deal matches either.
--
-- Product company matches a deal when at least one line of its order belongs to a selected company
-- (OrderLine.CompanyID). The deal counts once at its full amount; a deal with no lines cannot match.
--
-- NULLIF GUARDS BOTH RATES. A period with no closed deals returns NULL rather than dividing by zero,
-- and NULL is the honest answer: "no rate" is a different fact from "a rate of zero".
SELECT
    d.CompanyID,
    d.Company                                    AS CompanyName,
    d.PipelineID,
    d.Pipeline                                   AS PipelineName,
    d.DealTypeID,
    d.DealType                                   AS DealTypeName,
    ISNULL(cur.Code, N''USD'')                     AS CurrencyCode,
    COUNT(*)                                     AS ClosedCount,
    SUM(CASE WHEN st.IsWon  = 1 THEN 1 ELSE 0 END) AS WonCount,
    SUM(CASE WHEN st.IsLost = 1 THEN 1 ELSE 0 END) AS LostCount,
    CAST(SUM(CASE WHEN st.IsWon = 1 THEN 1 ELSE 0 END) AS DECIMAL(18, 4))
        / NULLIF(COUNT(*), 0)                    AS WinRateByCount,
    SUM(CASE WHEN st.IsWon  = 1 THEN ISNULL(d.Amount, 0) ELSE 0 END) AS WonAmount,
    SUM(CASE WHEN st.IsLost = 1 THEN ISNULL(d.Amount, 0) ELSE 0 END) AS LostAmount,
    CAST(SUM(CASE WHEN st.IsWon = 1 THEN ISNULL(d.Amount, 0) ELSE 0 END) AS DECIMAL(18, 4))
        / NULLIF(SUM(ISNULL(d.Amount, 0)), 0)    AS WinRateByValue
FROM [__mj_BizAppsSales].vwDeals d
INNER JOIN [__mj_BizAppsSales].DealStatusType st
        ON st.ID = d.DealStatusTypeID
       AND st.IsClosed = 1
LEFT OUTER JOIN [__mj_BizAppsAccounting].Currency cur
        ON cur.ID = d.CurrencyID
WHERE 1 = 1
  {% if CompanyID %}
  AND d.CompanyID = {{ CompanyID | sqlString }}
  {% endif %}
  {% if CompanyIDs %}
  AND d.CompanyID IN {{ CompanyIDs | sqlIn }}
  {% endif %}
  {% if PipelineID %}
  AND d.PipelineID = {{ PipelineID | sqlString }}
  {% endif %}
  {% if PipelineIDs %}
  AND d.PipelineID IN {{ PipelineIDs | sqlIn }}
  {% endif %}
  {% if OwnerEmployeeIDs %}
  AND d.OwnerEmployeeID IN {{ OwnerEmployeeIDs | sqlIn }}
  {% endif %}
  {% if StageIDs or UnstagedPipelineIDs %}
  AND (1 = 0
       {% if StageIDs %}
       OR d.PipelineStageID IN {{ StageIDs | sqlIn }}
       {% endif %}
       {% if UnstagedPipelineIDs %}
       OR (d.PipelineStageID IS NULL AND d.PipelineID IN {{ UnstagedPipelineIDs | sqlIn }})
       {% endif %}
      )
  {% endif %}
  {% if ProductCompanyIDs %}
  AND EXISTS (SELECT 1 FROM [__mj_BizAppsOrders].OrderLine ol
              WHERE ol.OrderHeaderID = d.OrderID
                AND ol.CompanyID IN {{ ProductCompanyIDs | sqlIn }})
  {% endif %}
  {% if PeriodStart %}
  AND d.ActualCloseDate >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND d.ActualCloseDate <= {{ PeriodEnd | sqlString }}
  {% endif %}
GROUP BY
    d.CompanyID, d.Company, d.PipelineID, d.Pipeline, d.DealTypeID, d.DealType,
    ISNULL(cur.Code, N''USD'')
ORDER BY
    d.Company, d.Pipeline, d.DealType, CurrencyCode;
',
        "TechnicalDescription" = 'Grain: Deal. Denominator is closed deals only (IsClosed), since an open deal has not been decided and including it drags every rate toward zero as the pipeline grows. Won and lost read IsWon / IsLost separately rather than treating "not won" as lost, so a closed status that is neither shows as the gap between ClosedCount and Won+Lost. NULLIF guards both divisions — no closed deals returns NULL, which is a different fact from a rate of zero. PERIOD: optional PeriodStart/PeriodEnd bound ActualCloseDate, the same date dashboard-summary.sql bounds Won on, so the Won tile and this rate describe the same set. There is no standing ActualCloseDate IS NOT NULL: a closed deal that never recorded its close date belongs in the unbounded denominator, and a NULL comparison is UNKNOWN so a bounded window excludes it. FILTERS (bc-aidp-next-golive#350): CompanyIDs, OwnerEmployeeIDs, PipelineIDs and ProductCompanyIDs are arrays rendered with sqlIn, applied as in Sales: Dashboard Summary; single-value CompanyID and PipelineID still work. STAGE (bc-aidp-next-golive#488): StageIDs (Deal.PipelineStageID) and UnstagedPipelineIDs (a deal with no stage in one of those pipelines) are arrays rendered with sqlIn; a deal matches either.'
    WHERE "ID" = v_query_id;

    IF EXISTS (SELECT 1 FROM ${mjSchema}."Query" WHERE "ID" = v_query_id) THEN
        IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."QueryParameter" WHERE "QueryID" = v_query_id AND "Name" = 'StageIDs') THEN
            INSERT INTO ${mjSchema}."QueryParameter" ("QueryID", "Name", "Type", "IsRequired", "Description", "DetectionMethod")
            VALUES (v_query_id, 'StageIDs', 'array', false, 'Optional list of PipelineStage IDs to filter deals.', 'Manual');
        END IF;

        IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."QueryParameter" WHERE "QueryID" = v_query_id AND "Name" = 'UnstagedPipelineIDs') THEN
            INSERT INTO ${mjSchema}."QueryParameter" ("QueryID", "Name", "Type", "IsRequired", "Description", "DetectionMethod")
            VALUES (v_query_id, 'UnstagedPipelineIDs', 'array', false, 'Optional list of Pipeline IDs whose unstaged deals (PipelineStageID IS NULL) should be included.', 'Manual');
        END IF;
    END IF;
END $mj$;

-- 7. UI-role entity permission grants (Record Access Slice 6A)
UPDATE ${mjSchema}."EntityPermission" AS ep
SET "CanCreate" = true,
    "CanRead"   = true,
    "CanUpdate" = true,
    "CanDelete" = false
FROM ${mjSchema}."Entity" AS e,
     ${mjSchema}."Role"   AS r
WHERE e."ID" = ep."EntityID"
  AND r."ID" = ep."RoleID"
  AND e."Name" IN (
        'MJ_BizApps_Sales: Deals',
        'MJ_BizApps_Sales: Sales Accounts',
        'MJ_BizApps_Sales: Sales Contacts'
      )
  AND r."Name" = 'UI'
  AND (ep."Type" IS NULL OR ep."Type" = 'Allow');

UPDATE ${mjSchema}."EntityPermission" AS ep
SET "CanCreate" = true,
    "CanRead"   = true,
    "CanUpdate" = true,
    "CanDelete" = true
FROM ${mjSchema}."Entity" AS e,
     ${mjSchema}."Role"   AS r
WHERE e."ID" = ep."EntityID"
  AND r."ID" = ep."RoleID"
  AND e."Name" IN (
        'MJ_BizApps_Sales: Deal Team Members',
        'MJ_BizApps_Sales: Deal Payment Schedules',
        'MJ_BizApps_Sales: Deal Contact Roles'
      )
  AND r."Name" = 'UI'
  AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
