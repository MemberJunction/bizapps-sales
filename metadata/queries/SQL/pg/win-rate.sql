-- PostgreSQL variant of win-rate.sql (#352).
SELECT
    d."CompanyID",
    d."Company"                                    AS "CompanyName",
    d."PipelineID",
    d."Pipeline"                                   AS "PipelineName",
    d."DealTypeID",
    d."DealType"                                   AS "DealTypeName",
    COALESCE(cur."Code", 'USD')                    AS "CurrencyCode",
    COUNT(*)                                       AS "ClosedCount",
    SUM(CASE WHEN st."IsWon"  = TRUE THEN 1 ELSE 0 END) AS "WonCount",
    SUM(CASE WHEN st."IsLost" = TRUE THEN 1 ELSE 0 END) AS "LostCount",
    CAST(SUM(CASE WHEN st."IsWon" = TRUE THEN 1 ELSE 0 END) AS DECIMAL(18, 4))
        / NULLIF(COUNT(*), 0)                      AS "WinRateByCount",
    SUM(CASE WHEN st."IsWon"  = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "WonAmount",
    SUM(CASE WHEN st."IsLost" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "LostAmount",
    CAST(SUM(CASE WHEN st."IsWon" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS DECIMAL(18, 4))
        / NULLIF(SUM(COALESCE(d."Amount", 0)), 0)  AS "WinRateByValue"
FROM __mj_bizappssales."vwDeals" d
INNER JOIN __mj_bizappssales."DealStatusType" st
        ON st."ID" = d."DealStatusTypeID"
       AND st."IsClosed" = TRUE
LEFT OUTER JOIN __mj_bizappsaccounting."Currency" cur
        ON cur."ID" = d."CurrencyID"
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
  {% if OwnerEmployeeIDs %}
  AND d."OwnerEmployeeID" IN {{ OwnerEmployeeIDs | sqlIn }}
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
  {% if ProductCompanyIDs %}
  AND EXISTS (SELECT 1 FROM __mj_bizappsorders."OrderLine" ol
              WHERE ol."OrderHeaderID" = d."OrderID"
                AND ol."CompanyID" IN {{ ProductCompanyIDs | sqlIn }})
  {% endif %}
  {% if PeriodStart %}
  AND d."ActualCloseDate" >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND d."ActualCloseDate" <= {{ PeriodEnd | sqlString }}
  {% endif %}
GROUP BY
    d."CompanyID", d."Company", d."PipelineID", d."Pipeline", d."DealTypeID", d."DealType",
    COALESCE(cur."Code", 'USD')
ORDER BY
    d."Company", d."Pipeline", d."DealType", "CurrencyCode";
