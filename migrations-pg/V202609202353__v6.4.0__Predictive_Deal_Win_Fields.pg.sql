-- @mj-pg-provenance: split-bake v1 source=V202609202353__v6.4.0__Predictive_Deal_Win_Fields.sql source-sha256=1bb7b9cab0b6f3c55668584763eac3084e1720c9837446e54d5b7df54d7e040a mode=baked
-- =============================================================================
-- PostgreSQL counterpart of V202609202353__v6.4.0__Predictive_Deal_Win_Fields.sql
-- Adds materialized prediction write-back columns on Deal, establishes layered
-- vwDealsGenerated + vwDeals wrapper view with engineered operational features,
-- grants SELECT to app roles, and registers all 11 EntityField metadata rows.
-- =============================================================================

SET standard_conforming_strings = on;

-- 1. Deal: Add materialized prediction fields
ALTER TABLE __mj_bizappssales."Deal"
    ADD COLUMN IF NOT EXISTS "PredictedWinProbability" DECIMAL(5, 4) NULL,
    ADD COLUMN IF NOT EXISTS "PredictedWinRiskBand" VARCHAR(20) NULL,
    ADD COLUMN IF NOT EXISTS "PredictedWinScoredAt" TIMESTAMPTZ NULL;

DO $mj$
BEGIN
    IF NOT EXISTS (
        SELECT 1
          FROM pg_constraint c
          JOIN pg_class t ON t.oid = c.conrelid
          JOIN pg_namespace n ON n.oid = t.relnamespace
         WHERE n.nspname = '__mj_bizappssales'
           AND t.relname = 'Deal'
           AND c.conname = 'CK_Deal_PredictedWinRiskBand'
    ) THEN
        ALTER TABLE __mj_bizappssales."Deal"
            ADD CONSTRAINT "CK_Deal_PredictedWinRiskBand"
            CHECK ("PredictedWinRiskBand" IN ('Low', 'Medium', 'High', 'Critical'));
    END IF;
END $mj$;

COMMENT ON COLUMN __mj_bizappssales."Deal"."PredictedWinProbability" IS '0.0000 to 1.0000 probability that the deal will close as Won.';
COMMENT ON COLUMN __mj_bizappssales."Deal"."PredictedWinRiskBand" IS 'Categorical priority/risk tier derived from deal win probability: Low, Medium, High, Critical.';
COMMENT ON COLUMN __mj_bizappssales."Deal"."PredictedWinScoredAt" IS 'Timestamp when the deal was last scored by the predictive deal win propensity model.';

-- 2. Establish Layered Base Views for Deals
UPDATE ${mjSchema}."Entity"
   SET "BaseViewGenerated" = FALSE,
       "GeneratedBaseViewName" = 'vwDealsGenerated'
 WHERE "Name" = 'MJ_BizApps_Sales: Deals'
   AND ("BaseViewGenerated" IS DISTINCT FROM FALSE
        OR "GeneratedBaseViewName" IS NULL
        OR "GeneratedBaseViewName" <> 'vwDealsGenerated');

DROP VIEW IF EXISTS __mj_bizappssales."vwDeals" CASCADE;
DROP VIEW IF EXISTS __mj_bizappssales."vwDealsGenerated" CASCADE;

CREATE VIEW __mj_bizappssales."vwDealsGenerated"
AS
SELECT
    d.*,
    mjBizAppsSalesPipeline_PipelineID."Name" AS "Pipeline",
    mjBizAppsSalesPipelineStage_PipelineStageID."Name" AS "PipelineStage",
    mjBizAppsSalesDealType_DealTypeID."Name" AS "DealType",
    mjBizAppsSalesDealStatusType_DealStatusTypeID."Name" AS "DealStatusType",
    mjBizAppsSalesSalesAccount_AccountID."Name" AS "Account",
    MJCompany_CompanyID."Name" AS "Company",
    MJEmployee_OwnerEmployeeID."FirstLast" AS "OwnerEmployee",
    mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID."Name" AS "ForecastCategoryType",
    mjBizAppsSalesLossReason_LossReasonID."Name" AS "LossReason",
    mjBizAppsSalesLeadSourceType_LeadSourceTypeID."Name" AS "LeadSourceType",
    MJUser_ClosedByUserID."Name" AS "ClosedByUser",
    mjBizAppsOrdersOrderHeader_OrderID."OrderNumber" AS "Order"
FROM
    __mj_bizappssales."Deal" AS d
INNER JOIN
    __mj_bizappssales."Pipeline" AS mjBizAppsSalesPipeline_PipelineID
  ON
    d."PipelineID" = mjBizAppsSalesPipeline_PipelineID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."PipelineStage" AS mjBizAppsSalesPipelineStage_PipelineStageID
  ON
    d."PipelineStageID" = mjBizAppsSalesPipelineStage_PipelineStageID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."DealType" AS mjBizAppsSalesDealType_DealTypeID
  ON
    d."DealTypeID" = mjBizAppsSalesDealType_DealTypeID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."DealStatusType" AS mjBizAppsSalesDealStatusType_DealStatusTypeID
  ON
    d."DealStatusTypeID" = mjBizAppsSalesDealStatusType_DealStatusTypeID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."vwSalesAccounts" AS mjBizAppsSalesSalesAccount_AccountID
  ON
    d."AccountID" = mjBizAppsSalesSalesAccount_AccountID."ID"
INNER JOIN
    ${mjSchema}."Company" AS MJCompany_CompanyID
  ON
    d."CompanyID" = MJCompany_CompanyID."ID"
LEFT OUTER JOIN
    ${mjSchema}."vwEmployees" AS MJEmployee_OwnerEmployeeID
  ON
    d."OwnerEmployeeID" = MJEmployee_OwnerEmployeeID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."ForecastCategoryType" AS mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID
  ON
    d."ForecastCategoryTypeID" = mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."LossReason" AS mjBizAppsSalesLossReason_LossReasonID
  ON
    d."LossReasonID" = mjBizAppsSalesLossReason_LossReasonID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."LeadSourceType" AS mjBizAppsSalesLeadSourceType_LeadSourceTypeID
  ON
    d."LeadSourceTypeID" = mjBizAppsSalesLeadSourceType_LeadSourceTypeID."ID"
LEFT OUTER JOIN
    ${mjSchema}."User" AS MJUser_ClosedByUserID
  ON
    d."ClosedByUserID" = MJUser_ClosedByUserID."ID"
LEFT OUTER JOIN
    __mj_bizappsorders."OrderHeader" AS mjBizAppsOrdersOrderHeader_OrderID
  ON
    d."OrderID" = mjBizAppsOrdersOrderHeader_OrderID."ID";

CREATE VIEW __mj_bizappssales."vwDeals"
AS
SELECT
    g.*,
    CASE
        WHEN mjBizAppsSalesDealStatusType_DealStatusTypeID."Code" = 'WON' THEN 1
        WHEN mjBizAppsSalesDealStatusType_DealStatusTypeID."Code" IN ('LOST', 'ABANDONED') THEN 0
        ELSE NULL
    END AS "WinOutcome",
    CASE
        WHEN g."ExpectedCloseDate" IS NOT NULL AND g."StartDate" IS NOT NULL THEN (g."ExpectedCloseDate" - g."StartDate")
        WHEN g."ExpectedCloseDate" IS NOT NULL THEN (g."ExpectedCloseDate" - CAST(g."__mj_CreatedAt" AS DATE))
        ELSE NULL
    END AS "DaysToExpectedClose",
    COALESCE(ps."HasPaymentSchedule", 0) AS "HasPaymentSchedule",
    COALESCE(team."TeamMemberCount", 0) AS "TeamMemberCount",
    COALESCE(team."HasPartnerInvolved", 0) AS "HasPartnerInvolved",
    CASE WHEN g."Amount" >= 100000 THEN 1 ELSE 0 END AS "IsEnterpriseTier",
    CASE WHEN g."AutoRenew" = TRUE THEN 1 ELSE 0 END AS "AutoRenewFlag",
    CASE WHEN g."StandardAgreementModified" = TRUE THEN 1 ELSE 0 END AS "StandardAgreementModifiedFlag"
FROM
    __mj_bizappssales."vwDealsGenerated" AS g
LEFT OUTER JOIN
    __mj_bizappssales."DealStatusType" AS mjBizAppsSalesDealStatusType_DealStatusTypeID
  ON
    g."DealStatusTypeID" = mjBizAppsSalesDealStatusType_DealStatusTypeID."ID"
LEFT OUTER JOIN (
    SELECT "DealID", 1 AS "HasPaymentSchedule"
    FROM __mj_bizappssales."DealPaymentSchedule"
    GROUP BY "DealID"
) AS ps ON ps."DealID" = g."ID"
LEFT OUTER JOIN (
    SELECT
        tm."DealID",
        COUNT(*)::INT AS "TeamMemberCount",
        MAX(CASE WHEN r."Code" = 'PARTNERMGR' THEN 1 ELSE 0 END) AS "HasPartnerInvolved"
    FROM __mj_bizappssales."DealTeamMember" tm
    JOIN __mj_bizappssales."DealRole" r ON tm."DealRoleID" = r."ID"
    GROUP BY tm."DealID"
) AS team ON team."DealID" = g."ID";

DO $mj$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cdp_UI') THEN
        GRANT SELECT ON __mj_bizappssales."vwDeals" TO "cdp_UI";
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cdp_Developer') THEN
        GRANT SELECT ON __mj_bizappssales."vwDeals" TO "cdp_Developer";
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cdp_Integration') THEN
        GRANT SELECT ON __mj_bizappssales."vwDeals" TO "cdp_Integration";
    END IF;
END $mj$;

-- 3. Register new EntityFields (3 materialized + 8 virtual)
DO $mj$
DECLARE
    v_deal_entity_id UUID;
    v_max_seq INT;
BEGIN
    SELECT "ID" INTO v_deal_entity_id FROM ${mjSchema}."Entity" WHERE "Name" = 'MJ_BizApps_Sales: Deals';
    IF v_deal_entity_id IS NULL THEN
        RAISE EXCEPTION 'Entity not registered: MJ_BizApps_Sales: Deals';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = v_deal_entity_id AND "Name" = 'PredictedWinProbability') THEN
        INSERT INTO ${mjSchema}."EntityField" (
            "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale",
            "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed",
            "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView",
            "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt"
        ) VALUES (
            'f3e8b282-249c-4817-be3d-00efad3569d3', v_deal_entity_id,
            (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = v_deal_entity_id),
            'PredictedWinProbability', 'Predicted Win Probability',
            '0.0000 to 1.0000 probability that the deal will close as Won.',
            'decimal', 5, 5, 4, TRUE, NULL, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search',
            NOW() AT TIME ZONE 'UTC', NOW() AT TIME ZONE 'UTC'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = v_deal_entity_id AND "Name" = 'PredictedWinRiskBand') THEN
        INSERT INTO ${mjSchema}."EntityField" (
            "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale",
            "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed",
            "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView",
            "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt"
        ) VALUES (
            '7c778bdc-ec7e-4275-b8be-49792d542d0b', v_deal_entity_id,
            (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = v_deal_entity_id),
            'PredictedWinRiskBand', 'Predicted Win Risk Band',
            'Categorical priority/risk tier derived from deal win probability: Low, Medium, High, Critical.',
            'nvarchar', 20, 0, 0, TRUE, NULL, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search',
            NOW() AT TIME ZONE 'UTC', NOW() AT TIME ZONE 'UTC'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = v_deal_entity_id AND "Name" = 'PredictedWinScoredAt') THEN
        INSERT INTO ${mjSchema}."EntityField" (
            "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length", "Precision", "Scale",
            "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "IsComputed",
            "IsNameField", "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView",
            "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt"
        ) VALUES (
            'b1e35f02-c32a-4f17-b0e5-5577a1fd3950', v_deal_entity_id,
            (SELECT COALESCE(MAX("Sequence"), 0) + 1 FROM ${mjSchema}."EntityField" WHERE "EntityID" = v_deal_entity_id),
            'PredictedWinScoredAt', 'Predicted Win Scored At',
            'Timestamp when the deal was last scored by the predictive deal win propensity model.',
            'datetimeoffset', 10, 34, 7, TRUE, NULL, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search',
            NOW() AT TIME ZONE 'UTC', NOW() AT TIME ZONE 'UTC'
        );
    END IF;

    SELECT COALESCE(MAX("Sequence"), 0) INTO v_max_seq
      FROM ${mjSchema}."EntityField"
     WHERE "EntityID" = v_deal_entity_id;

    INSERT INTO ${mjSchema}."EntityField" (
        "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description",
        "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultInView",
        "IsVirtual", "AllowUpdateAPI", "Status"
    )
    SELECT
        gen_random_uuid(),
        v_deal_entity_id,
        v_max_seq + ROW_NUMBER() OVER (ORDER BY f.name),
        f.name,
        f.display_name,
        f.description,
        f.type,
        f.length,
        f.precision,
        f.scale,
        TRUE,
        FALSE,
        TRUE,
        FALSE,
        'Active'
    FROM (VALUES
        ('WinOutcome', 'Win Outcome', 'int', 4, 10, 0, 'Binary outcome: 1 if Closed Won, 0 if Closed Lost/Abandoned, NULL if active/open.'),
        ('DaysToExpectedClose', 'Days To Expected Close', 'int', 4, 10, 0, 'Projected deal cycle duration in days from start or creation to expected close.'),
        ('HasPaymentSchedule', 'Has Payment Schedule', 'bit', 1, 1, 0, '1 if the deal negotiated a customized milestone payment schedule, otherwise 0.'),
        ('TeamMemberCount', 'Team Member Count', 'int', 4, 10, 0, 'Number of assigned team members collaborated on this deal.'),
        ('HasPartnerInvolved', 'Has Partner Involved', 'bit', 1, 1, 0, '1 if a partner manager role is attached to the deal team, otherwise 0.'),
        ('IsEnterpriseTier', 'Is Enterprise Tier', 'bit', 1, 1, 0, '1 if deal amount is >= $100k enterprise tier threshold, otherwise 0.'),
        ('AutoRenewFlag', 'Auto Renew Flag', 'bit', 1, 1, 0, 'Binary indicator whether the deal contract specifies auto-renewal.'),
        ('StandardAgreementModifiedFlag', 'Standard Agreement Modified Flag', 'bit', 1, 1, 0, 'Binary indicator whether standard contractual terms were modified.')
    ) AS f(name, display_name, type, length, precision, scale, description)
    WHERE NOT EXISTS (
        SELECT 1 FROM ${mjSchema}."EntityField" ef
         WHERE ef."EntityID" = v_deal_entity_id AND ef."Name" = f.name
    );
END $mj$;
