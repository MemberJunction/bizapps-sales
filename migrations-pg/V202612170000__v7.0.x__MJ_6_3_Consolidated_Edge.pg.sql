-- @mj-pg-provenance: split-bake v1 source=V202612170000__v7.0.x__MJ_6_3_Consolidated_Edge.sql source-sha256=99e7f41cab8d02f8e71f09d049de119eb1fc9a17a833cdafe9dc92dfa5f7fa1d mode=baked
-- ============================================================================
-- MemberJunction PostgreSQL Migration — V202612170000__v7.0.x__MJ_6_3_Consolidated_Edge.sql
-- ============================================================================
-- BizApps Sales v7.0.x (MJ 6.3) — Consolidated Edge Migration
--   Part 1: Deal.ProposalArtifactID (additive FK to __mj.Artifact + native PG CodeGen)
--   Part 2: Record Access Slice 6A (declarative policies, Tier-1 projection
--           triggers, Native RLS filters, atomic backfill & RecordGrant flip)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS __mj_bizappssales;
SET search_path TO __mj_bizappssales, __mj, public;
SET standard_conforming_strings = on;

-- ============================================================================
-- PART 1: Deal.ProposalArtifactID + Native PG CodeGen
-- ============================================================================

ALTER TABLE "__mj_bizappssales"."Deal"
  ADD COLUMN "ProposalArtifactID" UUID NULL CONSTRAINT "FK_Deal_ProposalArtifact" REFERENCES "__mj"."Artifact" (
    "ID"
  );

CREATE INDEX "IX_Deal_ProposalArtifactID" ON "__mj_bizappssales"."Deal"("ProposalArtifactID")
WHERE
  "ProposalArtifactID" IS NOT NULL;

COMMENT ON COLUMN "__mj_bizappssales"."Deal"."ProposalArtifactID" IS 'Optional foreign key referencing the MJ Docs (MJ: Artifacts) record for this Deal (Customer Proposal, Executive Deal Brief, or Mutual Action Plan).';

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM "__mj"."EntityField" WHERE "ID" = '109a68cb-0a14-4abc-b9ec-779cdd159b7a' OR ("EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND "Name" = 'ProposalArtifactID')) THEN
    INSERT INTO "__mj"."EntityField" ("ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed", "RelatedEntityID", "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt") VALUES ('109a68cb-0a14-4abc-b9ec-779cdd159b7a', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' /* Entity: MJ_BizApps_Sales: Deals */, (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM "__mj"."EntityField" WHERE "EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'), 'ProposalArtifactID', 'Proposal Artifact ID', 'Optional foreign key referencing the MJ Docs (MJ: Artifacts) record for this Deal (Customer Proposal, Executive Deal Brief, or Mutual Action Plan).', 'uniqueidentifier', 16, 0, 0, TRUE, NULL, FALSE, TRUE, FALSE, FALSE, 'F48D2341-8667-40BB-BCA8-87D7F80E16CD', 'ID', FALSE, FALSE, TRUE, FALSE, FALSE, FALSE, 'Search', NOW(), NOW());
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM "__mj"."EntityRelationship" WHERE "ID" = 'cd835b73-d939-4bf1-9ea4-52208c16a808' OR ("EntityID" = 'F48D2341-8667-40BB-BCA8-87D7F80E16CD' AND "RelatedEntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND "RelatedEntityJoinField" = 'ProposalArtifactID')) THEN
    INSERT INTO "__mj"."EntityRelationship" ("ID", "EntityID", "RelatedEntityID", "RelatedEntityJoinField", "Type", "BundleInAPI", "DisplayInForm", "Sequence", "__mj_CreatedAt", "__mj_UpdatedAt") VALUES ('cd835b73-d939-4bf1-9ea4-52208c16a808', 'F48D2341-8667-40BB-BCA8-87D7F80E16CD', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'ProposalArtifactID', 'One To Many', TRUE, TRUE, 10, NOW(), NOW());
  END IF;
END $$;

-- Resolved conversion gap [1]: PostgreSQL equivalent of EXEC [__mj].[spUpdateEntityFieldRelatedEntityNameFieldMap]
UPDATE "__mj"."EntityField"
SET "RelatedEntityNameFieldMap" = 'ProposalArtifact',
    "__mj_UpdatedAt" = NOW()
WHERE "EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'
  AND "Name" = 'ProposalArtifactID';

-- Resolved conversion gap [2]: FK index guard matching SQL Server IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID
CREATE INDEX IF NOT EXISTS "IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID"
  ON "__mj_bizappssales"."Deal" ("ProposalArtifactID");

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM "__mj"."EntityField" WHERE "ID" = '3c7c0de4-301f-40bc-a87b-cd829227d39b' OR ("EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND "Name" = 'ProposalArtifact')) THEN
    INSERT INTO "__mj"."EntityField" ("ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed", "RelatedEntityID", "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt") VALUES ('3c7c0de4-301f-40bc-a87b-cd829227d39b', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' /* Entity: MJ_BizApps_Sales: Deals */, (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM "__mj"."EntityField" WHERE "EntityID" = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'), 'ProposalArtifact', 'Proposal Artifact', NULL, 'nvarchar', 510, 0, 0, TRUE, NULL, FALSE, FALSE, TRUE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', NOW(), NOW());
  END IF;
END $$;

-- ===================== CodeGen (native PG, baked) =====================

-- ============================================================
-- PostgreSQL Generated SQL for Entity: MJ_BizApps_Sales: Deals
-- Item: Index for Foreign Keys
-- ============================================================
-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'PipelineID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_pipeline_id"
            ON "__mj_bizappssales"."Deal" ("PipelineID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'PipelineStageID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_pipeline_stage_id"
            ON "__mj_bizappssales"."Deal" ("PipelineStageID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'DealTypeID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_deal_type_id"
            ON "__mj_bizappssales"."Deal" ("DealTypeID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'DealStatusTypeID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_deal_status_type_id"
            ON "__mj_bizappssales"."Deal" ("DealStatusTypeID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'AccountID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_account_id"
            ON "__mj_bizappssales"."Deal" ("AccountID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'PrimaryContactID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_primary_contact_id"
            ON "__mj_bizappssales"."Deal" ("PrimaryContactID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'BillingContactID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_billing_contact_id"
            ON "__mj_bizappssales"."Deal" ("BillingContactID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'CompanyID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_company_id"
            ON "__mj_bizappssales"."Deal" ("CompanyID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'OwnerEmployeeID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_owner_employee_id"
            ON "__mj_bizappssales"."Deal" ("OwnerEmployeeID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'CurrencyID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_currency_id"
            ON "__mj_bizappssales"."Deal" ("CurrencyID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'ForecastCategoryTypeID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_forecast_category_type_id"
            ON "__mj_bizappssales"."Deal" ("ForecastCategoryTypeID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'LossReasonID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_loss_reason_id"
            ON "__mj_bizappssales"."Deal" ("LossReasonID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'LeadSourceTypeID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_lead_source_type_id"
            ON "__mj_bizappssales"."Deal" ("LeadSourceTypeID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'ContractID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_contract_id"
            ON "__mj_bizappssales"."Deal" ("ContractID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'RenewsContractID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_renews_contract_id"
            ON "__mj_bizappssales"."Deal" ("RenewsContractID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'ClosedByUserID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_closed_by_user_id"
            ON "__mj_bizappssales"."Deal" ("ClosedByUserID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'OrderID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_order_id"
            ON "__mj_bizappssales"."Deal" ("OrderID");
    END IF;
END
$$;

-- Skipped when another non-partial index already leads with the column.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index ix
        INNER JOIN pg_class t ON t.oid = ix.indrelid
        INNER JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = '__mj_bizappssales'
          AND t.relname = 'Deal'
          AND ix.indpred IS NULL
          AND ix.indnkeyatts >= 1
              AND ix.indkey[0] = (SELECT a.attnum FROM pg_attribute a WHERE a.attrelid = t.oid AND a.attname = 'ProposalArtifactID')
    ) THEN
        CREATE INDEX IF NOT EXISTS "idx_auto_mj_fkey_deal_proposal_artifact_id"
            ON "__mj_bizappssales"."Deal" ("ProposalArtifactID");
    END IF;
END
$$;

-- ============================================================
-- PostgreSQL Generated SQL for Entity: MJ_BizApps_Sales: Deals
-- Item: vwDealsGenerated
-- ============================================================

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Deals
-----               SCHEMA:      __mj_BizAppsSales
-----               BASE TABLE:  Deal
-----               PRIMARY KEY: ID
------------------------------------------------------------
DO $vw_regen$
DECLARE
  vsql CONSTANT TEXT := $vsql$CREATE OR REPLACE VIEW "__mj_bizappssales"."vwDealsGenerated"
AS
SELECT
    d.*,
    mjBizAppsSalesPipeline_PipelineID."Name" AS "Pipeline",
    mjBizAppsSalesPipelineStage_PipelineStageID."Name" AS "PipelineStage",
    mjBizAppsSalesDealType_DealTypeID."Name" AS "DealType",
    mjBizAppsSalesDealStatusType_DealStatusTypeID."Name" AS "DealStatusType",
    mjBizAppsSalesSalesAccount_AccountID."Name" AS "Account",
    mjBizAppsSalesSalesContact_PrimaryContactID."DisplayNameAndEmail" AS "PrimaryContact",
    mjBizAppsSalesSalesContact_BillingContactID."DisplayNameAndEmail" AS "BillingContact",
    MJCompany_CompanyID."Name" AS "Company",
    MJEmployee_OwnerEmployeeID."FirstLast" AS "OwnerEmployee",
    mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID."Name" AS "ForecastCategoryType",
    mjBizAppsSalesLossReason_LossReasonID."Name" AS "LossReason",
    mjBizAppsSalesLeadSourceType_LeadSourceTypeID."Name" AS "LeadSourceType",
    MJUser_ClosedByUserID."Name" AS "ClosedByUser",
    mjBizAppsOrdersOrderHeader_OrderID."OrderNumber" AS "Order",
    MJArtifact_ProposalArtifactID."Name" AS "ProposalArtifact"
FROM
    "__mj_bizappssales"."Deal" AS d
LEFT OUTER JOIN
    "__mj_bizappssales"."Pipeline" AS mjBizAppsSalesPipeline_PipelineID
  ON
    "d"."PipelineID" = mjBizAppsSalesPipeline_PipelineID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."PipelineStage" AS mjBizAppsSalesPipelineStage_PipelineStageID
  ON
    "d"."PipelineStageID" = mjBizAppsSalesPipelineStage_PipelineStageID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."DealType" AS mjBizAppsSalesDealType_DealTypeID
  ON
    "d"."DealTypeID" = mjBizAppsSalesDealType_DealTypeID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."DealStatusType" AS mjBizAppsSalesDealStatusType_DealStatusTypeID
  ON
    "d"."DealStatusTypeID" = mjBizAppsSalesDealStatusType_DealStatusTypeID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."vwSalesAccounts" AS mjBizAppsSalesSalesAccount_AccountID
  ON
    "d"."AccountID" = mjBizAppsSalesSalesAccount_AccountID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."vwSalesContacts" AS mjBizAppsSalesSalesContact_PrimaryContactID
  ON
    "d"."PrimaryContactID" = mjBizAppsSalesSalesContact_PrimaryContactID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."vwSalesContacts" AS mjBizAppsSalesSalesContact_BillingContactID
  ON
    "d"."BillingContactID" = mjBizAppsSalesSalesContact_BillingContactID."ID"
LEFT OUTER JOIN
    "__mj"."Company" AS MJCompany_CompanyID
  ON
    "d"."CompanyID" = MJCompany_CompanyID."ID"
LEFT OUTER JOIN
    "__mj"."vwEmployees" AS MJEmployee_OwnerEmployeeID
  ON
    "d"."OwnerEmployeeID" = MJEmployee_OwnerEmployeeID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."ForecastCategoryType" AS mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID
  ON
    "d"."ForecastCategoryTypeID" = mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."LossReason" AS mjBizAppsSalesLossReason_LossReasonID
  ON
    "d"."LossReasonID" = mjBizAppsSalesLossReason_LossReasonID."ID"
LEFT OUTER JOIN
    "__mj_bizappssales"."LeadSourceType" AS mjBizAppsSalesLeadSourceType_LeadSourceTypeID
  ON
    "d"."LeadSourceTypeID" = mjBizAppsSalesLeadSourceType_LeadSourceTypeID."ID"
LEFT OUTER JOIN
    "__mj"."User" AS MJUser_ClosedByUserID
  ON
    "d"."ClosedByUserID" = MJUser_ClosedByUserID."ID"
LEFT OUTER JOIN
    "__mj_bizappsorders"."OrderHeader" AS mjBizAppsOrdersOrderHeader_OrderID
  ON
    "d"."OrderID" = mjBizAppsOrdersOrderHeader_OrderID."ID"
LEFT OUTER JOIN
    "__mj"."Artifact" AS MJArtifact_ProposalArtifactID
  ON
    "d"."ProposalArtifactID" = MJArtifact_ProposalArtifactID."ID"
$vsql$;
  rec RECORD;
BEGIN
  EXECUTE vsql;
EXCEPTION WHEN invalid_table_definition THEN
  -- 42P16: column rename/reorder/type change. CREATE OR REPLACE can't handle
  -- non-additive shape changes — must DROP CASCADE + recreate. CASCADE drops
  -- every dependent view (anything that JOINs this view in its body), so we
  -- capture each dependent's definition + grants BEFORE the drop and replay
  -- them afterward (best-effort). Without this, on a fresh-DB replay where
  -- one entity's wrapper triggers (e.g. vwAIModelTypes shape changed since
  -- baseline V202605021056), CASCADE wipes downstream views (vwAIModels)
  -- that the wrapper for this entity doesn't know how to recreate, and
  -- those views stay permanently missing.
  CREATE TEMP TABLE IF NOT EXISTS _vw_regen_deps (
    schema_name TEXT,
    view_name   TEXT,
    relkind     CHAR(1),
    definition  TEXT,
    grants_sql  TEXT,
    depth       INT
  ) ON COMMIT DROP;
  DELETE FROM _vw_regen_deps;

  -- Every view that DROP ... CASCADE removes: direct dependents AND theirs, transitively.
  -- Capturing only direct dependents restored vwTestRuns after a vwTestSuiteRuns regen but
  -- not vwConversations / vwConversationDetails, which select from vwTestRuns — they and their
  -- CRUD functions stayed permanently missing. depth is the LONGEST path from the target, so
  -- replaying in depth order always recreates a view after every view it reads.
  CREATE TEMP TABLE IF NOT EXISTS _vw_regen_dep_oids (
    view_oid OID,
    depth    INT
  ) ON COMMIT DROP;
  DELETE FROM _vw_regen_dep_oids;
  INSERT INTO _vw_regen_dep_oids (view_oid, depth)
  WITH RECURSIVE deps(view_oid, depth) AS (
      SELECT DISTINCT dc.oid, 1
      FROM pg_depend d
      JOIN pg_rewrite r ON r.oid = d.objid AND d.classid = 'pg_rewrite'::regclass
      JOIN pg_class dc ON dc.oid = r.ev_class AND dc.relkind IN ('v', 'm')
      JOIN pg_class tc ON tc.oid = d.refobjid
      JOIN pg_namespace tn ON tn.oid = tc.relnamespace
      WHERE tn.nspname = '__mj_bizappssales'
        AND tc.relname = 'vwDealsGenerated'
        AND tc.relkind IN ('v', 'm')
        AND dc.oid <> tc.oid
    UNION
      SELECT dc.oid, deps.depth + 1
      FROM deps
      JOIN pg_depend d ON d.refobjid = deps.view_oid
      JOIN pg_rewrite r ON r.oid = d.objid AND d.classid = 'pg_rewrite'::regclass
      JOIN pg_class dc ON dc.oid = r.ev_class AND dc.relkind IN ('v', 'm')
      WHERE dc.oid <> deps.view_oid
        AND deps.depth < 50
  )
  SELECT view_oid, MAX(depth) FROM deps GROUP BY view_oid;

  -- Capture dependent FUNCTIONS too. CASCADE drops every function with
  -- RETURNS SETOF <view> (the codegen-emitted spCreate/spUpdate/spDelete
  -- pattern) when the target view is dropped. Without restoring them,
  -- post-codegen CRUD validation reports those routines as missing —
  -- e.g. "MJ: Recommendation Items → missing create routine
  -- spCreateRecommendationItem" — even though the next codegen pass
  -- emits them. The restored definitions are pg_get_functiondef() output
  -- which is a complete CREATE OR REPLACE FUNCTION statement plus a
  -- trailing semicolon; replaying them verbatim recreates the function
  -- with its original body, parameter list, and return type.
  CREATE TEMP TABLE IF NOT EXISTS _vw_regen_fn_deps (
    schema_name TEXT,
    fn_name     TEXT,
    fn_oid      OID,
    definition  TEXT
  ) ON COMMIT DROP;
  DELETE FROM _vw_regen_fn_deps;

  -- Capture dependents. NOTES on the grants_sql build:
  --   - Resolve role name via pg_get_userbyid(oid) — returns the bare,
  --     unquoted role name (or 'unknown (OID=N)' if the oid no longer
  --     exists). pg_get_userbyid is a public catalog function available to
  --     every database user, including unprivileged accounts on managed
  --     PostgreSQL services (Amazon RDS, Azure Database for PostgreSQL,
  --     Cloud SQL) where pg_authid is restricted to the rds_superuser /
  --     azure_pg_admin / cloudsqlsuperuser group. Earlier revisions joined
  --     to pg_authid which works on self-hosted PG but fails with
  --     "permission denied for table pg_authid" on managed services.
  --   - The earlier (broken) approach cast (aclexplode).grantee::regrole::text
  --     which RETURNS the role name pre-quoted when it contains uppercase
  --     (e.g. cdp_Developer comes back already wrapped); calling quote_ident
  --     on the already-quoted string double-wrapped and the GRANT failed at
  --     replay with "role does not exist". Using
  --     pg_get_userbyid returns a bare name and lets quote_ident wrap it
  --     correctly exactly once.
  --   - PUBLIC is grantee oid 0; pg_get_userbyid(0) returns 'unknown
  --     (OID=0)' so handle the PUBLIC case explicitly and use it as the
  --     literal 'PUBLIC' rather than quote_ident on the synthetic name.
  INSERT INTO _vw_regen_deps (schema_name, view_name, relkind, definition, grants_sql, depth)
  SELECT
      dn.nspname,
      dc.relname,
      dc.relkind,
      pg_get_viewdef(dc.oid),
      (SELECT string_agg(
          'GRANT ' || g.privilege || ' ON ' || quote_ident(dn.nspname) || '.' || quote_ident(dc.relname) ||
          ' TO ' || (CASE WHEN g.grantee_oid = 0 THEN 'PUBLIC' ELSE quote_ident(pg_get_userbyid(g.grantee_oid)) END) || ';',
          E'
')
       FROM (
           SELECT (aclexplode(dc.relacl)).grantee AS grantee_oid,
                  (aclexplode(dc.relacl)).privilege_type AS privilege
       ) g
       WHERE g.privilege IN ('SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER')),
      o.depth
  FROM _vw_regen_dep_oids o
  JOIN pg_class dc ON dc.oid = o.view_oid
  JOIN pg_namespace dn ON dn.oid = dc.relnamespace;

  -- Capture dependent functions. Two paths matter on PG:
  --   1. Functions whose RETURN type references the view (RETURNS SETOF
  --      <view>) — pg_depend records this as type=pg_type → pg_class.
  --   2. Functions whose body references the view (used by sql functions
  --      and by some plpgsql edge cases) — pg_depend records this as
  --      pg_proc → pg_class.
  -- pg_get_functiondef returns a complete CREATE OR REPLACE FUNCTION
  -- statement that we replay verbatim. We DO include RETURNS-only
  -- references because that's the dominant codegen pattern (sp* CRUD
  -- functions all RETURNS SETOF the matching vwX).
  -- The set is the target view plus every view captured above, because CASCADE drops the
  -- functions of each of them, not only the target's.
  INSERT INTO _vw_regen_fn_deps (schema_name, fn_name, fn_oid, definition)
  SELECT DISTINCT
      pn.nspname,
      pp.proname,
      pp.oid,
      pg_get_functiondef(pp.oid)
  FROM pg_proc pp
  JOIN pg_namespace pn ON pn.oid = pp.pronamespace
  WHERE pp.prokind IN ('f', 'p')
    AND EXISTS (
      SELECT 1
      FROM pg_class c
      WHERE (c.oid IN (SELECT view_oid FROM _vw_regen_dep_oids)
             OR c.oid = (SELECT tc.oid FROM pg_class tc
                         JOIN pg_namespace tn ON tn.oid = tc.relnamespace
                         WHERE tn.nspname = '__mj_bizappssales'
                           AND tc.relname = 'vwDealsGenerated'
                           AND tc.relkind IN ('v', 'm')))
        AND (pp.prorettype = c.reltype
             OR EXISTS (SELECT 1 FROM pg_depend d
                        WHERE d.classid = 'pg_proc'::regclass
                          AND d.objid = pp.oid
                          AND d.refobjid = c.oid))
  );

  DROP VIEW IF EXISTS "__mj_bizappssales"."vwDealsGenerated" CASCADE;
  EXECUTE vsql;

  -- Replay captured dependents. Best-effort: log + continue on failure.
  -- IMPORTANT: the CREATE VIEW and the GRANTs run in SEPARATE inner BEGIN
  -- blocks. PL/pgSQL's BEGIN ... EXCEPTION creates an implicit savepoint
  -- and rolls back EVERY statement in the block on any exception. If we
  -- combined CREATE+GRANT in one block and a GRANT failed (e.g. role not
  -- present in target environment), the just-recreated VIEW would also
  -- get rolled back and stay missing — the exact failure mode this
  -- wrapper exists to prevent.
  FOR rec IN SELECT schema_name, view_name, relkind, definition, grants_sql FROM _vw_regen_deps ORDER BY depth, view_name LOOP
    BEGIN
      IF rec.relkind = 'm' THEN
        EXECUTE 'CREATE MATERIALIZED VIEW ' || quote_ident(rec.schema_name) || '.' || quote_ident(rec.view_name) || ' AS ' || rec.definition;
      ELSE
        EXECUTE 'CREATE VIEW ' || quote_ident(rec.schema_name) || '.' || quote_ident(rec.view_name) || ' AS ' || rec.definition;
      END IF;
    EXCEPTION WHEN OTHERS THEN
      RAISE NOTICE 'Best-effort restore skipped dependent %.%: %', rec.schema_name, rec.view_name, SQLERRM;
    END;

    IF rec.grants_sql IS NOT NULL THEN
      BEGIN
        EXECUTE rec.grants_sql;
      EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'Best-effort grant restore skipped %.%: %', rec.schema_name, rec.view_name, SQLERRM;
      END;
    END IF;
  END LOOP;

  -- Replay captured dependent functions AFTER all dependent views are
  -- restored — most codegen-emitted sp* functions reference both the
  -- target view AND the dependent views in their bodies/return types.
  -- Wrapped per-function in its own savepoint so a single failure
  -- doesn't poison subsequent restores or the just-recreated target.
  FOR rec IN SELECT schema_name, fn_name, definition FROM _vw_regen_fn_deps LOOP
    BEGIN
      EXECUTE rec.definition;
    EXCEPTION WHEN OTHERS THEN
      RAISE NOTICE 'Best-effort restore skipped dependent function %.%: %', rec.schema_name, rec.fn_name, SQLERRM;
    END;
  END LOOP;

  DROP TABLE _vw_regen_deps;
  DROP TABLE _vw_regen_dep_oids;
  DROP TABLE _vw_regen_fn_deps;
END $vw_regen$;

DO $if_view_exists$
BEGIN
  IF to_regclass('"__mj_bizappssales"."vwDeals"') IS NOT NULL THEN
    EXECUTE 'GRANT SELECT ON "__mj_bizappssales"."vwDeals" TO "cdp_Developer";
GRANT SELECT ON "__mj_bizappssales"."vwDeals" TO "cdp_Integration";
GRANT SELECT ON "__mj_bizappssales"."vwDeals" TO "cdp_UI";';
  END IF;
END
$if_view_exists$;


DO $if_view_exists$
BEGIN
  IF to_regclass('"__mj_bizappssales"."vwDeals"') IS NOT NULL THEN
    EXECUTE 'SELECT "__mj"."spRebindLayeredOuterView"(''__mj_bizappssales'', ''vwDeals'', ''vwDealsGenerated'');';
  END IF;
END
$if_view_exists$;


-- ============================================================
-- PostgreSQL Generated SQL for Entity: MJ_BizApps_Sales: Deals
-- Item: Permissions for vwDeals
-- ============================================================
DO $if_view_exists$
BEGIN
  IF to_regclass('"__mj_bizappssales"."vwDeals"') IS NOT NULL THEN
    EXECUTE 'GRANT SELECT ON "__mj_bizappssales"."vwDeals" TO "cdp_Developer";
GRANT SELECT ON "__mj_bizappssales"."vwDeals" TO "cdp_Integration";
GRANT SELECT ON "__mj_bizappssales"."vwDeals" TO "cdp_UI";';
  END IF;
END
$if_view_exists$;


-- ============================================================
-- PostgreSQL Generated SQL for Entity: MJ_BizApps_Sales: Deals
-- Item: spCreateDeal
-- ============================================================

------------------------------------------------------------
----- CREATE FUNCTION FOR Deal (JSON-arg shape)
------------------------------------------------------------
DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT oid::regprocedure AS sig
             FROM pg_proc
             WHERE proname = 'spCreateDeal'
               AND pronamespace = '"__mj_bizappssales"'::regnamespace
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spCreateDeal"(p_data JSONB)
RETURNS SETOF "__mj_bizappssales"."vwDeals"
AS $$
DECLARE
    v_id UUID;
    v_field_name TEXT;
    v_cast_expr  TEXT;
    v_col_list   TEXT;
    v_val_list   TEXT;
    v_sql        TEXT;
BEGIN
    IF p_data ? 'ID' THEN
        v_id := (p_data->>'ID')::UUID;
    ELSE
        v_id := gen_random_uuid();
    END IF;

    v_col_list := quote_ident('ID');
    v_val_list := quote_literal(v_id) || '::UUID';

    -- Build column / value lists from keys present in p_data. Absent keys are
    -- omitted entirely so the column's DEFAULT applies (matching the typed-arg
    -- sproc's default-substitution semantics).
    FOREACH v_field_name IN ARRAY ARRAY['DealNumber', 'Name', 'PipelineID', 'PipelineStageID', 'DealTypeID', 'DealStatusTypeID', 'AccountID', 'PrimaryContactID', 'BillingContactID', 'CompanyID', 'OwnerEmployeeID', 'Amount', 'AmountIsComputed', 'AmountComputedAt', 'AmountSourceHash', 'CurrencyID', 'MRR', 'ARR', 'TermMonths', 'EstimatedProjectWeeks', 'ExecutionDate', 'StartDate', 'ExpectedCloseDate', 'ActualCloseDate', 'Probability', 'ForecastCategoryTypeID', 'LossReasonID', 'LossNotes', 'LeadSourceTypeID', 'CampaignID', 'ContractID', 'RenewsContractID', 'AutoRenew', 'AnnualIncreasePctOverride', 'CancellationNoticeDaysOverride', 'PaymentMethod', 'StandardAgreementModified', 'ContractVariances', 'Description', 'NextStep', 'NextStepDate', 'ClosedAt', 'ClosedByUserID', 'OrderID', 'PredictedWinProbability', 'PredictedWinRiskBand', 'PredictedWinScoredAt', 'LeadSourceDetail', 'CreationDate', 'ProposalArtifactID']
    LOOP
        IF p_data ? v_field_name THEN
            v_cast_expr := CASE v_field_name
        WHEN 'DealNumber' THEN '($1->>''DealNumber'')'
        WHEN 'Name' THEN '($1->>''Name'')'
        WHEN 'PipelineID' THEN '($1->>''PipelineID'')::UUID'
        WHEN 'PipelineStageID' THEN '($1->>''PipelineStageID'')::UUID'
        WHEN 'DealTypeID' THEN '($1->>''DealTypeID'')::UUID'
        WHEN 'DealStatusTypeID' THEN '($1->>''DealStatusTypeID'')::UUID'
        WHEN 'AccountID' THEN '($1->>''AccountID'')::UUID'
        WHEN 'PrimaryContactID' THEN '($1->>''PrimaryContactID'')::UUID'
        WHEN 'BillingContactID' THEN '($1->>''BillingContactID'')::UUID'
        WHEN 'CompanyID' THEN '($1->>''CompanyID'')::UUID'
        WHEN 'OwnerEmployeeID' THEN '($1->>''OwnerEmployeeID'')::UUID'
        WHEN 'Amount' THEN '($1->>''Amount'')::DECIMAL(19, 4)'
        WHEN 'AmountIsComputed' THEN 'COALESCE(($1->>''AmountIsComputed'')::BOOLEAN, FALSE)'
        WHEN 'AmountComputedAt' THEN '($1->>''AmountComputedAt'')::TIMESTAMPTZ'
        WHEN 'AmountSourceHash' THEN '($1->>''AmountSourceHash'')'
        WHEN 'CurrencyID' THEN '($1->>''CurrencyID'')::UUID'
        WHEN 'MRR' THEN '($1->>''MRR'')::DECIMAL(19, 4)'
        WHEN 'ARR' THEN '($1->>''ARR'')::DECIMAL(19, 4)'
        WHEN 'TermMonths' THEN '($1->>''TermMonths'')::INT'
        WHEN 'EstimatedProjectWeeks' THEN '($1->>''EstimatedProjectWeeks'')::INT'
        WHEN 'ExecutionDate' THEN '($1->>''ExecutionDate'')::DATE'
        WHEN 'StartDate' THEN '($1->>''StartDate'')::DATE'
        WHEN 'ExpectedCloseDate' THEN '($1->>''ExpectedCloseDate'')::DATE'
        WHEN 'ActualCloseDate' THEN '($1->>''ActualCloseDate'')::DATE'
        WHEN 'Probability' THEN '($1->>''Probability'')::DECIMAL(5, 2)'
        WHEN 'ForecastCategoryTypeID' THEN '($1->>''ForecastCategoryTypeID'')::UUID'
        WHEN 'LossReasonID' THEN '($1->>''LossReasonID'')::UUID'
        WHEN 'LossNotes' THEN '($1->>''LossNotes'')'
        WHEN 'LeadSourceTypeID' THEN '($1->>''LeadSourceTypeID'')::UUID'
        WHEN 'CampaignID' THEN '($1->>''CampaignID'')::UUID'
        WHEN 'ContractID' THEN '($1->>''ContractID'')::UUID'
        WHEN 'RenewsContractID' THEN '($1->>''RenewsContractID'')::UUID'
        WHEN 'AutoRenew' THEN 'COALESCE(($1->>''AutoRenew'')::BOOLEAN, FALSE)'
        WHEN 'AnnualIncreasePctOverride' THEN '($1->>''AnnualIncreasePctOverride'')::DECIMAL(5, 2)'
        WHEN 'CancellationNoticeDaysOverride' THEN '($1->>''CancellationNoticeDaysOverride'')::INT'
        WHEN 'PaymentMethod' THEN '($1->>''PaymentMethod'')'
        WHEN 'StandardAgreementModified' THEN 'COALESCE(($1->>''StandardAgreementModified'')::BOOLEAN, FALSE)'
        WHEN 'ContractVariances' THEN '($1->>''ContractVariances'')'
        WHEN 'Description' THEN '($1->>''Description'')'
        WHEN 'NextStep' THEN '($1->>''NextStep'')'
        WHEN 'NextStepDate' THEN '($1->>''NextStepDate'')::DATE'
        WHEN 'ClosedAt' THEN '($1->>''ClosedAt'')::TIMESTAMPTZ'
        WHEN 'ClosedByUserID' THEN '($1->>''ClosedByUserID'')::UUID'
        WHEN 'OrderID' THEN '($1->>''OrderID'')::UUID'
        WHEN 'PredictedWinProbability' THEN '($1->>''PredictedWinProbability'')::DECIMAL(5, 4)'
        WHEN 'PredictedWinRiskBand' THEN '($1->>''PredictedWinRiskBand'')'
        WHEN 'PredictedWinScoredAt' THEN '($1->>''PredictedWinScoredAt'')::TIMESTAMPTZ'
        WHEN 'LeadSourceDetail' THEN '($1->>''LeadSourceDetail'')'
        WHEN 'CreationDate' THEN 'COALESCE(($1->>''CreationDate'')::TIMESTAMPTZ, NOW() AT TIME ZONE ''UTC'')'
        WHEN 'ProposalArtifactID' THEN '($1->>''ProposalArtifactID'')::UUID'
            END;
            v_col_list := v_col_list || ', ' || quote_ident(v_field_name);
            v_val_list := v_val_list || ', ' || v_cast_expr;
        END IF;
    END LOOP;

    v_sql := format(
        'INSERT INTO "__mj_bizappssales"."Deal" (%s) VALUES (%s)',
        v_col_list,
        v_val_list
    );
    -- Pass p_data as a positional parameter so the cast expressions inside
    -- v_val_list (which reference $1) can read the JSONB payload.
    EXECUTE v_sql USING p_data;

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwDeals"
    WHERE "ID" = v_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spCreateDeal" TO "cdp_Developer";
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spCreateDeal" TO "cdp_Integration";
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spCreateDeal" TO "cdp_UI";


-- ============================================================
-- PostgreSQL Generated SQL for Entity: MJ_BizApps_Sales: Deals
-- Item: spUpdateDeal
-- ============================================================

------------------------------------------------------------
----- UPDATE FUNCTION FOR Deal (JSON-arg shape)
------------------------------------------------------------
DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT oid::regprocedure AS sig
             FROM pg_proc
             WHERE proname = 'spUpdateDeal'
               AND pronamespace = '"__mj_bizappssales"'::regnamespace
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spUpdateDeal"(p_data JSONB)
RETURNS SETOF "__mj_bizappssales"."vwDeals"
AS $$
DECLARE
    v_id UUID := (p_data->>'ID')::UUID;
    v_updated_count INTEGER;
BEGIN
    IF p_data IS NULL OR NOT (p_data ? 'ID') THEN
        RAISE EXCEPTION 'spUpdateDeal: p_data must include "ID"';
    END IF;

    UPDATE "__mj_bizappssales"."Deal"
    SET
        "DealNumber" = CASE WHEN p_data ? 'DealNumber' THEN (p_data->>'DealNumber') ELSE "DealNumber" END,
        "Name" = CASE WHEN p_data ? 'Name' THEN (p_data->>'Name') ELSE "Name" END,
        "PipelineID" = CASE WHEN p_data ? 'PipelineID' THEN (p_data->>'PipelineID')::UUID ELSE "PipelineID" END,
        "PipelineStageID" = CASE WHEN p_data ? 'PipelineStageID' THEN (p_data->>'PipelineStageID')::UUID ELSE "PipelineStageID" END,
        "DealTypeID" = CASE WHEN p_data ? 'DealTypeID' THEN (p_data->>'DealTypeID')::UUID ELSE "DealTypeID" END,
        "DealStatusTypeID" = CASE WHEN p_data ? 'DealStatusTypeID' THEN (p_data->>'DealStatusTypeID')::UUID ELSE "DealStatusTypeID" END,
        "AccountID" = CASE WHEN p_data ? 'AccountID' THEN (p_data->>'AccountID')::UUID ELSE "AccountID" END,
        "PrimaryContactID" = CASE WHEN p_data ? 'PrimaryContactID' THEN (p_data->>'PrimaryContactID')::UUID ELSE "PrimaryContactID" END,
        "BillingContactID" = CASE WHEN p_data ? 'BillingContactID' THEN (p_data->>'BillingContactID')::UUID ELSE "BillingContactID" END,
        "CompanyID" = CASE WHEN p_data ? 'CompanyID' THEN (p_data->>'CompanyID')::UUID ELSE "CompanyID" END,
        "OwnerEmployeeID" = CASE WHEN p_data ? 'OwnerEmployeeID' THEN (p_data->>'OwnerEmployeeID')::UUID ELSE "OwnerEmployeeID" END,
        "Amount" = CASE WHEN p_data ? 'Amount' THEN (p_data->>'Amount')::DECIMAL(19, 4) ELSE "Amount" END,
        "AmountIsComputed" = CASE WHEN p_data ? 'AmountIsComputed' THEN (p_data->>'AmountIsComputed')::BOOLEAN ELSE "AmountIsComputed" END,
        "AmountComputedAt" = CASE WHEN p_data ? 'AmountComputedAt' THEN (p_data->>'AmountComputedAt')::TIMESTAMPTZ ELSE "AmountComputedAt" END,
        "AmountSourceHash" = CASE WHEN p_data ? 'AmountSourceHash' THEN (p_data->>'AmountSourceHash') ELSE "AmountSourceHash" END,
        "CurrencyID" = CASE WHEN p_data ? 'CurrencyID' THEN (p_data->>'CurrencyID')::UUID ELSE "CurrencyID" END,
        "MRR" = CASE WHEN p_data ? 'MRR' THEN (p_data->>'MRR')::DECIMAL(19, 4) ELSE "MRR" END,
        "ARR" = CASE WHEN p_data ? 'ARR' THEN (p_data->>'ARR')::DECIMAL(19, 4) ELSE "ARR" END,
        "TermMonths" = CASE WHEN p_data ? 'TermMonths' THEN (p_data->>'TermMonths')::INT ELSE "TermMonths" END,
        "EstimatedProjectWeeks" = CASE WHEN p_data ? 'EstimatedProjectWeeks' THEN (p_data->>'EstimatedProjectWeeks')::INT ELSE "EstimatedProjectWeeks" END,
        "ExecutionDate" = CASE WHEN p_data ? 'ExecutionDate' THEN (p_data->>'ExecutionDate')::DATE ELSE "ExecutionDate" END,
        "StartDate" = CASE WHEN p_data ? 'StartDate' THEN (p_data->>'StartDate')::DATE ELSE "StartDate" END,
        "ExpectedCloseDate" = CASE WHEN p_data ? 'ExpectedCloseDate' THEN (p_data->>'ExpectedCloseDate')::DATE ELSE "ExpectedCloseDate" END,
        "ActualCloseDate" = CASE WHEN p_data ? 'ActualCloseDate' THEN (p_data->>'ActualCloseDate')::DATE ELSE "ActualCloseDate" END,
        "Probability" = CASE WHEN p_data ? 'Probability' THEN (p_data->>'Probability')::DECIMAL(5, 2) ELSE "Probability" END,
        "ForecastCategoryTypeID" = CASE WHEN p_data ? 'ForecastCategoryTypeID' THEN (p_data->>'ForecastCategoryTypeID')::UUID ELSE "ForecastCategoryTypeID" END,
        "LossReasonID" = CASE WHEN p_data ? 'LossReasonID' THEN (p_data->>'LossReasonID')::UUID ELSE "LossReasonID" END,
        "LossNotes" = CASE WHEN p_data ? 'LossNotes' THEN (p_data->>'LossNotes') ELSE "LossNotes" END,
        "LeadSourceTypeID" = CASE WHEN p_data ? 'LeadSourceTypeID' THEN (p_data->>'LeadSourceTypeID')::UUID ELSE "LeadSourceTypeID" END,
        "CampaignID" = CASE WHEN p_data ? 'CampaignID' THEN (p_data->>'CampaignID')::UUID ELSE "CampaignID" END,
        "ContractID" = CASE WHEN p_data ? 'ContractID' THEN (p_data->>'ContractID')::UUID ELSE "ContractID" END,
        "RenewsContractID" = CASE WHEN p_data ? 'RenewsContractID' THEN (p_data->>'RenewsContractID')::UUID ELSE "RenewsContractID" END,
        "AutoRenew" = CASE WHEN p_data ? 'AutoRenew' THEN (p_data->>'AutoRenew')::BOOLEAN ELSE "AutoRenew" END,
        "AnnualIncreasePctOverride" = CASE WHEN p_data ? 'AnnualIncreasePctOverride' THEN (p_data->>'AnnualIncreasePctOverride')::DECIMAL(5, 2) ELSE "AnnualIncreasePctOverride" END,
        "CancellationNoticeDaysOverride" = CASE WHEN p_data ? 'CancellationNoticeDaysOverride' THEN (p_data->>'CancellationNoticeDaysOverride')::INT ELSE "CancellationNoticeDaysOverride" END,
        "PaymentMethod" = CASE WHEN p_data ? 'PaymentMethod' THEN (p_data->>'PaymentMethod') ELSE "PaymentMethod" END,
        "StandardAgreementModified" = CASE WHEN p_data ? 'StandardAgreementModified' THEN (p_data->>'StandardAgreementModified')::BOOLEAN ELSE "StandardAgreementModified" END,
        "ContractVariances" = CASE WHEN p_data ? 'ContractVariances' THEN (p_data->>'ContractVariances') ELSE "ContractVariances" END,
        "Description" = CASE WHEN p_data ? 'Description' THEN (p_data->>'Description') ELSE "Description" END,
        "NextStep" = CASE WHEN p_data ? 'NextStep' THEN (p_data->>'NextStep') ELSE "NextStep" END,
        "NextStepDate" = CASE WHEN p_data ? 'NextStepDate' THEN (p_data->>'NextStepDate')::DATE ELSE "NextStepDate" END,
        "ClosedAt" = CASE WHEN p_data ? 'ClosedAt' THEN (p_data->>'ClosedAt')::TIMESTAMPTZ ELSE "ClosedAt" END,
        "ClosedByUserID" = CASE WHEN p_data ? 'ClosedByUserID' THEN (p_data->>'ClosedByUserID')::UUID ELSE "ClosedByUserID" END,
        "OrderID" = CASE WHEN p_data ? 'OrderID' THEN (p_data->>'OrderID')::UUID ELSE "OrderID" END,
        "PredictedWinProbability" = CASE WHEN p_data ? 'PredictedWinProbability' THEN (p_data->>'PredictedWinProbability')::DECIMAL(5, 4) ELSE "PredictedWinProbability" END,
        "PredictedWinRiskBand" = CASE WHEN p_data ? 'PredictedWinRiskBand' THEN (p_data->>'PredictedWinRiskBand') ELSE "PredictedWinRiskBand" END,
        "PredictedWinScoredAt" = CASE WHEN p_data ? 'PredictedWinScoredAt' THEN (p_data->>'PredictedWinScoredAt')::TIMESTAMPTZ ELSE "PredictedWinScoredAt" END,
        "LeadSourceDetail" = CASE WHEN p_data ? 'LeadSourceDetail' THEN (p_data->>'LeadSourceDetail') ELSE "LeadSourceDetail" END,
        "CreationDate" = CASE WHEN p_data ? 'CreationDate' THEN (p_data->>'CreationDate')::TIMESTAMPTZ ELSE "CreationDate" END,
        "ProposalArtifactID" = CASE WHEN p_data ? 'ProposalArtifactID' THEN (p_data->>'ProposalArtifactID')::UUID ELSE "ProposalArtifactID" END,
        "__mj_UpdatedAt" = NOW()
    WHERE
        "ID" = v_id;

    GET DIAGNOSTICS v_updated_count = ROW_COUNT;

    IF v_updated_count = 0 THEN
        -- Nothing was updated, return empty result set
        RETURN;
    END IF;

    -- Return the updated record from the base view
    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwDeals"
    WHERE "ID" = v_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spUpdateDeal" TO "cdp_Developer";
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spUpdateDeal" TO "cdp_Integration";
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spUpdateDeal" TO "cdp_UI";


------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the Deal table
------------------------------------------------------------
CREATE OR REPLACE FUNCTION "__mj_bizappssales"."fn_trg_update_deal"()
RETURNS TRIGGER AS $$
BEGIN
    NEW."__mj_UpdatedAt" := NOW() AT TIME ZONE 'UTC';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS "trg_update_deal" ON "__mj_bizappssales"."Deal";

CREATE TRIGGER "trg_update_deal"
BEFORE UPDATE ON "__mj_bizappssales"."Deal"
FOR EACH ROW
EXECUTE FUNCTION "__mj_bizappssales"."fn_trg_update_deal"();



-- ============================================================
-- PostgreSQL Generated SQL for Entity: MJ_BizApps_Sales: Deals
-- Item: spDeleteDeal
-- ============================================================

------------------------------------------------------------
----- DELETE FUNCTION FOR Deal
------------------------------------------------------------
DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT oid::regprocedure AS sig
             FROM pg_proc
             WHERE proname = 'spDeleteDeal'
               AND pronamespace = '"__mj_bizappssales"'::regnamespace
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spDeleteDeal"(
    p_id UUID
) RETURNS TABLE("ID" UUID) AS $$
#variable_conflict use_column
DECLARE
    v_affected_count INTEGER;
BEGIN

    DELETE FROM "__mj_bizappssales"."Deal"
    WHERE "ID" = p_id;

    GET DIAGNOSTICS v_affected_count = ROW_COUNT;

    IF v_affected_count = 0 THEN
        RETURN QUERY SELECT NULL::UUID AS "ID";
    ELSE
        RETURN QUERY SELECT p_id AS "ID";
    END IF;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spDeleteDeal" TO "cdp_Developer";
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spDeleteDeal" TO "cdp_Integration";
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spDeleteDeal" TO "cdp_UI";

-- ============================================================================
-- PART 2: Record Access Slice 6A — Policies, Triggers, RLS, Backfill & Flip
-- ============================================================================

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
