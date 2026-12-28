-- PostgreSQL variant of dashboard-summary.sql (#352).
WITH scoped AS (
    SELECT
        d."ID",
        d."Amount",
        d."AmountIsComputed",
        d."Probability",
        d."ExpectedCloseDate",
        d."OwnerEmployeeID",
        COALESCE(cur."Code", 'USD')             AS "CurrencyCode",
        st."ID"                                 AS "StatusID",
        COALESCE(st."IsOpen", FALSE)            AS "IsOpen",
        COALESCE(st."IsWon", FALSE)             AS "IsWon",
        COALESCE(fc."IncludeInPipeline", TRUE)  AS "IncludeInPipeline",
        COALESCE(fc."IncludeInCommit", FALSE)   AS "IncludeInCommit",
        COALESCE(fc."IncludeInBestCase", FALSE) AS "IncludeInBestCase",
        CASE WHEN st."IsOpen" = TRUE AND st."IsWon" = FALSE
              {% if PeriodStart %}
              AND d."ExpectedCloseDate" >= {{ PeriodStart | sqlString }}
              {% endif %}
              {% if PeriodEnd %}
              AND d."ExpectedCloseDate" <= {{ PeriodEnd | sqlString }}
              {% endif %}
             THEN 1 ELSE 0 END                  AS "OpenInPeriod",
        CASE WHEN st."IsWon" = TRUE
              {% if PeriodStart %}
              AND d."ActualCloseDate" >= {{ PeriodStart | sqlString }}
              {% endif %}
              {% if PeriodEnd %}
              AND d."ActualCloseDate" <= {{ PeriodEnd | sqlString }}
              {% endif %}
             THEN 1 ELSE 0 END                  AS "WonInPeriod",
        CASE WHEN EXISTS (SELECT 1 FROM __mj_bizappsorders."OrderLine" ol WHERE ol."OrderHeaderID" = d."OrderID")
             THEN 1 ELSE 0 END                  AS "HasLines",
        CASE WHEN 1 = 1
              {% if ProductCompanyIDs %}
              AND EXISTS (SELECT 1 FROM __mj_bizappsorders."OrderLine" ol
                          WHERE ol."OrderHeaderID" = d."OrderID"
                            AND ol."CompanyID" IN {{ ProductCompanyIDs | sqlIn }})
              {% endif %}
             THEN 1 ELSE 0 END                  AS "InProductScope"
    FROM __mj_bizappssales."vwDeals" d
    LEFT OUTER JOIN __mj_bizappssales."DealStatusType" st
            ON st."ID" = d."DealStatusTypeID"
    INNER JOIN __mj_bizappssales."Pipeline" p
            ON p."ID" = d."PipelineID"
    LEFT OUTER JOIN __mj_bizappssales."ForecastCategoryType" fc
            ON fc."ID" = d."ForecastCategoryTypeID"
    LEFT OUTER JOIN __mj_bizappsaccounting."Currency" cur
            ON cur."ID" = d."CurrencyID"
    WHERE 1 = 1
      {% if CompanyID %}
      AND d."CompanyID" = {{ CompanyID | sqlString }}
      {% endif %}
      {% if CompanyIDs %}
      AND d."CompanyID" IN {{ CompanyIDs | sqlIn }}
      {% endif %}
      {% if OwnerEmployeeIDs %}
      AND d."OwnerEmployeeID" IN {{ OwnerEmployeeIDs | sqlIn }}
      {% endif %}
      {% if PipelineID %}
      AND d."PipelineID" = {{ PipelineID | sqlString }}
      {% endif %}
      {% if PipelineIDs %}
      AND d."PipelineID" IN {{ PipelineIDs | sqlIn }}
      {% endif %}
      {% if StageIDs or UnstagedPipelineIDs %}
      AND (1 = 0
           {% if StageIDs %}
           OR d."PipelineStageID" IN {{ StageIDs | sqlIn }}
           {% endif %}
           {% if UnstagedPipelineIDs %}
           OR (d."PipelineStageID" IS NULL AND d."PipelineID" IN {{ UnstagedPipelineIDs | sqlIn }})
           {% endif %}
          )
      {% endif %}
      {% if not PipelineID and not PipelineIDs %}
      AND (COALESCE(st."IsOpen", FALSE) = FALSE OR p."IncludeInForecast" = TRUE)
      {% endif %}
)
SELECT
    s."CurrencyCode",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE THEN COALESCE(s."Amount", 0) ELSE 0 END)
                                                                                       AS "OpenAmount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 THEN 1 ELSE 0 END)                              AS "OpenCount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = FALSE THEN 1 ELSE 0 END)
                                                                                       AS "OpenOmittedCount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE AND s."IncludeInCommit" = TRUE
             THEN COALESCE(s."Amount", 0) ELSE 0 END)                                  AS "CommitAmount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE AND s."IncludeInCommit" = TRUE
             THEN 1 ELSE 0 END)                                                        AS "CommitCount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE AND s."IncludeInCommit" = FALSE
              AND s."IncludeInBestCase" = TRUE
             THEN COALESCE(s."Amount", 0) ELSE 0 END)                                  AS "BestCaseOnlyAmount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE AND s."IncludeInCommit" = FALSE
              AND s."IncludeInBestCase" = FALSE
             THEN COALESCE(s."Amount", 0) ELSE 0 END)                                  AS "PipelineOnlyAmount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE
             THEN COALESCE(s."Amount", 0) * COALESCE(s."Probability", 0) / 100.0 ELSE 0 END)
                                                                                       AS "WeightedAmount",
    COUNT(*)                                                                           AS "TotalCount",
    SUM(CASE WHEN s."StatusID" IS NULL THEN 1 ELSE 0 END)                              AS "NoStatusCount",
    SUM(CASE WHEN s."IsOpen" = TRUE AND s."ExpectedCloseDate" < bt."Today" THEN 1 ELSE 0 END)
                                                                                       AS "PastExpectedCloseCount",
    SUM(CASE WHEN s."IsOpen" = TRUE AND s."OwnerEmployeeID" IS NULL THEN 1 ELSE 0 END) AS "NoOwnerCount",
    SUM(CASE WHEN s."IsOpen" = TRUE AND s."ExpectedCloseDate" IS NULL THEN 1 ELSE 0 END) AS "NoCloseDateCount",
    SUM(CASE WHEN s."WonInPeriod" = 1 THEN 1 ELSE 0 END)                               AS "WonCount",
    SUM(CASE WHEN s."WonInPeriod" = 1 THEN COALESCE(s."Amount", 0) ELSE 0 END)         AS "WonAmount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE AND s."AmountIsComputed" = TRUE
             THEN COALESCE(s."Amount", 0) ELSE 0 END)                                  AS "OpenPricedAmount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE AND s."AmountIsComputed" = FALSE
             THEN COALESCE(s."Amount", 0) ELSE 0 END)                                  AS "OpenStatedAmount",
    SUM(CASE WHEN s."OpenInPeriod" = 1 AND s."IncludeInPipeline" = TRUE AND s."Amount" IS NULL
             THEN 1 ELSE 0 END)                                                        AS "OpenNoAmountCount",
    (SELECT COUNT(*) FROM scoped x WHERE x."HasLines" = 0)                             AS "NoLinesDealCount"
FROM scoped s
CROSS JOIN (SELECT __mj_bizappscommon."fnBusinessDayOf"(NOW()) AS "Today") AS bt
WHERE s."InProductScope" = 1
GROUP BY s."CurrencyCode"
ORDER BY s."CurrencyCode";
