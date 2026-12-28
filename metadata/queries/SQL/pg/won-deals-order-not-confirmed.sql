-- PostgreSQL variant of won-deals-order-not-confirmed.sql (#352).
WITH won AS (
    SELECT
        d."ID",
        d."DealNumber",
        d."Name",
        d."CompanyID",
        d."Company",
        d."AccountID",
        d."Account",
        d."OwnerEmployeeID",
        d."OwnerEmployee",
        d."Amount",
        d."OrderID",
        d."ClosedByUserID",
        d."ClosedByUser",
        COALESCE(
            d."ActualCloseDate",
            __mj_bizappscommon."fnBusinessDayOf"(d."ClosedAt"),
            __mj_bizappscommon."fnBusinessDayOf"(d."__mj_UpdatedAt")
        ) AS "CloseDate"
    FROM __mj_bizappssales."vwDeals" d
    INNER JOIN __mj_bizappssales."DealStatusType" st
            ON st."ID" = d."DealStatusTypeID"
           AND st."IsWon" = TRUE
)
SELECT
    w."ID"                                          AS "DealID",
    w."DealNumber",
    w."Name"                                        AS "DealName",
    w."CompanyID",
    w."Company"                                     AS "CompanyName",
    w."AccountID",
    w."Account"                                     AS "AccountName",
    w."OwnerEmployeeID",
    w."OwnerEmployee"                               AS "OwnerName",
    w."ClosedByUserID",
    w."ClosedByUser"                                AS "ClosedByUserName",
    w."CloseDate",
    (CAST(bt."Today" AS DATE) - CAST(w."CloseDate" AS DATE)) AS "DaysSinceClose",
    w."Amount"                                      AS "DealAmount",
    w."OrderID",
    o."OrderNumber",
    o."Status"                                      AS "OrderStatus",
    o."TotalGross"                                  AS "OrderTotalGross"
FROM won w
CROSS JOIN (SELECT __mj_bizappscommon."fnBusinessDayOf"(NOW()) AS "Today") AS bt
LEFT JOIN __mj_bizappsorders."vwOrderHeaders" o
       ON o."ID" = w."OrderID"
WHERE (o."ID" IS NULL OR o."Status" <> 'Confirmed')
  {% if CompanyID %}
  AND w."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
  {% if MinDaysSinceClose %}
  AND (CAST(bt."Today" AS DATE) - CAST(w."CloseDate" AS DATE)) >= {{ MinDaysSinceClose | sqlNumber }}
  {% endif %}
  {% if PeriodStart %}
  AND w."CloseDate" >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND w."CloseDate" <= {{ PeriodEnd | sqlString }}
  {% endif %}
ORDER BY
    w."Company", w."CloseDate", w."DealNumber";
