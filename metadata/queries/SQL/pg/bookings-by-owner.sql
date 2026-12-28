-- PostgreSQL variant of bookings-by-owner.sql (#352).
WITH owner_row AS (
    SELECT
        tm."DealID",
        tm."EmployeeID",
        tm."PersonID",
        r."Name" AS "OwnerRoleName"
    FROM __mj_bizappssales."DealTeamMember" tm
    INNER JOIN __mj_bizappssales."DealRole" r
            ON r."ID" = tm."DealRoleID"
           AND r."IsOwnerRole" = TRUE
    WHERE tm."IsActive" = TRUE
)
SELECT
    tm."EmployeeID",
    tm."PersonID",
    COALESCE(tm."EmployeeID", tm."PersonID")      AS "OwnerID",
    CASE WHEN tm."EmployeeID" IS NOT NULL THEN 'Employee'
         WHEN tm."PersonID" IS NOT NULL THEN 'Person'
         ELSE 'Unassigned'
    END                                           AS "OwnerKind",
    COALESCE(emp."FirstName" || ' ' || emp."LastName", per."DisplayName", '(unassigned)') AS "OwnerName",
    tm."OwnerRoleName",
    d."CompanyID",
    d."Company"                                   AS "CompanyName",
    d."PipelineID",
    d."Pipeline"                                  AS "PipelineName",
    SUM(CASE WHEN st."IsWon"  = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "BookedAmount",
    SUM(CASE WHEN st."IsWon"  = TRUE THEN 1 ELSE 0 END)                       AS "WonCount",
    SUM(CASE WHEN st."IsLost" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "LostAmount",
    SUM(CASE WHEN st."IsLost" = TRUE THEN 1 ELSE 0 END)                       AS "LostCount",
    CAST(SUM(CASE WHEN st."IsWon" = TRUE THEN 1 ELSE 0 END) AS DECIMAL(18, 4))
        / NULLIF(COUNT(*), 0)                                                 AS "WinRateByCount",
    SUM(CASE WHEN st."IsWon" = TRUE AND d."AmountIsComputed" = FALSE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "BookedStatedAmount"
FROM __mj_bizappssales."vwDeals" d
INNER JOIN __mj_bizappssales."DealStatusType" st
        ON st."ID" = d."DealStatusTypeID"
       AND st."IsClosed" = TRUE
LEFT OUTER JOIN owner_row tm
        ON tm."DealID" = d."ID"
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
    tm."EmployeeID", tm."PersonID", emp."FirstName", emp."LastName", per."DisplayName", tm."OwnerRoleName",
    d."CompanyID", d."Company", d."PipelineID", d."Pipeline"
ORDER BY
    "BookedAmount" DESC;
