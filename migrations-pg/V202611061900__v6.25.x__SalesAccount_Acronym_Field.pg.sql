-- =============================================================================================
-- PostgreSQL counterpart of V202611061900__v6.25.x__SalesAccount_Acronym_Field.sql
-- =============================================================================================
-- `mj sql-convert --from tsql --to postgres` (MJ CLI 6.1.6) output, finished by hand:
--   * The view, the EntityField row and the grants are the converter's.
--   * The two DELETEs before the EntityField INSERT are hand-written, matching the T-SQL file.
--   * CodeGen's CRUD procedures (spCreate/spUpdate/spDelete) and its __mj_UpdatedAt trigger are
--     NOT here: the converter cannot translate T-SQL procedures or triggers. A PostgreSQL host
--     runs `mj codegen` after installing, which generates them natively. The converter's notes
--     for them remain, commented out.
--   * The ${mjSchema} placeholder is written as __mj, as in the other files in this folder.
--   * The T-SQL file's explanatory header, which the converter moved to the end, is dropped;
--     read it in the T-SQL file.
-- Schema names are written unquoted, as the converter emits them, so they fold to the lowercase
-- schema a PostgreSQL install uses.
-- =============================================================================================

SET standard_conforming_strings = on;

-- ============================================================================
-- MemberJunction PostgreSQL Migration
-- Converted from SQL Server using TypeScript conversion pipeline
-- ============================================================================

-- Extensions
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Schema
--
-- The schema name is emitted UNQUOTED, so PostgreSQL folds it to lowercase. That is deliberate and
-- self-consistent: everything downstream in a converted migration refers to it unquoted too, so
-- both definition and lookup land on the same folded name.
--
-- DOWNSTREAM NOTE for the build engineer: a PostgreSQL database that was populated by an EARLIER
-- converter — one that emitted a quoted, case-preserved name — already holds that mixed-case
-- schema: for a target named MySchema_Name, the quoted "MySchema_Name". Re-converting against
-- that database creates a SECOND, empty schema myschema_name rather than reusing the existing
-- one, because IF NOT EXISTS compares the folded name and finds no match. The repo's own committed
-- migrations-pg files are unaffected (the only quoted CREATE SCHEMAs there are the four pg_dump
-- baselines, which this path does not produce), so this is an open-app / downstream concern, not
-- one for this repo's Flyway history.
CREATE SCHEMA IF NOT EXISTS __mj_BizAppsSales;
SET search_path TO __mj_BizAppsSales, public;

-- Ensure backslashes in string literals are treated literally (not as escape sequences)
SET standard_conforming_strings = on;

-- NOTE: Earlier converter versions made INTEGER to BOOLEAN cast implicit by
-- modifying the system catalog so SS-style INSERT INTO bool_col VALUES (1)
-- would work. That modification required pg_catalog write privileges, which
-- managed PG (RDS, Aurora, Cloud SQL, Azure) does not grant. As of v5.30 all
-- bulk INSERTs are emitted with native TRUE/FALSE values directly, so the
-- cast modification is no longer needed. Removed to support managed-PG
-- installs out of the box.


-- ===================== Views =====================

DO $do$
DECLARE
  v_target_schema CONSTANT TEXT := '__mj_bizappssales';
  v_target_name CONSTANT TEXT := 'vwSalesAccounts';
  vsql CONSTANT TEXT := $vsql$CREATE OR REPLACE VIEW __mj_BizAppsSales."vwSalesAccounts"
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
    __mj_isa_p1."Acronym",
    "MJEmployee_OwnerEmployeeID"."FirstLast" AS "OwnerEmployee",
    "mjBizAppsSalesAccountType_AccountTypeID"."Name" AS "AccountType",
    "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"."Name" AS "LifecycleStageType",
    "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"."Name" AS "LeadSourceType",
    "mjBizAppsSalesSalesContact_DefaultPrimaryContactID"."DisplayNameAndEmail" AS "DefaultPrimaryContact",
    "mjBizAppsSalesSalesContact_DefaultBillingContactID"."DisplayNameAndEmail" AS "DefaultBillingContact"
FROM
    __mj_BizAppsSales."SalesAccount" AS s
INNER JOIN
    __mj_BizAppsCommon."Organization" AS __mj_isa_p1
  ON
    s."ID" = __mj_isa_p1."ID"
LEFT OUTER JOIN
    __mj."vwEmployees" AS "MJEmployee_OwnerEmployeeID"
  ON
    s."OwnerEmployeeID" = "MJEmployee_OwnerEmployeeID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."AccountType" AS "mjBizAppsSalesAccountType_AccountTypeID"
  ON
    s."AccountTypeID" = "mjBizAppsSalesAccountType_AccountTypeID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."LifecycleStageType" AS "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"
  ON
    s."LifecycleStageTypeID" = "mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."LeadSourceType" AS "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"
  ON
    s."LeadSourceTypeID" = "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."vwSalesContacts" AS "mjBizAppsSalesSalesContact_DefaultPrimaryContactID"
  ON
    s."DefaultPrimaryContactID" = "mjBizAppsSalesSalesContact_DefaultPrimaryContactID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."vwSalesContacts" AS "mjBizAppsSalesSalesContact_DefaultBillingContactID"
  ON
    s."DefaultBillingContactID" = "mjBizAppsSalesSalesContact_DefaultBillingContactID"."ID"$vsql$;
  v_target_oid OID;
  v_dep RECORD;
  v_captured JSONB[] := ARRAY[]::JSONB[];
  v_n INTEGER;
BEGIN
  EXECUTE vsql;
EXCEPTION WHEN invalid_table_definition THEN
  -- Column list changed; need CASCADE. Preserve dependent views first.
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


-- ===================== Stored Procedures (sp*) =====================

-- SKIPPED: procedure (auto-conversion not supported)
-- CREATE PROCEDURE [__mj_BizAppsSales].[spCreateSalesAccount]
--     @ID UUID = NULL,
--     @OwnerEmployeeID_Clear bit = 0,
--     @OwnerEmployeeID UUID = NULL,
--     @AccountTypeID_Clear ...

-- SKIPPED: procedure (auto-conversion not supported)
-- CREATE PROCEDURE [__mj_BizAppsSales].[spUpdateSalesAccount]
--     @ID UUID,
--     @OwnerEmployeeID_Clear bit = 0,
--     @OwnerEmployeeID UUID = NULL,
--     @AccountTypeID_Clear bit = 0...

-- SKIPPED: procedure (auto-conversion not supported)
-- CREATE PROCEDURE [__mj_BizAppsSales].[spDeleteSalesAccount]
--     @ID UUID
-- AS
-- BEGIN
--     SET NOCOUNT ON;
-- 
--     DELETE FROM
--         [__mj_BizAppsSales].[SalesAccount]
--     WHERE
--         [ID] = @...


-- ===================== Triggers =====================

-- SKIPPED: trigger (auto-conversion not supported)
-- CREATE TRIGGER [__mj_BizAppsSales].trgUpdateSalesAccount
-- ON "__mj_BizAppsSales"."SalesAccount"
-- AFTER UPDATE
-- AS
-- BEGIN
--     SET NOCOUNT ON;
--     UPDATE
--         "__mj_BizAppsSales"."SalesAccount"
--     SET
 


-- ===================== Data (INSERT/UPDATE/DELETE) =====================

-- Written by hand, as in the T-SQL file: a host where CodeGen already registered Acronym under its
-- own ID would fail the fixed-ID INSERT on the (EntityID, Name) unique index. EntityFieldValue has
-- no cascade, so its rows go first; EntityFieldPermission rows cascade with the field.
DELETE FROM __mj."EntityFieldValue"
WHERE "EntityFieldID" IN (
    SELECT "ID" FROM __mj."EntityField"
    WHERE "EntityID" = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND "Name" = 'Acronym'
);

DELETE FROM __mj."EntityField"
WHERE "EntityID" = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND "Name" = 'Acronym';

INSERT INTO __mj."EntityField" (
                  "ID", "EntityID", "Name", "Type", "AllowsNull",
                  "Length", "Precision", "Scale",
                  "Sequence", "IsVirtual", "AllowUpdateAPI",
                  "IsPrimaryKey", "IsUnique",
                  "__mj_CreatedAt", "__mj_UpdatedAt")
               VALUES (
                  '6139528b-32ab-4bf5-89c5-fd66070fd897', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'Acronym',
                  'TEXT', TRUE,
                  40, 0, 0,
                  (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM __mj."EntityField" WHERE "EntityID" = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'), TRUE, TRUE, FALSE, FALSE,
                  NOW(), NOW());

/* Update entity timestamp for MJ_BizApps_Sales: Sales Accounts after IS-A field sync */

UPDATE __mj."Entity" SET "__mj_UpdatedAt"=NOW() WHERE "ID"='15A9B6F8-9566-4A37-8588-2D00E8F1CB9A';

/* Base View SQL for MJ_BizApps_Sales: Sales Accounts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Accounts
-- Item: vwSalesAccounts
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Sales Accounts
-----               SCHEMA:      __mj_BizAppsSales
-----               BASE TABLE:  SalesAccount
-----               PRIMARY KEY: ID
------------------------------------------------------------


-- ===================== Grants =====================

DO $$ BEGIN REVOKE SELECT ON __mj_BizAppsSales."vwSalesAccounts" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE SELECT ON __mj_BizAppsSales."vwSalesAccounts" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE SELECT ON __mj_BizAppsSales."vwSalesAccounts" FROM "cdp_UI"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT SELECT ON __mj_BizAppsSales."vwSalesAccounts" TO "cdp_UI", "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* Base View Permissions SQL for MJ_BizApps_Sales: Sales Accounts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Accounts
-- Item: Permissions for vwSalesAccounts
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------;

DO $$ BEGIN REVOKE SELECT ON __mj_BizAppsSales."vwSalesAccounts" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE SELECT ON __mj_BizAppsSales."vwSalesAccounts" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE SELECT ON __mj_BizAppsSales."vwSalesAccounts" FROM "cdp_UI"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT SELECT ON __mj_BizAppsSales."vwSalesAccounts" TO "cdp_UI", "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spCreate SQL for MJ_BizApps_Sales: Sales Accounts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Accounts
-- Item: spCreateSalesAccount
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR SalesAccount
------------------------------------------------------------;

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateSalesAccount" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateSalesAccount" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateSalesAccount" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spCreate Permissions for MJ_BizApps_Sales: Sales Accounts */

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateSalesAccount" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateSalesAccount" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateSalesAccount" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spUpdate SQL for MJ_BizApps_Sales: Sales Accounts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Accounts
-- Item: spUpdateSalesAccount
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR SalesAccount
------------------------------------------------------------;

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateSalesAccount" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateSalesAccount" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateSalesAccount" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateSalesAccount" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateSalesAccount" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateSalesAccount" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spDelete SQL for MJ_BizApps_Sales: Sales Accounts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Accounts
-- Item: spDeleteSalesAccount
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR SalesAccount
------------------------------------------------------------;

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteSalesAccount" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteSalesAccount" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteSalesAccount" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spDelete Permissions for MJ_BizApps_Sales: Sales Accounts */

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteSalesAccount" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteSalesAccount" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteSalesAccount" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
-- ===================== Other =====================


/* Create IS-A parent field Acronym on MJ_BizApps_Sales: Sales Accounts */

/* spUpdate Permissions for MJ_BizApps_Sales: Sales Accounts */


-- ============================================================
-- Restore/create CRUD functions for PostgreSQL catalog parity
-- ============================================================

DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT p.oid::regprocedure AS sig
             FROM pg_proc p
             JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE p.proname = 'spCreateSalesAccount'
               AND n.nspname = '__mj_bizappssales'
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spCreateSalesAccount"(
    p_id uuid DEFAULT NULL,
    p_owneremployeeid_clear BOOLEAN DEFAULT FALSE,
    p_owneremployeeid uuid DEFAULT NULL,
    p_accounttypeid_clear BOOLEAN DEFAULT FALSE,
    p_accounttypeid uuid DEFAULT NULL,
    p_lifecyclestagetypeid_clear BOOLEAN DEFAULT FALSE,
    p_lifecyclestagetypeid uuid DEFAULT NULL,
    p_leadsourcetypeid_clear BOOLEAN DEFAULT FALSE,
    p_leadsourcetypeid uuid DEFAULT NULL,
    p_territory_clear BOOLEAN DEFAULT FALSE,
    p_territory character varying(100) DEFAULT NULL,
    p_tier_clear BOOLEAN DEFAULT FALSE,
    p_tier character varying(50) DEFAULT NULL,
    p_icpfitscore_clear BOOLEAN DEFAULT FALSE,
    p_icpfitscore integer DEFAULT NULL,
    p_industrycode_clear BOOLEAN DEFAULT FALSE,
    p_industrycode character varying(50) DEFAULT NULL,
    p_employeecountband_clear BOOLEAN DEFAULT FALSE,
    p_employeecountband character varying(50) DEFAULT NULL,
    p_annualrevenueband_clear BOOLEAN DEFAULT FALSE,
    p_annualrevenueband character varying(50) DEFAULT NULL,
    p_healthstatus_clear BOOLEAN DEFAULT FALSE,
    p_healthstatus character varying(50) DEFAULT NULL,
    p_firstclosedwondate_clear BOOLEAN DEFAULT FALSE,
    p_firstclosedwondate date DEFAULT NULL,
    p_isactive boolean DEFAULT NULL,
    p_defaultprimarycontactid_clear BOOLEAN DEFAULT FALSE,
    p_defaultprimarycontactid uuid DEFAULT NULL,
    p_defaultbillingcontactid_clear BOOLEAN DEFAULT FALSE,
    p_defaultbillingcontactid uuid DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwSalesAccounts" AS $$
DECLARE
    v_new_id UUID := COALESCE(p_id, gen_random_uuid());
BEGIN
    INSERT INTO "__mj_bizappssales"."SalesAccount" (
        "ID", "OwnerEmployeeID", "AccountTypeID", "LifecycleStageTypeID", "LeadSourceTypeID", "Territory", "Tier", "ICPFitScore", "IndustryCode", "EmployeeCountBand", "AnnualRevenueBand", "HealthStatus", "FirstClosedWonDate", "IsActive", "DefaultPrimaryContactID", "DefaultBillingContactID"
    ) VALUES (
        v_new_id,
        CASE WHEN p_owneremployeeid_clear THEN NULL ELSE p_owneremployeeid END,
        CASE WHEN p_accounttypeid_clear THEN NULL ELSE p_accounttypeid END,
        CASE WHEN p_lifecyclestagetypeid_clear THEN NULL ELSE p_lifecyclestagetypeid END,
        CASE WHEN p_leadsourcetypeid_clear THEN NULL ELSE p_leadsourcetypeid END,
        CASE WHEN p_territory_clear THEN NULL ELSE p_territory END,
        CASE WHEN p_tier_clear THEN NULL ELSE p_tier END,
        CASE WHEN p_icpfitscore_clear THEN NULL ELSE p_icpfitscore END,
        CASE WHEN p_industrycode_clear THEN NULL ELSE p_industrycode END,
        CASE WHEN p_employeecountband_clear THEN NULL ELSE p_employeecountband END,
        CASE WHEN p_annualrevenueband_clear THEN NULL ELSE p_annualrevenueband END,
        CASE WHEN p_healthstatus_clear THEN NULL ELSE p_healthstatus END,
        CASE WHEN p_firstclosedwondate_clear THEN NULL ELSE p_firstclosedwondate END,
        COALESCE(p_isactive, true),
        CASE WHEN p_defaultprimarycontactid_clear THEN NULL ELSE p_defaultprimarycontactid END,
        CASE WHEN p_defaultbillingcontactid_clear THEN NULL ELSE p_defaultbillingcontactid END
    );

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwSalesAccounts"
    WHERE "ID" = v_new_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spCreateSalesAccount" TO "cdp_Developer", "cdp_Integration";

DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT p.oid::regprocedure AS sig
             FROM pg_proc p
             JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE p.proname = 'spUpdateSalesAccount'
               AND n.nspname = '__mj_bizappssales'
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spUpdateSalesAccount"(
    p_id uuid,
    p_owneremployeeid_clear BOOLEAN DEFAULT FALSE,
    p_owneremployeeid uuid DEFAULT NULL,
    p_accounttypeid_clear BOOLEAN DEFAULT FALSE,
    p_accounttypeid uuid DEFAULT NULL,
    p_lifecyclestagetypeid_clear BOOLEAN DEFAULT FALSE,
    p_lifecyclestagetypeid uuid DEFAULT NULL,
    p_leadsourcetypeid_clear BOOLEAN DEFAULT FALSE,
    p_leadsourcetypeid uuid DEFAULT NULL,
    p_territory_clear BOOLEAN DEFAULT FALSE,
    p_territory character varying(100) DEFAULT NULL,
    p_tier_clear BOOLEAN DEFAULT FALSE,
    p_tier character varying(50) DEFAULT NULL,
    p_icpfitscore_clear BOOLEAN DEFAULT FALSE,
    p_icpfitscore integer DEFAULT NULL,
    p_industrycode_clear BOOLEAN DEFAULT FALSE,
    p_industrycode character varying(50) DEFAULT NULL,
    p_employeecountband_clear BOOLEAN DEFAULT FALSE,
    p_employeecountband character varying(50) DEFAULT NULL,
    p_annualrevenueband_clear BOOLEAN DEFAULT FALSE,
    p_annualrevenueband character varying(50) DEFAULT NULL,
    p_healthstatus_clear BOOLEAN DEFAULT FALSE,
    p_healthstatus character varying(50) DEFAULT NULL,
    p_firstclosedwondate_clear BOOLEAN DEFAULT FALSE,
    p_firstclosedwondate date DEFAULT NULL,
    p_isactive boolean DEFAULT NULL,
    p_defaultprimarycontactid_clear BOOLEAN DEFAULT FALSE,
    p_defaultprimarycontactid uuid DEFAULT NULL,
    p_defaultbillingcontactid_clear BOOLEAN DEFAULT FALSE,
    p_defaultbillingcontactid uuid DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwSalesAccounts" AS $$
DECLARE
    v_updated_count INTEGER;
BEGIN
    UPDATE "__mj_bizappssales"."SalesAccount"
    SET
        "OwnerEmployeeID" = CASE WHEN p_owneremployeeid_clear THEN NULL ELSE COALESCE(p_owneremployeeid, "OwnerEmployeeID") END,
        "AccountTypeID" = CASE WHEN p_accounttypeid_clear THEN NULL ELSE COALESCE(p_accounttypeid, "AccountTypeID") END,
        "LifecycleStageTypeID" = CASE WHEN p_lifecyclestagetypeid_clear THEN NULL ELSE COALESCE(p_lifecyclestagetypeid, "LifecycleStageTypeID") END,
        "LeadSourceTypeID" = CASE WHEN p_leadsourcetypeid_clear THEN NULL ELSE COALESCE(p_leadsourcetypeid, "LeadSourceTypeID") END,
        "Territory" = CASE WHEN p_territory_clear THEN NULL ELSE COALESCE(p_territory, "Territory") END,
        "Tier" = CASE WHEN p_tier_clear THEN NULL ELSE COALESCE(p_tier, "Tier") END,
        "ICPFitScore" = CASE WHEN p_icpfitscore_clear THEN NULL ELSE COALESCE(p_icpfitscore, "ICPFitScore") END,
        "IndustryCode" = CASE WHEN p_industrycode_clear THEN NULL ELSE COALESCE(p_industrycode, "IndustryCode") END,
        "EmployeeCountBand" = CASE WHEN p_employeecountband_clear THEN NULL ELSE COALESCE(p_employeecountband, "EmployeeCountBand") END,
        "AnnualRevenueBand" = CASE WHEN p_annualrevenueband_clear THEN NULL ELSE COALESCE(p_annualrevenueband, "AnnualRevenueBand") END,
        "HealthStatus" = CASE WHEN p_healthstatus_clear THEN NULL ELSE COALESCE(p_healthstatus, "HealthStatus") END,
        "FirstClosedWonDate" = CASE WHEN p_firstclosedwondate_clear THEN NULL ELSE COALESCE(p_firstclosedwondate, "FirstClosedWonDate") END,
        "IsActive" = COALESCE(p_isactive, "IsActive"),
        "DefaultPrimaryContactID" = CASE WHEN p_defaultprimarycontactid_clear THEN NULL ELSE COALESCE(p_defaultprimarycontactid, "DefaultPrimaryContactID") END,
        "DefaultBillingContactID" = CASE WHEN p_defaultbillingcontactid_clear THEN NULL ELSE COALESCE(p_defaultbillingcontactid, "DefaultBillingContactID") END
    WHERE "ID" = p_id;

    GET DIAGNOSTICS v_updated_count = ROW_COUNT;
    IF v_updated_count = 0 THEN
        RETURN;
    END IF;

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwSalesAccounts"
    WHERE "ID" = p_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spUpdateSalesAccount" TO "cdp_Developer", "cdp_Integration";

