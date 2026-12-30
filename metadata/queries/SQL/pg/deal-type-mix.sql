-- PostgreSQL variant of deal-type-mix.sql (#352).
SELECT
    d."DealTypeID",
    dt."Name"                                     AS "DealTypeName",
    dt."RequiresRenewalSource",
    d."CompanyID",
    d."Company"                                   AS "CompanyName",
    d."PipelineID",
    d."Pipeline"                                  AS "PipelineName",
    SUM(CASE WHEN st."IsWon" = TRUE THEN 1 ELSE 0 END)                       AS "WonCount",
    SUM(CASE WHEN st."IsWon" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "WonAmount",
    SUM(CASE WHEN st."IsOpen" = TRUE THEN 1 ELSE 0 END)                      AS "OpenCount",
    SUM(CASE WHEN st."IsOpen" = TRUE THEN COALESCE(d."Amount", 0) ELSE 0 END) AS "OpenAmount",
    SUM(CASE WHEN st."IsLost" = TRUE THEN 1 ELSE 0 END)                      AS "LostCount",
    SUM(CASE WHEN dt."RequiresRenewalSource" = TRUE AND d."RenewsContractID" IS NULL THEN 1 ELSE 0 END)
                                                  AS "RenewalsMissingSource"
FROM __mj_bizappssales."vwDeals" d
INNER JOIN __mj_bizappssales."DealStatusType" st
        ON st."ID" = d."DealStatusTypeID"
INNER JOIN __mj_bizappssales."DealType" dt
        ON dt."ID" = d."DealTypeID"
INNER JOIN __mj_bizappssales."Pipeline" p
        ON p."ID" = d."PipelineID"
WHERE 1 = 1
  {% if CompanyID %}
  AND d."CompanyID" = {{ CompanyID | sqlString }}
  {% endif %}
  {% if PipelineID %}
  AND d."PipelineID" = {{ PipelineID | sqlString }}
  {% else %}
  AND (st."IsOpen" = FALSE OR p."IncludeInForecast" = TRUE)
  {% endif %}
  {% if PeriodStart %}
  AND COALESCE(d."ActualCloseDate", d."ExpectedCloseDate") >= {{ PeriodStart | sqlString }}
  {% endif %}
  {% if PeriodEnd %}
  AND COALESCE(d."ActualCloseDate", d."ExpectedCloseDate") <= {{ PeriodEnd | sqlString }}
  {% endif %}
GROUP BY
    d."DealTypeID", dt."Name", dt."RequiresRenewalSource",
    d."CompanyID", d."Company", d."PipelineID", d."Pipeline"
ORDER BY
    "WonAmount" DESC;
