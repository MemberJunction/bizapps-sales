-- PostgreSQL variant of stage-conversion-and-dwell.sql (#352).
SELECT
    p."ID"                                        AS "PipelineID",
    p."Name"                                      AS "PipelineName",
    e."FromStageID",
    fs."Name"                                     AS "FromStageName",
    fs."DisplayOrder"                             AS "FromStageOrder",
    e."ToStageID",
    ts."Name"                                     AS "ToStageName",
    ts."DisplayOrder"                             AS "ToStageOrder",
    CASE WHEN ts."DisplayOrder" > fs."DisplayOrder" + 1 THEN 1 ELSE 0 END AS "IsSkip",
    CASE WHEN ts."DisplayOrder" < fs."DisplayOrder"     THEN 1 ELSE 0 END AS "IsBackward",
    COUNT(*)                                      AS "TransitionCount",
    COUNT(DISTINCT e."DealID")                    AS "DealCount",
    AVG(CAST(e."DaysInPreviousStage" AS DOUBLE PRECISION))     AS "AvgDaysInFromStage",
    MAX(e."DaysInPreviousStage")                               AS "MaxDaysInFromStage",
    SUM(COALESCE(e."AmountAtTransition", 0))                   AS "AmountMoved",
    AVG(CAST(e."ProbabilityAtTransition" AS DOUBLE PRECISION)) AS "AvgProbabilityLeaving"
FROM __mj_bizappssales."DealStageEvent" e
INNER JOIN __mj_bizappssales."vwDeals" d
        ON d."ID" = e."DealID"
INNER JOIN __mj_bizappssales."Pipeline" p
        ON p."ID" = d."PipelineID"
LEFT OUTER JOIN __mj_bizappssales."PipelineStage" fs
        ON fs."ID" = e."FromStageID"
LEFT OUTER JOIN __mj_bizappssales."PipelineStage" ts
        ON ts."ID" = e."ToStageID"
WHERE 1 = 1
  {% if CompanyID %}
  AND d."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
  {% if PipelineID %}
  AND d."PipelineID" = {{ PipelineID | sqlString }}
  {% endif %}
  {% if PeriodStart %}
  AND e."ChangedAt" >= (CAST({{ PeriodStart | sqlString }} AS DATE) - 1)
  AND __mj_bizappscommon."fnBusinessDayOf"(e."ChangedAt") >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND e."ChangedAt" < (CAST({{ PeriodEnd | sqlString }} AS DATE) + 2)
  AND __mj_bizappscommon."fnBusinessDayOf"(e."ChangedAt") <= {{ PeriodEnd | sqlString }}
  {% endif %}
GROUP BY
    p."ID", p."Name", e."FromStageID", fs."Name", fs."DisplayOrder",
    e."ToStageID", ts."Name", ts."DisplayOrder"
ORDER BY
    p."Name", fs."DisplayOrder", ts."DisplayOrder";
