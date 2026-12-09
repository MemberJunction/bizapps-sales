-- =============================================================================================
-- PostgreSQL counterpart of V202611041530__v6.24.x__Deal_CreationDate.sql
-- =============================================================================================
-- `mj sql-convert --from tsql --to postgres --schema __mj_BizAppsSales` (MJ CLI 6.1.6) output,
-- finished by hand. The converter reported 0 errors and 12 skipped objects.
--   * The column, the index, the view, the EntityField rows, grants and the column comment are
--     the converter's.
--   * CodeGen's CRUD procedures (spCreate/spUpdate/spDelete) and its __mj_UpdatedAt trigger are
--     NOT here: the converter cannot translate T-SQL procedures or triggers. A PostgreSQL host
--     runs `mj codegen` after installing, which generates them natively. Their notes remain,
--     fully commented out --- the trigger's needed finishing by hand, because the converter
--     commented only its first two lines and left nine lines of raw T-SQL executable.
--   * THE BACKFILL WAS REWRITTEN BY HAND. The converter translated T-SQL's
--     `UPDATE <alias> ... FROM <target> <alias>` literally, which PostgreSQL rejects: the target
--     cannot be a bare alias, and SET may not qualify its column. The rule it implements is
--     unchanged.
--   * ONE COMMENT PARAGRAPH WAS REWRITTEN. The converter rewrites T-SQL function names inside
--     comments, which turned the paragraph explaining `GETUTCDATE()` vs `SYSUTCDATETIME()` into
--     "`NOW()`, NOT `NOW()`". It now points at the T-SQL file instead.
--   * ${mjSchema} is left as the placeholder the converter emits, as in the sibling files.
-- Schema names are written unquoted, as the converter emits them, so they fold to the lowercase
-- schema a PostgreSQL install uses. UNVALIDATED AGAINST A LIVE PostgreSQL SERVER: this repo has
-- no PostgreSQL host, as with every file in this directory.
-- =============================================================================================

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


-- ===================== DDL: Tables, PKs, Indexes =====================

-- =============================================================================
-- Deal.CreationDate — the business creation date, for deal aging (#532).
-- =============================================================================
-- WHY NOT `__mj_CreatedAt`. That column records WHEN THE ROW WAS WRITTEN, and for
-- imported history that is import day, not deal day. It is CodeGen-maintained and not
-- editable, so it cannot carry a corrected date. The repo already pays for the gap:
-- `metadata/queries/SQL/deal-cycle-time.sql` cannot use it and infers a start instead —
-- the earlier of `__mj_CreatedAt` and the first `DealStageEvent.ChangedAt` — because on
-- seeded data a naive DATEDIFF from the row stamp returns NEGATIVE cycle times. This
-- column is where that inferred date belongs.
--
-- EDITABLE, deliberately. A rep or an AD corrects a deal whose creation date arrived
-- wrong from an import. That is the whole point of a second column: the row stamp stays
-- immutable provenance, this one carries the business fact.
--
-- `NOW()` HERE, WHERE THE T-SQL FILE USES `GETUTCDATE()`, and only the T-SQL choice is
-- load-bearing. On SQL Server the default has to be a function CodeGen's inline-safe list
-- recognises, or it is emitted into the generated create procedure as a QUOTED STRING and
-- raises a conversion error for any caller that passes NULL (MemberJunction/MJ#4000, fixed on
-- `next` by MJ PR #6067, NOT backported to `lts/6.1`); `SYSUTCDATETIME()` is absent from that
-- list and `GETUTCDATE()` is on it. PostgreSQL has no equivalent hazard and `NOW()` is what the
-- converter emits, so nothing here needs that care. The full reasoning stays in the T-SQL
-- counterpart and is deliberately NOT repeated: the converter rewrites T-SQL function names
-- inside comments too, and turned the original paragraph into "`NOW()`, NOT `NOW()`".
--
-- THE BACKFILL IS NOT THE DEFAULT, AND THAT DISTINCTION IS THE WHOLE MIGRATION. Adding a
-- NOT NULL column with a default stamps EVERY EXISTING DEAL with this migration's run
-- instant — the same defect the cycle-time query exists to dodge, applied permanently to
-- every seeded and imported deal. So the UPDATE below re-derives each existing row from the
-- earliest evidence the deal existed, using the rule that query already uses. New rows take
-- the default; existing rows take their history.
--
-- NO CHECK CONSTRAINT. A `CreationDate <= ActualCloseDate` ordering check would reject real
-- imported data, and this table already made that call explicitly for ExecutionDate and
-- StartDate. The cycle-time query deliberately EXCLUDES a close stamped before its start so
-- it stays visible as a data gap rather than being clamped; moving that into a constraint
-- would turn a visible gap into a failed import.
-- =============================================================================

ALTER TABLE __mj_BizAppsSales."Deal"
 ADD COLUMN IF NOT EXISTS "CreationDate" TIMESTAMPTZ NOT NULL
        CONSTRAINT "DF_Deal_CreationDate" DEFAULT NOW();

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_PipelineID" ON __mj_BizAppsSales."Deal" ("PipelineID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_PipelineStageID" ON __mj_BizAppsSales."Deal" ("PipelineStageID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_DealTypeID" ON __mj_BizAppsSales."Deal" ("DealTypeID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID" ON __mj_BizAppsSales."Deal" ("DealStatusTypeID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_AccountID" ON __mj_BizAppsSales."Deal" ("AccountID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID" ON __mj_BizAppsSales."Deal" ("PrimaryContactID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_BillingContactID" ON __mj_BizAppsSales."Deal" ("BillingContactID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_CompanyID" ON __mj_BizAppsSales."Deal" ("CompanyID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID" ON __mj_BizAppsSales."Deal" ("OwnerEmployeeID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_CurrencyID" ON __mj_BizAppsSales."Deal" ("CurrencyID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID" ON __mj_BizAppsSales."Deal" ("ForecastCategoryTypeID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_LossReasonID" ON __mj_BizAppsSales."Deal" ("LossReasonID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID" ON __mj_BizAppsSales."Deal" ("LeadSourceTypeID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_ContractID" ON __mj_BizAppsSales."Deal" ("ContractID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_RenewsContractID" ON __mj_BizAppsSales."Deal" ("RenewsContractID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID" ON __mj_BizAppsSales."Deal" ("ClosedByUserID");

CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_OrderID" ON __mj_BizAppsSales."Deal" ("OrderID");


-- ===================== Views =====================

DO $do$
DECLARE
  v_target_schema CONSTANT TEXT := '__mj_bizappssales';
  v_target_name CONSTANT TEXT := 'vwDealsGenerated';
  vsql CONSTANT TEXT := $vsql$CREATE OR REPLACE VIEW __mj_BizAppsSales."vwDealsGenerated"
AS SELECT
    d.*,
    "mjBizAppsSalesPipeline_PipelineID"."Name" AS "Pipeline",
    "mjBizAppsSalesPipelineStage_PipelineStageID"."Name" AS "PipelineStage",
    "mjBizAppsSalesDealType_DealTypeID"."Name" AS "DealType",
    "mjBizAppsSalesDealStatusType_DealStatusTypeID"."Name" AS "DealStatusType",
    "mjBizAppsSalesSalesAccount_AccountID"."Name" AS "Account",
    "mjBizAppsSalesSalesContact_PrimaryContactID"."DisplayNameAndEmail" AS "PrimaryContact",
    "mjBizAppsSalesSalesContact_BillingContactID"."DisplayNameAndEmail" AS "BillingContact",
    "MJCompany_CompanyID"."Name" AS "Company",
    "MJEmployee_OwnerEmployeeID"."FirstLast" AS "OwnerEmployee",
    "mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID"."Name" AS "ForecastCategoryType",
    "mjBizAppsSalesLossReason_LossReasonID"."Name" AS "LossReason",
    "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"."Name" AS "LeadSourceType",
    "MJUser_ClosedByUserID"."Name" AS "ClosedByUser",
    "mjBizAppsOrdersOrderHeader_OrderID"."OrderNumber" AS "Order"
FROM
    __mj_BizAppsSales."Deal" AS d
INNER JOIN
    __mj_BizAppsSales."Pipeline" AS "mjBizAppsSalesPipeline_PipelineID"
  ON
    d."PipelineID" = "mjBizAppsSalesPipeline_PipelineID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."PipelineStage" AS "mjBizAppsSalesPipelineStage_PipelineStageID"
  ON
    d."PipelineStageID" = "mjBizAppsSalesPipelineStage_PipelineStageID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."DealType" AS "mjBizAppsSalesDealType_DealTypeID"
  ON
    d."DealTypeID" = "mjBizAppsSalesDealType_DealTypeID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."DealStatusType" AS "mjBizAppsSalesDealStatusType_DealStatusTypeID"
  ON
    d."DealStatusTypeID" = "mjBizAppsSalesDealStatusType_DealStatusTypeID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."vwSalesAccounts" AS "mjBizAppsSalesSalesAccount_AccountID"
  ON
    d."AccountID" = "mjBizAppsSalesSalesAccount_AccountID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."vwSalesContacts" AS "mjBizAppsSalesSalesContact_PrimaryContactID"
  ON
    d."PrimaryContactID" = "mjBizAppsSalesSalesContact_PrimaryContactID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."vwSalesContacts" AS "mjBizAppsSalesSalesContact_BillingContactID"
  ON
    d."BillingContactID" = "mjBizAppsSalesSalesContact_BillingContactID"."ID"
INNER JOIN
    __mj."Company" AS "MJCompany_CompanyID"
  ON
    d."CompanyID" = "MJCompany_CompanyID"."ID"
LEFT OUTER JOIN
    __mj."vwEmployees" AS "MJEmployee_OwnerEmployeeID"
  ON
    d."OwnerEmployeeID" = "MJEmployee_OwnerEmployeeID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."ForecastCategoryType" AS "mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID"
  ON
    d."ForecastCategoryTypeID" = "mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."LossReason" AS "mjBizAppsSalesLossReason_LossReasonID"
  ON
    d."LossReasonID" = "mjBizAppsSalesLossReason_LossReasonID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsSales."LeadSourceType" AS "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"
  ON
    d."LeadSourceTypeID" = "mjBizAppsSalesLeadSourceType_LeadSourceTypeID"."ID"
LEFT OUTER JOIN
    __mj."User" AS "MJUser_ClosedByUserID"
  ON
    d."ClosedByUserID" = "MJUser_ClosedByUserID"."ID"
LEFT OUTER JOIN
    __mj_BizAppsOrders."OrderHeader" AS "mjBizAppsOrdersOrderHeader_OrderID"
  ON
    d."OrderID" = "mjBizAppsOrdersOrderHeader_OrderID"."ID"$vsql$;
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
-- CREATE PROCEDURE [__mj_BizAppsSales].[spCreateDeal]
--     @ID UUID = NULL,
--     @DealNumber_Clear bit = 0,
--     @DealNumber VARCHAR(50) = NULL,
--     @Name VARCHAR(500),
--     @PipelineID unique...

-- SKIPPED: procedure (auto-conversion not supported)
-- CREATE PROCEDURE [__mj_BizAppsSales].[spUpdateDeal]
--     @ID UUID,
--     @DealNumber_Clear bit = 0,
--     @DealNumber VARCHAR(50) = NULL,
--     @Name VARCHAR(500) = NULL,
--     @PipelineID unique...

-- SKIPPED: procedure (auto-conversion not supported)
-- CREATE PROCEDURE [__mj_BizAppsSales].[spDeleteDeal]
--     @ID UUID
-- AS
-- BEGIN
--     SET NOCOUNT ON;
-- 
--     DELETE FROM
--         [__mj_BizAppsSales].[Deal]
--     WHERE
--         [ID] = @ID
-- 
-- 
--     -- Chec...


-- ===================== Triggers =====================

-- SKIPPED: trigger (auto-conversion not supported)
-- CREATE TRIGGER [__mj_BizAppsSales].trgUpdateDeal
-- ON "__mj_BizAppsSales"."Deal"
-- AFTER UPDATE
-- AS
-- BEGIN
--     SET NOCOUNT ON;
--     UPDATE
--         "__mj_BizAppsSales"."Deal"
--     SET
--         __mj_UpdatedAt = 


-- ===================== Data (INSERT/UPDATE/DELETE) =====================

-- Existing rows: the earliest evidence the deal existed, not this migration's run instant.
-- The correlated MIN is filtered to events EARLIER than the row stamp, so a deal whose
-- events all follow its creation (every natively-entered deal) falls through to COALESCE and
-- keeps `__mj_CreatedAt`. A deal with no events at all does the same.
UPDATE __mj_BizAppsSales."Deal" d
SET "CreationDate" = COALESCE(
        (SELECT MIN(e."ChangedAt")
           FROM __mj_BizAppsSales."DealStageEvent" e
          WHERE e."DealID" = d."ID"
            AND e."ChangedAt" < d."__mj_CreatedAt"),
        d."__mj_CreatedAt");

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM __mj."EntityField" WHERE "ID" = 'b3c1a716-5c4b-4b5c-ae60-4fa180e44480' OR ("EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND "Name" = 'CreationDate')
    ) THEN
        INSERT INTO __mj."EntityField"
        (
        "ID",
        "EntityID",
        "Sequence",
        "Name",
        "DisplayName",
        "Description",
        "Type",
        "Length",
        "Precision",
        "Scale",
        "AllowsNull",
        "DefaultValue",
        "AutoIncrement",
        "AllowUpdateAPI",
        "IsVirtual",
        "IsComputed",
        "RelatedEntityID",
        "RelatedEntityFieldName",
        "IsNameField",
        "IncludeInUserSearchAPI",
        "IncludeRelatedEntityNameFieldInBaseView",
        "DefaultInView",
        "IsPrimaryKey",
        "IsUnique",
        "RelatedEntityDisplayType",
        "__mj_CreatedAt",
        "__mj_UpdatedAt"
        )
        VALUES
        (
        'b3c1a716-5c4b-4b5c-ae60-4fa180e44480',
        '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', -- "Entity": "MJ_BizApps_Sales": "Deals"
        (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM __mj."EntityField" WHERE "EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'),
        'CreationDate',
        'Creation Date',
        'Date and Time the Deal was created, defaulted to the record creation date but editable by the User. Used for deal aging.',
        'TIMESTAMPTZ',
        10,
        34,
        7,
        FALSE,
        'NOW()',
        FALSE,
        TRUE,
        FALSE,
        FALSE,
        NULL,
        NULL,
        FALSE,
        FALSE,
        FALSE,
        FALSE,
        FALSE,
        FALSE,
        'Search',
        NOW(),
        NOW()
        );
    END IF;
END $$;

/* Refresh custom base views for modified entities so schema changes are picked up */


-- ===================== Grants =====================

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateDeal" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateDeal" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateDeal" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spCreate Permissions for MJ_BizApps_Sales: Deals */

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateDeal" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateDeal" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spCreateDeal" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spUpdate SQL for MJ_BizApps_Sales: Deals */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deals
-- Item: spUpdateDeal
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR Deal
------------------------------------------------------------;

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateDeal" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateDeal" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateDeal" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateDeal" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateDeal" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spUpdateDeal" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spDelete SQL for MJ_BizApps_Sales: Deals */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deals
-- Item: spDeleteDeal
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR Deal
------------------------------------------------------------;

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteDeal" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteDeal" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteDeal" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* spDelete Permissions for MJ_BizApps_Sales: Deals */

DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteDeal" FROM "cdp_Developer"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN REVOKE EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteDeal" FROM "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
DO $$ BEGIN GRANT EXECUTE ON FUNCTION __mj_BizAppsSales."spDeleteDeal" TO "cdp_Developer", "cdp_Integration"; EXCEPTION WHEN others THEN NULL; END $$;
/* Refresh custom base views for modified entities so schema changes are picked up */


-- ===================== Comments =====================

COMMENT ON COLUMN __mj_BizAppsSales."Deal"."CreationDate" IS 'Date and Time the Deal was created, defaulted to the record creation date but editable by the User. Used for deal aging.';


-- ===================== Other =====================

-- =============================================================================
-- CODEGEN OUTPUT — GENERATED CODE BELOW THIS LINE. DO NOT EDIT BY HAND.
-- =============================================================================
-- `mj codegen` (MJ CLI 6.1.6) against a database built from migrations only: MJ core v6.1.6,
-- bizapps-common v5.57.0, bizapps-tasks v1.10.0, bizapps-accounting v0.25.0,
-- bizapps-contracts v0.9.0, bizapps-orders v5.35.1 (not later: see V202610201332), then this
-- app's migrations at `next` plus the DDL above. Reported success with per-entity field/view
-- parity clean, and a second pass wrote no SQL and changed no file, so the run converges.
--
-- DEAL-SCOPED BLOCKS ONLY, matching V202611021600's selection. The same run also re-emitted
-- field categories for all 74 of Deal's fields, the entity icon, the FieldCategoryInfo settings
-- and AI validation functions for eleven entities. None of that is caused by this column --- it
-- is output the committed state predates --- so shipping it here would put unrelated metadata
-- changes in a migration about one field. Even this column's own Category UPDATE is omitted:
-- categorizing 1 of 74 fields pulls CreationDate out into a standalone section on the generated
-- form while leaving the other 73 in the default one.
-- =============================================================================

/* SQL text to insert 1 new entity field(s) */

/* spUpdate Permissions for MJ_BizApps_Sales: Deals */


-- ============================================================
-- Restore/create CRUD functions for PostgreSQL catalog parity
-- ============================================================

DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT p.oid::regprocedure AS sig
             FROM pg_proc p
             JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE p.proname = 'spCreateDeal'
               AND n.nspname = '__mj_bizappssales'
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spCreateDeal"(
    p_id uuid DEFAULT NULL,
    p_dealnumber_clear BOOLEAN DEFAULT FALSE,
    p_dealnumber character varying(50) DEFAULT NULL,
    p_name character varying(500) DEFAULT NULL,
    p_pipelineid uuid DEFAULT NULL,
    p_pipelinestageid_clear BOOLEAN DEFAULT FALSE,
    p_pipelinestageid uuid DEFAULT NULL,
    p_dealtypeid_clear BOOLEAN DEFAULT FALSE,
    p_dealtypeid uuid DEFAULT NULL,
    p_dealstatustypeid_clear BOOLEAN DEFAULT FALSE,
    p_dealstatustypeid uuid DEFAULT NULL,
    p_accountid_clear BOOLEAN DEFAULT FALSE,
    p_accountid uuid DEFAULT NULL,
    p_primarycontactid_clear BOOLEAN DEFAULT FALSE,
    p_primarycontactid uuid DEFAULT NULL,
    p_billingcontactid_clear BOOLEAN DEFAULT FALSE,
    p_billingcontactid uuid DEFAULT NULL,
    p_companyid uuid DEFAULT NULL,
    p_owneremployeeid_clear BOOLEAN DEFAULT FALSE,
    p_owneremployeeid uuid DEFAULT NULL,
    p_amount_clear BOOLEAN DEFAULT FALSE,
    p_amount numeric(19,4) DEFAULT NULL,
    p_amountiscomputed boolean DEFAULT NULL,
    p_amountcomputedat_clear BOOLEAN DEFAULT FALSE,
    p_amountcomputedat timestamp with time zone DEFAULT NULL,
    p_amountsourcehash_clear BOOLEAN DEFAULT FALSE,
    p_amountsourcehash character varying(128) DEFAULT NULL,
    p_currencyid_clear BOOLEAN DEFAULT FALSE,
    p_currencyid uuid DEFAULT NULL,
    p_mrr_clear BOOLEAN DEFAULT FALSE,
    p_mrr numeric(19,4) DEFAULT NULL,
    p_arr_clear BOOLEAN DEFAULT FALSE,
    p_arr numeric(19,4) DEFAULT NULL,
    p_termmonths_clear BOOLEAN DEFAULT FALSE,
    p_termmonths integer DEFAULT NULL,
    p_estimatedprojectweeks_clear BOOLEAN DEFAULT FALSE,
    p_estimatedprojectweeks integer DEFAULT NULL,
    p_executiondate_clear BOOLEAN DEFAULT FALSE,
    p_executiondate date DEFAULT NULL,
    p_startdate_clear BOOLEAN DEFAULT FALSE,
    p_startdate date DEFAULT NULL,
    p_expectedclosedate_clear BOOLEAN DEFAULT FALSE,
    p_expectedclosedate date DEFAULT NULL,
    p_actualclosedate_clear BOOLEAN DEFAULT FALSE,
    p_actualclosedate date DEFAULT NULL,
    p_probability_clear BOOLEAN DEFAULT FALSE,
    p_probability numeric(5,2) DEFAULT NULL,
    p_forecastcategorytypeid_clear BOOLEAN DEFAULT FALSE,
    p_forecastcategorytypeid uuid DEFAULT NULL,
    p_lossreasonid_clear BOOLEAN DEFAULT FALSE,
    p_lossreasonid uuid DEFAULT NULL,
    p_lossnotes_clear BOOLEAN DEFAULT FALSE,
    p_lossnotes text DEFAULT NULL,
    p_leadsourcetypeid_clear BOOLEAN DEFAULT FALSE,
    p_leadsourcetypeid uuid DEFAULT NULL,
    p_campaignid_clear BOOLEAN DEFAULT FALSE,
    p_campaignid uuid DEFAULT NULL,
    p_contractid_clear BOOLEAN DEFAULT FALSE,
    p_contractid uuid DEFAULT NULL,
    p_renewscontractid_clear BOOLEAN DEFAULT FALSE,
    p_renewscontractid uuid DEFAULT NULL,
    p_autorenew boolean DEFAULT NULL,
    p_annualincreasepctoverride_clear BOOLEAN DEFAULT FALSE,
    p_annualincreasepctoverride numeric(5,2) DEFAULT NULL,
    p_cancellationnoticedaysoverride_clear BOOLEAN DEFAULT FALSE,
    p_cancellationnoticedaysoverride integer DEFAULT NULL,
    p_paymentmethod_clear BOOLEAN DEFAULT FALSE,
    p_paymentmethod character varying(50) DEFAULT NULL,
    p_standardagreementmodified boolean DEFAULT NULL,
    p_contractvariances_clear BOOLEAN DEFAULT FALSE,
    p_contractvariances text DEFAULT NULL,
    p_description_clear BOOLEAN DEFAULT FALSE,
    p_description text DEFAULT NULL,
    p_nextstep_clear BOOLEAN DEFAULT FALSE,
    p_nextstep character varying(1000) DEFAULT NULL,
    p_nextstepdate_clear BOOLEAN DEFAULT FALSE,
    p_nextstepdate date DEFAULT NULL,
    p_closedat_clear BOOLEAN DEFAULT FALSE,
    p_closedat timestamp with time zone DEFAULT NULL,
    p_closedbyuserid_clear BOOLEAN DEFAULT FALSE,
    p_closedbyuserid uuid DEFAULT NULL,
    p_orderid_clear BOOLEAN DEFAULT FALSE,
    p_orderid uuid DEFAULT NULL,
    p_predictedwinprobability_clear BOOLEAN DEFAULT FALSE,
    p_predictedwinprobability numeric(5,4) DEFAULT NULL,
    p_predictedwinriskband_clear BOOLEAN DEFAULT FALSE,
    p_predictedwinriskband character varying(20) DEFAULT NULL,
    p_predictedwinscoredat_clear BOOLEAN DEFAULT FALSE,
    p_predictedwinscoredat timestamp with time zone DEFAULT NULL,
    p_leadsourcedetail_clear BOOLEAN DEFAULT FALSE,
    p_leadsourcedetail character varying(500) DEFAULT NULL,
    p_creationdate timestamp with time zone DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwDeals" AS $$
DECLARE
    v_new_id UUID := COALESCE(p_id, gen_random_uuid());
BEGIN
    INSERT INTO "__mj_bizappssales"."Deal" (
        "ID", "DealNumber", "Name", "PipelineID", "PipelineStageID", "DealTypeID", "DealStatusTypeID", "AccountID", "PrimaryContactID", "BillingContactID", "CompanyID", "OwnerEmployeeID", "Amount", "AmountIsComputed", "AmountComputedAt", "AmountSourceHash", "CurrencyID", "MRR", "ARR", "TermMonths", "EstimatedProjectWeeks", "ExecutionDate", "StartDate", "ExpectedCloseDate", "ActualCloseDate", "Probability", "ForecastCategoryTypeID", "LossReasonID", "LossNotes", "LeadSourceTypeID", "CampaignID", "ContractID", "RenewsContractID", "AutoRenew", "AnnualIncreasePctOverride", "CancellationNoticeDaysOverride", "PaymentMethod", "StandardAgreementModified", "ContractVariances", "Description", "NextStep", "NextStepDate", "ClosedAt", "ClosedByUserID", "OrderID", "PredictedWinProbability", "PredictedWinRiskBand", "PredictedWinScoredAt", "LeadSourceDetail", "CreationDate"
    ) VALUES (
        v_new_id,
        CASE WHEN p_dealnumber_clear THEN NULL ELSE p_dealnumber END,
        p_name,
        p_pipelineid,
        CASE WHEN p_pipelinestageid_clear THEN NULL ELSE p_pipelinestageid END,
        CASE WHEN p_dealtypeid_clear THEN NULL ELSE p_dealtypeid END,
        CASE WHEN p_dealstatustypeid_clear THEN NULL ELSE p_dealstatustypeid END,
        CASE WHEN p_accountid_clear THEN NULL ELSE p_accountid END,
        CASE WHEN p_primarycontactid_clear THEN NULL ELSE p_primarycontactid END,
        CASE WHEN p_billingcontactid_clear THEN NULL ELSE p_billingcontactid END,
        p_companyid,
        CASE WHEN p_owneremployeeid_clear THEN NULL ELSE p_owneremployeeid END,
        CASE WHEN p_amount_clear THEN NULL ELSE p_amount END,
        COALESCE(p_amountiscomputed, false),
        CASE WHEN p_amountcomputedat_clear THEN NULL ELSE p_amountcomputedat END,
        CASE WHEN p_amountsourcehash_clear THEN NULL ELSE p_amountsourcehash END,
        CASE WHEN p_currencyid_clear THEN NULL ELSE p_currencyid END,
        CASE WHEN p_mrr_clear THEN NULL ELSE p_mrr END,
        CASE WHEN p_arr_clear THEN NULL ELSE p_arr END,
        CASE WHEN p_termmonths_clear THEN NULL ELSE p_termmonths END,
        CASE WHEN p_estimatedprojectweeks_clear THEN NULL ELSE p_estimatedprojectweeks END,
        CASE WHEN p_executiondate_clear THEN NULL ELSE p_executiondate END,
        CASE WHEN p_startdate_clear THEN NULL ELSE p_startdate END,
        CASE WHEN p_expectedclosedate_clear THEN NULL ELSE p_expectedclosedate END,
        CASE WHEN p_actualclosedate_clear THEN NULL ELSE p_actualclosedate END,
        CASE WHEN p_probability_clear THEN NULL ELSE p_probability END,
        CASE WHEN p_forecastcategorytypeid_clear THEN NULL ELSE p_forecastcategorytypeid END,
        CASE WHEN p_lossreasonid_clear THEN NULL ELSE p_lossreasonid END,
        CASE WHEN p_lossnotes_clear THEN NULL ELSE p_lossnotes END,
        CASE WHEN p_leadsourcetypeid_clear THEN NULL ELSE p_leadsourcetypeid END,
        CASE WHEN p_campaignid_clear THEN NULL ELSE p_campaignid END,
        CASE WHEN p_contractid_clear THEN NULL ELSE p_contractid END,
        CASE WHEN p_renewscontractid_clear THEN NULL ELSE p_renewscontractid END,
        COALESCE(p_autorenew, false),
        CASE WHEN p_annualincreasepctoverride_clear THEN NULL ELSE p_annualincreasepctoverride END,
        CASE WHEN p_cancellationnoticedaysoverride_clear THEN NULL ELSE p_cancellationnoticedaysoverride END,
        CASE WHEN p_paymentmethod_clear THEN NULL ELSE COALESCE(p_paymentmethod, 'ACH'::character varying) END,
        COALESCE(p_standardagreementmodified, false),
        CASE WHEN p_contractvariances_clear THEN NULL ELSE p_contractvariances END,
        CASE WHEN p_description_clear THEN NULL ELSE p_description END,
        CASE WHEN p_nextstep_clear THEN NULL ELSE p_nextstep END,
        CASE WHEN p_nextstepdate_clear THEN NULL ELSE p_nextstepdate END,
        CASE WHEN p_closedat_clear THEN NULL ELSE p_closedat END,
        CASE WHEN p_closedbyuserid_clear THEN NULL ELSE p_closedbyuserid END,
        CASE WHEN p_orderid_clear THEN NULL ELSE p_orderid END,
        CASE WHEN p_predictedwinprobability_clear THEN NULL ELSE p_predictedwinprobability END,
        CASE WHEN p_predictedwinriskband_clear THEN NULL ELSE p_predictedwinriskband END,
        CASE WHEN p_predictedwinscoredat_clear THEN NULL ELSE p_predictedwinscoredat END,
        CASE WHEN p_leadsourcedetail_clear THEN NULL ELSE p_leadsourcedetail END,
        COALESCE(p_creationdate, now())
    );

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwDeals"
    WHERE "ID" = v_new_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spCreateDeal" TO "cdp_Developer", "cdp_Integration";

DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT p.oid::regprocedure AS sig
             FROM pg_proc p
             JOIN pg_namespace n ON n.oid = p.pronamespace
             WHERE p.proname = 'spUpdateDeal'
               AND n.nspname = '__mj_bizappssales'
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spUpdateDeal"(
    p_id uuid,
    p_dealnumber_clear BOOLEAN DEFAULT FALSE,
    p_dealnumber character varying(50) DEFAULT NULL,
    p_name character varying(500) DEFAULT NULL,
    p_pipelineid uuid DEFAULT NULL,
    p_pipelinestageid_clear BOOLEAN DEFAULT FALSE,
    p_pipelinestageid uuid DEFAULT NULL,
    p_dealtypeid_clear BOOLEAN DEFAULT FALSE,
    p_dealtypeid uuid DEFAULT NULL,
    p_dealstatustypeid_clear BOOLEAN DEFAULT FALSE,
    p_dealstatustypeid uuid DEFAULT NULL,
    p_accountid_clear BOOLEAN DEFAULT FALSE,
    p_accountid uuid DEFAULT NULL,
    p_primarycontactid_clear BOOLEAN DEFAULT FALSE,
    p_primarycontactid uuid DEFAULT NULL,
    p_billingcontactid_clear BOOLEAN DEFAULT FALSE,
    p_billingcontactid uuid DEFAULT NULL,
    p_companyid uuid DEFAULT NULL,
    p_owneremployeeid_clear BOOLEAN DEFAULT FALSE,
    p_owneremployeeid uuid DEFAULT NULL,
    p_amount_clear BOOLEAN DEFAULT FALSE,
    p_amount numeric(19,4) DEFAULT NULL,
    p_amountiscomputed boolean DEFAULT NULL,
    p_amountcomputedat_clear BOOLEAN DEFAULT FALSE,
    p_amountcomputedat timestamp with time zone DEFAULT NULL,
    p_amountsourcehash_clear BOOLEAN DEFAULT FALSE,
    p_amountsourcehash character varying(128) DEFAULT NULL,
    p_currencyid_clear BOOLEAN DEFAULT FALSE,
    p_currencyid uuid DEFAULT NULL,
    p_mrr_clear BOOLEAN DEFAULT FALSE,
    p_mrr numeric(19,4) DEFAULT NULL,
    p_arr_clear BOOLEAN DEFAULT FALSE,
    p_arr numeric(19,4) DEFAULT NULL,
    p_termmonths_clear BOOLEAN DEFAULT FALSE,
    p_termmonths integer DEFAULT NULL,
    p_estimatedprojectweeks_clear BOOLEAN DEFAULT FALSE,
    p_estimatedprojectweeks integer DEFAULT NULL,
    p_executiondate_clear BOOLEAN DEFAULT FALSE,
    p_executiondate date DEFAULT NULL,
    p_startdate_clear BOOLEAN DEFAULT FALSE,
    p_startdate date DEFAULT NULL,
    p_expectedclosedate_clear BOOLEAN DEFAULT FALSE,
    p_expectedclosedate date DEFAULT NULL,
    p_actualclosedate_clear BOOLEAN DEFAULT FALSE,
    p_actualclosedate date DEFAULT NULL,
    p_probability_clear BOOLEAN DEFAULT FALSE,
    p_probability numeric(5,2) DEFAULT NULL,
    p_forecastcategorytypeid_clear BOOLEAN DEFAULT FALSE,
    p_forecastcategorytypeid uuid DEFAULT NULL,
    p_lossreasonid_clear BOOLEAN DEFAULT FALSE,
    p_lossreasonid uuid DEFAULT NULL,
    p_lossnotes_clear BOOLEAN DEFAULT FALSE,
    p_lossnotes text DEFAULT NULL,
    p_leadsourcetypeid_clear BOOLEAN DEFAULT FALSE,
    p_leadsourcetypeid uuid DEFAULT NULL,
    p_campaignid_clear BOOLEAN DEFAULT FALSE,
    p_campaignid uuid DEFAULT NULL,
    p_contractid_clear BOOLEAN DEFAULT FALSE,
    p_contractid uuid DEFAULT NULL,
    p_renewscontractid_clear BOOLEAN DEFAULT FALSE,
    p_renewscontractid uuid DEFAULT NULL,
    p_autorenew boolean DEFAULT NULL,
    p_annualincreasepctoverride_clear BOOLEAN DEFAULT FALSE,
    p_annualincreasepctoverride numeric(5,2) DEFAULT NULL,
    p_cancellationnoticedaysoverride_clear BOOLEAN DEFAULT FALSE,
    p_cancellationnoticedaysoverride integer DEFAULT NULL,
    p_paymentmethod_clear BOOLEAN DEFAULT FALSE,
    p_paymentmethod character varying(50) DEFAULT NULL,
    p_standardagreementmodified boolean DEFAULT NULL,
    p_contractvariances_clear BOOLEAN DEFAULT FALSE,
    p_contractvariances text DEFAULT NULL,
    p_description_clear BOOLEAN DEFAULT FALSE,
    p_description text DEFAULT NULL,
    p_nextstep_clear BOOLEAN DEFAULT FALSE,
    p_nextstep character varying(1000) DEFAULT NULL,
    p_nextstepdate_clear BOOLEAN DEFAULT FALSE,
    p_nextstepdate date DEFAULT NULL,
    p_closedat_clear BOOLEAN DEFAULT FALSE,
    p_closedat timestamp with time zone DEFAULT NULL,
    p_closedbyuserid_clear BOOLEAN DEFAULT FALSE,
    p_closedbyuserid uuid DEFAULT NULL,
    p_orderid_clear BOOLEAN DEFAULT FALSE,
    p_orderid uuid DEFAULT NULL,
    p_predictedwinprobability_clear BOOLEAN DEFAULT FALSE,
    p_predictedwinprobability numeric(5,4) DEFAULT NULL,
    p_predictedwinriskband_clear BOOLEAN DEFAULT FALSE,
    p_predictedwinriskband character varying(20) DEFAULT NULL,
    p_predictedwinscoredat_clear BOOLEAN DEFAULT FALSE,
    p_predictedwinscoredat timestamp with time zone DEFAULT NULL,
    p_leadsourcedetail_clear BOOLEAN DEFAULT FALSE,
    p_leadsourcedetail character varying(500) DEFAULT NULL,
    p_creationdate timestamp with time zone DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwDeals" AS $$
DECLARE
    v_updated_count INTEGER;
BEGIN
    UPDATE "__mj_bizappssales"."Deal"
    SET
        "DealNumber" = CASE WHEN p_dealnumber_clear THEN NULL ELSE COALESCE(p_dealnumber, "DealNumber") END,
        "Name" = COALESCE(p_name, "Name"),
        "PipelineID" = COALESCE(p_pipelineid, "PipelineID"),
        "PipelineStageID" = CASE WHEN p_pipelinestageid_clear THEN NULL ELSE COALESCE(p_pipelinestageid, "PipelineStageID") END,
        "DealTypeID" = CASE WHEN p_dealtypeid_clear THEN NULL ELSE COALESCE(p_dealtypeid, "DealTypeID") END,
        "DealStatusTypeID" = CASE WHEN p_dealstatustypeid_clear THEN NULL ELSE COALESCE(p_dealstatustypeid, "DealStatusTypeID") END,
        "AccountID" = CASE WHEN p_accountid_clear THEN NULL ELSE COALESCE(p_accountid, "AccountID") END,
        "PrimaryContactID" = CASE WHEN p_primarycontactid_clear THEN NULL ELSE COALESCE(p_primarycontactid, "PrimaryContactID") END,
        "BillingContactID" = CASE WHEN p_billingcontactid_clear THEN NULL ELSE COALESCE(p_billingcontactid, "BillingContactID") END,
        "CompanyID" = COALESCE(p_companyid, "CompanyID"),
        "OwnerEmployeeID" = CASE WHEN p_owneremployeeid_clear THEN NULL ELSE COALESCE(p_owneremployeeid, "OwnerEmployeeID") END,
        "Amount" = CASE WHEN p_amount_clear THEN NULL ELSE COALESCE(p_amount, "Amount") END,
        "AmountIsComputed" = COALESCE(p_amountiscomputed, "AmountIsComputed"),
        "AmountComputedAt" = CASE WHEN p_amountcomputedat_clear THEN NULL ELSE COALESCE(p_amountcomputedat, "AmountComputedAt") END,
        "AmountSourceHash" = CASE WHEN p_amountsourcehash_clear THEN NULL ELSE COALESCE(p_amountsourcehash, "AmountSourceHash") END,
        "CurrencyID" = CASE WHEN p_currencyid_clear THEN NULL ELSE COALESCE(p_currencyid, "CurrencyID") END,
        "MRR" = CASE WHEN p_mrr_clear THEN NULL ELSE COALESCE(p_mrr, "MRR") END,
        "ARR" = CASE WHEN p_arr_clear THEN NULL ELSE COALESCE(p_arr, "ARR") END,
        "TermMonths" = CASE WHEN p_termmonths_clear THEN NULL ELSE COALESCE(p_termmonths, "TermMonths") END,
        "EstimatedProjectWeeks" = CASE WHEN p_estimatedprojectweeks_clear THEN NULL ELSE COALESCE(p_estimatedprojectweeks, "EstimatedProjectWeeks") END,
        "ExecutionDate" = CASE WHEN p_executiondate_clear THEN NULL ELSE COALESCE(p_executiondate, "ExecutionDate") END,
        "StartDate" = CASE WHEN p_startdate_clear THEN NULL ELSE COALESCE(p_startdate, "StartDate") END,
        "ExpectedCloseDate" = CASE WHEN p_expectedclosedate_clear THEN NULL ELSE COALESCE(p_expectedclosedate, "ExpectedCloseDate") END,
        "ActualCloseDate" = CASE WHEN p_actualclosedate_clear THEN NULL ELSE COALESCE(p_actualclosedate, "ActualCloseDate") END,
        "Probability" = CASE WHEN p_probability_clear THEN NULL ELSE COALESCE(p_probability, "Probability") END,
        "ForecastCategoryTypeID" = CASE WHEN p_forecastcategorytypeid_clear THEN NULL ELSE COALESCE(p_forecastcategorytypeid, "ForecastCategoryTypeID") END,
        "LossReasonID" = CASE WHEN p_lossreasonid_clear THEN NULL ELSE COALESCE(p_lossreasonid, "LossReasonID") END,
        "LossNotes" = CASE WHEN p_lossnotes_clear THEN NULL ELSE COALESCE(p_lossnotes, "LossNotes") END,
        "LeadSourceTypeID" = CASE WHEN p_leadsourcetypeid_clear THEN NULL ELSE COALESCE(p_leadsourcetypeid, "LeadSourceTypeID") END,
        "CampaignID" = CASE WHEN p_campaignid_clear THEN NULL ELSE COALESCE(p_campaignid, "CampaignID") END,
        "ContractID" = CASE WHEN p_contractid_clear THEN NULL ELSE COALESCE(p_contractid, "ContractID") END,
        "RenewsContractID" = CASE WHEN p_renewscontractid_clear THEN NULL ELSE COALESCE(p_renewscontractid, "RenewsContractID") END,
        "AutoRenew" = COALESCE(p_autorenew, "AutoRenew"),
        "AnnualIncreasePctOverride" = CASE WHEN p_annualincreasepctoverride_clear THEN NULL ELSE COALESCE(p_annualincreasepctoverride, "AnnualIncreasePctOverride") END,
        "CancellationNoticeDaysOverride" = CASE WHEN p_cancellationnoticedaysoverride_clear THEN NULL ELSE COALESCE(p_cancellationnoticedaysoverride, "CancellationNoticeDaysOverride") END,
        "PaymentMethod" = CASE WHEN p_paymentmethod_clear THEN NULL ELSE COALESCE(p_paymentmethod, "PaymentMethod") END,
        "StandardAgreementModified" = COALESCE(p_standardagreementmodified, "StandardAgreementModified"),
        "ContractVariances" = CASE WHEN p_contractvariances_clear THEN NULL ELSE COALESCE(p_contractvariances, "ContractVariances") END,
        "Description" = CASE WHEN p_description_clear THEN NULL ELSE COALESCE(p_description, "Description") END,
        "NextStep" = CASE WHEN p_nextstep_clear THEN NULL ELSE COALESCE(p_nextstep, "NextStep") END,
        "NextStepDate" = CASE WHEN p_nextstepdate_clear THEN NULL ELSE COALESCE(p_nextstepdate, "NextStepDate") END,
        "ClosedAt" = CASE WHEN p_closedat_clear THEN NULL ELSE COALESCE(p_closedat, "ClosedAt") END,
        "ClosedByUserID" = CASE WHEN p_closedbyuserid_clear THEN NULL ELSE COALESCE(p_closedbyuserid, "ClosedByUserID") END,
        "OrderID" = CASE WHEN p_orderid_clear THEN NULL ELSE COALESCE(p_orderid, "OrderID") END,
        "PredictedWinProbability" = CASE WHEN p_predictedwinprobability_clear THEN NULL ELSE COALESCE(p_predictedwinprobability, "PredictedWinProbability") END,
        "PredictedWinRiskBand" = CASE WHEN p_predictedwinriskband_clear THEN NULL ELSE COALESCE(p_predictedwinriskband, "PredictedWinRiskBand") END,
        "PredictedWinScoredAt" = CASE WHEN p_predictedwinscoredat_clear THEN NULL ELSE COALESCE(p_predictedwinscoredat, "PredictedWinScoredAt") END,
        "LeadSourceDetail" = CASE WHEN p_leadsourcedetail_clear THEN NULL ELSE COALESCE(p_leadsourcedetail, "LeadSourceDetail") END,
        "CreationDate" = COALESCE(p_creationdate, "CreationDate")
    WHERE "ID" = p_id;

    GET DIAGNOSTICS v_updated_count = ROW_COUNT;
    IF v_updated_count = 0 THEN
        RETURN;
    END IF;

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwDeals"
    WHERE "ID" = p_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spUpdateDeal" TO "cdp_Developer", "cdp_Integration";

