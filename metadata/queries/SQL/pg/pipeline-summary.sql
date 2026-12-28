-- PostgreSQL variant of pipeline-summary.sql (#352).
SELECT
    d."PipelineID",
    d."Pipeline"                                    AS "PipelineName",
    d."PipelineStageID",
    d."PipelineStage"                               AS "StageName",
    ps."DisplayOrder"                               AS "StageOrder",
    d."CompanyID",
    d."Company"                                     AS "CompanyName",
    COUNT(*)                                        AS "DealCount",
    SUM(COALESCE(d."Amount", 0))                    AS "OpenAmount",
    SUM(COALESCE(d."Amount", 0) * COALESCE(d."Probability", 0) / 100.0) AS "WeightedAmount",
    SUM(CASE WHEN d."AmountIsComputed" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "PricedAmount",
    SUM(CASE WHEN d."AmountIsComputed" = TRUE THEN 0 ELSE COALESCE(d."Amount", 0) END) AS "StatedAmount",
    SUM(CASE WHEN d."Amount" IS NULL THEN 1 ELSE 0 END)                                AS "NoAmountCount"
FROM __mj_bizappssales."vwDeals" d
INNER JOIN __mj_bizappssales."DealStatusType" st
        ON st."ID" = d."DealStatusTypeID"
       AND st."IsOpen" = TRUE
INNER JOIN __mj_bizappssales."Pipeline" p
        ON p."ID" = d."PipelineID"
LEFT OUTER JOIN __mj_bizappssales."PipelineStage" ps
        ON ps."ID" = d."PipelineStageID"
WHERE 1 = 1
  {% if CompanyID %}
  AND d."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
  {% if PipelineID %}
  AND d."PipelineID" = {{ PipelineID | sqlString }}
  {% else %}
  AND p."IncludeInForecast" = TRUE
  {% endif %}
  {% if PeriodStart %}
  AND d."ExpectedCloseDate" >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND d."ExpectedCloseDate" <= {{ PeriodEnd | sqlString }}
  {% endif %}
GROUP BY
    d."PipelineID", d."Pipeline", d."PipelineStageID", d."PipelineStage", ps."DisplayOrder",
    d."CompanyID", d."Company"
ORDER BY
    d."Pipeline", ps."DisplayOrder";
