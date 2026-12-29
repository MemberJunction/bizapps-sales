-- =============================================================================
-- BizApps Sales v7.0.x (MJ 6.3) -- Metadata_Sync
-- =============================================================================
-- Synchronizes the metadata changes landed since V202612170100__v7.0.x__Metadata_Sync.sql
-- (bizapps-sales#690, PR #691):
--   1. Sales: Dashboard Summary, Sales: Deal Roster and Sales: Won Deals With
--      Unconfirmed Orders read the business day from the scalar
--      fnBusinessDayOf(SYSDATETIMEOFFSET()), not the table function fnBusinessToday(),
--      which MJ 6.3's saved-query relation gate refuses. Dashboard Summary reads
--      vwDeals, not the Deal table. SQL and TechnicalDescription.
--   2. Sales: Stage Conversion and Dwell reads vwDeals, not the Deal table. SQL only.
--   3. MJ: Query Permissions for Developer and Integration on the three queries in 1.
--      A saved query gets no Record Access filter (MemberJunction/MJ#7528), so these
--      read every deal; only roles that read Deals, Order Lines and Order Headers
--      unfiltered may run them. Ships WITH the SQL in 1: without these rows the new
--      SQL passes the gate for every user.
--
-- Hand-authored, like V202612170100: generated from metadata/queries/ (each query's
-- @file SQL and TechnicalDescription verbatim, `[__mj].` written as the core-schema
-- placeholder) rather than from a sync-push log.
-- Idempotent: safe to re-run on fresh installs and on upgrades from v7.0.0.
-- Retired on `mj app remove` with the queries themselves: QueryPermission rows follow
-- their Query (migrations-teardown/V001__Retire_Sales_Core_Rows.sql).
-- =============================================================================

-- 1. Query sync: Sales: Dashboard Summary
DECLARE @ID_dash UNIQUEIDENTIFIER;
SET @ID_dash = '5A1E5000-0001-4000-A000-00000000000E';
DECLARE @SQL_dash NVARCHAR(MAX);
SET @SQL_dash = N'-- The dashboard tiles, forecast and attention counts, as ONE row of scalars. Master plan §9.5.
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
    -- The Deals VIEW, never the Deal table: MJ refuses a non-Owner saved query that reads an RLS-protected
    -- base table, and the view is where the database applies each caller''s record access (Slice 6A).
    FROM [__mj_BizAppsSales].vwDeals d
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
-- against the business day rather than the UTC day, which rolls over in the evening for a business
-- west of Greenwich (bc-aidp-next-golive#168). The scalar fnBusinessDayOf(now), never FROM
-- fnBusinessToday(): MJ 6.3 refuses a saved query that reads a table function to every user but
-- Owner and System, and the dashboard then showed "figures unavailable" (bizapps-sales#690).
-- fnBusinessDayOf reads its zone from fnBusinessToday, so the two name the same day.
CROSS JOIN (SELECT [__mj_BizAppsCommon].[fnBusinessDayOf](SYSDATETIMEOFFSET()) AS Today) AS bt
WHERE s.InProductScope = 1
GROUP BY s.CurrencyCode
ORDER BY s.CurrencyCode;
';
DECLARE @Tech_dash NVARCHAR(MAX);
SET @Tech_dash = N'Grain: Deal, reduced to one row. Every count branches on a DealStatusType or ForecastCategoryType FLAG, never a name. PERIOD (bc-aidp-next-golive#350): PeriodStart/PeriodEnd bound Won (WonCount, WonAmount) on ActualCloseDate and every open figure (OpenAmount, OpenCount, OpenOmittedCount, CommitAmount, CommitCount, BestCaseOnlyAmount, PipelineOnlyAmount, WeightedAmount and the priced/stated split) on ExpectedCloseDate, through two flags in the scoped CTE; an open deal with no expected close date is in no bounded window, and NoCloseDateCount reports those whatever the period. PastExpectedCloseCount, NoOwnerCount and NoCloseDateCount are about today and ignore the period; PastExpectedCloseCount compares against today''s business day from __mj_BizAppsCommon.fnBusinessDayOf(SYSDATETIMEOFFSET()) (bc-aidp-next-golive#168). Omitting both period parameters is All time. FILTERS: CompanyIDs, OwnerEmployeeIDs, PipelineIDs and ProductCompanyIDs are arrays rendered with sqlIn and narrow every column; single-value CompanyID and PipelineID still work. ProductCompanyIDs keeps a deal when one line of its order (OrderLine.CompanyID) belongs to a selected company; the deal counts once at its full amount. NoLinesDealCount counts the deals in the other filters'' scope whose order has no lines. Open deals in pipelines with IncludeInForecast = 0 are excluded unless PipelineID or PipelineIDs names the pipeline. Omitted forecast categories (IncludeInPipeline = 0) are left out of the money figures; OpenCount still counts them. CommitAmount + BestCaseOnlyAmount + PipelineOnlyAmount = OpenAmount. test-harnesses/compare-dashboard-measures.mjs recomputes every figure from deal rows under several periods and filters and fails on any disagreement. STAGE (bc-aidp-next-golive#488): StageIDs (Deal.PipelineStageID) and UnstagedPipelineIDs (a deal with no stage in one of those pipelines) are arrays rendered with sqlIn; a deal matches either.';

UPDATE [${mjSchema}].[Query]
SET [SQL] = @SQL_dash,
    [TechnicalDescription] = @Tech_dash
WHERE [ID] = @ID_dash;

IF EXISTS (SELECT 1 FROM [${mjSchema}].[Query] WHERE [ID] = @ID_dash)
   AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[QueryPermission] WHERE [ID] = '415A5CC1-F70A-4BB8-A27D-0927E9A321C7')
    INSERT INTO [${mjSchema}].[QueryPermission] ([ID], [QueryID], [RoleID])
    SELECT '415A5CC1-F70A-4BB8-A27D-0927E9A321C7', @ID_dash, r.[ID] FROM [${mjSchema}].[Role] AS r WHERE r.[Name] = N'Developer';

IF EXISTS (SELECT 1 FROM [${mjSchema}].[Query] WHERE [ID] = @ID_dash)
   AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[QueryPermission] WHERE [ID] = '2550EF6F-5997-46FD-98CB-5670BED139DA')
    INSERT INTO [${mjSchema}].[QueryPermission] ([ID], [QueryID], [RoleID])
    SELECT '2550EF6F-5997-46FD-98CB-5670BED139DA', @ID_dash, r.[ID] FROM [${mjSchema}].[Role] AS r WHERE r.[Name] = N'Integration';
GO

-- 2. Query sync: Sales: Deal Roster
DECLARE @ID_roster UNIQUEIDENTIFIER;
SET @ID_roster = '5A1E5000-0001-4000-A000-00000000000D';
DECLARE @SQL_roster NVARCHAR(MAX);
SET @SQL_roster = N'-- The deal roster — one row per deal, dimensioned, for a grid or a drill-through target.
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
    -- the BUSINESS day (bt.Today, below), not the UTC day: from 6 PM Central (7 PM in daylight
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
               LEFT OUTER JOIN [${mjSchema}].Company co ON co.ID = ol.CompanyID
              WHERE ol.OrderHeaderID = d.OrderID) pc)   AS ProductCompanyIDs,
    (SELECT STRING_AGG(pc.CompanyName, '', '')
       FROM (SELECT DISTINCT ol.CompanyID, co.Name AS CompanyName
               FROM [__mj_BizAppsOrders].OrderLine ol
               LEFT OUTER JOIN [${mjSchema}].Company co ON co.ID = ol.CompanyID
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
-- One row: the business day. The scalar fnBusinessDayOf(now), never FROM fnBusinessToday(): MJ 6.3
-- refuses a saved query that reads a table function to every user but Owner and System, and the
-- roster then came back empty (bizapps-sales#690). fnBusinessDayOf reads its zone from
-- fnBusinessToday, so the two name the same day.
CROSS JOIN (SELECT [__mj_BizAppsCommon].[fnBusinessDayOf](SYSDATETIMEOFFSET()) AS Today) AS bt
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
';
DECLARE @Tech_roster NVARCHAR(MAX);
SET @Tech_roster = N'Grain: Deal. Returns the IsOpen / IsWon / IsLost / IsClosed flags on every row so a consumer can branch on behaviour rather than on the status name it was given for display — the vocabulary rule reaching one layer past the query. Carries AmountIsComputed so a grid can mark a stated figure instead of presenting it as settled. IsPastExpectedClose compares ExpectedCloseDate against today''s business day from __mj_BizAppsCommon.fnBusinessDayOf(SYSDATETIMEOFFSET()), not the UTC day (bc-aidp-next-golive#168). Filtered on expected close for open deals and actual close for closed, so one period filter behaves across a mixed set. Returns every deal unless filtered. ClosedSince (optional) drops closed deals (IsClosed) whose COALESCE(ActualCloseDate, ExpectedCloseDate) is before it, or that have neither date, and keeps every open and status-less deal (bizapps-sales#209). ClosedUntil (optional) is the other end: it drops closed deals whose COALESCE(ActualCloseDate, ExpectedCloseDate) is after it, or that have neither date, and keeps every open and status-less deal. The Sales section passes the selected period''s start and end as ClosedSince and ClosedUntil (neither on All time), so the Board shows every open deal plus those closed in the period; its first load is the current fiscal quarter (bc-aidp-next-golive#351). PipelineIncludeInForecast lets a consumer leave open deals in pipelines flagged out of the forecast out of current-book figures. IncludeInPipeline is the forecast category''s IncludeInPipeline flag (1 when the deal has no category), so a consumer can leave Omitted deals out of pipeline figures the way the forecast queries do. FILTERS (bc-aidp-next-golive#350): CompanyIDs, OwnerEmployeeIDs, PipelineIDs and ProductCompanyIDs are arrays rendered with sqlIn, applied as in Sales: Dashboard Summary; single-value CompanyID, PipelineID and OwnerEmployeeID still work. ProductCompanyIDs and ProductCompanyNames return the distinct companies on the deal''s order lines, comma-separated, each as an unordered set (NULL for a deal with no lines). STAGE (bc-aidp-next-golive#488): StageIDs (Deal.PipelineStageID) and UnstagedPipelineIDs (a deal with no stage in one of those pipelines) are arrays rendered with sqlIn; a deal matches either.';

UPDATE [${mjSchema}].[Query]
SET [SQL] = @SQL_roster,
    [TechnicalDescription] = @Tech_roster
WHERE [ID] = @ID_roster;

IF EXISTS (SELECT 1 FROM [${mjSchema}].[Query] WHERE [ID] = @ID_roster)
   AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[QueryPermission] WHERE [ID] = '16969B8F-9440-4775-B761-8D4D06DBBDDF')
    INSERT INTO [${mjSchema}].[QueryPermission] ([ID], [QueryID], [RoleID])
    SELECT '16969B8F-9440-4775-B761-8D4D06DBBDDF', @ID_roster, r.[ID] FROM [${mjSchema}].[Role] AS r WHERE r.[Name] = N'Developer';

IF EXISTS (SELECT 1 FROM [${mjSchema}].[Query] WHERE [ID] = @ID_roster)
   AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[QueryPermission] WHERE [ID] = 'D2F87B54-D90F-4C9D-BCBF-232D0E714B1A')
    INSERT INTO [${mjSchema}].[QueryPermission] ([ID], [QueryID], [RoleID])
    SELECT 'D2F87B54-D90F-4C9D-BCBF-232D0E714B1A', @ID_roster, r.[ID] FROM [${mjSchema}].[Role] AS r WHERE r.[Name] = N'Integration';
GO

-- 3. Query sync: Sales: Won Deals With Unconfirmed Orders
DECLARE @ID_won UNIQUEIDENTIFIER;
SET @ID_won = '5A1E5000-0001-4000-A000-000000000010';
DECLARE @SQL_won NVARCHAR(MAX);
SET @SQL_won = N'-- Won deals whose order was never confirmed. Finance exception review, golive #279 type 3.
--
-- A deal won and never booked is never billed, and nothing else in the system says so: closing a
-- deal Won creates the contract and the review tasks, but the order stays at whatever status the
-- stage left it. This lists every won deal whose order is still not Confirmed, for finance to clear
-- at month end until the nightly exception check replaces it.
--
-- THE LINK IS Deal.OrderID. DealEntityServer.Save() provisions a Draft order on a deal''s first save,
-- so an empty OrderID is the unusual case, not the normal one. It is still reported (OrderStatus is
-- NULL) because it is the same exception: nothing will bill this deal.
--
-- A VOIDED ORDER IS REPORTED TOO. A won deal whose order was voided and not replaced has the same
-- outcome as one never confirmed, and finance decides whether that was intended.
--
-- WON IS DealStatusType.IsWon, never a status name. Order Status is a CHECK-constrained column
-- (Draft, Quoted, Confirmed, Voided), not seeded vocabulary, so it is compared by value.
--
-- DATE DIMENSION: ActualCloseDate, falling back to ClosedAt''s BUSINESS day (fnBusinessDayOf) for a
-- deal closed without one. ActualCloseDate is stamped on the business day (bc-aidp-next-golive#168);
-- a CAST of ClosedAt took the UTC day, the NEXT day for a close in the Central evening, so the
-- fallback would have been a different kind of day from the column it stands in for. DaysSinceClose
-- counts to the business day, fnBusinessDayOf(SYSDATETIMEOFFSET()), the same "today" the orders views
-- use, so a deal closed late in the evening does not age a day early. Never FROM fnBusinessToday():
-- MJ 6.3 refuses a saved query that reads a table function to every user but Owner and System
-- (bizapps-sales#690). fnBusinessDayOf reads its zone from fnBusinessToday, so the two name the same day.
--
-- MinDaysSinceClose is the grace period before a won deal counts as an exception. It is optional
-- until finance sets the threshold; omitted, every won deal with an unconfirmed order is listed.
WITH won AS (
    SELECT
        d.ID,
        d.DealNumber,
        d.Name,
        d.CompanyID,
        d.Company,
        d.AccountID,
        d.Account,
        d.OwnerEmployeeID,
        d.OwnerEmployee,
        d.Amount,
        d.OrderID,
        d.ClosedByUserID,
        d.ClosedByUser,
        COALESCE(
            d.ActualCloseDate,
            [__mj_BizAppsCommon].[fnBusinessDayOf](d.ClosedAt),
            [__mj_BizAppsCommon].[fnBusinessDayOf](d.__mj_UpdatedAt)
        ) AS CloseDate
    FROM [__mj_BizAppsSales].vwDeals d
    INNER JOIN [__mj_BizAppsSales].DealStatusType st
            ON st.ID = d.DealStatusTypeID
           AND st.IsWon = 1
)
SELECT
    w.ID                                    AS DealID,
    w.DealNumber,
    w.Name                                  AS DealName,
    w.CompanyID,
    w.Company                               AS CompanyName,
    w.AccountID,
    w.Account                               AS AccountName,
    w.OwnerEmployeeID,
    w.OwnerEmployee                         AS OwnerName,
    w.ClosedByUserID,
    w.ClosedByUser                          AS ClosedByUserName,
    w.CloseDate,
    DATEDIFF(DAY, w.CloseDate, bt.Today)    AS DaysSinceClose,
    w.Amount                                AS DealAmount,
    w.OrderID,
    o.OrderNumber,
    o.Status                                AS OrderStatus,
    o.TotalGross                            AS OrderTotalGross
FROM won w
CROSS JOIN (SELECT [__mj_BizAppsCommon].[fnBusinessDayOf](SYSDATETIMEOFFSET()) AS Today) AS bt
LEFT JOIN [__mj_BizAppsOrders].vwOrderHeaders o
       ON o.ID = w.OrderID
WHERE (o.ID IS NULL OR o.Status <> N''Confirmed'')
  {% if CompanyID %}
  AND w.CompanyID = {{ CompanyID | sqlString }}
  {% endif %}
  {% if MinDaysSinceClose %}
  AND DATEDIFF(DAY, w.CloseDate, bt.Today) >= {{ MinDaysSinceClose | sqlNumber }}
  {% endif %}
  {% if PeriodStart %}
  AND w.CloseDate >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND w.CloseDate <= {{ PeriodEnd | sqlString }}
  {% endif %}
ORDER BY
    w.Company, w.CloseDate, w.DealNumber;
';
DECLARE @Tech_won NVARCHAR(MAX);
SET @Tech_won = N'Grain: Deal. Won is DealStatusType.IsWon. The order is reached through Deal.OrderID and read from __mj_BizAppsOrders.vwOrderHeaders; a deal qualifies when the order is missing or its Status is not Confirmed. Date dimension: ActualCloseDate, falling back to ClosedAt''s business day from __mj_BizAppsCommon.fnBusinessDayOf() (not its UTC day, bc-aidp-next-golive#168). DaysSinceClose counts to today''s business day, __mj_BizAppsCommon.fnBusinessDayOf(SYSDATETIMEOFFSET()) (bizapps-sales#690). Optional parameters: CompanyID; MinDaysSinceClose (grace period, omitted = no grace); PeriodStart/PeriodEnd bound the close date inclusively.';

UPDATE [${mjSchema}].[Query]
SET [SQL] = @SQL_won,
    [TechnicalDescription] = @Tech_won
WHERE [ID] = @ID_won;

IF EXISTS (SELECT 1 FROM [${mjSchema}].[Query] WHERE [ID] = @ID_won)
   AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[QueryPermission] WHERE [ID] = '03DF58E4-2459-42B1-851C-105672EA124E')
    INSERT INTO [${mjSchema}].[QueryPermission] ([ID], [QueryID], [RoleID])
    SELECT '03DF58E4-2459-42B1-851C-105672EA124E', @ID_won, r.[ID] FROM [${mjSchema}].[Role] AS r WHERE r.[Name] = N'Developer';

IF EXISTS (SELECT 1 FROM [${mjSchema}].[Query] WHERE [ID] = @ID_won)
   AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[QueryPermission] WHERE [ID] = '9F30B9E6-9349-4EC1-A4FF-534B6229B890')
    INSERT INTO [${mjSchema}].[QueryPermission] ([ID], [QueryID], [RoleID])
    SELECT '9F30B9E6-9349-4EC1-A4FF-534B6229B890', @ID_won, r.[ID] FROM [${mjSchema}].[Role] AS r WHERE r.[Name] = N'Integration';
GO

-- 4. Query sync: Sales: Stage Conversion and Dwell
DECLARE @ID_stage UNIQUEIDENTIFIER;
SET @ID_stage = '5A1E5000-0001-4000-A000-000000000006';
DECLARE @SQL_stage NVARCHAR(MAX);
SET @SQL_stage = N'-- Stage conversion and dwell time. Master plan §9.3, measure 7 — the TRANSITION grain (§9.1).
--
-- THIS IS THE ONE QUERY THAT CANNOT BE ANSWERED FROM `Deal`, and that is why DealStageEvent is
-- append-only. A deal''s current stage says where it is; only the event log says where it has BEEN,
-- how long it sat there, and what it was worth on the way out. Reconstructing this from Deal is not
-- merely hard, it is impossible once a deal moves twice.
--
-- DATE DIMENSION: ChangedAt — the transition date. §9.2 lists it as its own dimension precisely
-- because it answers questions neither close date can.
--
-- THE PERIOD IS IN BUSINESS DAYS (#289). ChangedAt is a DATETIMEOFFSET and PeriodStart/PeriodEnd are
-- date-only, so comparing them directly put both bounds at UTC midnight: a move made on the last
-- evening of the period (after 6 PM Central, 7 PM in daylight time) fell out, and one from the evening
-- before the period fell in. Each bound is now judged on `[__mj_BizAppsCommon].[fnBusinessDayOf]()`,
-- the business day of the instant — a function, not an inline `AT TIME ZONE`, which MJ''s SQL parser
-- cannot read (see deal-cycle-time.sql). The padded UTC range beside it (a day before the start, two
-- after the end) is wider than any zone offset and only lets an index on ChangedAt narrow the scan.
--
-- DWELL COMES FROM THE STAMP, NOT FROM ARITHMETIC ACROSS ROWS. DealStageEvent.DaysInPreviousStage is
-- recorded at transition time. Deriving it here by joining each event to its predecessor would give a
-- different answer for any deal whose history was imported rather than lived — the HubSpot importer
-- preserves original ChangedAt values, so the gaps between events are real history and the stamps are
-- the authority on them.
--
-- SKIPPED STAGES FALL OUT OF THIS FOR FREE. Because rows are keyed on the (From, To) pair rather than
-- on adjacency, a jump from Discovery straight to Negotiation appears as its own pair rather than
-- being silently absorbed into two hops that never happened.
--
-- AMOUNT AT TRANSITION IS THE DEPARTING VALUE. The event stamps what the deal was worth on the way
-- OUT of the from-stage, so a conversion rate weighted by value reflects what was actually at stake
-- at that moment rather than what the deal is worth today.
SELECT
    p.ID                                        AS PipelineID,
    p.Name                                      AS PipelineName,
    e.FromStageID,
    fs.Name                                     AS FromStageName,
    fs.DisplayOrder                             AS FromStageOrder,
    e.ToStageID,
    ts.Name                                     AS ToStageName,
    ts.DisplayOrder                             AS ToStageOrder,
    -- A move that lands in a stage further down the board than the next one is a SKIP, and it is
    -- worth seeing: skipped stages are either a process shortcut worth adopting or a discipline
    -- problem worth naming.
    CASE WHEN ts.DisplayOrder > fs.DisplayOrder + 1 THEN 1 ELSE 0 END AS IsSkip,
    CASE WHEN ts.DisplayOrder < fs.DisplayOrder    THEN 1 ELSE 0 END AS IsBackward,
    COUNT(*)                                    AS TransitionCount,
    COUNT(DISTINCT e.DealID)                    AS DealCount,
    AVG(CAST(e.DaysInPreviousStage AS FLOAT))   AS AvgDaysInFromStage,
    MAX(e.DaysInPreviousStage)                  AS MaxDaysInFromStage,
    SUM(ISNULL(e.AmountAtTransition, 0))        AS AmountMoved,
    AVG(CAST(e.ProbabilityAtTransition AS FLOAT)) AS AvgProbabilityLeaving
FROM [__mj_BizAppsSales].DealStageEvent e
-- The Deals VIEW, never the Deal table: MJ refuses a non-Owner saved query that reads an RLS-protected
-- base table, and the view is where the database applies each caller''s record access (Slice 6A).
INNER JOIN [__mj_BizAppsSales].vwDeals d
        ON d.ID = e.DealID
INNER JOIN [__mj_BizAppsSales].Pipeline p
        ON p.ID = d.PipelineID
LEFT OUTER JOIN [__mj_BizAppsSales].PipelineStage fs
        ON fs.ID = e.FromStageID
LEFT OUTER JOIN [__mj_BizAppsSales].PipelineStage ts
        ON ts.ID = e.ToStageID
WHERE 1 = 1
  {% if CompanyID %}
  AND d.CompanyID = {{ CompanyID | sqlString }}
  {% endif %}
  {% if PipelineID %}
  AND d.PipelineID = {{ PipelineID | sqlString }}
  {% endif %}
  {% if PeriodStart %}
  AND e.ChangedAt >= DATEADD(day, -1, {{ PeriodStart | sqlString }})
  AND [__mj_BizAppsCommon].[fnBusinessDayOf](e.ChangedAt) >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND e.ChangedAt < DATEADD(day, 2, {{ PeriodEnd | sqlString }})
  AND [__mj_BizAppsCommon].[fnBusinessDayOf](e.ChangedAt) <= {{ PeriodEnd | sqlString }}
  {% endif %}
GROUP BY
    p.ID, p.Name, e.FromStageID, fs.Name, fs.DisplayOrder,
    e.ToStageID, ts.Name, ts.DisplayOrder
ORDER BY
    p.Name, fs.DisplayOrder, ts.DisplayOrder;
';
DECLARE @Tech_stage NVARCHAR(MAX);
SET @Tech_stage = N'Grain: DealStageEvent. Date dimension: ChangedAt. Dwell comes from the stored DaysInPreviousStage stamp rather than being derived by joining each event to its predecessor — the importer preserves original ChangedAt values, so the stamps are the authority. AmountAtTransition is the DEPARTING value, so value-weighted conversion reflects what was at stake at that moment rather than what the deal is worth today.';

UPDATE [${mjSchema}].[Query]
SET [SQL] = @SQL_stage,
    [TechnicalDescription] = @Tech_stage
WHERE [ID] = @ID_stage;
GO
