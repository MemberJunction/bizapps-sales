-- PostgreSQL variant of confirmed-orders-missing-agreement.sql (#352).
WITH checked AS (
    SELECT
        o."ID"                                        AS "OrderID",
        o."OrderNumber",
        o."OrderType",
        o."OrderDate",
        o."ConfirmedAt",
        o."CompanyID",
        o."Company"                                   AS "CompanyName",
        COALESCE(o."BillToOrganization", o."BillToPerson") AS "CustomerName",
        o."TotalGross",
        o."Balance",
        o."SalesRepUser"                              AS "SalesRepName",
        d."ID"                                        AS "DealID",
        d."DealNumber",
        d."Name"                                      AS "DealName",
        d."OwnerEmployee"                             AS "DealOwnerName",
        c."ID"                                        AS "ContractID",
        c."ContractNumber",
        c."ContractType",
        c."State"                                     AS "ContractState",
        c."ExecutedDate",
        CASE WHEN d."ID" IS NULL THEN FALSE ELSE TRUE END AS "HasDeal",
        CASE WHEN c."ID" IS NOT NULL OR ct."RequiresExecutedDocument" = FALSE THEN TRUE ELSE FALSE END AS "HasContract",
        CASE WHEN ct."RequiresExecutedDocument" = FALSE OR c."ExecutedDate" IS NOT NULL THEN TRUE ELSE FALSE END AS "HasSignedDate",
        CASE WHEN ct."RequiresExecutedDocument" = FALSE OR c."IsAwaitingDocument" = FALSE THEN TRUE ELSE FALSE END AS "HasExecutedDocument"
    FROM __mj_bizappsorders."vwOrderHeaders" o
    LEFT JOIN LATERAL (
        SELECT
            x."ID",
            x."DealNumber",
            x."Name",
            x."OwnerEmployee",
            COALESCE(x."ContractID", x."RenewsContractID") AS "ContractID"
        FROM __mj_bizappssales."vwDeals" x
        LEFT JOIN __mj_bizappssales."DealStatusType" xs
               ON xs."ID" = x."DealStatusTypeID"
        WHERE x."OrderID" = o."ID"
        ORDER BY CASE WHEN xs."IsWon" = TRUE THEN 0 ELSE 1 END, x."__mj_CreatedAt" DESC, x."ID"
        LIMIT 1
    ) d ON TRUE
    LEFT JOIN __mj_bizappscontracts."vwContracts" c
           ON c."ID" = d."ContractID"
    LEFT JOIN __mj_bizappscontracts."ContractType" ct
           ON ct."ID" = c."ContractTypeID"
    WHERE o."Status" = 'Confirmed'
      AND o."SourceCheckoutWidgetID" IS NULL
      AND o."Origin" <> 'Migration'
      AND o."ReversesOrderHeaderID" IS NULL
      AND o."OrderType" NOT IN ('Return', 'Cancellation')
      AND NOT (
          EXISTS (
              SELECT 1 FROM __mj_bizappsorders."OrderLine" ol
              WHERE ol."OrderHeaderID" = o."ID"
                AND ol."ParentOrderLineID" IS NULL
                AND ol."ReversesOrderLineID" IS NULL
                AND ol."RenewsSubscriptionID" IS NOT NULL
          )
          AND NOT EXISTS (
              SELECT 1 FROM __mj_bizappsorders."OrderLine" ol
              WHERE ol."OrderHeaderID" = o."ID"
                AND ol."ParentOrderLineID" IS NULL
                AND ol."ReversesOrderLineID" IS NULL
                AND ol."RenewsSubscriptionID" IS NULL
          )
      )
      {% if CompanyID %}
      AND o."CompanyID" = {{ CompanyID | sqlString }}
      {% endif %}
      {% if CompanyIDs %}
      AND o."CompanyID" IN {{ CompanyIDs | sqlIn }}
      {% endif %}
)
SELECT
    "OrderID", "OrderNumber", "OrderType", "OrderDate", "ConfirmedAt", "CompanyID", "CompanyName", "CustomerName",
    "TotalGross", "Balance", "SalesRepName", "DealID", "DealNumber", "DealName", "DealOwnerName", "ContractID",
    "ContractNumber", "ContractType", "ContractState", "ExecutedDate",
    "HasDeal", "HasContract", "HasSignedDate", "HasExecutedDocument"
FROM checked
WHERE "HasDeal" = FALSE OR "HasContract" = FALSE OR "HasSignedDate" = FALSE OR "HasExecutedDocument" = FALSE
ORDER BY "CompanyName", "ConfirmedAt", "OrderNumber";
