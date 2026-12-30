-- PostgreSQL variant of party-lookup-promotable-contacts.sql (#352).
-- Promote picker (D-PR3): exact complement of Sales: Party Lookup Contacts.
SELECT
    p."ID",
    p."DisplayName" AS "Name",
    p."Email"       AS "Detail"
FROM __mj_bizappscommon."Person" p
WHERE (
       p."LastName"    ILIKE {{ Term | sqlLikeBegins }}
    OR p."DisplayName" ILIKE {{ Term | sqlLikeBegins }}
    OR p."Email"       ILIKE {{ Term | sqlLikeBegins }}
    {% if Domain %}
    OR p."EmailDomain" ILIKE {{ Domain | sqlLikeBegins }}
    {% endif %}
)
  AND NOT EXISTS (SELECT 1 FROM __mj_bizappssales."SalesContact" sc WHERE sc."ID" = p."ID")
ORDER BY p."DisplayName", p."ID"
LIMIT 20;
