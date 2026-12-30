-- PostgreSQL variant of deal-owners-without-linked-login.sql (#352).
WITH owners AS (
    SELECT
        d."OwnerEmployeeID",
        MAX(d."OwnerEmployee")                              AS "OwnerName",
        COUNT(*)                                            AS "DealCount",
        SUM(CASE WHEN st."IsOpen" = TRUE THEN 1 ELSE 0 END) AS "OpenDealCount",
        SUM(CASE WHEN st."IsWon"  = TRUE THEN 1 ELSE 0 END) AS "WonDealCount"
    FROM __mj_bizappssales."vwDeals" d
    LEFT JOIN __mj_bizappssales."DealStatusType" st
           ON st."ID" = d."DealStatusTypeID"
    WHERE d."OwnerEmployeeID" IS NOT NULL
      {% if CompanyID %}
      AND d."CompanyID" = {{ CompanyID | sqlString }}
      {% endif %}
    GROUP BY d."OwnerEmployeeID"
)
SELECT
    o."OwnerEmployeeID",
    o."OwnerName",
    e."Email"                         AS "OwnerEmail",
    e."Active"                        AS "EmployeeActive",
    COALESCE(u."LinkedLoginCount", 0) AS "LinkedLoginCount",
    o."DealCount",
    o."OpenDealCount",
    o."WonDealCount"
FROM owners o
LEFT JOIN __mj."Employee" e
       ON e."ID" = o."OwnerEmployeeID"
LEFT JOIN LATERAL (
    SELECT COUNT(*) AS "LinkedLoginCount"
    FROM __mj."User" lu
    WHERE lu."EmployeeID" = o."OwnerEmployeeID"
) u ON TRUE
WHERE COALESCE(u."LinkedLoginCount", 0) <> 1
ORDER BY o."WonDealCount" DESC, o."OwnerName";
