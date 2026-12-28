-- PostgreSQL variant of forecast-by-category.sql (#352).
SELECT
    d."CompanyID",
    d."Company"                                   AS "CompanyName",
    d."PipelineID",
    d."Pipeline"                                  AS "PipelineName",
    SUM(CASE WHEN fc."IncludeInCommit"   = TRUE AND st."IsOpen" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "CommitAmount",
    SUM(CASE WHEN fc."IncludeInBestCase" = TRUE AND st."IsOpen" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "BestCaseAmount",
    SUM(CASE WHEN fc."IncludeInPipeline" = TRUE AND st."IsOpen" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "PipelineAmount",
    SUM(CASE WHEN st."IsWon" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END)                                    AS "ClosedWonAmount",
    SUM(CASE WHEN fc."IncludeInCommit"   = TRUE AND st."IsOpen" = TRUE THEN 1 ELSE 0 END)                       AS "CommitDealCount",
    SUM(CASE WHEN st."IsOpen" = TRUE THEN 1 ELSE 0 END)                                                         AS "OpenDealCount",
    SUM(CASE WHEN st."IsOpen" = TRUE AND d."ForecastCategoryTypeID" IS NULL THEN 1 ELSE 0 END)                  AS "UncategorizedOpenCount"
FROM __mj_bizappssales."vwDeals" d
INNER JOIN __mj_bizappssales."DealStatusType" st
        ON st."ID" = d."DealStatusTypeID"
INNER JOIN __mj_bizappssales."Pipeline" p
        ON p."ID" = d."PipelineID"
LEFT OUTER JOIN __mj_bizappssales."ForecastCategoryType" fc
        ON fc."ID" = d."ForecastCategoryTypeID"
WHERE 1 = 1
  {% if CompanyID %}
  AND d."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
  {% if PipelineID %}
  AND d."PipelineID" = {{ PipelineID | sqlString }}
  {% else %}
  AND (st."IsOpen" = FALSE OR p."IncludeInForecast" = TRUE)
  {% endif %}
  {% if PeriodStart %}
  AND (
        (st."IsOpen" = TRUE AND d."ExpectedCloseDate" >= {{ PeriodStart | sqlString }})
     OR (st."IsWon"  = TRUE AND d."ActualCloseDate"   >= {{ PeriodStart | sqlString }})
      )
  {% endif %}
  {% if PeriodEnd %}
  AND (
        (st."IsOpen" = TRUE AND d."ExpectedCloseDate" <= {{ PeriodEnd | sqlString }})
     OR (st."IsWon"  = TRUE AND d."ActualCloseDate"   <= {{ PeriodEnd | sqlString }})
      )
  {% endif %}
GROUP BY
    d."CompanyID", d."Company", d."PipelineID", d."Pipeline"
ORDER BY
    d."Company", d."Pipeline";
