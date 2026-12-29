-- @mj-pg-provenance: split-bake v1 source=V202612291100__v7.2.x__Enable_SoftDelete_And_RecordMerge_SalesAccount_SalesContact.sql source-sha256=c086e863710ce0a282f1386c578073c4baaa2c2c0507b7050c1a1112dd564274 mode=hand-authored
-- =============================================================================
-- PostgreSQL counterpart of V202612291100__v7.2.x__Enable_SoftDelete_And_RecordMerge_SalesAccount_SalesContact.sql
-- =============================================================================

SET search_path TO "__mj_bizappssales", public;
SET standard_conforming_strings = on;

-- 1. Add __mj_DeletedAt to SalesAccount and SalesContact
ALTER TABLE "__mj_bizappssales"."SalesAccount"
    ADD COLUMN "__mj_DeletedAt" TIMESTAMPTZ NULL;

COMMENT ON COLUMN "__mj_bizappssales"."SalesAccount"."__mj_DeletedAt"
    IS 'Timestamp when this record was soft-deleted (NULL when active).';

ALTER TABLE "__mj_bizappssales"."SalesContact"
    ADD COLUMN "__mj_DeletedAt" TIMESTAMPTZ NULL;

COMMENT ON COLUMN "__mj_bizappssales"."SalesContact"."__mj_DeletedAt"
    IS 'Timestamp when this record was soft-deleted (NULL when active).';

-- 2. Enable Soft Delete + Record Merge on Sales Accounts and Sales Contacts entities
UPDATE "__mj"."Entity"
SET "DeleteType" = 'Soft',
    "AllowDeleteAPI" = TRUE,
    "AllowRecordMerge" = TRUE,
    "AllowDirectSQLDelete" = FALSE,
    "__mj_UpdatedAt" = NOW() AT TIME ZONE 'UTC'
WHERE "Name" IN (
    'MJ_BizApps_Sales: Sales Accounts',
    'MJ_BizApps_Sales: Sales Contacts'
);

-- 3. Insert __mj_DeletedAt EntityField metadata rows
INSERT INTO "__mj"."EntityField"
(
    "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description",
    "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue",
    "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "RelatedEntityID",
    "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI",
    "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey",
    "IsUnique", "RelatedEntityDisplayType", "IncludeInGeneratedForm"
)
VALUES
(
    'ac6e7b43-8052-4eb4-bd9c-3fa06b2c4d33'::uuid,
    '15a9b6f8-9566-4a37-8588-2d00e8f1cb9a'::uuid,
    COALESCE((SELECT MAX("Sequence") FROM "__mj"."EntityField" WHERE "EntityID" = '15a9b6f8-9566-4a37-8588-2d00e8f1cb9a'::uuid), 0) + 1,
    '__mj_DeletedAt', 'Deleted At',
    'Timestamp when this record was soft-deleted (NULL when active).',
    'timestamptz', 8, 0, 0, TRUE, NULL,
    FALSE, FALSE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', TRUE
);

INSERT INTO "__mj"."EntityField"
(
    "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description",
    "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue",
    "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "RelatedEntityID",
    "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI",
    "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey",
    "IsUnique", "RelatedEntityDisplayType", "IncludeInGeneratedForm"
)
VALUES
(
    'bd7f8c54-9163-4fc5-cead-40b17c3d5e44'::uuid,
    '530174b2-654e-4e14-bf28-3ef29ac9833d'::uuid,
    COALESCE((SELECT MAX("Sequence") FROM "__mj"."EntityField" WHERE "EntityID" = '530174b2-654e-4e14-bf28-3ef29ac9833d'::uuid), 0) + 1,
    '__mj_DeletedAt', 'Deleted At',
    'Timestamp when this record was soft-deleted (NULL when active).',
    'timestamptz', 8, 0, 0, TRUE, NULL,
    FALSE, FALSE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', TRUE
);

-- 4. Recreate base views with soft-delete filter and refreshed s.* column list
DO $do$
DECLARE
  v_target_schema CONSTANT TEXT := '__mj_bizappssales';
  v_target_name CONSTANT TEXT := 'vwSalesAccounts';
  vsql CONSTANT TEXT := $vsql$CREATE OR REPLACE VIEW "__mj_bizappssales"."vwSalesAccounts"
AS SELECT
    s.*,
    __mj_isa_p1."Name",
    __mj_isa_p1."LegalName",
    __mj_isa_p1."OrganizationTypeID",
    __mj_isa_p1."ParentID",
    __mj_isa_p1."Website",
    __mj_isa_p1."LogoURL",
    __mj_isa_p1."Description",
    __mj_isa_p1."Email",
    __mj_isa_p1."Phone",
    __mj_isa_p1."FoundedDate",
    __mj_isa_p1."TaxID",
    __mj_isa_p1."Status",
    __mj_isa_p1."WebsiteDomain",
    __mj_isa_p1."Acronym",
    "MJEmployee_OwnerEmployeeID"."FirstLast" AS "OwnerEmployee",
    "mjBizAppsSalesAccountType_AccountTypeID"."Name" AS "AccountType",
    "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"."Name" AS "LifecycleStageType",
    "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"."Name" AS "LeadSourceType",
    "mjBizAppsSalesSalesContact_DefaultPrimaryContactID"."DisplayNameAndEmail" AS "DefaultPrimaryContact",
    "mjBizAppsSalesSalesContact_DefaultBillingContactID"."DisplayNameAndEmail" AS "DefaultBillingContact"
FROM
    "__mj_bizappssales"."SalesAccount" AS s
INNER JOIN
    "__mj_bizappscommon"."Organization" AS __mj_isa_p1
  ON
    s."ID" = __mj_isa_p1."ID"
LEFT OUTER JOIN
    "__mj"."vwEmployees" AS "MJEmployee_OwnerEmployeeID"
  ON
    s."OwnerEmployeeID" = "MJEmployee_OwnerEmployeeID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."AccountType" AS "mjBizAppsSalesAccountType_AccountTypeID"
  ON
    s."AccountTypeID" = "mjBizAppsSalesAccountType_AccountTypeID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."LifecycleStageType" AS "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"
  ON
    s."LifecycleStageTypeID" = "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."LeadSourceType" AS "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"
  ON
    s."LeadSourceTypeID" = "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."vwSalesContacts" AS "mjBizAppsSalesSalesContact_DefaultPrimaryContactID"
  ON
    s."DefaultPrimaryContactID" = "mjBizAppsSalesSalesContact_DefaultPrimaryContactID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."vwSalesContacts" AS "mjBizAppsSalesSalesContact_DefaultBillingContactID"
  ON
    s."DefaultBillingContactID" = "mjBizAppsSalesSalesContact_DefaultBillingContactID"."ID"
WHERE
    s."__mj_DeletedAt" IS NULL$vsql$;
  v_target_oid OID;
  v_dep RECORD;
  v_captured JSONB[] := ARRAY[]::JSONB[];
  v_n INTEGER;
BEGIN
  EXECUTE vsql;
EXCEPTION WHEN invalid_table_definition THEN
  SELECT c.oid INTO v_target_oid
  FROM pg_class c JOIN pg_namespace n ON c.relnamespace = n.oid
  WHERE n.nspname = v_target_schema AND c.relname = v_target_name AND c.relkind = 'v';
  IF v_target_oid IS NOT NULL THEN
    FOR v_dep IN
      WITH RECURSIVE deps AS (
        SELECT c.oid, c.relname AS name, n.nspname AS schema, 1 AS depth
        FROM pg_rewrite r
        JOIN pg_depend d ON d.objid = r.oid
        JOIN pg_class c ON c.oid = r.ev_class
        JOIN pg_namespace n ON c.relnamespace = n.oid
        WHERE d.refobjid = v_target_oid AND d.deptype = 'n'
          AND c.oid <> v_target_oid AND c.relkind = 'v'
        UNION
        SELECT c.oid, c.relname, n.nspname, p.depth + 1
        FROM deps p
        JOIN pg_rewrite r ON TRUE
        JOIN pg_depend d ON d.objid = r.oid AND d.refobjid = p.oid
        JOIN pg_class c ON c.oid = r.ev_class
        JOIN pg_namespace n ON c.relnamespace = n.oid
        WHERE c.relkind = 'v' AND c.oid <> p.oid
      )
      SELECT oid, name, schema, MAX(depth) AS max_depth,
             pg_catalog.pg_get_viewdef(oid, true) AS viewdef
      FROM deps GROUP BY oid, name, schema
      ORDER BY MAX(depth) ASC
    LOOP
      v_captured := v_captured || jsonb_build_object(
        'schema', v_dep.schema, 'name', v_dep.name, 'def', v_dep.viewdef);
    END LOOP;
  END IF;
  EXECUTE format('DROP VIEW IF EXISTS %I.%I CASCADE', v_target_schema, v_target_name);
  EXECUTE vsql;
  IF v_captured IS NOT NULL AND array_length(v_captured, 1) > 0 THEN
    FOR v_n IN 1..array_length(v_captured, 1) LOOP
      BEGIN
        EXECUTE format('CREATE VIEW %I.%I AS %s',
          v_captured[v_n]->>'schema', v_captured[v_n]->>'name', v_captured[v_n]->>'def');
      EXCEPTION WHEN others THEN
        RAISE WARNING 'Could not restore dependent view %.%: %',
          v_captured[v_n]->>'schema', v_captured[v_n]->>'name', SQLERRM;
      END;
    END LOOP;
  END IF;
END;
$do$;

GRANT SELECT ON "__mj_bizappssales"."vwSalesAccounts" TO "cdp_UI", "cdp_Developer", "cdp_Integration";

DO $do$
DECLARE
  v_target_schema CONSTANT TEXT := '__mj_bizappssales';
  v_target_name CONSTANT TEXT := 'vwSalesContactsGenerated';
  vsql CONSTANT TEXT := $vsql$CREATE OR REPLACE VIEW "__mj_bizappssales"."vwSalesContactsGenerated"
AS SELECT
    s.*,
    __mj_isa_p1."FirstName",
    __mj_isa_p1."LastName",
    __mj_isa_p1."MiddleName",
    __mj_isa_p1."Prefix",
    __mj_isa_p1."Suffix",
    __mj_isa_p1."PreferredName",
    __mj_isa_p1."Title",
    __mj_isa_p1."Email",
    __mj_isa_p1."Phone",
    __mj_isa_p1."DateOfBirth",
    __mj_isa_p1."Gender",
    __mj_isa_p1."PhotoURL",
    __mj_isa_p1."Bio",
    __mj_isa_p1."LinkedUserID",
    __mj_isa_p1."Status",
    __mj_isa_p1."SeniorityLevelID",
    __mj_isa_p1."DisplayName",
    __mj_isa_p1."EmailDomain",
    "MJEmployee_OwnerEmployeeID"."FirstLast" AS "OwnerEmployee",
    "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"."Name" AS "LifecycleStageType",
    "mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID"."Name" AS "BuyingRoleType",
    "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"."Name" AS "LeadSourceType"
FROM
    "__mj_bizappssales"."SalesContact" AS s
INNER JOIN
    "__mj_bizappscommon"."Person" AS __mj_isa_p1
  ON
    s."ID" = __mj_isa_p1."ID"
LEFT OUTER JOIN
    "__mj"."vwEmployees" AS "MJEmployee_OwnerEmployeeID"
  ON
    s."OwnerEmployeeID" = "MJEmployee_OwnerEmployeeID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."LifecycleStageType" AS "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"
  ON
    s."LifecycleStageTypeID" = "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."BuyingRoleType" AS "mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID"
  ON
    s."BuyingRoleTypeID" = "mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."LeadSourceType" AS "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"
  ON
    s."LeadSourceTypeID" = "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"."ID"
WHERE
    s."__mj_DeletedAt" IS NULL$vsql$;
  v_target_oid OID;
  v_dep RECORD;
  v_captured JSONB[] := ARRAY[]::JSONB[];
  v_n INTEGER;
BEGIN
  EXECUTE vsql;
EXCEPTION WHEN invalid_table_definition THEN
  SELECT c.oid INTO v_target_oid
  FROM pg_class c JOIN pg_namespace n ON c.relnamespace = n.oid
  WHERE n.nspname = v_target_schema AND c.relname = v_target_name AND c.relkind = 'v';
  IF v_target_oid IS NOT NULL THEN
    FOR v_dep IN
      WITH RECURSIVE deps AS (
        SELECT c.oid, c.relname AS name, n.nspname AS schema, 1 AS depth
        FROM pg_rewrite r
        JOIN pg_depend d ON d.objid = r.oid
        JOIN pg_class c ON c.oid = r.ev_class
        JOIN pg_namespace n ON c.relnamespace = n.oid
        WHERE d.refobjid = v_target_oid AND d.deptype = 'n'
          AND c.oid <> v_target_oid AND c.relkind = 'v'
        UNION
        SELECT c.oid, c.relname, n.nspname, p.depth + 1
        FROM deps p
        JOIN pg_rewrite r ON TRUE
        JOIN pg_depend d ON d.objid = r.oid AND d.refobjid = p.oid
        JOIN pg_class c ON c.oid = r.ev_class
        JOIN pg_namespace n ON c.relnamespace = n.oid
        WHERE c.relkind = 'v' AND c.oid <> p.oid
      )
      SELECT oid, name, schema, MAX(depth) AS max_depth,
             pg_catalog.pg_get_viewdef(oid, true) AS viewdef
      FROM deps GROUP BY oid, name, schema
      ORDER BY MAX(depth) ASC
    LOOP
      v_captured := v_captured || jsonb_build_object(
        'schema', v_dep.schema, 'name', v_dep.name, 'def', v_dep.viewdef);
    END LOOP;
  END IF;
  EXECUTE format('DROP VIEW IF EXISTS %I.%I CASCADE', v_target_schema, v_target_name);
  EXECUTE vsql;
  IF v_captured IS NOT NULL AND array_length(v_captured, 1) > 0 THEN
    FOR v_n IN 1..array_length(v_captured, 1) LOOP
      BEGIN
        EXECUTE format('CREATE VIEW %I.%I AS %s',
          v_captured[v_n]->>'schema', v_captured[v_n]->>'name', v_captured[v_n]->>'def');
      EXCEPTION WHEN others THEN
        RAISE WARNING 'Could not restore dependent view %.%: %',
          v_captured[v_n]->>'schema', v_captured[v_n]->>'name', SQLERRM;
      END;
    END LOOP;
  END IF;
END;
$do$;

DO $do$
DECLARE
  v_target_schema CONSTANT TEXT := '__mj_bizappssales';
  v_target_name CONSTANT TEXT := 'vwSalesContacts';
  vsql CONSTANT TEXT := $vsql$CREATE OR REPLACE VIEW "__mj_bizappssales"."vwSalesContacts"
AS SELECT
    g.*,
    CASE
        WHEN NULLIF(BTRIM(p."PrimaryEmail"), '') IS NULL
            THEN p."DisplayName"
        ELSE CONCAT(p."DisplayName", ' (', BTRIM(p."PrimaryEmail"), ')')
    END AS "DisplayNameAndEmail"
FROM
    "__mj_bizappssales"."vwSalesContactsGenerated" AS g
INNER JOIN
    "__mj_bizappscommon"."vwPeople" AS p
  ON
    g."ID" = p."ID"$vsql$;
  v_target_oid OID;
  v_dep RECORD;
  v_captured JSONB[] := ARRAY[]::JSONB[];
  v_n INTEGER;
BEGIN
  EXECUTE vsql;
EXCEPTION WHEN invalid_table_definition THEN
  SELECT c.oid INTO v_target_oid
  FROM pg_class c JOIN pg_namespace n ON c.relnamespace = n.oid
  WHERE n.nspname = v_target_schema AND c.relname = v_target_name AND c.relkind = 'v';
  IF v_target_oid IS NOT NULL THEN
    FOR v_dep IN
      WITH RECURSIVE deps AS (
        SELECT c.oid, c.relname AS name, n.nspname AS schema, 1 AS depth
        FROM pg_rewrite r
        JOIN pg_depend d ON d.objid = r.oid
        JOIN pg_class c ON c.oid = r.ev_class
        JOIN pg_namespace n ON c.relnamespace = n.oid
        WHERE d.refobjid = v_target_oid AND d.deptype = 'n'
          AND c.oid <> v_target_oid AND c.relkind = 'v'
        UNION
        SELECT c.oid, c.relname, n.nspname, p.depth + 1
        FROM deps p
        JOIN pg_rewrite r ON TRUE
        JOIN pg_depend d ON d.objid = r.oid AND d.refobjid = p.oid
        JOIN pg_class c ON c.oid = r.ev_class
        JOIN pg_namespace n ON c.relnamespace = n.oid
        WHERE c.relkind = 'v' AND c.oid <> p.oid
      )
      SELECT oid, name, schema, MAX(depth) AS max_depth,
             pg_catalog.pg_get_viewdef(oid, true) AS viewdef
      FROM deps GROUP BY oid, name, schema
      ORDER BY MAX(depth) ASC
    LOOP
      v_captured := v_captured || jsonb_build_object(
        'schema', v_dep.schema, 'name', v_dep.name, 'def', v_dep.viewdef);
    END LOOP;
  END IF;
  EXECUTE format('DROP VIEW IF EXISTS %I.%I CASCADE', v_target_schema, v_target_name);
  EXECUTE vsql;
  IF v_captured IS NOT NULL AND array_length(v_captured, 1) > 0 THEN
    FOR v_n IN 1..array_length(v_captured, 1) LOOP
      BEGIN
        EXECUTE format('CREATE VIEW %I.%I AS %s',
          v_captured[v_n]->>'schema', v_captured[v_n]->>'name', v_captured[v_n]->>'def');
      EXCEPTION WHEN others THEN
        RAISE WARNING 'Could not restore dependent view %.%: %',
          v_captured[v_n]->>'schema', v_captured[v_n]->>'name', SQLERRM;
      END;
    END LOOP;
  END IF;
END;
$do$;

GRANT SELECT ON "__mj_bizappssales"."vwSalesContacts" TO "cdp_UI", "cdp_Developer", "cdp_Integration";

-- 5. Update spDeleteSalesAccount and spDeleteSalesContact to soft-delete
CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spDeleteSalesAccount"(
    p_id UUID
) RETURNS TABLE("ID" UUID) AS $$
#variable_conflict use_column
DECLARE
    v_affected_count INTEGER;
BEGIN
    UPDATE "__mj_bizappssales"."SalesAccount"
    SET "__mj_DeletedAt" = NOW() AT TIME ZONE 'UTC'
    WHERE "ID" = p_id
      AND "__mj_DeletedAt" IS NULL;

    GET DIAGNOSTICS v_affected_count = ROW_COUNT;

    IF v_affected_count = 0 THEN
        RETURN QUERY SELECT NULL::UUID AS "ID";
    ELSE
        RETURN QUERY SELECT p_id AS "ID";
    END IF;
END;
$$ LANGUAGE plpgsql;

GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spDeleteSalesAccount"(UUID) TO "cdp_Developer", "cdp_Integration";

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spDeleteSalesContact"(
    p_id UUID
) RETURNS TABLE("ID" UUID) AS $$
#variable_conflict use_column
DECLARE
    v_affected_count INTEGER;
BEGIN
    UPDATE "__mj_bizappssales"."SalesContact"
    SET "__mj_DeletedAt" = NOW() AT TIME ZONE 'UTC'
    WHERE "ID" = p_id
      AND "__mj_DeletedAt" IS NULL;

    GET DIAGNOSTICS v_affected_count = ROW_COUNT;

    IF v_affected_count = 0 THEN
        RETURN QUERY SELECT NULL::UUID AS "ID";
    ELSE
        RETURN QUERY SELECT p_id AS "ID";
    END IF;
END;
$$ LANGUAGE plpgsql;

GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spDeleteSalesContact"(UUID) TO "cdp_Developer", "cdp_Integration";
