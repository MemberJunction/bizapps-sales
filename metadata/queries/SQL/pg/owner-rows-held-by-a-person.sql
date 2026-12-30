-- PostgreSQL variant of owner-rows-held-by-a-person.sql (#352, #438).
SELECT
    d."ID"                         AS "DealID",
    d."DealNumber",
    d."Name"                       AS "DealName",
    d."CompanyID",
    d."Company"                    AS "CompanyName",
    d."DealStatusType"             AS "StatusName",
    COALESCE(st."IsOpen", FALSE)   AS "IsOpen",
    d."OwnerEmployeeID",
    tm."ID"                        AS "TeamMemberID",
    tm."DealRole"                  AS "RoleName",
    tm."IsActive"                  AS "TeamMemberActive",
    tm."PersonID",
    tm."Person"                    AS "PersonName",
    p."PrimaryEmail"               AS "PersonEmail",
    CASE WHEN m."MatchCount" = 1 THEN one."EmployeeID" END AS "MatchingEmployeeID",
    COALESCE(m."MatchCount", 0)    AS "MatchingEmployeeCount"
FROM __mj_bizappssales."vwDealTeamMembers" tm
INNER JOIN __mj_bizappssales."DealRole" r
        ON r."ID" = tm."DealRoleID"
       AND r."IsOwnerRole" = TRUE
INNER JOIN __mj_bizappssales."vwDeals" d
        ON d."ID" = tm."DealID"
LEFT JOIN __mj_bizappssales."DealStatusType" st
       ON st."ID" = d."DealStatusTypeID"
LEFT JOIN __mj_bizappscommon."vwPeople" p
       ON p."ID" = tm."PersonID"
LEFT JOIN LATERAL (
    SELECT COUNT(*) AS "MatchCount"
    FROM __mj."Employee" e
    WHERE e."Email" = p."PrimaryEmail"
) m ON TRUE
LEFT JOIN LATERAL (
    SELECT e."ID" AS "EmployeeID"
    FROM __mj."Employee" e
    WHERE e."Email" = p."PrimaryEmail"
    LIMIT 1
) one ON TRUE
WHERE tm."EmployeeID" IS NULL
  AND tm."PersonID" IS NOT NULL
  {% if CompanyID %}
  AND d."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
ORDER BY COALESCE(st."IsOpen", FALSE) DESC, d."DealNumber";
