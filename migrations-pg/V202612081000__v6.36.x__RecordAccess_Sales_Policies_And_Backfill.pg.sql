-- @mj-pg-provenance: split-bake v1 source=V202612081000__v6.36.x__RecordAccess_Sales_Policies_And_Backfill.sql source-sha256=a36fd3956ff87c68591cc232eb39168fc86869a3c41e88c5086aeb052bb2298e mode=baked
-- ============================================================================
-- MemberJunction PostgreSQL Migration — V202612081000__v6.36.x__RecordAccess_Sales_Policies_And_Backfill.sql
-- ============================================================================
-- BizApps Sales v6.36.x — Record Access Slice 6A: Declarative Policies,
-- Tier-1 Projection Triggers, Native RLS Filters, Atomic Backfill & Flip
-- Plan: plans/mj-core-record-access-framework.md (Sections 5.2, 6.1, 7 Slice 6)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS __mj_bizappssales;
SET search_path TO __mj_bizappssales, __mj, public;
SET standard_conforming_strings = on;

-- -----------------------------------------------------------------------------
-- 1. Least-privilege SELECT grants for mj_rls_bypass on source tables
-- -----------------------------------------------------------------------------
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'mj_rls_bypass') THEN
        GRANT USAGE ON SCHEMA __mj_bizappssales TO mj_rls_bypass;
        GRANT SELECT ON __mj_bizappssales."Deal" TO mj_rls_bypass;
        GRANT SELECT ON __mj_bizappssales."DealTeamMember" TO mj_rls_bypass;
        GRANT SELECT ON __mj_bizappssales."SalesAccount" TO mj_rls_bypass;
        GRANT SELECT ON __mj_bizappssales."SalesContact" TO mj_rls_bypass;
        GRANT SELECT ON __mj_bizappssales."ForecastSnapshot" TO mj_rls_bypass;
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 2a. Trigger: Deal -> RecordAccessGrant (Owner + Account/Contact TeamJoin)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION __mj_bizappssales."trgDeal_ProjectEntityAccessPolicy_func"()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, __mj, pg_temp
AS $fn$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NOT EXISTS (
            SELECT 1
            FROM new_tbl AS n
            INNER JOIN old_tbl AS o ON o."ID" = n."ID"
            WHERE n."ID" IS DISTINCT FROM o."ID"
               OR n."OwnerEmployeeID" IS DISTINCT FROM o."OwnerEmployeeID"
               OR n."AccountID" IS DISTINCT FROM o."AccountID"
               OR n."PrimaryContactID" IS DISTINCT FROM o."PrimaryContactID"
        ) THEN
            RETURN NULL;
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid
          AND rag."SourceKind" IN ('Owner', 'Team')
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(o."ID"::text) FROM old_tbl AS o);
        RETURN NULL;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid
          AND rag."SourceKind" IN ('Owner', 'Team')
          AND rag."SourceRecordKey" IN (
              SELECT lower(o."ID"::text) FROM old_tbl AS o
              UNION
              SELECT lower(n."ID"::text) FROM new_tbl AS n
          );
    ELSE
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid
          AND rag."SourceKind" IN ('Owner', 'Team')
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(n."ID"::text) FROM new_tbl AS n);
    END IF;

    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        u."EntityID", u."RecordUUID", u."RecordKey", u."PrincipalType", u."PrincipalID",
        BOOL_OR(u."CanRead"), BOOL_OR(u."CanUpdate"), BOOL_OR(u."CanDelete"), BOOL_OR(u."CanShare"),
        MAX(u."MaxVisibilityTier")::smallint,
        BOOL_OR(u."InheritUpHierarchy"), BOOL_OR(u."PropagatesToLinked"),
        u."SourceKind", u."SourceEntityID", u."SourceRecordKey", MAX(u."ExpiresAt")
    FROM (
        SELECT
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid AS "EntityID",
            i."ID" AS "RecordUUID",
            lower(i."ID"::text) AS "RecordKey",
            'Employee'::varchar(50) AS "PrincipalType",
            i."OwnerEmployeeID" AS "PrincipalID",
            TRUE AS "CanRead", TRUE AS "CanUpdate", TRUE AS "CanDelete", TRUE AS "CanShare",
            0::smallint AS "MaxVisibilityTier", TRUE AS "InheritUpHierarchy", TRUE AS "PropagatesToLinked",
            'Owner'::varchar(30) AS "SourceKind",
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid AS "SourceEntityID",
            lower(i."ID"::text) AS "SourceRecordKey",
            NULL::timestamptz AS "ExpiresAt"
        FROM new_tbl AS i
        WHERE i."OwnerEmployeeID" IS NOT NULL

        UNION ALL

        SELECT
            '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid,
            i."AccountID", lower(i."AccountID"::text),
            'Employee'::varchar(50), i."OwnerEmployeeID",
            TRUE, FALSE, FALSE, FALSE,
            1::smallint, TRUE, FALSE,
            'Team'::varchar(30),
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid,
            lower(i."ID"::text), NULL::timestamptz
        FROM new_tbl AS i
        WHERE i."AccountID" IS NOT NULL AND i."OwnerEmployeeID" IS NOT NULL

        UNION ALL

        SELECT
            '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid,
            i."PrimaryContactID", lower(i."PrimaryContactID"::text),
            'Employee'::varchar(50), i."OwnerEmployeeID",
            TRUE, FALSE, FALSE, FALSE,
            1::smallint, TRUE, FALSE,
            'Team'::varchar(30),
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid,
            lower(i."ID"::text), NULL::timestamptz
        FROM new_tbl AS i
        WHERE i."PrimaryContactID" IS NOT NULL AND i."OwnerEmployeeID" IS NOT NULL
    ) AS u
    GROUP BY u."EntityID", u."RecordUUID", u."RecordKey", u."PrincipalType", u."PrincipalID", u."SourceKind", u."SourceEntityID", u."SourceRecordKey";

    RETURN NULL;
END;
$fn$;

REVOKE ALL ON FUNCTION __mj_bizappssales."trgDeal_ProjectEntityAccessPolicy_func"() FROM PUBLIC;
DROP TRIGGER IF EXISTS "trgDeal_ProjectEntityAccessPolicy_ins" ON __mj_bizappssales."Deal";
DROP TRIGGER IF EXISTS "trgDeal_ProjectEntityAccessPolicy_upd" ON __mj_bizappssales."Deal";
DROP TRIGGER IF EXISTS "trgDeal_ProjectEntityAccessPolicy_del" ON __mj_bizappssales."Deal";

CREATE TRIGGER "trgDeal_ProjectEntityAccessPolicy_ins"
AFTER INSERT ON __mj_bizappssales."Deal"
REFERENCING NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgDeal_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgDeal_ProjectEntityAccessPolicy_upd"
AFTER UPDATE ON __mj_bizappssales."Deal"
REFERENCING OLD TABLE AS old_tbl NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgDeal_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgDeal_ProjectEntityAccessPolicy_del"
AFTER DELETE ON __mj_bizappssales."Deal"
REFERENCING OLD TABLE AS old_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgDeal_ProjectEntityAccessPolicy_func"();

-- -----------------------------------------------------------------------------
-- 2b. Trigger: DealTeamMember -> RecordAccessGrant (Active Employee & Person)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION __mj_bizappssales."trgDealTeamMember_ProjectEntityAccessPolicy_func"()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, __mj, pg_temp
AS $fn$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NOT EXISTS (
            SELECT 1
            FROM new_tbl AS n
            INNER JOIN old_tbl AS o ON o."ID" = n."ID"
            WHERE n."ID" IS DISTINCT FROM o."ID"
               OR n."DealID" IS DISTINCT FROM o."DealID"
               OR n."EmployeeID" IS DISTINCT FROM o."EmployeeID"
               OR n."PersonID" IS DISTINCT FROM o."PersonID"
               OR n."IsActive" IS DISTINCT FROM o."IsActive"
        ) THEN
            RETURN NULL;
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid
          AND rag."SourceKind" = 'Team'
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(o."ID"::text) FROM old_tbl AS o);
        RETURN NULL;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid
          AND rag."SourceKind" = 'Team'
          AND rag."SourceRecordKey" IN (
              SELECT lower(o."ID"::text) FROM old_tbl AS o
              UNION
              SELECT lower(n."ID"::text) FROM new_tbl AS n
          );
    ELSE
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid
          AND rag."SourceKind" = 'Team'
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(n."ID"::text) FROM new_tbl AS n);
    END IF;

    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        u."EntityID", u."RecordUUID", u."RecordKey", u."PrincipalType", u."PrincipalID",
        BOOL_OR(u."CanRead"), BOOL_OR(u."CanUpdate"), BOOL_OR(u."CanDelete"), BOOL_OR(u."CanShare"),
        MAX(u."MaxVisibilityTier")::smallint,
        BOOL_OR(u."InheritUpHierarchy"), BOOL_OR(u."PropagatesToLinked"),
        u."SourceKind", u."SourceEntityID", u."SourceRecordKey", MAX(u."ExpiresAt")
    FROM (
        SELECT
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid AS "EntityID",
            i."DealID" AS "RecordUUID",
            lower(i."DealID"::text) AS "RecordKey",
            'Employee'::varchar(50) AS "PrincipalType",
            i."EmployeeID" AS "PrincipalID",
            TRUE AS "CanRead", TRUE AS "CanUpdate", FALSE AS "CanDelete", FALSE AS "CanShare",
            1::smallint AS "MaxVisibilityTier", TRUE AS "InheritUpHierarchy", TRUE AS "PropagatesToLinked",
            'Team'::varchar(30) AS "SourceKind",
            'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid AS "SourceEntityID",
            lower(i."ID"::text) AS "SourceRecordKey",
            NULL::timestamptz AS "ExpiresAt"
        FROM new_tbl AS i
        WHERE i."IsActive" IS TRUE AND i."DealID" IS NOT NULL AND i."EmployeeID" IS NOT NULL

        UNION ALL

        SELECT
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid,
            i."DealID", lower(i."DealID"::text),
            'Person'::varchar(50), i."PersonID",
            TRUE, TRUE, FALSE, FALSE,
            1::smallint, TRUE, TRUE,
            'Team'::varchar(30),
            'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid,
            lower(i."ID"::text), NULL::timestamptz
        FROM new_tbl AS i
        WHERE i."IsActive" IS TRUE AND i."DealID" IS NOT NULL AND i."PersonID" IS NOT NULL
    ) AS u
    GROUP BY u."EntityID", u."RecordUUID", u."RecordKey", u."PrincipalType", u."PrincipalID", u."SourceKind", u."SourceEntityID", u."SourceRecordKey";

    RETURN NULL;
END;
$fn$;

REVOKE ALL ON FUNCTION __mj_bizappssales."trgDealTeamMember_ProjectEntityAccessPolicy_func"() FROM PUBLIC;
DROP TRIGGER IF EXISTS "trgDealTeamMember_ProjectEntityAccessPolicy_ins" ON __mj_bizappssales."DealTeamMember";
DROP TRIGGER IF EXISTS "trgDealTeamMember_ProjectEntityAccessPolicy_upd" ON __mj_bizappssales."DealTeamMember";
DROP TRIGGER IF EXISTS "trgDealTeamMember_ProjectEntityAccessPolicy_del" ON __mj_bizappssales."DealTeamMember";

CREATE TRIGGER "trgDealTeamMember_ProjectEntityAccessPolicy_ins"
AFTER INSERT ON __mj_bizappssales."DealTeamMember"
REFERENCING NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgDealTeamMember_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgDealTeamMember_ProjectEntityAccessPolicy_upd"
AFTER UPDATE ON __mj_bizappssales."DealTeamMember"
REFERENCING OLD TABLE AS old_tbl NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgDealTeamMember_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgDealTeamMember_ProjectEntityAccessPolicy_del"
AFTER DELETE ON __mj_bizappssales."DealTeamMember"
REFERENCING OLD TABLE AS old_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgDealTeamMember_ProjectEntityAccessPolicy_func"();

-- -----------------------------------------------------------------------------
-- 2c. Trigger: SalesAccount -> RecordAccessGrant (Owner)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION __mj_bizappssales."trgSalesAccount_ProjectEntityAccessPolicy_func"()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, __mj, pg_temp
AS $fn$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NOT EXISTS (
            SELECT 1
            FROM new_tbl AS n
            INNER JOIN old_tbl AS o ON o."ID" = n."ID"
            WHERE n."ID" IS DISTINCT FROM o."ID"
               OR n."OwnerEmployeeID" IS DISTINCT FROM o."OwnerEmployeeID"
        ) THEN
            RETURN NULL;
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid
          AND rag."SourceKind" = 'Owner'
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(o."ID"::text) FROM old_tbl AS o);
        RETURN NULL;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid
          AND rag."SourceKind" = 'Owner'
          AND rag."SourceRecordKey" IN (
              SELECT lower(o."ID"::text) FROM old_tbl AS o
              UNION
              SELECT lower(n."ID"::text) FROM new_tbl AS n
          );
    ELSE
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid
          AND rag."SourceKind" = 'Owner'
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(n."ID"::text) FROM new_tbl AS n);
    END IF;

    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid,
        i."ID", lower(i."ID"::text),
        'Employee'::varchar(50), i."OwnerEmployeeID",
        TRUE, TRUE, TRUE, TRUE,
        0::smallint, TRUE, TRUE,
        'Owner'::varchar(30),
        '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid,
        lower(i."ID"::text), NULL::timestamptz
    FROM new_tbl AS i
    WHERE i."OwnerEmployeeID" IS NOT NULL;

    RETURN NULL;
END;
$fn$;

REVOKE ALL ON FUNCTION __mj_bizappssales."trgSalesAccount_ProjectEntityAccessPolicy_func"() FROM PUBLIC;
DROP TRIGGER IF EXISTS "trgSalesAccount_ProjectEntityAccessPolicy_ins" ON __mj_bizappssales."SalesAccount";
DROP TRIGGER IF EXISTS "trgSalesAccount_ProjectEntityAccessPolicy_upd" ON __mj_bizappssales."SalesAccount";
DROP TRIGGER IF EXISTS "trgSalesAccount_ProjectEntityAccessPolicy_del" ON __mj_bizappssales."SalesAccount";

CREATE TRIGGER "trgSalesAccount_ProjectEntityAccessPolicy_ins"
AFTER INSERT ON __mj_bizappssales."SalesAccount"
REFERENCING NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgSalesAccount_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgSalesAccount_ProjectEntityAccessPolicy_upd"
AFTER UPDATE ON __mj_bizappssales."SalesAccount"
REFERENCING OLD TABLE AS old_tbl NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgSalesAccount_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgSalesAccount_ProjectEntityAccessPolicy_del"
AFTER DELETE ON __mj_bizappssales."SalesAccount"
REFERENCING OLD TABLE AS old_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgSalesAccount_ProjectEntityAccessPolicy_func"();

-- -----------------------------------------------------------------------------
-- 2d. Trigger: SalesContact -> RecordAccessGrant (Owner)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION __mj_bizappssales."trgSalesContact_ProjectEntityAccessPolicy_func"()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, __mj, pg_temp
AS $fn$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NOT EXISTS (
            SELECT 1
            FROM new_tbl AS n
            INNER JOIN old_tbl AS o ON o."ID" = n."ID"
            WHERE n."ID" IS DISTINCT FROM o."ID"
               OR n."OwnerEmployeeID" IS DISTINCT FROM o."OwnerEmployeeID"
        ) THEN
            RETURN NULL;
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid
          AND rag."SourceKind" = 'Owner'
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(o."ID"::text) FROM old_tbl AS o);
        RETURN NULL;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid
          AND rag."SourceKind" = 'Owner'
          AND rag."SourceRecordKey" IN (
              SELECT lower(o."ID"::text) FROM old_tbl AS o
              UNION
              SELECT lower(n."ID"::text) FROM new_tbl AS n
          );
    ELSE
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid
          AND rag."SourceKind" = 'Owner'
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(n."ID"::text) FROM new_tbl AS n);
    END IF;

    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid,
        i."ID", lower(i."ID"::text),
        'Employee'::varchar(50), i."OwnerEmployeeID",
        TRUE, TRUE, TRUE, TRUE,
        0::smallint, TRUE, TRUE,
        'Owner'::varchar(30),
        '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid,
        lower(i."ID"::text), NULL::timestamptz
    FROM new_tbl AS i
    WHERE i."OwnerEmployeeID" IS NOT NULL;

    RETURN NULL;
END;
$fn$;

REVOKE ALL ON FUNCTION __mj_bizappssales."trgSalesContact_ProjectEntityAccessPolicy_func"() FROM PUBLIC;
DROP TRIGGER IF EXISTS "trgSalesContact_ProjectEntityAccessPolicy_ins" ON __mj_bizappssales."SalesContact";
DROP TRIGGER IF EXISTS "trgSalesContact_ProjectEntityAccessPolicy_upd" ON __mj_bizappssales."SalesContact";
DROP TRIGGER IF EXISTS "trgSalesContact_ProjectEntityAccessPolicy_del" ON __mj_bizappssales."SalesContact";

CREATE TRIGGER "trgSalesContact_ProjectEntityAccessPolicy_ins"
AFTER INSERT ON __mj_bizappssales."SalesContact"
REFERENCING NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgSalesContact_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgSalesContact_ProjectEntityAccessPolicy_upd"
AFTER UPDATE ON __mj_bizappssales."SalesContact"
REFERENCING OLD TABLE AS old_tbl NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgSalesContact_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgSalesContact_ProjectEntityAccessPolicy_del"
AFTER DELETE ON __mj_bizappssales."SalesContact"
REFERENCING OLD TABLE AS old_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgSalesContact_ProjectEntityAccessPolicy_func"();

-- -----------------------------------------------------------------------------
-- 2e. Trigger: ForecastSnapshot -> RecordAccessGrant (Owner + Company-Wide)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION __mj_bizappssales."trgForecastSnapshot_ProjectEntityAccessPolicy_func"()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, __mj, pg_temp
AS $fn$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NOT EXISTS (
            SELECT 1
            FROM new_tbl AS n
            INNER JOIN old_tbl AS o ON o."ID" = n."ID"
            WHERE n."ID" IS DISTINCT FROM o."ID"
               OR n."OwnerEmployeeID" IS DISTINCT FROM o."OwnerEmployeeID"
               OR n."CompanyID" IS DISTINCT FROM o."CompanyID"
        ) THEN
            RETURN NULL;
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid
          AND rag."SourceKind" IN ('Owner', 'Company')
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(o."ID"::text) FROM old_tbl AS o);
        RETURN NULL;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid
          AND rag."SourceKind" IN ('Owner', 'Company')
          AND rag."SourceRecordKey" IN (
              SELECT lower(o."ID"::text) FROM old_tbl AS o
              UNION
              SELECT lower(n."ID"::text) FROM new_tbl AS n
          );
    ELSE
        DELETE FROM "__mj"."RecordAccessGrant" AS rag
        WHERE rag."SourceEntityID" = '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid
          AND rag."SourceKind" IN ('Owner', 'Company')
          AND rag."SourceRecordKey" IN (SELECT DISTINCT lower(n."ID"::text) FROM new_tbl AS n);
    END IF;

    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid,
        i."ID", lower(i."ID"::text),
        'Employee'::varchar(50), i."OwnerEmployeeID",
        TRUE, TRUE, TRUE, TRUE,
        0::smallint, TRUE, FALSE,
        'Owner'::varchar(30),
        '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid,
        lower(i."ID"::text), NULL::timestamptz
    FROM new_tbl AS i
    WHERE i."OwnerEmployeeID" IS NOT NULL

    UNION ALL

    SELECT
        '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid,
        i."ID", lower(i."ID"::text),
        'Company'::varchar(50), i."CompanyID",
        TRUE, FALSE, FALSE, FALSE,
        1::smallint, FALSE, FALSE,
        'Company'::varchar(30),
        '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid,
        lower(i."ID"::text), NULL::timestamptz
    FROM new_tbl AS i
    WHERE i."OwnerEmployeeID" IS NULL AND i."CompanyID" IS NOT NULL;

    RETURN NULL;
END;
$fn$;

REVOKE ALL ON FUNCTION __mj_bizappssales."trgForecastSnapshot_ProjectEntityAccessPolicy_func"() FROM PUBLIC;
DROP TRIGGER IF EXISTS "trgForecastSnapshot_ProjectEntityAccessPolicy_ins" ON __mj_bizappssales."ForecastSnapshot";
DROP TRIGGER IF EXISTS "trgForecastSnapshot_ProjectEntityAccessPolicy_upd" ON __mj_bizappssales."ForecastSnapshot";
DROP TRIGGER IF EXISTS "trgForecastSnapshot_ProjectEntityAccessPolicy_del" ON __mj_bizappssales."ForecastSnapshot";

CREATE TRIGGER "trgForecastSnapshot_ProjectEntityAccessPolicy_ins"
AFTER INSERT ON __mj_bizappssales."ForecastSnapshot"
REFERENCING NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgForecastSnapshot_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgForecastSnapshot_ProjectEntityAccessPolicy_upd"
AFTER UPDATE ON __mj_bizappssales."ForecastSnapshot"
REFERENCING OLD TABLE AS old_tbl NEW TABLE AS new_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgForecastSnapshot_ProjectEntityAccessPolicy_func"();

CREATE TRIGGER "trgForecastSnapshot_ProjectEntityAccessPolicy_del"
AFTER DELETE ON __mj_bizappssales."ForecastSnapshot"
REFERENCING OLD TABLE AS old_tbl
FOR EACH STATEMENT EXECUTE FUNCTION __mj_bizappssales."trgForecastSnapshot_ProjectEntityAccessPolicy_func"();

-- Transfer trigger function ownership to mj_rls_bypass when role exists
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'mj_rls_bypass')
       AND pg_has_role(current_user, 'mj_rls_bypass', 'MEMBER') THEN
        ALTER FUNCTION __mj_bizappssales."trgDeal_ProjectEntityAccessPolicy_func"() OWNER TO mj_rls_bypass;
        ALTER FUNCTION __mj_bizappssales."trgDealTeamMember_ProjectEntityAccessPolicy_func"() OWNER TO mj_rls_bypass;
        ALTER FUNCTION __mj_bizappssales."trgSalesAccount_ProjectEntityAccessPolicy_func"() OWNER TO mj_rls_bypass;
        ALTER FUNCTION __mj_bizappssales."trgSalesContact_ProjectEntityAccessPolicy_func"() OWNER TO mj_rls_bypass;
        ALTER FUNCTION __mj_bizappssales."trgForecastSnapshot_ProjectEntityAccessPolicy_func"() OWNER TO mj_rls_bypass;
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 3. Upsert declarative MJ: Entity Access Policies metadata
-- -----------------------------------------------------------------------------
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('701335CF-1519-485D-9737-ED0EB8B3E320'::uuid, '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'Sales: Deal Owner', 'Grants full access on a Deal to its OwnerEmployeeID and propagates up the employee reporting chain and to linked polymorphic records (Activities, Comments, Files, Artifacts, Tasks, Meetings).', 'Owner',
     '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'ID', 'Employee',
     'OwnerEmployeeID', 0::smallint, TRUE,
     TRUE, TRUE, TRUE,
     TRUE, TRUE, NULL,
     NULL, TRUE, 10)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('3778E439-768D-43C4-B07A-A73608249BC6'::uuid, '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'Sales: Deal Team Member (Employee)', 'Grants read/update access on a Deal to active internal Employee DealTeamMember rows (Tier 1), inheriting up the reporting chain and propagating to internal linked records.', 'TeamJoin',
     'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid, 'DealID', 'Employee',
     'EmployeeID', 1::smallint, TRUE,
     TRUE, TRUE, TRUE,
     FALSE, FALSE, NULL,
     '[{"Field":"IsActive","Op":"=","Values":[true]}]', TRUE, 20)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('C78F993E-3DAC-403C-9D48-7E3914B08C43'::uuid, '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'Sales: Deal Team Member (Person)', 'Grants read/update access on a Deal to active Person DealTeamMember rows (Tier 1), inheriting up the Person reporting chain and propagating to internal linked records.', 'TeamJoin',
     'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid, 'DealID', 'Person',
     'PersonID', 1::smallint, TRUE,
     TRUE, TRUE, TRUE,
     FALSE, FALSE, NULL,
     '[{"Field":"IsActive","Op":"=","Values":[true]}]', TRUE, 30)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('F0CDE110-9B76-4960-AC25-0915D929375C'::uuid, 'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid, 'Sales: Deal Team Members Inherit Deal', 'Inherits record access on DealTeamMember rows from the parent Deal via DealID.', 'ParentInherit',
     '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'ID', NULL,
     NULL, 1::smallint, TRUE,
     FALSE, TRUE, TRUE,
     FALSE, FALSE, 'DealID',
     NULL, TRUE, 10)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('CF75BF67-6D66-4012-9A1A-D931B3FDF250'::uuid, '69B5DBE6-F0A4-4291-9947-0B2B8129F349'::uuid, 'Sales: Deal Payment Schedules Inherit Deal', 'Inherits record access on DealPaymentSchedule rows from the parent Deal via DealID.', 'ParentInherit',
     '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'ID', NULL,
     NULL, 1::smallint, TRUE,
     FALSE, TRUE, TRUE,
     FALSE, FALSE, 'DealID',
     NULL, TRUE, 10)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('4F385490-C757-4657-A0B4-8AF0B2F3BD12'::uuid, '862535EB-36DD-4434-8B4E-E256363E781F'::uuid, 'Sales: Deal Contact Roles Inherit Deal', 'Inherits record access on DealContactRole rows from the parent Deal via DealID.', 'ParentInherit',
     '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'ID', NULL,
     NULL, 1::smallint, TRUE,
     FALSE, TRUE, TRUE,
     FALSE, FALSE, 'DealID',
     NULL, TRUE, 10)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('CC8CFA45-1975-4E92-915B-DB748B30A996'::uuid, '5AC3D14E-A9BA-4667-AF73-5928DAE446BF'::uuid, 'Sales: Deal Stage Events Inherit Deal', 'Inherits read access on append-only DealStageEvent rows from the parent Deal via DealID.', 'ParentInherit',
     '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'ID', NULL,
     NULL, 1::smallint, TRUE,
     FALSE, TRUE, FALSE,
     FALSE, FALSE, 'DealID',
     NULL, TRUE, 10)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('3965D246-98E6-4DD6-A7BA-3A5615790FDA'::uuid, '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid, 'Sales: Sales Account Owner', 'Grants full access on a SalesAccount to its OwnerEmployeeID, inheriting up the employee reporting chain and propagating to linked records.', 'Owner',
     '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid, 'ID', 'Employee',
     'OwnerEmployeeID', 0::smallint, TRUE,
     TRUE, TRUE, TRUE,
     TRUE, TRUE, NULL,
     NULL, TRUE, 10)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('86B42F3B-B7F0-49B0-BBAE-27F88E33AFA7'::uuid, '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid, 'Sales: Sales Account via Deal Owner', 'Grants read access on a SalesAccount to the OwnerEmployeeID (and reporting chain) of any Deal referencing it via AccountID.', 'TeamJoin',
     '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'AccountID', 'Employee',
     'OwnerEmployeeID', 1::smallint, TRUE,
     FALSE, TRUE, FALSE,
     FALSE, FALSE, NULL,
     NULL, TRUE, 20)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('5533F427-F0E0-4787-BA70-AA7EC85928A6'::uuid, '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid, 'Sales: Sales Contact Owner', 'Grants full access on a SalesContact to its OwnerEmployeeID, inheriting up the employee reporting chain and propagating to linked records.', 'Owner',
     '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid, 'ID', 'Employee',
     'OwnerEmployeeID', 0::smallint, TRUE,
     TRUE, TRUE, TRUE,
     TRUE, TRUE, NULL,
     NULL, TRUE, 10)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('E1EBAF8E-099C-46C4-A5D6-AAA35E5C2780'::uuid, '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid, 'Sales: Sales Contact via Deal Owner', 'Grants read access on a SalesContact to the OwnerEmployeeID (and reporting chain) of any Deal referencing it via PrimaryContactID.', 'TeamJoin',
     '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid, 'PrimaryContactID', 'Employee',
     'OwnerEmployeeID', 1::smallint, TRUE,
     FALSE, TRUE, FALSE,
     FALSE, FALSE, NULL,
     NULL, TRUE, 20)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('C156E629-D995-42B1-A6E3-F7B77473BD30'::uuid, '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid, 'Sales: Forecast Snapshot Owner', 'Grants access on rep-scoped ForecastSnapshot rows to OwnerEmployeeID and their reporting chain.', 'Owner',
     '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid, 'ID', 'Employee',
     'OwnerEmployeeID', 0::smallint, TRUE,
     FALSE, TRUE, TRUE,
     TRUE, TRUE, NULL,
     NULL, TRUE, 10)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";
INSERT INTO "__mj"."EntityAccessPolicy"
    ("ID", "EntityID", "Name", "Description", "PolicyKind", "SourceEntityID", "TargetRecordField",
     "PrincipalSourceType", "PrincipalIDField", "DefaultMaxVisibilityTier", "InheritUpHierarchy",
     "PropagatesToLinked", "CanRead", "CanUpdate", "CanDelete", "CanShare",
     "ParentEntityField", "ConditionRulesJSON", "IsActive", "Sequence")
VALUES
    ('B8B1BFE2-C0A7-44E7-AD1B-FFDF023AD3CE'::uuid, '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid, 'Sales: Forecast Snapshot Company-Wide', 'Grants read access on company-level ForecastSnapshot rows (where OwnerEmployeeID IS NULL) to active employees of CompanyID.', 'Company',
     '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid, 'ID', 'Company',
     'CompanyID', 1::smallint, FALSE,
     FALSE, TRUE, FALSE,
     FALSE, FALSE, NULL,
     '[{"Field":"OwnerEmployeeID","Op":"IS NULL"}]', TRUE, 20)
ON CONFLICT ("ID") DO UPDATE SET
    "EntityID" = EXCLUDED."EntityID",
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "PolicyKind" = EXCLUDED."PolicyKind",
    "SourceEntityID" = EXCLUDED."SourceEntityID",
    "TargetRecordField" = EXCLUDED."TargetRecordField",
    "PrincipalSourceType" = EXCLUDED."PrincipalSourceType",
    "PrincipalIDField" = EXCLUDED."PrincipalIDField",
    "DefaultMaxVisibilityTier" = EXCLUDED."DefaultMaxVisibilityTier",
    "InheritUpHierarchy" = EXCLUDED."InheritUpHierarchy",
    "PropagatesToLinked" = EXCLUDED."PropagatesToLinked",
    "CanRead" = EXCLUDED."CanRead",
    "CanUpdate" = EXCLUDED."CanUpdate",
    "CanDelete" = EXCLUDED."CanDelete",
    "CanShare" = EXCLUDED."CanShare",
    "ParentEntityField" = EXCLUDED."ParentEntityField",
    "ConditionRulesJSON" = EXCLUDED."ConditionRulesJSON",
    "IsActive" = EXCLUDED."IsActive",
    "Sequence" = EXCLUDED."Sequence";

-- -----------------------------------------------------------------------------
-- 4. Upsert Native / Native RowLevelSecurityFilter rows & bind EntityPermission
-- -----------------------------------------------------------------------------
INSERT INTO "__mj"."RowLevelSecurityFilter"
    ("ID", "Name", "Description", "FilterText", "PlatformVariants")
VALUES
    ('2F27D3D9-E76E-4E31-AC9B-8002DBF6044B'::uuid, 'Sales: Record Access - Deals', 'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deals (Owner, active DealTeamMember Employee/Person, employee/person reporting chain, and broadcast grants).', '([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))', '{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}')
ON CONFLICT ("ID") DO UPDATE SET
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "FilterText" = EXCLUDED."FilterText",
    "PlatformVariants" = EXCLUDED."PlatformVariants";
INSERT INTO "__mj"."RowLevelSecurityFilter"
    ("ID", "Name", "Description", "FilterText", "PlatformVariants")
VALUES
    ('8EFF5DC7-EF41-4D5D-8B6E-1B1E5198822E'::uuid, 'Sales: Record Access - Deal Team Members', 'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Team Members inheriting from parent Deal via DealID.', '([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))', '{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}')
ON CONFLICT ("ID") DO UPDATE SET
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "FilterText" = EXCLUDED."FilterText",
    "PlatformVariants" = EXCLUDED."PlatformVariants";
INSERT INTO "__mj"."RowLevelSecurityFilter"
    ("ID", "Name", "Description", "FilterText", "PlatformVariants")
VALUES
    ('E5D6D495-AD49-41EF-A508-82B67D1E0689'::uuid, 'Sales: Record Access - Deal Payment Schedules', 'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Payment Schedules inheriting from parent Deal via DealID.', '([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))', '{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}')
ON CONFLICT ("ID") DO UPDATE SET
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "FilterText" = EXCLUDED."FilterText",
    "PlatformVariants" = EXCLUDED."PlatformVariants";
INSERT INTO "__mj"."RowLevelSecurityFilter"
    ("ID", "Name", "Description", "FilterText", "PlatformVariants")
VALUES
    ('F870D02B-8B53-4C77-B5FF-60FB0ACD17FA'::uuid, 'Sales: Record Access - Deal Contact Roles', 'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Contact Roles inheriting from parent Deal via DealID.', '([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))', '{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}')
ON CONFLICT ("ID") DO UPDATE SET
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "FilterText" = EXCLUDED."FilterText",
    "PlatformVariants" = EXCLUDED."PlatformVariants";
INSERT INTO "__mj"."RowLevelSecurityFilter"
    ("ID", "Name", "Description", "FilterText", "PlatformVariants")
VALUES
    ('D58D8F44-01EB-4872-97F3-56697E19911F'::uuid, 'Sales: Record Access - Deal Stage Events', 'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Stage Events inheriting from parent Deal via DealID.', '([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))', '{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}')
ON CONFLICT ("ID") DO UPDATE SET
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "FilterText" = EXCLUDED."FilterText",
    "PlatformVariants" = EXCLUDED."PlatformVariants";
INSERT INTO "__mj"."RowLevelSecurityFilter"
    ("ID", "Name", "Description", "FilterText", "PlatformVariants")
VALUES
    ('E985980C-2472-4BA1-89DE-BFACE5F8DAD8'::uuid, 'Sales: Record Access - Sales Accounts', 'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Sales Accounts (OwnerEmployeeID, reporting chain, and Deal owners).', '([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))', '{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}')
ON CONFLICT ("ID") DO UPDATE SET
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "FilterText" = EXCLUDED."FilterText",
    "PlatformVariants" = EXCLUDED."PlatformVariants";
INSERT INTO "__mj"."RowLevelSecurityFilter"
    ("ID", "Name", "Description", "FilterText", "PlatformVariants")
VALUES
    ('456A486A-AF84-44C8-A2E1-5751215DDA13'::uuid, 'Sales: Record Access - Sales Contacts', 'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Sales Contacts (OwnerEmployeeID, reporting chain, and Deal owners).', '([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))', '{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}')
ON CONFLICT ("ID") DO UPDATE SET
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "FilterText" = EXCLUDED."FilterText",
    "PlatformVariants" = EXCLUDED."PlatformVariants";
INSERT INTO "__mj"."RowLevelSecurityFilter"
    ("ID", "Name", "Description", "FilterText", "PlatformVariants")
VALUES
    ('C0D75767-DABB-4C92-87F4-A29B24AF6A7E'::uuid, 'Sales: Record Access - Forecast Snapshots', 'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Forecast Snapshots (OwnerEmployeeID + reporting chain, or company-wide snapshots where OwnerEmployeeID IS NULL).', '([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))', '{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}')
ON CONFLICT ("ID") DO UPDATE SET
    "Name" = EXCLUDED."Name",
    "Description" = EXCLUDED."Description",
    "FilterText" = EXCLUDED."FilterText",
    "PlatformVariants" = EXCLUDED."PlatformVariants";
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid
   AND r."Name" = 'UI'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid
   AND r."Name" = 'Sales User'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = '8EFF5DC7-EF41-4D5D-8B6E-1B1E5198822E'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid
   AND r."Name" = 'UI'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = 'E5D6D495-AD49-41EF-A508-82B67D1E0689'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = '69B5DBE6-F0A4-4291-9947-0B2B8129F349'::uuid
   AND r."Name" = 'UI'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = 'F870D02B-8B53-4C77-B5FF-60FB0ACD17FA'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = '862535EB-36DD-4434-8B4E-E256363E781F'::uuid
   AND r."Name" = 'UI'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = 'D58D8F44-01EB-4872-97F3-56697E19911F'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF'::uuid
   AND r."Name" = 'UI'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = 'E985980C-2472-4BA1-89DE-BFACE5F8DAD8'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid
   AND r."Name" = 'UI'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = '456A486A-AF84-44C8-A2E1-5751215DDA13'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid
   AND r."Name" = 'UI'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');
UPDATE "__mj"."EntityPermission" AS ep
   SET "ReadRLSFilterID" = 'C0D75767-DABB-4C92-87F4-A29B24AF6A7E'::uuid
  FROM "__mj"."Role" AS r
 WHERE r."ID" = ep."RoleID"
   AND ep."EntityID" = '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid
   AND r."Name" = 'UI'
   AND (ep."Type" IS NULL OR ep."Type" = 'Allow');

-- -----------------------------------------------------------------------------
-- 5. Atomic Backfill-Before-Flip (RecordAccessGrant backfill -> RecordGrant)
-- -----------------------------------------------------------------------------
DO $$
BEGIN
    DELETE FROM "__mj"."RecordAccessGrant"
    WHERE ("SourceEntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid AND "SourceKind" IN ('Owner', 'Team'))
       OR ("SourceEntityID" = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid AND "SourceKind" = 'Team')
       OR ("SourceEntityID" = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid AND "SourceKind" = 'Owner')
       OR ("SourceEntityID" = '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid AND "SourceKind" = 'Owner')
       OR ("SourceEntityID" = '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid AND "SourceKind" IN ('Owner', 'Company'));

    -- Backfill 1: Deal (Owner -> Deal; TeamJoin -> SalesAccount & SalesContact)
    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        u."EntityID", u."RecordUUID", u."RecordKey", u."PrincipalType", u."PrincipalID",
        BOOL_OR(u."CanRead"), BOOL_OR(u."CanUpdate"), BOOL_OR(u."CanDelete"), BOOL_OR(u."CanShare"),
        MAX(u."MaxVisibilityTier")::smallint,
        BOOL_OR(u."InheritUpHierarchy"), BOOL_OR(u."PropagatesToLinked"),
        u."SourceKind", u."SourceEntityID", u."SourceRecordKey", MAX(u."ExpiresAt")
    FROM (
        SELECT
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid AS "EntityID",
            d."ID" AS "RecordUUID", lower(d."ID"::text) AS "RecordKey",
            'Employee'::varchar(50) AS "PrincipalType", d."OwnerEmployeeID" AS "PrincipalID",
            TRUE AS "CanRead", TRUE AS "CanUpdate", TRUE AS "CanDelete", TRUE AS "CanShare",
            0::smallint AS "MaxVisibilityTier", TRUE AS "InheritUpHierarchy", TRUE AS "PropagatesToLinked",
            'Owner'::varchar(30) AS "SourceKind",
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid AS "SourceEntityID",
            lower(d."ID"::text) AS "SourceRecordKey", NULL::timestamptz AS "ExpiresAt"
        FROM __mj_bizappssales."Deal" AS d
        WHERE d."OwnerEmployeeID" IS NOT NULL

        UNION ALL

        SELECT
            '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid,
            d."AccountID", lower(d."AccountID"::text),
            'Employee'::varchar(50), d."OwnerEmployeeID",
            TRUE, FALSE, FALSE, FALSE,
            1::smallint, TRUE, FALSE,
            'Team'::varchar(30),
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid,
            lower(d."ID"::text), NULL::timestamptz
        FROM __mj_bizappssales."Deal" AS d
        WHERE d."AccountID" IS NOT NULL AND d."OwnerEmployeeID" IS NOT NULL

        UNION ALL

        SELECT
            '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid,
            d."PrimaryContactID", lower(d."PrimaryContactID"::text),
            'Employee'::varchar(50), d."OwnerEmployeeID",
            TRUE, FALSE, FALSE, FALSE,
            1::smallint, TRUE, FALSE,
            'Team'::varchar(30),
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid,
            lower(d."ID"::text), NULL::timestamptz
        FROM __mj_bizappssales."Deal" AS d
        WHERE d."PrimaryContactID" IS NOT NULL AND d."OwnerEmployeeID" IS NOT NULL
    ) AS u
    GROUP BY u."EntityID", u."RecordUUID", u."RecordKey", u."PrincipalType", u."PrincipalID", u."SourceKind", u."SourceEntityID", u."SourceRecordKey";

    -- Backfill 2: DealTeamMember (Active Employee & Person -> Deal)
    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        u."EntityID", u."RecordUUID", u."RecordKey", u."PrincipalType", u."PrincipalID",
        BOOL_OR(u."CanRead"), BOOL_OR(u."CanUpdate"), BOOL_OR(u."CanDelete"), BOOL_OR(u."CanShare"),
        MAX(u."MaxVisibilityTier")::smallint,
        BOOL_OR(u."InheritUpHierarchy"), BOOL_OR(u."PropagatesToLinked"),
        u."SourceKind", u."SourceEntityID", u."SourceRecordKey", MAX(u."ExpiresAt")
    FROM (
        SELECT
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid AS "EntityID",
            dtm."DealID" AS "RecordUUID", lower(dtm."DealID"::text) AS "RecordKey",
            'Employee'::varchar(50) AS "PrincipalType", dtm."EmployeeID" AS "PrincipalID",
            TRUE AS "CanRead", TRUE AS "CanUpdate", FALSE AS "CanDelete", FALSE AS "CanShare",
            1::smallint AS "MaxVisibilityTier", TRUE AS "InheritUpHierarchy", TRUE AS "PropagatesToLinked",
            'Team'::varchar(30) AS "SourceKind",
            'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid AS "SourceEntityID",
            lower(dtm."ID"::text) AS "SourceRecordKey", NULL::timestamptz AS "ExpiresAt"
        FROM __mj_bizappssales."DealTeamMember" AS dtm
        WHERE dtm."IsActive" IS TRUE AND dtm."DealID" IS NOT NULL AND dtm."EmployeeID" IS NOT NULL

        UNION ALL

        SELECT
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid,
            dtm."DealID", lower(dtm."DealID"::text),
            'Person'::varchar(50), dtm."PersonID",
            TRUE, TRUE, FALSE, FALSE,
            1::smallint, TRUE, TRUE,
            'Team'::varchar(30),
            'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid,
            lower(dtm."ID"::text), NULL::timestamptz
        FROM __mj_bizappssales."DealTeamMember" AS dtm
        WHERE dtm."IsActive" IS TRUE AND dtm."DealID" IS NOT NULL AND dtm."PersonID" IS NOT NULL
    ) AS u
    GROUP BY u."EntityID", u."RecordUUID", u."RecordKey", u."PrincipalType", u."PrincipalID", u."SourceKind", u."SourceEntityID", u."SourceRecordKey";

    -- Backfill 3: SalesAccount (Owner)
    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid,
        sa."ID", lower(sa."ID"::text),
        'Employee'::varchar(50), sa."OwnerEmployeeID",
        TRUE, TRUE, TRUE, TRUE,
        0::smallint, TRUE, TRUE,
        'Owner'::varchar(30),
        '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid,
        lower(sa."ID"::text), NULL::timestamptz
    FROM __mj_bizappssales."SalesAccount" AS sa
    WHERE sa."OwnerEmployeeID" IS NOT NULL;

    -- Backfill 4: SalesContact (Owner)
    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid,
        sc."ID", lower(sc."ID"::text),
        'Employee'::varchar(50), sc."OwnerEmployeeID",
        TRUE, TRUE, TRUE, TRUE,
        0::smallint, TRUE, TRUE,
        'Owner'::varchar(30),
        '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid,
        lower(sc."ID"::text), NULL::timestamptz
    FROM __mj_bizappssales."SalesContact" AS sc
    WHERE sc."OwnerEmployeeID" IS NOT NULL;

    -- Backfill 5: ForecastSnapshot (Owner + Company-Wide)
    INSERT INTO "__mj"."RecordAccessGrant"
        ("EntityID", "RecordUUID", "RecordKey", "PrincipalType", "PrincipalID",
         "CanRead", "CanUpdate", "CanDelete", "CanShare",
         "MaxVisibilityTier", "InheritUpHierarchy", "PropagatesToLinked",
         "SourceKind", "SourceEntityID", "SourceRecordKey", "ExpiresAt")
    SELECT
        '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid,
        fs."ID", lower(fs."ID"::text),
        'Employee'::varchar(50), fs."OwnerEmployeeID",
        TRUE, TRUE, TRUE, TRUE,
        0::smallint, TRUE, FALSE,
        'Owner'::varchar(30),
        '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid,
        lower(fs."ID"::text), NULL::timestamptz
    FROM __mj_bizappssales."ForecastSnapshot" AS fs
    WHERE fs."OwnerEmployeeID" IS NOT NULL

    UNION ALL

    SELECT
        '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid,
        fs."ID", lower(fs."ID"::text),
        'Company'::varchar(50), fs."CompanyID",
        TRUE, FALSE, FALSE, FALSE,
        1::smallint, FALSE, FALSE,
        'Company'::varchar(30),
        '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid,
        lower(fs."ID"::text), NULL::timestamptz
    FROM __mj_bizappssales."ForecastSnapshot" AS fs
    WHERE fs."OwnerEmployeeID" IS NULL AND fs."CompanyID" IS NOT NULL;

    -- Atomic model flip AFTER backfill completes
    UPDATE "__mj"."Entity"
       SET "RecordAccessModel" = 'RecordGrant'
     WHERE "ID" IN (
         '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'::uuid,
         'A5BC9EE5-4C4E-408B-BB07-3C718227B616'::uuid,
         '69B5DBE6-F0A4-4291-9947-0B2B8129F349'::uuid,
         '862535EB-36DD-4434-8B4E-E256363E781F'::uuid,
         '5AC3D14E-A9BA-4667-AF73-5928DAE446BF'::uuid,
         '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'::uuid,
         '530174B2-654E-4E14-BF28-3EF29AC9833D'::uuid,
         '4697F309-CD43-42DD-A2B5-2747473E5B98'::uuid
     );
END $$;
