-- @mj-pg-provenance: split-bake v1 source=V202609190901__v6.1.x__SalesContact_DisplayNameAndEmail.sql source-sha256=2bac7aa1ed26bd7045047b2a277276a3e75e95bca7e46d6b7e5410b83ba4b030 mode=baked
-- =============================================================================
-- PostgreSQL counterpart of V202609190901__v6.1.x__SalesContact_DisplayNameAndEmail.sql
-- Replaces vwSalesContacts with the application-owned wrapper view adding
-- DisplayNameAndEmail, grants SELECT to app roles if present, and registers
-- DisplayNameAndEmail as the entity's name field.
-- =============================================================================

SET standard_conforming_strings = on;

CREATE OR REPLACE VIEW __mj_bizappssales."vwSalesContacts"
AS
SELECT
    g.*,
    CASE
        WHEN NULLIF(BTRIM(p."PrimaryEmail"), '') IS NULL
            THEN p."DisplayName"
        ELSE CONCAT(p."DisplayName", ' (', BTRIM(p."PrimaryEmail"), ')')
    END AS "DisplayNameAndEmail"
FROM
    __mj_bizappssales."vwSalesContactsGenerated" AS g
INNER JOIN
    __mj_bizappscommon."vwPeople" AS p
  ON
    g."ID" = p."ID";

DO $mj$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cdp_UI') THEN
        GRANT SELECT ON __mj_bizappssales."vwSalesContacts" TO "cdp_UI";
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cdp_Developer') THEN
        GRANT SELECT ON __mj_bizappssales."vwSalesContacts" TO "cdp_Developer";
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cdp_Integration') THEN
        GRANT SELECT ON __mj_bizappssales."vwSalesContacts" TO "cdp_Integration";
    END IF;
END $mj$;

INSERT INTO ${mjSchema}."EntityField"
    ("EntityID", "Sequence", "Name", "DisplayName", "Description",
     "Type", "Length", "AllowsNull", "IsVirtual", "IsNameField",
     "AllowUpdateAPI", "AllowUpdateInView", "IncludeInGeneratedForm",
     "AutoUpdateIsNameField", "AutoUpdateDisplayName", "AutoUpdateDescription")
SELECT
    e."ID",
    (SELECT COALESCE(MAX(f2."Sequence"), 0) + 1 FROM ${mjSchema}."EntityField" f2 WHERE f2."EntityID" = e."ID"),
    'DisplayNameAndEmail',
    'Name and Email',
    'The contact''s display name, followed by their primary email in brackets when they have one. Derived in vwSalesContacts; this is what lookups to a Sales Contact show instead of a GUID.',
    'nvarchar',
    COALESCE((SELECT c.character_maximum_length FROM information_schema.columns c
               WHERE c.table_schema = '__mj_bizappssales'
                 AND c.table_name   = 'vwSalesContacts'
                 AND c.column_name  = 'DisplayNameAndEmail'), 1000),
    TRUE,
    TRUE,
    TRUE,
    FALSE,
    FALSE,
    FALSE,
    FALSE,
    FALSE,
    FALSE
FROM ${mjSchema}."Entity" e
WHERE e."Name" = 'MJ_BizApps_Sales: Sales Contacts'
  AND NOT EXISTS (
        SELECT 1 FROM ${mjSchema}."EntityField" f
         WHERE f."EntityID" = e."ID" AND f."Name" = 'DisplayNameAndEmail');

UPDATE ${mjSchema}."EntityField" f
   SET "IsNameField" = FALSE
  FROM ${mjSchema}."Entity" e
 WHERE e."ID" = f."EntityID"
   AND e."Name" = 'MJ_BizApps_Sales: Sales Contacts'
   AND f."Name" <> 'DisplayNameAndEmail'
   AND f."IsNameField" = TRUE;
