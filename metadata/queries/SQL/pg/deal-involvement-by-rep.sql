-- PostgreSQL variant of deal-involvement-by-rep.sql (#352).
SELECT
    tm."EmployeeID",
    tm."PersonID",
    COALESCE(tm."EmployeeID", tm."PersonID")      AS "RepID",
    CASE WHEN tm."EmployeeID" IS NOT NULL THEN 'Employee'
         WHEN tm."PersonID" IS NOT NULL THEN 'Person'
    END                                           AS "RepKind",
    COALESCE(emp."FirstName" || ' ' || emp."LastName", per."DisplayName") AS "RepName",
    tm."DealRoleID",
    r."Name"                                      AS "RoleName",
    r."IsOwnerRole",
    d."CompanyID",
    d."Company"                                   AS "CompanyName",
    COUNT(*)                                      AS "DealsInvolvedIn",
    SUM(CASE WHEN st."IsWon" = TRUE THEN 1 ELSE 0 END) AS "WonDealsInvolvedIn",
    SUM(CASE WHEN st."IsWon" = TRUE
             THEN COALESCE(d."Amount", 0) * COALESCE(tm."AttributionPct", 0) / 100.0
             ELSE 0 END)                          AS "WeightedWonAmount",
    SUM(CASE WHEN st."IsWon" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "WonAmountOfDealsTouched",
    AVG(CAST(COALESCE(tm."AttributionPct", 0) AS DOUBLE PRECISION))          AS "AvgAttributionPct",
    SUM(CASE WHEN tm."AttributionPct" IS NULL THEN 1 ELSE 0 END)             AS "UnstatedAttributionCount"
FROM __mj_bizappssales."vwDeals" d
INNER JOIN __mj_bizappssales."DealStatusType" st
        ON st."ID" = d."DealStatusTypeID"
       AND st."IsClosed" = TRUE
INNER JOIN __mj_bizappssales."DealTeamMember" tm
        ON tm."DealID" = d."ID"
       AND tm."IsActive" = TRUE
INNER JOIN __mj_bizappssales."DealRole" r
        ON r."ID" = tm."DealRoleID"
LEFT OUTER JOIN __mj."Employee" emp
        ON emp."ID" = tm."EmployeeID"
LEFT OUTER JOIN __mj_bizappscommon."Person" per
        ON per."ID" = tm."PersonID"
WHERE d."ActualCloseDate" IS NOT NULL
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
GROUP BY
    tm."EmployeeID", tm."PersonID", emp."FirstName", emp."LastName", per."DisplayName",
    tm."DealRoleID", r."Name", r."IsOwnerRole",
    d."CompanyID", d."Company"
ORDER BY
    "WeightedWonAmount" DESC;
