-- PostgreSQL variant of deal-roster.sql (#352).
SELECT
    d."ID"                                        AS "DealID",
    d."DealNumber",
    d."Name"                                      AS "DealName",
    d."CompanyID",
    d."Company"                                   AS "CompanyName",
    d."AccountID",
    d."Account"                                   AS "AccountName",
    d."PipelineID",
    d."Pipeline"                                  AS "PipelineName",
    p."IncludeInForecast"                         AS "PipelineIncludeInForecast",
    d."PipelineStageID",
    d."PipelineStage"                             AS "StageName",
    ps."DisplayOrder"                             AS "StageOrder",
    d."DealTypeID",
    d."DealType"                                  AS "DealTypeName",
    d."DealStatusTypeID",
    d."DealStatusType"                            AS "StatusName",
    COALESCE(st."IsOpen", FALSE)                  AS "IsOpen",
    COALESCE(st."IsWon", FALSE)                   AS "IsWon",
    COALESCE(st."IsLost", FALSE)                  AS "IsLost",
    COALESCE(st."IsClosed", FALSE)                AS "IsClosed",
    CASE WHEN d."DealStatusTypeID" IS NULL OR st."ID" IS NULL THEN 1 ELSE 0 END AS "HasNoStatus",
    d."ForecastCategoryType"                      AS "ForecastCategoryName",
    fc."IncludeInCommit",
    fc."IncludeInBestCase",
    COALESCE(fc."IncludeInPipeline", TRUE)        AS "IncludeInPipeline",
    d."OwnerEmployeeID",
    d."OwnerEmployee"                             AS "OwnerName",
    d."Amount",
    d."CurrencyID",
    d."AmountIsComputed",
    d."AmountComputedAt",
    d."Probability",
    COALESCE(d."Amount", 0) * COALESCE(d."Probability", 0) / 100.0 AS "WeightedAmount",
    d."ExpectedCloseDate",
    d."ActualCloseDate",
    CASE WHEN COALESCE(st."IsOpen", FALSE) = TRUE
          AND d."ExpectedCloseDate" IS NOT NULL
          AND d."ExpectedCloseDate" < bt."Today"
         THEN 1 ELSE 0 END                        AS "IsPastExpectedClose",
    d."OrderID",
    (SELECT STRING_AGG(CAST(pc."CompanyID" AS VARCHAR(36)), ',')
       FROM (SELECT DISTINCT ol."CompanyID", co."Name" AS "CompanyName"
               FROM __mj_bizappsorders."OrderLine" ol
               LEFT OUTER JOIN __mj."Company" co ON co."ID" = ol."CompanyID"
              WHERE ol."OrderHeaderID" = d."OrderID") pc) AS "ProductCompanyIDs",
    (SELECT STRING_AGG(pc."CompanyName", ', ')
       FROM (SELECT DISTINCT ol."CompanyID", co."Name" AS "CompanyName"
               FROM __mj_bizappsorders."OrderLine" ol
               LEFT OUTER JOIN __mj."Company" co ON co."ID" = ol."CompanyID"
              WHERE ol."OrderHeaderID" = d."OrderID") pc) AS "ProductCompanyNames",
    d."ContractID",
    d."__mj_CreatedAt"                            AS "CreatedAt"
FROM __mj_bizappssales."vwDeals" d
LEFT OUTER JOIN __mj_bizappssales."DealStatusType" st
        ON st."ID" = d."DealStatusTypeID"
INNER JOIN __mj_bizappssales."Pipeline" p
        ON p."ID" = d."PipelineID"
LEFT OUTER JOIN __mj_bizappssales."PipelineStage" ps
        ON ps."ID" = d."PipelineStageID"
LEFT OUTER JOIN __mj_bizappssales."ForecastCategoryType" fc
        ON fc."ID" = d."ForecastCategoryTypeID"
CROSS JOIN (SELECT __mj_bizappscommon."fnBusinessDayOf"(NOW()) AS "Today") AS bt
WHERE 1 = 1
  {% if CompanyID %}
  AND d."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
  {% if CompanyIDs %}
  AND d."CompanyID" IN {{ CompanyIDs | sqlIn }}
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
  {% if OwnerEmployeeID %}
  AND d."OwnerEmployeeID" = {{ OwnerEmployeeID | sqlString }}
  {% endif %}
  {% if OwnerEmployeeIDs %}
  AND d."OwnerEmployeeID" IN {{ OwnerEmployeeIDs | sqlIn }}
  {% endif %}
  {% if ProductCompanyIDs %}
  AND EXISTS (SELECT 1 FROM __mj_bizappsorders."OrderLine" ol
              WHERE ol."OrderHeaderID" = d."OrderID"
                AND ol."CompanyID" IN {{ ProductCompanyIDs | sqlIn }})
  {% endif %}
  {% if OpenOnly == "true" %}
  AND COALESCE(st."IsOpen", FALSE) = TRUE
  {% endif %}
  {% if PeriodStart %}
  AND COALESCE(d."ActualCloseDate", d."ExpectedCloseDate") >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if ClosedSince %}
  AND (COALESCE(st."IsClosed", FALSE) = FALSE
       OR COALESCE(d."ActualCloseDate", d."ExpectedCloseDate") >= {{ ClosedSince | sqlString }})
  {% endif %}
  {% if ClosedUntil %}
  AND (COALESCE(st."IsClosed", FALSE) = FALSE
       OR COALESCE(d."ActualCloseDate", d."ExpectedCloseDate") <= {{ ClosedUntil | sqlString }})
  {% endif %}
  {% if PeriodEnd %}
  AND COALESCE(d."ActualCloseDate", d."ExpectedCloseDate") <= {{ PeriodEnd | sqlString }}
  {% endif %}
ORDER BY
    CASE WHEN COALESCE(st."IsOpen", FALSE) = TRUE THEN 0 ELSE 1 END,
    d."ExpectedCloseDate",
    d."Amount" DESC;
