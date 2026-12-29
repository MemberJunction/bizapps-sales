-- @mj-pg-provenance: split-bake v1 source=V202609202353__v6.4.0__Predictive_Deal_Win_Fields.sql source-sha256=1bb7b9cab0b6f3c55668584763eac3084e1720c9837446e54d5b7df54d7e040a mode=hand-finished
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
    p_predictedwinscoredat timestamp with time zone DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwDeals" AS $$
DECLARE
    v_new_id UUID := COALESCE(p_id, gen_random_uuid());
BEGIN
    INSERT INTO "__mj_bizappssales"."Deal" (
        "ID", "DealNumber", "Name", "PipelineID", "PipelineStageID", "DealTypeID", "DealStatusTypeID", "AccountID", "PrimaryContactID", "BillingContactID", "CompanyID", "OwnerEmployeeID", "Amount", "AmountIsComputed", "AmountComputedAt", "AmountSourceHash", "CurrencyID", "MRR", "ARR", "TermMonths", "EstimatedProjectWeeks", "ExecutionDate", "StartDate", "ExpectedCloseDate", "ActualCloseDate", "Probability", "ForecastCategoryTypeID", "LossReasonID", "LossNotes", "LeadSourceTypeID", "CampaignID", "ContractID", "RenewsContractID", "AutoRenew", "AnnualIncreasePctOverride", "CancellationNoticeDaysOverride", "PaymentMethod", "StandardAgreementModified", "ContractVariances", "Description", "NextStep", "NextStepDate", "ClosedAt", "ClosedByUserID", "OrderID", "PredictedWinProbability", "PredictedWinRiskBand", "PredictedWinScoredAt"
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
        CASE WHEN p_predictedwinscoredat_clear THEN NULL ELSE p_predictedwinscoredat END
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
    p_predictedwinscoredat timestamp with time zone DEFAULT NULL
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
        "PredictedWinScoredAt" = CASE WHEN p_predictedwinscoredat_clear THEN NULL ELSE COALESCE(p_predictedwinscoredat, "PredictedWinScoredAt") END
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

