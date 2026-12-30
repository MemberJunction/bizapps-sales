-- PostgreSQL variant of bookings-by-period.sql (#352).
WITH closed AS (
    SELECT
        {% if Granularity == "year" %}
        CAST(DATE_TRUNC('year', d."ActualCloseDate") AS DATE)    AS "PeriodStart",
        {% elif Granularity == "quarter" %}
        CAST(DATE_TRUNC('quarter', d."ActualCloseDate") AS DATE) AS "PeriodStart",
        {% else %}
        CAST(DATE_TRUNC('month', d."ActualCloseDate") AS DATE)   AS "PeriodStart",
        {% endif %}
        d."CompanyID",
        d."Company",
        d."PipelineID",
        d."Pipeline",
        d."Amount",
        d."AmountIsComputed",
        st."IsWon",
        st."IsLost"
    FROM __mj_bizappssales."vwDeals" d
    INNER JOIN __mj_bizappssales."DealStatusType" st
            ON st."ID" = d."DealStatusTypeID"
           AND st."IsClosed" = TRUE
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
)
SELECT
    c."CompanyID",
    c."Company"                                   AS "CompanyName",
    c."PipelineID",
    c."Pipeline"                                  AS "PipelineName",
    c."PeriodStart",
    SUM(CASE WHEN c."IsWon"  = TRUE THEN COALESCE(c."Amount", 0) ELSE 0 END) AS "BookedAmount",
    SUM(CASE WHEN c."IsWon"  = TRUE THEN 1 ELSE 0 END)                       AS "WonCount",
    SUM(CASE WHEN c."IsLost" = TRUE THEN COALESCE(c."Amount", 0) ELSE 0 END) AS "LostAmount",
    SUM(CASE WHEN c."IsLost" = TRUE THEN 1 ELSE 0 END)                       AS "LostCount",
    SUM(CASE WHEN c."IsWon" = TRUE AND c."AmountIsComputed" = TRUE THEN COALESCE(c."Amount", 0) ELSE 0 END) AS "BookedPricedAmount",
    SUM(CASE WHEN c."IsWon" = TRUE AND c."AmountIsComputed" = FALSE THEN COALESCE(c."Amount", 0) ELSE 0 END) AS "BookedStatedAmount"
FROM closed c
GROUP BY
    c."CompanyID", c."Company", c."PipelineID", c."Pipeline", c."PeriodStart"
ORDER BY
    c."PeriodStart" DESC, c."Company", c."Pipeline";
