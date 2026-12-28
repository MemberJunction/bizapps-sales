-- PostgreSQL variant of forecast-history.sql (#352).
SELECT
    fs."CapturedAt",
    fs."PeriodStart",
    fs."PeriodEnd",
    fs."CompanyID",
    co."Name"                                     AS "CompanyName",
    fs."PipelineID",
    p."Name"                                      AS "PipelineName",
    fs."OwnerEmployeeID",
    emp."FirstName" || ' ' || emp."LastName"      AS "OwnerName",
    fs."CommitAmount",
    fs."BestCaseAmount",
    fs."PipelineAmount",
    fs."ClosedAmount",
    fs."CommitAmount" - LAG(fs."CommitAmount") OVER (
        PARTITION BY fs."CompanyID", fs."PipelineID", fs."OwnerEmployeeID", fs."PeriodStart"
        ORDER BY fs."CapturedAt"
    )                                             AS "CommitChangeSincePrior",
    fs."ClosedAmount" - LAG(fs."ClosedAmount") OVER (
        PARTITION BY fs."CompanyID", fs."PipelineID", fs."OwnerEmployeeID", fs."PeriodStart"
        ORDER BY fs."CapturedAt"
    )                                             AS "ClosedChangeSincePrior"
FROM __mj_bizappssales."ForecastSnapshot" fs
LEFT OUTER JOIN __mj."Company" co ON co."ID" = fs."CompanyID"
LEFT OUTER JOIN __mj_bizappssales."Pipeline" p ON p."ID" = fs."PipelineID"
LEFT OUTER JOIN __mj."Employee" emp ON emp."ID" = fs."OwnerEmployeeID"
WHERE 1 = 1
  {% if CompanyID %}
  AND fs."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
  {% if PipelineID %}
  AND fs."PipelineID" = {{ PipelineID | sqlString }}
  {% endif %}
  {% if PeriodStart %}
  AND fs."PeriodStart" >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND fs."PeriodEnd" <= {{ PeriodEnd | sqlString }}
  {% endif %}
  {% if CapturedOnOrBefore %}
  AND fs."CapturedAt" < (CAST({{ CapturedOnOrBefore | sqlString }} AS DATE) + 2)
  AND __mj_bizappscommon."fnBusinessDayOf"(fs."CapturedAt") <= {{ CapturedOnOrBefore | sqlString }}
  {% endif %}
ORDER BY
    fs."CapturedAt" DESC, co."Name", p."Name";
