-- PostgreSQL variant of party-lookup-promotable-accounts.sql (#352).
-- Promote picker (D-PR3): exact complement of Sales: Party Lookup Accounts.
SELECT
    o."ID",
    o."Name",
    NULLIF(CONCAT_WS(' · ', NULLIF(o."Acronym", ''), NULLIF(o."WebsiteDomain", '')), '') AS "Detail"
FROM __mj_bizappscommon."Organization" o
WHERE (
       o."Name"      ILIKE {{ Term | sqlLikeBegins }}
    OR o."LegalName" ILIKE {{ Term | sqlLikeBegins }}
    OR o."Acronym"   ILIKE {{ Term | sqlLikeBegins }}
    {% if Domain %}
    OR o."WebsiteDomain" ILIKE {{ Domain | sqlLikeBegins }}
    {% endif %}
)
  AND NOT EXISTS (SELECT 1 FROM __mj_bizappssales."SalesAccount" sa WHERE sa."ID" = o."ID")
ORDER BY o."Name", o."ID"
LIMIT 20;
