-- PostgreSQL variant of slippage.sql (#352).
WITH raw_slips AS (
    SELECT
        CASE
            WHEN STRPOS(rc."RecordID", '|') > 0
             AND SUBSTR(rc."RecordID", STRPOS(rc."RecordID", '|') + 1, 36) LIKE '________-____-____-____-____________'
            THEN CAST(SUBSTR(rc."RecordID", STRPOS(rc."RecordID", '|') + 1, 36) AS UUID)
        END                                       AS "DealID",
        rc."ID"                                   AS "ChangeID",
        rc."ChangedAt",
        CASE
            WHEN LEFT(LTRIM(rc."ChangesJSON"), 1) = '{' AND RIGHT(RTRIM(rc."ChangesJSON"), 1) = '}'
            THEN jsonb_extract_path_text(CAST(rc."ChangesJSON" AS JSONB), 'ExpectedCloseDate', 'oldValue')
        END                                       AS "FromRaw",
        CASE
            WHEN LEFT(LTRIM(rc."ChangesJSON"), 1) = '{' AND RIGHT(RTRIM(rc."ChangesJSON"), 1) = '}'
            THEN jsonb_extract_path_text(CAST(rc."ChangesJSON" AS JSONB), 'ExpectedCloseDate', 'newValue')
        END                                       AS "ToRaw"
    FROM __mj."RecordChange" rc
    INNER JOIN __mj."Entity" e
            ON e."ID" = rc."EntityID"
           AND e."Name" = 'MJ_BizApps_Sales: Deals'
    WHERE rc."Type" = 'Update'
      AND LEFT(LTRIM(rc."ChangesJSON"), 1) = '{'
      AND RIGHT(RTRIM(rc."ChangesJSON"), 1) = '}'
      AND jsonb_extract_path_text(CAST(rc."ChangesJSON" AS JSONB), 'ExpectedCloseDate', 'field') IS NOT NULL
      {% if PeriodStart %}
      AND rc."ChangedAt" >= (CAST({{ PeriodStart | sqlString }} AS DATE) - 1)
      AND __mj_bizappscommon."fnBusinessDayOf"(rc."ChangedAt") >= {{ PeriodStart | sqlString }}
      {% endif %}
      {% if PeriodEnd %}
      AND rc."ChangedAt" < (CAST({{ PeriodEnd | sqlString }} AS DATE) + 2)
      AND __mj_bizappscommon."fnBusinessDayOf"(rc."ChangedAt") <= {{ PeriodEnd | sqlString }}
      {% endif %}
),
slips AS (
    SELECT
        r."DealID",
        r."ChangeID",
        r."ChangedAt",
        CASE WHEN r."FromRaw" LIKE '____-__-__%' THEN CAST(SUBSTR(r."FromRaw", 1, 10) AS DATE) END AS "FromDate",
        CASE WHEN r."ToRaw"   LIKE '____-__-__%' THEN CAST(SUBSTR(r."ToRaw",   1, 10) AS DATE) END AS "ToDate"
    FROM raw_slips r
),
moves AS (
    SELECT
        s."DealID",
        s."ChangedAt",
        s."FromDate",
        s."ToDate",
        ROW_NUMBER() OVER (PARTITION BY s."DealID" ORDER BY s."ChangedAt" ASC, s."ChangeID" ASC)   AS "FirstRank",
        ROW_NUMBER() OVER (PARTITION BY s."DealID" ORDER BY s."ChangedAt" DESC, s."ChangeID" DESC) AS "LastRank"
    FROM slips s
    WHERE s."DealID" IS NOT NULL
      AND s."FromDate" IS NOT NULL
      AND s."ToDate" IS NOT NULL
      AND s."FromDate" <> s."ToDate"
)
SELECT
    d."ID"                                        AS "DealID",
    d."DealNumber",
    d."Name"                                      AS "DealName",
    d."CompanyID",
    d."Company"                                   AS "CompanyName",
    d."PipelineID",
    d."Pipeline"                                  AS "PipelineName",
    d."PipelineStage"                             AS "StageName",
    d."OwnerEmployee"                             AS "OwnerName",
    d."Amount",
    d."AmountIsComputed",
    st."IsOpen"                                   AS "IsStillOpen",
    COUNT(*)                                      AS "SlipCount",
    MAX(CASE WHEN m."FirstRank" = 1 THEN m."FromDate" END) AS "EarliestExpected",
    MAX(CASE WHEN m."LastRank" = 1 THEN m."ToDate" END)    AS "CurrentExpected",
    (MAX(CASE WHEN m."LastRank" = 1 THEN m."ToDate" END) - MAX(CASE WHEN m."FirstRank" = 1 THEN m."FromDate" END)) AS "NetDaysSlipped",
    MAX(m."ChangedAt")                            AS "LastSlippedAt"
FROM moves m
INNER JOIN __mj_bizappssales."vwDeals" d
        ON d."ID" = m."DealID"
INNER JOIN __mj_bizappssales."DealStatusType" st
        ON st."ID" = d."DealStatusTypeID"
WHERE 1 = 1
  {% if CompanyID %}
  AND d."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
  {% if PipelineID %}
  AND d."PipelineID" = {{ PipelineID | sqlString }}
  {% endif %}
  {% if OpenOnly == "true" %}
  AND st."IsOpen" = TRUE
  {% endif %}
GROUP BY
    d."ID", d."DealNumber", d."Name", d."CompanyID", d."Company", d."PipelineID", d."Pipeline",
    d."PipelineStage", d."OwnerEmployee", d."Amount", d."AmountIsComputed", st."IsOpen"
ORDER BY
    "NetDaysSlipped" DESC, d."Amount" DESC;
