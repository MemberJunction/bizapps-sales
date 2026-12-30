-- PostgreSQL variant of product-mix-and-discount-depth.sql (#352).
WITH deal_lines AS (
    SELECT
        d."ID"                    AS "DealID",
        d."CompanyID",
        d."Company",
        d."PipelineID",
        d."Pipeline",
        st."IsWon",
        st."IsOpen",
        ol."ProductID",
        ol."Quantity",
        ol."UnitPrice",
        ol."DiscountPct",
        ol."DiscountAmount",
        ol."LineTotalNet"
    FROM __mj_bizappssales."vwDeals" d
    INNER JOIN __mj_bizappssales."DealStatusType" st
            ON st."ID" = d."DealStatusTypeID"
    INNER JOIN __mj_bizappsorders."OrderLine" ol
            ON ol."OrderHeaderID" = d."OrderID"
    WHERE d."OrderID" IS NOT NULL
      {% if CompanyID %}
      AND d."CompanyID" = {{ CompanyID | sqlString }}
      {% endif %}
      {% if PipelineID %}
      AND d."PipelineID" = {{ PipelineID | sqlString }}
      {% endif %}
      {% if WonOnly == "true" %}
      AND st."IsWon" = TRUE
      {% endif %}
      {% if PeriodStart %}
      AND COALESCE(d."ActualCloseDate", d."ExpectedCloseDate") >= {{ PeriodStart | sqlString }}
      {% endif %}
      {% if PeriodEnd %}
      AND COALESCE(d."ActualCloseDate", d."ExpectedCloseDate") <= {{ PeriodEnd | sqlString }}
      {% endif %}
),
totals AS (
    SELECT COUNT(DISTINCT "DealID") AS "DealsWithLines" FROM deal_lines
)
SELECT
    dl."ProductID",
    p."Name"                                      AS "ProductName",
    p."ProductType"                               AS "ProductTypeName",
    dl."CompanyID",
    dl."Company"                                  AS "CompanyName",
    COUNT(*)                                      AS "LineCount",
    COUNT(DISTINCT dl."DealID")                   AS "DealCount",
    CAST(COUNT(DISTINCT dl."DealID") AS DECIMAL(18, 4))
        / NULLIF((SELECT "DealsWithLines" FROM totals), 0) AS "AttachRate",
    SUM(COALESCE(dl."Quantity", 0))               AS "TotalQuantity",
    SUM(COALESCE(dl."LineTotalNet", 0))           AS "TotalNet",
    AVG(CAST(COALESCE(dl."DiscountPct", 0) AS DOUBLE PRECISION)) AS "AvgDiscountPct",
    MAX(dl."DiscountPct")                         AS "MaxDiscountPct",
    SUM(COALESCE(dl."DiscountAmount", 0))         AS "TotalDiscountAmount",
    SUM(CASE WHEN COALESCE(dl."DiscountPct", 0) > 0 OR COALESCE(dl."DiscountAmount", 0) > 0
             THEN 1 ELSE 0 END)                   AS "DiscountedLineCount"
FROM deal_lines dl
LEFT OUTER JOIN __mj_bizappsorders."vwProducts" p
        ON p."ID" = dl."ProductID"
GROUP BY
    dl."ProductID", p."Name", p."ProductType", dl."CompanyID", dl."Company"
ORDER BY
    "TotalNet" DESC;
