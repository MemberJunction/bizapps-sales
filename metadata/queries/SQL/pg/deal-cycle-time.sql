-- PostgreSQL variant of deal-cycle-time.sql (#352).
-- PostgreSQL evaluates PERCENTILE_CONT as an ordered-set aggregate inside GROUP BY directly.
WITH closed AS (
    SELECT
        d."CompanyID",
        d."Company",
        d."PipelineID",
        d."Pipeline",
        st."IsWon",
        st."IsLost",
        (CAST(d."ActualCloseDate" AS DATE) - CAST(started."StartedAt" AS DATE)) AS "DaysToClose"
    FROM __mj_bizappssales."vwDeals" d
    INNER JOIN __mj_bizappssales."DealStatusType" st
            ON st."ID" = d."DealStatusTypeID"
           AND st."IsClosed" = TRUE
    CROSS JOIN LATERAL (
        SELECT __mj_bizappscommon."fnBusinessDayOf"(
            CASE WHEN ev."FirstEventAt" IS NOT NULL AND ev."FirstEventAt" < d."__mj_CreatedAt"
                 THEN ev."FirstEventAt" ELSE d."__mj_CreatedAt" END) AS "StartedAt"
        FROM (
            SELECT MIN(e."ChangedAt") AS "FirstEventAt"
            FROM __mj_bizappssales."DealStageEvent" e
            WHERE e."DealID" = d."ID"
        ) ev
    ) started
    WHERE d."ActualCloseDate" IS NOT NULL
      AND d."ActualCloseDate" >= started."StartedAt"
      {% if CompanyID %}
      AND d."CompanyID" = {{ CompanyID | sqlString }}
      {% endif %}
      {% if PipelineID %}
      AND d."PipelineID" = {{ PipelineID | sqlString }}
      {% endif %}
      {% if PeriodStart %}
      AND d."ActualCloseDate" >= {{ PeriodStart | sqlString }}
      {% endif %}
      {% if PeriodEnd %}
      AND d."ActualCloseDate" <= {{ PeriodEnd | sqlString }}
      {% endif %}
)
SELECT
    c."CompanyID",
    c."Company"                         AS "CompanyName",
    c."PipelineID",
    c."Pipeline"                        AS "PipelineName",
    CASE WHEN c."IsWon" = TRUE THEN 'Won' WHEN c."IsLost" = TRUE THEN 'Lost' ELSE 'Closed (neither)' END AS "Outcome",
    COUNT(*)                            AS "DealCount",
    AVG(CAST(c."DaysToClose" AS DOUBLE PRECISION)) AS "AvgDaysToClose",
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY CAST(c."DaysToClose" AS DOUBLE PRECISION)) AS "MedianDaysToClose",
    MIN(c."DaysToClose")                AS "FastestDays",
    MAX(c."DaysToClose")                AS "SlowestDays"
FROM closed c
GROUP BY
    c."CompanyID", c."Company", c."PipelineID", c."Pipeline", c."IsWon", c."IsLost"
ORDER BY
    c."Company", c."Pipeline", "Outcome";
