-- @mj-pg-provenance: split-bake v1 source=V202609291800__v6.9.x__SalesContact_SeniorityLevel.sql source-sha256=ffafa75d996d391889dfdc75e5276fff901ef179f14eb7a6c38bddb4ece154f3 mode=hand-finished
-- =============================================================================
-- PostgreSQL counterpart of V202609291800__v6.9.x__SalesContact_SeniorityLevel.sql
-- Registers inherited SeniorityLevelID on Sales Contacts, PredictedWinRiskBand
-- EntityFieldValues, cross-app EntityRelationships (Currencies/Contracts -> Deals),
-- and PrimaryContact/BillingContact/SalesContact lookup fields.
-- (vwSalesContactsGenerated already includes SeniorityLevelID from V202609190900.)
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE SCHEMA IF NOT EXISTS __mj_bizappssales;
SET search_path TO __mj_bizappssales, public;
SET standard_conforming_strings = on;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityField" WHERE "ID" = '92be72d3-13e6-4dd2-951b-bcb20ee2c446' OR ("EntityID" = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND "Name" = 'SeniorityLevelID')) THEN
    INSERT INTO ${mjSchema}."EntityField" ("ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed", "RelatedEntityID", "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt")
    VALUES ('92be72d3-13e6-4dd2-951b-bcb20ee2c446', '530174B2-654E-4E14-BF28-3EF29AC9833D', (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = '530174B2-654E-4E14-BF28-3EF29AC9833D'), 'SeniorityLevelID', 'Seniority Level ID', NULL, 'uniqueidentifier', 16, 0, 0, TRUE, NULL, FALSE, FALSE, TRUE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', NOW(), NOW());
  END IF;
END $$;

-- Update IS-A parent field SeniorityLevelID on MJ_BizApps_Sales: Sales Contacts
UPDATE ${mjSchema}."EntityField"
   SET "IsVirtual" = TRUE, "Type" = 'uniqueidentifier', "Length" = 16, "Precision" = 0, "Scale" = 0, "AllowsNull" = TRUE, "AllowUpdateAPI" = TRUE
 WHERE "ID" = '92BE72D3-13E6-4DD2-951B-BCB20EE2C446';

UPDATE ${mjSchema}."Entity"
   SET "__mj_UpdatedAt" = NOW()
 WHERE "ID" = '530174B2-654E-4E14-BF28-3EF29AC9833D';

-- PredictedWinRiskBand EntityFieldValues + ValueListType
DO $$
DECLARE
  v_risk_band_field_id UUID;
BEGIN
  SELECT f."ID" INTO v_risk_band_field_id
    FROM ${mjSchema}."EntityField" f
    JOIN ${mjSchema}."Entity" e ON e."ID" = f."EntityID"
   WHERE e."Name" = 'MJ_BizApps_Sales: Deals'
     AND f."Name" = 'PredictedWinRiskBand'
   LIMIT 1;

  IF v_risk_band_field_id IS NOT NULL THEN
    IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityFieldValue" WHERE "ID" = 'bdf041e3-97e2-4f6a-b569-5bf9dafaf7af' OR ("EntityFieldID" = v_risk_band_field_id AND "Value" = 'Critical')) THEN
      INSERT INTO ${mjSchema}."EntityFieldValue" ("ID", "EntityFieldID", "Sequence", "Value", "Code", "__mj_CreatedAt", "__mj_UpdatedAt")
      VALUES ('bdf041e3-97e2-4f6a-b569-5bf9dafaf7af', v_risk_band_field_id, 1, 'Critical', 'Critical', NOW() AT TIME ZONE 'UTC', NOW() AT TIME ZONE 'UTC');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityFieldValue" WHERE "ID" = '344436f1-0b9e-4dbd-8cda-e433b15c6fa3' OR ("EntityFieldID" = v_risk_band_field_id AND "Value" = 'High')) THEN
      INSERT INTO ${mjSchema}."EntityFieldValue" ("ID", "EntityFieldID", "Sequence", "Value", "Code", "__mj_CreatedAt", "__mj_UpdatedAt")
      VALUES ('344436f1-0b9e-4dbd-8cda-e433b15c6fa3', v_risk_band_field_id, 2, 'High', 'High', NOW() AT TIME ZONE 'UTC', NOW() AT TIME ZONE 'UTC');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityFieldValue" WHERE "ID" = 'b39aa5a0-5bf0-435d-b222-ad21e1e52b37' OR ("EntityFieldID" = v_risk_band_field_id AND "Value" = 'Low')) THEN
      INSERT INTO ${mjSchema}."EntityFieldValue" ("ID", "EntityFieldID", "Sequence", "Value", "Code", "__mj_CreatedAt", "__mj_UpdatedAt")
      VALUES ('b39aa5a0-5bf0-435d-b222-ad21e1e52b37', v_risk_band_field_id, 3, 'Low', 'Low', NOW() AT TIME ZONE 'UTC', NOW() AT TIME ZONE 'UTC');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityFieldValue" WHERE "ID" = '85305867-7ba6-48dc-8969-f6a93bb0b974' OR ("EntityFieldID" = v_risk_band_field_id AND "Value" = 'Medium')) THEN
      INSERT INTO ${mjSchema}."EntityFieldValue" ("ID", "EntityFieldID", "Sequence", "Value", "Code", "__mj_CreatedAt", "__mj_UpdatedAt")
      VALUES ('85305867-7ba6-48dc-8969-f6a93bb0b974', v_risk_band_field_id, 4, 'Medium', 'Medium', NOW() AT TIME ZONE 'UTC', NOW() AT TIME ZONE 'UTC');
    END IF;

    UPDATE ${mjSchema}."EntityField" SET "ValueListType" = 'List' WHERE "ID" = v_risk_band_field_id;
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityRelationship" WHERE "ID" = '58736666-44da-4a0e-be3d-f728b84db3e4') THEN
    INSERT INTO ${mjSchema}."EntityRelationship" ("ID", "EntityID", "RelatedEntityID", "RelatedEntityJoinField", "Type", "BundleInAPI", "DisplayInForm", "Sequence", "__mj_CreatedAt", "__mj_UpdatedAt")
    VALUES ('58736666-44da-4a0e-be3d-f728b84db3e4', 'D3329BE1-541B-4918-B1CB-3D7A0454EBA7', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'CurrencyID', 'One To Many', TRUE, TRUE, 7, NOW(), NOW());
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityRelationship" WHERE "ID" = 'e6c26395-ce33-4023-8ce4-b5e988926dcb') THEN
    INSERT INTO ${mjSchema}."EntityRelationship" ("ID", "EntityID", "RelatedEntityID", "RelatedEntityJoinField", "Type", "BundleInAPI", "DisplayInForm", "Sequence", "__mj_CreatedAt", "__mj_UpdatedAt")
    VALUES ('e6c26395-ce33-4023-8ce4-b5e988926dcb', '5DEB0B11-ED6C-48B3-9200-F4441396C5E2', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'ContractID', 'One To Many', TRUE, TRUE, 4, NOW(), NOW());
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityRelationship" WHERE "ID" = 'a2098aee-84a2-41dc-acc6-d478ee538926') THEN
    INSERT INTO ${mjSchema}."EntityRelationship" ("ID", "EntityID", "RelatedEntityID", "RelatedEntityJoinField", "Type", "BundleInAPI", "DisplayInForm", "Sequence", "__mj_CreatedAt", "__mj_UpdatedAt")
    VALUES ('a2098aee-84a2-41dc-acc6-d478ee538926', '5DEB0B11-ED6C-48B3-9200-F4441396C5E2', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'RenewsContractID', 'One To Many', TRUE, TRUE, 5, NOW(), NOW());
  END IF;
END $$;

-- RelatedEntityNameFieldMap updates (replaces T-SQL EXEC spUpdateEntityFieldRelatedEntityNameFieldMap)
UPDATE ${mjSchema}."EntityField" SET "RelatedEntityNameFieldMap" = 'SalesContact' WHERE "ID" = '9BC78A7F-4FF8-4707-8613-C0A960B71814';
UPDATE ${mjSchema}."EntityField" SET "RelatedEntityNameFieldMap" = 'PrimaryContact' WHERE "ID" = '15EE2878-83D2-4D3F-8010-E53132678BBC';
UPDATE ${mjSchema}."EntityField" SET "RelatedEntityNameFieldMap" = 'BillingContact' WHERE "ID" = '95BFECF9-D5DF-415D-955C-890F48086E91';

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityField" WHERE "ID" = '767b4256-0de1-4f94-8eec-0a06e0383864' OR ("EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND "Name" = 'PrimaryContact')) THEN
    INSERT INTO ${mjSchema}."EntityField" ("ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed", "RelatedEntityID", "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt")
    VALUES ('767b4256-0de1-4f94-8eec-0a06e0383864', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'), 'PrimaryContact', 'Primary Contact', NULL, 'nvarchar', 1408, 0, 0, TRUE, NULL, FALSE, FALSE, TRUE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', NOW(), NOW());
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityField" WHERE "ID" = '4d55882b-7546-456d-9b32-72118b107fd5' OR ("EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND "Name" = 'BillingContact')) THEN
    INSERT INTO ${mjSchema}."EntityField" ("ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed", "RelatedEntityID", "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt")
    VALUES ('4d55882b-7546-456d-9b32-72118b107fd5', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'), 'BillingContact', 'Billing Contact', NULL, 'nvarchar', 1408, 0, 0, TRUE, NULL, FALSE, FALSE, TRUE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', NOW(), NOW());
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityField" WHERE "ID" = '9bdd5f7e-f0c4-4ff0-bb0b-957f537be95f' OR ("EntityID" = '862535EB-36DD-4434-8B4E-E256363E781F' AND "Name" = 'SalesContact')) THEN
    INSERT INTO ${mjSchema}."EntityField" ("ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed", "RelatedEntityID", "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt")
    VALUES ('9bdd5f7e-f0c4-4ff0-bb0b-957f537be95f', '862535EB-36DD-4434-8B4E-E256363E781F', (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = '862535EB-36DD-4434-8B4E-E256363E781F'), 'SalesContact', 'Sales Contact', NULL, 'nvarchar', 1408, 0, 0, FALSE, NULL, FALSE, FALSE, TRUE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', NOW(), NOW());
  END IF;
END $$;

-- Rebuild vwDealContactRoles to expose the SalesContact lookup column and restore its CRUD functions
DROP VIEW IF EXISTS "__mj_bizappssales"."vwDealContactRoles" CASCADE;

CREATE VIEW "__mj_bizappssales"."vwDealContactRoles"
AS
SELECT
    d.*,
    "mjBizAppsSalesDeal_DealID"."Name" AS "Deal",
    "mjBizAppsSalesSalesContact_SalesContactID"."DisplayNameAndEmail" AS "SalesContact",
    "mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID"."Name" AS "BuyingRoleType"
FROM
    "__mj_bizappssales"."DealContactRole" AS d
INNER JOIN
    "__mj_bizappssales"."Deal" AS "mjBizAppsSalesDeal_DealID"
  ON
    d."DealID" = "mjBizAppsSalesDeal_DealID"."ID"
INNER JOIN
    "__mj_bizappssales"."vwSalesContacts" AS "mjBizAppsSalesSalesContact_SalesContactID"
  ON
    d."SalesContactID" = "mjBizAppsSalesSalesContact_SalesContactID"."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."BuyingRoleType" AS "mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID"
  ON
    d."BuyingRoleTypeID" = "mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID"."ID";

GRANT SELECT ON "__mj_bizappssales"."vwDealContactRoles" TO "cdp_UI", "cdp_Developer", "cdp_Integration";

DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT oid::regprocedure AS sig
             FROM pg_proc
             WHERE proname = 'spCreateDealContactRole'
               AND pronamespace = '__mj_bizappssales'::regnamespace
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spCreateDealContactRole"(
    p_id UUID DEFAULT NULL,
    p_dealid UUID DEFAULT NULL,
    p_salescontactid UUID DEFAULT NULL,
    p_buyingroletypeid_clear boolean DEFAULT false,
    p_buyingroletypeid UUID DEFAULT NULL,
    p_influence_clear boolean DEFAULT false,
    p_influence decimal(5, 2) DEFAULT NULL,
    p_notes_clear boolean DEFAULT false,
    p_notes TEXT DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwDealContactRoles" AS $$
DECLARE
    v_new_id UUID;
BEGIN
    v_new_id := COALESCE(p_id, gen_random_uuid());
    INSERT INTO "__mj_bizappssales"."DealContactRole"
        (
            "ID",
            "DealID",
            "SalesContactID",
            "BuyingRoleTypeID",
            "Influence",
            "Notes"
        )
    VALUES
        (
            v_new_id,
            p_dealid,
            p_salescontactid,
            CASE WHEN p_buyingroletypeid_clear = true THEN NULL ELSE COALESCE(p_buyingroletypeid, NULL) END,
            CASE WHEN p_influence_clear = true THEN NULL ELSE COALESCE(p_influence, NULL) END,
            CASE WHEN p_notes_clear = true THEN NULL ELSE COALESCE(p_notes, NULL) END
        );

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwDealContactRoles"
    WHERE "ID" = v_new_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spCreateDealContactRole" TO "cdp_Developer", "cdp_Integration";

DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT oid::regprocedure AS sig
             FROM pg_proc
             WHERE proname = 'spUpdateDealContactRole'
               AND pronamespace = '__mj_bizappssales'::regnamespace
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spUpdateDealContactRole"(
    p_id UUID,
    p_dealid UUID DEFAULT NULL,
    p_salescontactid UUID DEFAULT NULL,
    p_buyingroletypeid_clear boolean DEFAULT false,
    p_buyingroletypeid UUID DEFAULT NULL,
    p_influence_clear boolean DEFAULT false,
    p_influence decimal(5, 2) DEFAULT NULL,
    p_notes_clear boolean DEFAULT false,
    p_notes TEXT DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwDealContactRoles" AS $$
DECLARE
    v_updated_count INTEGER;
BEGIN
    UPDATE "__mj_bizappssales"."DealContactRole"
    SET
        "DealID" = COALESCE(p_dealid, "DealID"),
        "SalesContactID" = COALESCE(p_salescontactid, "SalesContactID"),
        "BuyingRoleTypeID" = CASE WHEN p_buyingroletypeid_clear = true THEN NULL ELSE COALESCE(p_buyingroletypeid, "BuyingRoleTypeID") END,
        "Influence" = CASE WHEN p_influence_clear = true THEN NULL ELSE COALESCE(p_influence, "Influence") END,
        "Notes" = CASE WHEN p_notes_clear = true THEN NULL ELSE COALESCE(p_notes, "Notes") END
    WHERE
        "ID" = p_id;

    GET DIAGNOSTICS v_updated_count = ROW_COUNT;

    IF v_updated_count = 0 THEN
        RETURN;
    END IF;

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwDealContactRoles"
    WHERE "ID" = p_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spUpdateDealContactRole" TO "cdp_Developer", "cdp_Integration";
