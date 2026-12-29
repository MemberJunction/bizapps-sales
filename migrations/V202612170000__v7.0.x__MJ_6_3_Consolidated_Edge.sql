-- =============================================================================
-- BizApps Sales v7.0.x (MJ 6.3) — Consolidated Edge Migration
-- =============================================================================
-- Consolidates the two MJ 6.3 edge-only migrations into a single v7.0.x
-- migration stamped +1 week after the latest lts/6.2 migration:
--   Part 1: Deal.ProposalArtifactID (additive FK to __mj.Artifact + CodeGen)
--   Part 2: Record Access Slice 6A (declarative policies, Tier-1 projection
--           triggers, Native RLS filters, atomic backfill & RecordGrant flip)
-- =============================================================================

-- =============================================================================
-- Deal.ProposalArtifactID — additive nullable FK to MJ Docs (MJ: Artifacts).
-- =============================================================================
-- Links a Sales Deal to an optional MJ Docs (MJ: Artifacts) deliverable
-- (Customer Proposal, Executive Deal Brief, or Mutual Action Plan) while
-- preserving 100% backward compatibility for existing Deals (NULL default).
-- Strictly additive per PUBLISH_NO_BREAK_POLICY.md: zero drops, renames, or
-- NOT NULL constraints without defaults.
-- =============================================================================

ALTER TABLE [${flyway:defaultSchema}].[Deal]
    ADD [ProposalArtifactID] UNIQUEIDENTIFIER NULL
        CONSTRAINT [FK_Deal_ProposalArtifact] FOREIGN KEY REFERENCES [${mjSchema}].[Artifact]([ID]);
GO

CREATE NONCLUSTERED INDEX [IX_Deal_ProposalArtifactID]
    ON [${flyway:defaultSchema}].[Deal] ([ProposalArtifactID])
    WHERE [ProposalArtifactID] IS NOT NULL;
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Optional foreign key referencing the MJ Docs (MJ: Artifacts) record for this Deal (Customer Proposal, Executive Deal Brief, or Mutual Action Plan).',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE',  @level1name = N'Deal',
    @level2type = N'COLUMN', @level2name = N'ProposalArtifactID';
GO




















































-- =============================================================================
-- CODEGEN OUTPUT — GENERATED CODE BELOW THIS LINE. DO NOT EDIT BY HAND.
-- =============================================================================
-- Captured from canonical `mj codegen` (MJ CLI 6.3.0-edge.1) scoped strictly to
-- MJ_BizApps_Sales: Deals after applying the additive DDL above.
-- =============================================================================

/* SQL text to insert 1 new entity field(s) */

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '109a68cb-0a14-4abc-b9ec-779cdd159b7a' OR (EntityID = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND Name = 'ProposalArtifactID')) BEGIN
         INSERT INTO [${mjSchema}].[EntityField]
         (
            [ID],
            [EntityID],
            [Sequence],
            [Name],
            [DisplayName],
            [Description],
            [Type],
            [Length],
            [Precision],
            [Scale],
            [AllowsNull],
            [DefaultValue],
            [AutoIncrement],
            [AllowUpdateAPI],
            [IsVirtual],
            [IsComputed],
            [RelatedEntityID],
            [RelatedEntityFieldName],
            [IsNameField],
            [IncludeInUserSearchAPI],
            [IncludeRelatedEntityNameFieldInBaseView],
            [DefaultInView],
            [IsPrimaryKey],
            [IsUnique],
            [RelatedEntityDisplayType],
            [__mj_CreatedAt],
            [__mj_UpdatedAt]
         )
         VALUES
         (
            '109a68cb-0a14-4abc-b9ec-779cdd159b7a',
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', -- Entity: MJ_BizApps_Sales: Deals
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'),
            'ProposalArtifactID',
            'Proposal Artifact ID',
            'Optional foreign key referencing the MJ Docs (MJ: Artifacts) record for this Deal (Customer Proposal, Executive Deal Brief, or Mutual Action Plan).',
            'uniqueidentifier',
            16,
            0,
            0,
            1,
            NULL,
            0,
            1,
            0,
            0,
            'F48D2341-8667-40BB-BCA8-87D7F80E16CD',
            'ID',
            0,
            0,
            1,
            0,
            0,
            0,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

/* Create Entity Relationship: MJ: Artifacts -> MJ_BizApps_Sales: Deals (One To Many via ProposalArtifactID) */
   IF NOT EXISTS (
      SELECT 1 FROM [${mjSchema}].[EntityRelationship] WHERE [ID] = 'cd835b73-d939-4bf1-9ea4-52208c16a808' OR ([EntityID] = 'F48D2341-8667-40BB-BCA8-87D7F80E16CD' AND [RelatedEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND [RelatedEntityJoinField] = 'ProposalArtifactID')
   )
   BEGIN
      INSERT INTO [${mjSchema}].[EntityRelationship] ([ID], [EntityID], [RelatedEntityID], [RelatedEntityJoinField], [Type], [BundleInAPI], [DisplayInForm], [Sequence], [__mj_CreatedAt], [__mj_UpdatedAt])
                    VALUES ('cd835b73-d939-4bf1-9ea4-52208c16a808', 'F48D2341-8667-40BB-BCA8-87D7F80E16CD', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'ProposalArtifactID', 'One To Many', 1, 1, 10, GETUTCDATE(), GETUTCDATE())
   END;

EXEC [${mjSchema}].[spUpdateEntityFieldRelatedEntityNameFieldMap] @EntityFieldID='109A68CB-0A14-4ABC-B9EC-779CDD159B7A', @RelatedEntityNameFieldMap='ProposalArtifact';

-- Index for foreign key ProposalArtifactID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[Deal]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[Deal]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'ProposalArtifactID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID ON [${flyway:defaultSchema}].[Deal] ([ProposalArtifactID]);

/* Base View SQL for MJ_BizApps_Sales: Deals */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deals
-- Item: vwDealsGenerated
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Deals
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  Deal
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDealsGenerated]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwDealsGenerated];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwDealsGenerated]
AS
SELECT
    d.*,
    mjBizAppsSalesPipeline_PipelineID.[Name] AS [Pipeline],
    mjBizAppsSalesPipelineStage_PipelineStageID.[Name] AS [PipelineStage],
    mjBizAppsSalesDealType_DealTypeID.[Name] AS [DealType],
    mjBizAppsSalesDealStatusType_DealStatusTypeID.[Name] AS [DealStatusType],
    mjBizAppsSalesSalesAccount_AccountID.[Name] AS [Account],
    mjBizAppsSalesSalesContact_PrimaryContactID.[DisplayNameAndEmail] AS [PrimaryContact],
    mjBizAppsSalesSalesContact_BillingContactID.[DisplayNameAndEmail] AS [BillingContact],
    MJCompany_CompanyID.[Name] AS [Company],
    MJEmployee_OwnerEmployeeID.[FirstLast] AS [OwnerEmployee],
    mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID.[Name] AS [ForecastCategoryType],
    mjBizAppsSalesLossReason_LossReasonID.[Name] AS [LossReason],
    mjBizAppsSalesLeadSourceType_LeadSourceTypeID.[Name] AS [LeadSourceType],
    MJUser_ClosedByUserID.[Name] AS [ClosedByUser],
    mjBizAppsOrdersOrderHeader_OrderID.[OrderNumber] AS [Order],
    MJArtifact_ProposalArtifactID.[Name] AS [ProposalArtifact]
FROM
    [${flyway:defaultSchema}].[Deal] AS d
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[Pipeline] AS mjBizAppsSalesPipeline_PipelineID
  ON
    [d].[PipelineID] = mjBizAppsSalesPipeline_PipelineID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[PipelineStage] AS mjBizAppsSalesPipelineStage_PipelineStageID
  ON
    [d].[PipelineStageID] = mjBizAppsSalesPipelineStage_PipelineStageID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[DealType] AS mjBizAppsSalesDealType_DealTypeID
  ON
    [d].[DealTypeID] = mjBizAppsSalesDealType_DealTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[DealStatusType] AS mjBizAppsSalesDealStatusType_DealStatusTypeID
  ON
    [d].[DealStatusTypeID] = mjBizAppsSalesDealStatusType_DealStatusTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[vwSalesAccounts] AS mjBizAppsSalesSalesAccount_AccountID
  ON
    [d].[AccountID] = mjBizAppsSalesSalesAccount_AccountID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[vwSalesContacts] AS mjBizAppsSalesSalesContact_PrimaryContactID
  ON
    [d].[PrimaryContactID] = mjBizAppsSalesSalesContact_PrimaryContactID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[vwSalesContacts] AS mjBizAppsSalesSalesContact_BillingContactID
  ON
    [d].[BillingContactID] = mjBizAppsSalesSalesContact_BillingContactID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[Company] AS MJCompany_CompanyID
  ON
    [d].[CompanyID] = MJCompany_CompanyID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[vwEmployees] AS MJEmployee_OwnerEmployeeID
  ON
    [d].[OwnerEmployeeID] = MJEmployee_OwnerEmployeeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[ForecastCategoryType] AS mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID
  ON
    [d].[ForecastCategoryTypeID] = mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[LossReason] AS mjBizAppsSalesLossReason_LossReasonID
  ON
    [d].[LossReasonID] = mjBizAppsSalesLossReason_LossReasonID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[LeadSourceType] AS mjBizAppsSalesLeadSourceType_LeadSourceTypeID
  ON
    [d].[LeadSourceTypeID] = mjBizAppsSalesLeadSourceType_LeadSourceTypeID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[User] AS MJUser_ClosedByUserID
  ON
    [d].[ClosedByUserID] = MJUser_ClosedByUserID.[ID]
LEFT OUTER JOIN
    [${mjSchema}_BizAppsOrders].[OrderHeader] AS mjBizAppsOrdersOrderHeader_OrderID
  ON
    [d].[OrderID] = mjBizAppsOrdersOrderHeader_OrderID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[Artifact] AS MJArtifact_ProposalArtifactID
  ON
    [d].[ProposalArtifactID] = MJArtifact_ProposalArtifactID.[ID]
GO
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDeals]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_UI]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_Integration]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDeals] TO [cdp_UI], [cdp_Developer], [cdp_Integration]';
END;

/* Refresh layered base view for MJ_BizApps_Sales: Deals after its inner view changed */
EXEC sp_refreshview '${flyway:defaultSchema}.vwDealsGenerated';
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDeals]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'EXEC sp_refreshview ''${flyway:defaultSchema}.vwDeals'';';
END

GO

/* Base View Permissions SQL for MJ_BizApps_Sales: Deals */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deals
-- Item: Permissions for vwDeals
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

IF OBJECT_ID('[${flyway:defaultSchema}].[vwDeals]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_UI]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_Integration]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDeals] TO [cdp_UI], [cdp_Developer], [cdp_Integration]';
END;


/* spCreate SQL for MJ_BizApps_Sales: Deals */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deals
-- Item: spCreateDeal
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR Deal
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDeal]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDeal];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDeal]
    @ID uniqueidentifier = NULL,
    @DealNumber_Clear bit = 0,
    @DealNumber nvarchar(50) = NULL,
    @Name nvarchar(500),
    @PipelineID uniqueidentifier,
    @PipelineStageID_Clear bit = 0,
    @PipelineStageID uniqueidentifier = NULL,
    @DealTypeID_Clear bit = 0,
    @DealTypeID uniqueidentifier = NULL,
    @DealStatusTypeID_Clear bit = 0,
    @DealStatusTypeID uniqueidentifier = NULL,
    @AccountID_Clear bit = 0,
    @AccountID uniqueidentifier = NULL,
    @PrimaryContactID_Clear bit = 0,
    @PrimaryContactID uniqueidentifier = NULL,
    @BillingContactID_Clear bit = 0,
    @BillingContactID uniqueidentifier = NULL,
    @CompanyID uniqueidentifier,
    @OwnerEmployeeID_Clear bit = 0,
    @OwnerEmployeeID uniqueidentifier = NULL,
    @Amount_Clear bit = 0,
    @Amount decimal(19, 4) = NULL,
    @AmountIsComputed bit = NULL,
    @AmountComputedAt_Clear bit = 0,
    @AmountComputedAt datetimeoffset = NULL,
    @AmountSourceHash_Clear bit = 0,
    @AmountSourceHash nvarchar(128) = NULL,
    @CurrencyID_Clear bit = 0,
    @CurrencyID uniqueidentifier = NULL,
    @MRR_Clear bit = 0,
    @MRR decimal(19, 4) = NULL,
    @ARR_Clear bit = 0,
    @ARR decimal(19, 4) = NULL,
    @TermMonths_Clear bit = 0,
    @TermMonths int = NULL,
    @EstimatedProjectWeeks_Clear bit = 0,
    @EstimatedProjectWeeks int = NULL,
    @ExecutionDate_Clear bit = 0,
    @ExecutionDate date = NULL,
    @StartDate_Clear bit = 0,
    @StartDate date = NULL,
    @ExpectedCloseDate_Clear bit = 0,
    @ExpectedCloseDate date = NULL,
    @ActualCloseDate_Clear bit = 0,
    @ActualCloseDate date = NULL,
    @Probability_Clear bit = 0,
    @Probability decimal(5, 2) = NULL,
    @ForecastCategoryTypeID_Clear bit = 0,
    @ForecastCategoryTypeID uniqueidentifier = NULL,
    @LossReasonID_Clear bit = 0,
    @LossReasonID uniqueidentifier = NULL,
    @LossNotes_Clear bit = 0,
    @LossNotes nvarchar(MAX) = NULL,
    @LeadSourceTypeID_Clear bit = 0,
    @LeadSourceTypeID uniqueidentifier = NULL,
    @CampaignID_Clear bit = 0,
    @CampaignID uniqueidentifier = NULL,
    @ContractID_Clear bit = 0,
    @ContractID uniqueidentifier = NULL,
    @RenewsContractID_Clear bit = 0,
    @RenewsContractID uniqueidentifier = NULL,
    @AutoRenew bit = NULL,
    @AnnualIncreasePctOverride_Clear bit = 0,
    @AnnualIncreasePctOverride decimal(5, 2) = NULL,
    @CancellationNoticeDaysOverride_Clear bit = 0,
    @CancellationNoticeDaysOverride int = NULL,
    @PaymentMethod_Clear bit = 0,
    @PaymentMethod nvarchar(50) = NULL,
    @StandardAgreementModified bit = NULL,
    @ContractVariances_Clear bit = 0,
    @ContractVariances nvarchar(MAX) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @NextStep_Clear bit = 0,
    @NextStep nvarchar(1000) = NULL,
    @NextStepDate_Clear bit = 0,
    @NextStepDate date = NULL,
    @ClosedAt_Clear bit = 0,
    @ClosedAt datetimeoffset = NULL,
    @ClosedByUserID_Clear bit = 0,
    @ClosedByUserID uniqueidentifier = NULL,
    @OrderID_Clear bit = 0,
    @OrderID uniqueidentifier = NULL,
    @PredictedWinProbability_Clear bit = 0,
    @PredictedWinProbability decimal(5, 4) = NULL,
    @PredictedWinRiskBand_Clear bit = 0,
    @PredictedWinRiskBand nvarchar(20) = NULL,
    @PredictedWinScoredAt_Clear bit = 0,
    @PredictedWinScoredAt datetimeoffset = NULL,
    @LeadSourceDetail_Clear bit = 0,
    @LeadSourceDetail nvarchar(500) = NULL,
    @CreationDate datetimeoffset = NULL,
    @ProposalArtifactID_Clear bit = 0,
    @ProposalArtifactID uniqueidentifier = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[Deal]
            (
                [ID],
                [DealNumber],
                [Name],
                [PipelineID],
                [PipelineStageID],
                [DealTypeID],
                [DealStatusTypeID],
                [AccountID],
                [PrimaryContactID],
                [BillingContactID],
                [CompanyID],
                [OwnerEmployeeID],
                [Amount],
                [AmountIsComputed],
                [AmountComputedAt],
                [AmountSourceHash],
                [CurrencyID],
                [MRR],
                [ARR],
                [TermMonths],
                [EstimatedProjectWeeks],
                [ExecutionDate],
                [StartDate],
                [ExpectedCloseDate],
                [ActualCloseDate],
                [Probability],
                [ForecastCategoryTypeID],
                [LossReasonID],
                [LossNotes],
                [LeadSourceTypeID],
                [CampaignID],
                [ContractID],
                [RenewsContractID],
                [AutoRenew],
                [AnnualIncreasePctOverride],
                [CancellationNoticeDaysOverride],
                [PaymentMethod],
                [StandardAgreementModified],
                [ContractVariances],
                [Description],
                [NextStep],
                [NextStepDate],
                [ClosedAt],
                [ClosedByUserID],
                [OrderID],
                [PredictedWinProbability],
                [PredictedWinRiskBand],
                [PredictedWinScoredAt],
                [LeadSourceDetail],
                [CreationDate],
                [ProposalArtifactID]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                CASE WHEN @DealNumber_Clear = 1 THEN NULL ELSE ISNULL(@DealNumber, NULL) END,
                @Name,
                @PipelineID,
                CASE WHEN @PipelineStageID_Clear = 1 THEN NULL ELSE ISNULL(@PipelineStageID, NULL) END,
                CASE WHEN @DealTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealTypeID, NULL) END,
                CASE WHEN @DealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealStatusTypeID, NULL) END,
                CASE WHEN @AccountID_Clear = 1 THEN NULL ELSE ISNULL(@AccountID, NULL) END,
                CASE WHEN @PrimaryContactID_Clear = 1 THEN NULL ELSE ISNULL(@PrimaryContactID, NULL) END,
                CASE WHEN @BillingContactID_Clear = 1 THEN NULL ELSE ISNULL(@BillingContactID, NULL) END,
                @CompanyID,
                CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, NULL) END,
                CASE WHEN @Amount_Clear = 1 THEN NULL ELSE ISNULL(@Amount, NULL) END,
                ISNULL(@AmountIsComputed, 0),
                CASE WHEN @AmountComputedAt_Clear = 1 THEN NULL ELSE ISNULL(@AmountComputedAt, NULL) END,
                CASE WHEN @AmountSourceHash_Clear = 1 THEN NULL ELSE ISNULL(@AmountSourceHash, NULL) END,
                CASE WHEN @CurrencyID_Clear = 1 THEN NULL ELSE ISNULL(@CurrencyID, NULL) END,
                CASE WHEN @MRR_Clear = 1 THEN NULL ELSE ISNULL(@MRR, NULL) END,
                CASE WHEN @ARR_Clear = 1 THEN NULL ELSE ISNULL(@ARR, NULL) END,
                CASE WHEN @TermMonths_Clear = 1 THEN NULL ELSE ISNULL(@TermMonths, NULL) END,
                CASE WHEN @EstimatedProjectWeeks_Clear = 1 THEN NULL ELSE ISNULL(@EstimatedProjectWeeks, NULL) END,
                CASE WHEN @ExecutionDate_Clear = 1 THEN NULL ELSE ISNULL(@ExecutionDate, NULL) END,
                CASE WHEN @StartDate_Clear = 1 THEN NULL ELSE ISNULL(@StartDate, NULL) END,
                CASE WHEN @ExpectedCloseDate_Clear = 1 THEN NULL ELSE ISNULL(@ExpectedCloseDate, NULL) END,
                CASE WHEN @ActualCloseDate_Clear = 1 THEN NULL ELSE ISNULL(@ActualCloseDate, NULL) END,
                CASE WHEN @Probability_Clear = 1 THEN NULL ELSE ISNULL(@Probability, NULL) END,
                CASE WHEN @ForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@ForecastCategoryTypeID, NULL) END,
                CASE WHEN @LossReasonID_Clear = 1 THEN NULL ELSE ISNULL(@LossReasonID, NULL) END,
                CASE WHEN @LossNotes_Clear = 1 THEN NULL ELSE ISNULL(@LossNotes, NULL) END,
                CASE WHEN @LeadSourceTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceTypeID, NULL) END,
                CASE WHEN @CampaignID_Clear = 1 THEN NULL ELSE ISNULL(@CampaignID, NULL) END,
                CASE WHEN @ContractID_Clear = 1 THEN NULL ELSE ISNULL(@ContractID, NULL) END,
                CASE WHEN @RenewsContractID_Clear = 1 THEN NULL ELSE ISNULL(@RenewsContractID, NULL) END,
                ISNULL(@AutoRenew, 0),
                CASE WHEN @AnnualIncreasePctOverride_Clear = 1 THEN NULL ELSE ISNULL(@AnnualIncreasePctOverride, NULL) END,
                CASE WHEN @CancellationNoticeDaysOverride_Clear = 1 THEN NULL ELSE ISNULL(@CancellationNoticeDaysOverride, NULL) END,
                CASE WHEN @PaymentMethod_Clear = 1 THEN NULL ELSE ISNULL(@PaymentMethod, 'ACH') END,
                ISNULL(@StandardAgreementModified, 0),
                CASE WHEN @ContractVariances_Clear = 1 THEN NULL ELSE ISNULL(@ContractVariances, NULL) END,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                CASE WHEN @NextStep_Clear = 1 THEN NULL ELSE ISNULL(@NextStep, NULL) END,
                CASE WHEN @NextStepDate_Clear = 1 THEN NULL ELSE ISNULL(@NextStepDate, NULL) END,
                CASE WHEN @ClosedAt_Clear = 1 THEN NULL ELSE ISNULL(@ClosedAt, NULL) END,
                CASE WHEN @ClosedByUserID_Clear = 1 THEN NULL ELSE ISNULL(@ClosedByUserID, NULL) END,
                CASE WHEN @OrderID_Clear = 1 THEN NULL ELSE ISNULL(@OrderID, NULL) END,
                CASE WHEN @PredictedWinProbability_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinProbability, NULL) END,
                CASE WHEN @PredictedWinRiskBand_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinRiskBand, NULL) END,
                CASE WHEN @PredictedWinScoredAt_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinScoredAt, NULL) END,
                CASE WHEN @LeadSourceDetail_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceDetail, NULL) END,
                ISNULL(@CreationDate, getutcdate()),
                CASE WHEN @ProposalArtifactID_Clear = 1 THEN NULL ELSE ISNULL(@ProposalArtifactID, NULL) END
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[Deal]
            (
                [DealNumber],
                [Name],
                [PipelineID],
                [PipelineStageID],
                [DealTypeID],
                [DealStatusTypeID],
                [AccountID],
                [PrimaryContactID],
                [BillingContactID],
                [CompanyID],
                [OwnerEmployeeID],
                [Amount],
                [AmountIsComputed],
                [AmountComputedAt],
                [AmountSourceHash],
                [CurrencyID],
                [MRR],
                [ARR],
                [TermMonths],
                [EstimatedProjectWeeks],
                [ExecutionDate],
                [StartDate],
                [ExpectedCloseDate],
                [ActualCloseDate],
                [Probability],
                [ForecastCategoryTypeID],
                [LossReasonID],
                [LossNotes],
                [LeadSourceTypeID],
                [CampaignID],
                [ContractID],
                [RenewsContractID],
                [AutoRenew],
                [AnnualIncreasePctOverride],
                [CancellationNoticeDaysOverride],
                [PaymentMethod],
                [StandardAgreementModified],
                [ContractVariances],
                [Description],
                [NextStep],
                [NextStepDate],
                [ClosedAt],
                [ClosedByUserID],
                [OrderID],
                [PredictedWinProbability],
                [PredictedWinRiskBand],
                [PredictedWinScoredAt],
                [LeadSourceDetail],
                [CreationDate],
                [ProposalArtifactID]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                CASE WHEN @DealNumber_Clear = 1 THEN NULL ELSE ISNULL(@DealNumber, NULL) END,
                @Name,
                @PipelineID,
                CASE WHEN @PipelineStageID_Clear = 1 THEN NULL ELSE ISNULL(@PipelineStageID, NULL) END,
                CASE WHEN @DealTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealTypeID, NULL) END,
                CASE WHEN @DealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealStatusTypeID, NULL) END,
                CASE WHEN @AccountID_Clear = 1 THEN NULL ELSE ISNULL(@AccountID, NULL) END,
                CASE WHEN @PrimaryContactID_Clear = 1 THEN NULL ELSE ISNULL(@PrimaryContactID, NULL) END,
                CASE WHEN @BillingContactID_Clear = 1 THEN NULL ELSE ISNULL(@BillingContactID, NULL) END,
                @CompanyID,
                CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, NULL) END,
                CASE WHEN @Amount_Clear = 1 THEN NULL ELSE ISNULL(@Amount, NULL) END,
                ISNULL(@AmountIsComputed, 0),
                CASE WHEN @AmountComputedAt_Clear = 1 THEN NULL ELSE ISNULL(@AmountComputedAt, NULL) END,
                CASE WHEN @AmountSourceHash_Clear = 1 THEN NULL ELSE ISNULL(@AmountSourceHash, NULL) END,
                CASE WHEN @CurrencyID_Clear = 1 THEN NULL ELSE ISNULL(@CurrencyID, NULL) END,
                CASE WHEN @MRR_Clear = 1 THEN NULL ELSE ISNULL(@MRR, NULL) END,
                CASE WHEN @ARR_Clear = 1 THEN NULL ELSE ISNULL(@ARR, NULL) END,
                CASE WHEN @TermMonths_Clear = 1 THEN NULL ELSE ISNULL(@TermMonths, NULL) END,
                CASE WHEN @EstimatedProjectWeeks_Clear = 1 THEN NULL ELSE ISNULL(@EstimatedProjectWeeks, NULL) END,
                CASE WHEN @ExecutionDate_Clear = 1 THEN NULL ELSE ISNULL(@ExecutionDate, NULL) END,
                CASE WHEN @StartDate_Clear = 1 THEN NULL ELSE ISNULL(@StartDate, NULL) END,
                CASE WHEN @ExpectedCloseDate_Clear = 1 THEN NULL ELSE ISNULL(@ExpectedCloseDate, NULL) END,
                CASE WHEN @ActualCloseDate_Clear = 1 THEN NULL ELSE ISNULL(@ActualCloseDate, NULL) END,
                CASE WHEN @Probability_Clear = 1 THEN NULL ELSE ISNULL(@Probability, NULL) END,
                CASE WHEN @ForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@ForecastCategoryTypeID, NULL) END,
                CASE WHEN @LossReasonID_Clear = 1 THEN NULL ELSE ISNULL(@LossReasonID, NULL) END,
                CASE WHEN @LossNotes_Clear = 1 THEN NULL ELSE ISNULL(@LossNotes, NULL) END,
                CASE WHEN @LeadSourceTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceTypeID, NULL) END,
                CASE WHEN @CampaignID_Clear = 1 THEN NULL ELSE ISNULL(@CampaignID, NULL) END,
                CASE WHEN @ContractID_Clear = 1 THEN NULL ELSE ISNULL(@ContractID, NULL) END,
                CASE WHEN @RenewsContractID_Clear = 1 THEN NULL ELSE ISNULL(@RenewsContractID, NULL) END,
                ISNULL(@AutoRenew, 0),
                CASE WHEN @AnnualIncreasePctOverride_Clear = 1 THEN NULL ELSE ISNULL(@AnnualIncreasePctOverride, NULL) END,
                CASE WHEN @CancellationNoticeDaysOverride_Clear = 1 THEN NULL ELSE ISNULL(@CancellationNoticeDaysOverride, NULL) END,
                CASE WHEN @PaymentMethod_Clear = 1 THEN NULL ELSE ISNULL(@PaymentMethod, 'ACH') END,
                ISNULL(@StandardAgreementModified, 0),
                CASE WHEN @ContractVariances_Clear = 1 THEN NULL ELSE ISNULL(@ContractVariances, NULL) END,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                CASE WHEN @NextStep_Clear = 1 THEN NULL ELSE ISNULL(@NextStep, NULL) END,
                CASE WHEN @NextStepDate_Clear = 1 THEN NULL ELSE ISNULL(@NextStepDate, NULL) END,
                CASE WHEN @ClosedAt_Clear = 1 THEN NULL ELSE ISNULL(@ClosedAt, NULL) END,
                CASE WHEN @ClosedByUserID_Clear = 1 THEN NULL ELSE ISNULL(@ClosedByUserID, NULL) END,
                CASE WHEN @OrderID_Clear = 1 THEN NULL ELSE ISNULL(@OrderID, NULL) END,
                CASE WHEN @PredictedWinProbability_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinProbability, NULL) END,
                CASE WHEN @PredictedWinRiskBand_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinRiskBand, NULL) END,
                CASE WHEN @PredictedWinScoredAt_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinScoredAt, NULL) END,
                CASE WHEN @LeadSourceDetail_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceDetail, NULL) END,
                ISNULL(@CreationDate, getutcdate()),
                CASE WHEN @ProposalArtifactID_Clear = 1 THEN NULL ELSE ISNULL(@ProposalArtifactID, NULL) END
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    SELECT * FROM [${flyway:defaultSchema}].[vwDeals] WHERE [ID] = (SELECT [ID] FROM @InsertedRow)
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deals */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] TO [cdp_Developer], [cdp_Integration];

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
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDeal]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDeal];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDeal]
    @ID uniqueidentifier,
    @DealNumber_Clear bit = 0,
    @DealNumber nvarchar(50) = NULL,
    @Name nvarchar(500) = NULL,
    @PipelineID uniqueidentifier = NULL,
    @PipelineStageID_Clear bit = 0,
    @PipelineStageID uniqueidentifier = NULL,
    @DealTypeID_Clear bit = 0,
    @DealTypeID uniqueidentifier = NULL,
    @DealStatusTypeID_Clear bit = 0,
    @DealStatusTypeID uniqueidentifier = NULL,
    @AccountID_Clear bit = 0,
    @AccountID uniqueidentifier = NULL,
    @PrimaryContactID_Clear bit = 0,
    @PrimaryContactID uniqueidentifier = NULL,
    @BillingContactID_Clear bit = 0,
    @BillingContactID uniqueidentifier = NULL,
    @CompanyID uniqueidentifier = NULL,
    @OwnerEmployeeID_Clear bit = 0,
    @OwnerEmployeeID uniqueidentifier = NULL,
    @Amount_Clear bit = 0,
    @Amount decimal(19, 4) = NULL,
    @AmountIsComputed bit = NULL,
    @AmountComputedAt_Clear bit = 0,
    @AmountComputedAt datetimeoffset = NULL,
    @AmountSourceHash_Clear bit = 0,
    @AmountSourceHash nvarchar(128) = NULL,
    @CurrencyID_Clear bit = 0,
    @CurrencyID uniqueidentifier = NULL,
    @MRR_Clear bit = 0,
    @MRR decimal(19, 4) = NULL,
    @ARR_Clear bit = 0,
    @ARR decimal(19, 4) = NULL,
    @TermMonths_Clear bit = 0,
    @TermMonths int = NULL,
    @EstimatedProjectWeeks_Clear bit = 0,
    @EstimatedProjectWeeks int = NULL,
    @ExecutionDate_Clear bit = 0,
    @ExecutionDate date = NULL,
    @StartDate_Clear bit = 0,
    @StartDate date = NULL,
    @ExpectedCloseDate_Clear bit = 0,
    @ExpectedCloseDate date = NULL,
    @ActualCloseDate_Clear bit = 0,
    @ActualCloseDate date = NULL,
    @Probability_Clear bit = 0,
    @Probability decimal(5, 2) = NULL,
    @ForecastCategoryTypeID_Clear bit = 0,
    @ForecastCategoryTypeID uniqueidentifier = NULL,
    @LossReasonID_Clear bit = 0,
    @LossReasonID uniqueidentifier = NULL,
    @LossNotes_Clear bit = 0,
    @LossNotes nvarchar(MAX) = NULL,
    @LeadSourceTypeID_Clear bit = 0,
    @LeadSourceTypeID uniqueidentifier = NULL,
    @CampaignID_Clear bit = 0,
    @CampaignID uniqueidentifier = NULL,
    @ContractID_Clear bit = 0,
    @ContractID uniqueidentifier = NULL,
    @RenewsContractID_Clear bit = 0,
    @RenewsContractID uniqueidentifier = NULL,
    @AutoRenew bit = NULL,
    @AnnualIncreasePctOverride_Clear bit = 0,
    @AnnualIncreasePctOverride decimal(5, 2) = NULL,
    @CancellationNoticeDaysOverride_Clear bit = 0,
    @CancellationNoticeDaysOverride int = NULL,
    @PaymentMethod_Clear bit = 0,
    @PaymentMethod nvarchar(50) = NULL,
    @StandardAgreementModified bit = NULL,
    @ContractVariances_Clear bit = 0,
    @ContractVariances nvarchar(MAX) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @NextStep_Clear bit = 0,
    @NextStep nvarchar(1000) = NULL,
    @NextStepDate_Clear bit = 0,
    @NextStepDate date = NULL,
    @ClosedAt_Clear bit = 0,
    @ClosedAt datetimeoffset = NULL,
    @ClosedByUserID_Clear bit = 0,
    @ClosedByUserID uniqueidentifier = NULL,
    @OrderID_Clear bit = 0,
    @OrderID uniqueidentifier = NULL,
    @PredictedWinProbability_Clear bit = 0,
    @PredictedWinProbability decimal(5, 4) = NULL,
    @PredictedWinRiskBand_Clear bit = 0,
    @PredictedWinRiskBand nvarchar(20) = NULL,
    @PredictedWinScoredAt_Clear bit = 0,
    @PredictedWinScoredAt datetimeoffset = NULL,
    @LeadSourceDetail_Clear bit = 0,
    @LeadSourceDetail nvarchar(500) = NULL,
    @CreationDate datetimeoffset = NULL,
    @ProposalArtifactID_Clear bit = 0,
    @ProposalArtifactID uniqueidentifier = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[Deal]
    SET
        [DealNumber] = CASE WHEN @DealNumber_Clear = 1 THEN NULL ELSE ISNULL(@DealNumber, [DealNumber]) END,
        [Name] = ISNULL(@Name, [Name]),
        [PipelineID] = ISNULL(@PipelineID, [PipelineID]),
        [PipelineStageID] = CASE WHEN @PipelineStageID_Clear = 1 THEN NULL ELSE ISNULL(@PipelineStageID, [PipelineStageID]) END,
        [DealTypeID] = CASE WHEN @DealTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealTypeID, [DealTypeID]) END,
        [DealStatusTypeID] = CASE WHEN @DealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealStatusTypeID, [DealStatusTypeID]) END,
        [AccountID] = CASE WHEN @AccountID_Clear = 1 THEN NULL ELSE ISNULL(@AccountID, [AccountID]) END,
        [PrimaryContactID] = CASE WHEN @PrimaryContactID_Clear = 1 THEN NULL ELSE ISNULL(@PrimaryContactID, [PrimaryContactID]) END,
        [BillingContactID] = CASE WHEN @BillingContactID_Clear = 1 THEN NULL ELSE ISNULL(@BillingContactID, [BillingContactID]) END,
        [CompanyID] = ISNULL(@CompanyID, [CompanyID]),
        [OwnerEmployeeID] = CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, [OwnerEmployeeID]) END,
        [Amount] = CASE WHEN @Amount_Clear = 1 THEN NULL ELSE ISNULL(@Amount, [Amount]) END,
        [AmountIsComputed] = ISNULL(@AmountIsComputed, [AmountIsComputed]),
        [AmountComputedAt] = CASE WHEN @AmountComputedAt_Clear = 1 THEN NULL ELSE ISNULL(@AmountComputedAt, [AmountComputedAt]) END,
        [AmountSourceHash] = CASE WHEN @AmountSourceHash_Clear = 1 THEN NULL ELSE ISNULL(@AmountSourceHash, [AmountSourceHash]) END,
        [CurrencyID] = CASE WHEN @CurrencyID_Clear = 1 THEN NULL ELSE ISNULL(@CurrencyID, [CurrencyID]) END,
        [MRR] = CASE WHEN @MRR_Clear = 1 THEN NULL ELSE ISNULL(@MRR, [MRR]) END,
        [ARR] = CASE WHEN @ARR_Clear = 1 THEN NULL ELSE ISNULL(@ARR, [ARR]) END,
        [TermMonths] = CASE WHEN @TermMonths_Clear = 1 THEN NULL ELSE ISNULL(@TermMonths, [TermMonths]) END,
        [EstimatedProjectWeeks] = CASE WHEN @EstimatedProjectWeeks_Clear = 1 THEN NULL ELSE ISNULL(@EstimatedProjectWeeks, [EstimatedProjectWeeks]) END,
        [ExecutionDate] = CASE WHEN @ExecutionDate_Clear = 1 THEN NULL ELSE ISNULL(@ExecutionDate, [ExecutionDate]) END,
        [StartDate] = CASE WHEN @StartDate_Clear = 1 THEN NULL ELSE ISNULL(@StartDate, [StartDate]) END,
        [ExpectedCloseDate] = CASE WHEN @ExpectedCloseDate_Clear = 1 THEN NULL ELSE ISNULL(@ExpectedCloseDate, [ExpectedCloseDate]) END,
        [ActualCloseDate] = CASE WHEN @ActualCloseDate_Clear = 1 THEN NULL ELSE ISNULL(@ActualCloseDate, [ActualCloseDate]) END,
        [Probability] = CASE WHEN @Probability_Clear = 1 THEN NULL ELSE ISNULL(@Probability, [Probability]) END,
        [ForecastCategoryTypeID] = CASE WHEN @ForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@ForecastCategoryTypeID, [ForecastCategoryTypeID]) END,
        [LossReasonID] = CASE WHEN @LossReasonID_Clear = 1 THEN NULL ELSE ISNULL(@LossReasonID, [LossReasonID]) END,
        [LossNotes] = CASE WHEN @LossNotes_Clear = 1 THEN NULL ELSE ISNULL(@LossNotes, [LossNotes]) END,
        [LeadSourceTypeID] = CASE WHEN @LeadSourceTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceTypeID, [LeadSourceTypeID]) END,
        [CampaignID] = CASE WHEN @CampaignID_Clear = 1 THEN NULL ELSE ISNULL(@CampaignID, [CampaignID]) END,
        [ContractID] = CASE WHEN @ContractID_Clear = 1 THEN NULL ELSE ISNULL(@ContractID, [ContractID]) END,
        [RenewsContractID] = CASE WHEN @RenewsContractID_Clear = 1 THEN NULL ELSE ISNULL(@RenewsContractID, [RenewsContractID]) END,
        [AutoRenew] = ISNULL(@AutoRenew, [AutoRenew]),
        [AnnualIncreasePctOverride] = CASE WHEN @AnnualIncreasePctOverride_Clear = 1 THEN NULL ELSE ISNULL(@AnnualIncreasePctOverride, [AnnualIncreasePctOverride]) END,
        [CancellationNoticeDaysOverride] = CASE WHEN @CancellationNoticeDaysOverride_Clear = 1 THEN NULL ELSE ISNULL(@CancellationNoticeDaysOverride, [CancellationNoticeDaysOverride]) END,
        [PaymentMethod] = CASE WHEN @PaymentMethod_Clear = 1 THEN NULL ELSE ISNULL(@PaymentMethod, [PaymentMethod]) END,
        [StandardAgreementModified] = ISNULL(@StandardAgreementModified, [StandardAgreementModified]),
        [ContractVariances] = CASE WHEN @ContractVariances_Clear = 1 THEN NULL ELSE ISNULL(@ContractVariances, [ContractVariances]) END,
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [NextStep] = CASE WHEN @NextStep_Clear = 1 THEN NULL ELSE ISNULL(@NextStep, [NextStep]) END,
        [NextStepDate] = CASE WHEN @NextStepDate_Clear = 1 THEN NULL ELSE ISNULL(@NextStepDate, [NextStepDate]) END,
        [ClosedAt] = CASE WHEN @ClosedAt_Clear = 1 THEN NULL ELSE ISNULL(@ClosedAt, [ClosedAt]) END,
        [ClosedByUserID] = CASE WHEN @ClosedByUserID_Clear = 1 THEN NULL ELSE ISNULL(@ClosedByUserID, [ClosedByUserID]) END,
        [OrderID] = CASE WHEN @OrderID_Clear = 1 THEN NULL ELSE ISNULL(@OrderID, [OrderID]) END,
        [PredictedWinProbability] = CASE WHEN @PredictedWinProbability_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinProbability, [PredictedWinProbability]) END,
        [PredictedWinRiskBand] = CASE WHEN @PredictedWinRiskBand_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinRiskBand, [PredictedWinRiskBand]) END,
        [PredictedWinScoredAt] = CASE WHEN @PredictedWinScoredAt_Clear = 1 THEN NULL ELSE ISNULL(@PredictedWinScoredAt, [PredictedWinScoredAt]) END,
        [LeadSourceDetail] = CASE WHEN @LeadSourceDetail_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceDetail, [LeadSourceDetail]) END,
        [CreationDate] = ISNULL(@CreationDate, [CreationDate]),
        [ProposalArtifactID] = CASE WHEN @ProposalArtifactID_Clear = 1 THEN NULL ELSE ISNULL(@ProposalArtifactID, [ProposalArtifactID]) END,
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDeals] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDeals]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDeal] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDeal] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDeal] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the Deal table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDeal]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDeal];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDeal
ON [${flyway:defaultSchema}].[Deal]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[Deal]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[Deal] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deals */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDeal] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDeal] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDeal] TO [cdp_Developer], [cdp_Integration];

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
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteDeal]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteDeal];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteDeal]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[Deal]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDeal] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDeal] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDeal] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Deals */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDeal] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDeal] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDeal] TO [cdp_Developer], [cdp_Integration];

/* SQL text to insert 1 new entity field(s) */

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '3c7c0de4-301f-40bc-a87b-cd829227d39b' OR (EntityID = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND Name = 'ProposalArtifact')) BEGIN
         INSERT INTO [${mjSchema}].[EntityField]
         (
            [ID],
            [EntityID],
            [Sequence],
            [Name],
            [DisplayName],
            [Description],
            [Type],
            [Length],
            [Precision],
            [Scale],
            [AllowsNull],
            [DefaultValue],
            [AutoIncrement],
            [AllowUpdateAPI],
            [IsVirtual],
            [IsComputed],
            [RelatedEntityID],
            [RelatedEntityFieldName],
            [IsNameField],
            [IncludeInUserSearchAPI],
            [IncludeRelatedEntityNameFieldInBaseView],
            [DefaultInView],
            [IsPrimaryKey],
            [IsUnique],
            [RelatedEntityDisplayType],
            [__mj_CreatedAt],
            [__mj_UpdatedAt]
         )
         VALUES
         (
            '3c7c0de4-301f-40bc-a87b-cd829227d39b',
            '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', -- Entity: MJ_BizApps_Sales: Deals
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'),
            'ProposalArtifact',
            'Proposal Artifact',
            NULL,
            'nvarchar',
            510,
            0,
            0,
            1,
            NULL,
            0,
            0,
            1,
            0,
            NULL,
            NULL,
            0,
            0,
            0,
            0,
            0,
            0,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

/* Refresh custom base views for modified entities so schema changes are picked up */
EXEC sp_refreshview '${flyway:defaultSchema}.vwDealsGenerated';
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDeals]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'EXEC sp_refreshview ''${flyway:defaultSchema}.vwDeals'';';
END
GO

-- =============================================================================
-- BizApps Sales v6.36.x — Record Access Slice 6A: Declarative Policies,
-- Tier-1 Projection Triggers, Native RLS Filters, Atomic Backfill & Flip
-- =============================================================================
-- Plan: plans/mj-core-record-access-framework.md (Sections 5.2, 6.1, 7 Slice 6)
--
-- Scope:
--   1. Least-privilege SELECT grants for [mj_rls_trigger_exec] on Sales source tables.
--   2. Consolidated Tier-1 projection triggers maintaining [${mjSchema}].[RecordAccessGrant]:
--        - Deal (Owner -> Deal; TeamJoin -> SalesAccount, SalesContact)
--        - DealTeamMember (Active Employee & Person TeamJoin -> Deal)
--        - SalesAccount (Owner -> SalesAccount)
--        - SalesContact (Owner -> SalesContact)
--        - ForecastSnapshot (Owner -> ForecastSnapshot; Company when OwnerEmployeeID IS NULL)
--   3. Idempotent upsert of MJ: Entity Access Policies, MJ: Row Level Security Filters
--      (Native / Native dual-dialect), and UI / Sales User EntityPermission bindings.
--   4. Atomic backfill of [${mjSchema}].[RecordAccessGrant] BEFORE flipping
--      [${mjSchema}].[Entity].[RecordAccessModel] = N'RecordGrant' for all 8 scoped
--      Sales entities inside a single transaction.
-- =============================================================================

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- -----------------------------------------------------------------------------
-- 1. Least-privilege SELECT grants for [mj_rls_trigger_exec] on source tables
-- -----------------------------------------------------------------------------
GRANT SELECT ON [${flyway:defaultSchema}].[Deal] TO [mj_rls_trigger_exec];
GRANT SELECT ON [${flyway:defaultSchema}].[DealTeamMember] TO [mj_rls_trigger_exec];
GRANT SELECT ON [${flyway:defaultSchema}].[SalesAccount] TO [mj_rls_trigger_exec];
GRANT SELECT ON [${flyway:defaultSchema}].[SalesContact] TO [mj_rls_trigger_exec];
GRANT SELECT ON [${flyway:defaultSchema}].[ForecastSnapshot] TO [mj_rls_trigger_exec];
GO

-- -----------------------------------------------------------------------------
-- 2a. Trigger: Deal -> RecordAccessGrant (Owner + Account/Contact TeamJoin)
-- -----------------------------------------------------------------------------
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER TRIGGER [${flyway:defaultSchema}].[trgDeal_ProjectEntityAccessPolicy]
ON [${flyway:defaultSchema}].[Deal]
WITH EXECUTE AS N'mj_rls_trigger_exec'
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        IF NOT (UPDATE([ID]) OR UPDATE([OwnerEmployeeID]) OR UPDATE([AccountID]) OR UPDATE([PrimaryContactID]))
            RETURN;
    END;

    DECLARE @AffectedKeys TABLE (SourceKey NVARCHAR(250) NOT NULL PRIMARY KEY);

    INSERT INTO @AffectedKeys (SourceKey)
    SELECT DISTINCT LOWER(CONVERT(NVARCHAR(36), src.[ID]))
    FROM (
        SELECT [ID] FROM deleted
        UNION ALL
        SELECT [ID] FROM inserted
    ) AS src;

    DELETE rag
    FROM [${mjSchema}].[RecordAccessGrant] AS rag
    INNER JOIN @AffectedKeys AS ak
        ON rag.[SourceRecordKey] = ak.SourceKey
    WHERE rag.[SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'
      AND rag.[SourceKind] IN (N'Owner', N'Team');

    IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO [${mjSchema}].[RecordAccessGrant]
            ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
             [CanRead], [CanUpdate], [CanDelete], [CanShare],
             [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
             [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
        SELECT
            u.[EntityID],
            u.[RecordUUID],
            u.[RecordKey],
            u.[PrincipalType],
            u.[PrincipalID],
            CAST(MAX(CAST(u.[CanRead] AS TINYINT)) AS BIT),
            CAST(MAX(CAST(u.[CanUpdate] AS TINYINT)) AS BIT),
            CAST(MAX(CAST(u.[CanDelete] AS TINYINT)) AS BIT),
            CAST(MAX(CAST(u.[CanShare] AS TINYINT)) AS BIT),
            CAST(MAX(u.[MaxVisibilityTier]) AS TINYINT),
            CAST(MAX(CAST(u.[InheritUpHierarchy] AS TINYINT)) AS BIT),
            CAST(MAX(CAST(u.[PropagatesToLinked] AS TINYINT)) AS BIT),
            u.[SourceKind],
            u.[SourceEntityID],
            u.[SourceRecordKey],
            MAX(u.[ExpiresAt])
        FROM (
            SELECT
                CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER) AS [EntityID],
                i.[ID] AS [RecordUUID],
                LOWER(CONVERT(NVARCHAR(36), i.[ID])) AS [RecordKey],
                CAST(N'Employee' AS NVARCHAR(50)) AS [PrincipalType],
                i.[OwnerEmployeeID] AS [PrincipalID],
                CAST(1 AS BIT) AS [CanRead],
                CAST(1 AS BIT) AS [CanUpdate],
                CAST(1 AS BIT) AS [CanDelete],
                CAST(1 AS BIT) AS [CanShare],
                CAST(0 AS TINYINT) AS [MaxVisibilityTier],
                CAST(1 AS BIT) AS [InheritUpHierarchy],
                CAST(1 AS BIT) AS [PropagatesToLinked],
                CAST(N'Owner' AS NVARCHAR(30)) AS [SourceKind],
                CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER) AS [SourceEntityID],
                LOWER(CONVERT(NVARCHAR(36), i.[ID])) AS [SourceRecordKey],
                CAST(NULL AS DATETIMEOFFSET(7)) AS [ExpiresAt]
            FROM inserted AS i
            WHERE i.[OwnerEmployeeID] IS NOT NULL

            UNION ALL

            SELECT
                CAST('15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AS UNIQUEIDENTIFIER),
                i.[AccountID],
                LOWER(CONVERT(NVARCHAR(36), i.[AccountID])),
                CAST(N'Employee' AS NVARCHAR(50)),
                i.[OwnerEmployeeID],
                CAST(1 AS BIT),
                CAST(0 AS BIT),
                CAST(0 AS BIT),
                CAST(0 AS BIT),
                CAST(1 AS TINYINT),
                CAST(1 AS BIT),
                CAST(0 AS BIT),
                CAST(N'Team' AS NVARCHAR(30)),
                CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER),
                LOWER(CONVERT(NVARCHAR(36), i.[ID])),
                CAST(NULL AS DATETIMEOFFSET(7))
            FROM inserted AS i
            WHERE i.[AccountID] IS NOT NULL
              AND i.[OwnerEmployeeID] IS NOT NULL

            UNION ALL

            SELECT
                CAST('530174B2-654E-4E14-BF28-3EF29AC9833D' AS UNIQUEIDENTIFIER),
                i.[PrimaryContactID],
                LOWER(CONVERT(NVARCHAR(36), i.[PrimaryContactID])),
                CAST(N'Employee' AS NVARCHAR(50)),
                i.[OwnerEmployeeID],
                CAST(1 AS BIT),
                CAST(0 AS BIT),
                CAST(0 AS BIT),
                CAST(0 AS BIT),
                CAST(1 AS TINYINT),
                CAST(1 AS BIT),
                CAST(0 AS BIT),
                CAST(N'Team' AS NVARCHAR(30)),
                CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER),
                LOWER(CONVERT(NVARCHAR(36), i.[ID])),
                CAST(NULL AS DATETIMEOFFSET(7))
            FROM inserted AS i
            WHERE i.[PrimaryContactID] IS NOT NULL
              AND i.[OwnerEmployeeID] IS NOT NULL
        ) AS u
        GROUP BY u.[EntityID], u.[RecordUUID], u.[RecordKey], u.[PrincipalType], u.[PrincipalID], u.[SourceKind], u.[SourceEntityID], u.[SourceRecordKey];
    END;
END;
GO

-- -----------------------------------------------------------------------------
-- 2b. Trigger: DealTeamMember -> RecordAccessGrant (Active Employee & Person)
-- -----------------------------------------------------------------------------
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER TRIGGER [${flyway:defaultSchema}].[trgDealTeamMember_ProjectEntityAccessPolicy]
ON [${flyway:defaultSchema}].[DealTeamMember]
WITH EXECUTE AS N'mj_rls_trigger_exec'
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        IF NOT (UPDATE([ID]) OR UPDATE([DealID]) OR UPDATE([EmployeeID]) OR UPDATE([PersonID]) OR UPDATE([IsActive]))
            RETURN;
    END;

    DECLARE @AffectedKeys TABLE (SourceKey NVARCHAR(250) NOT NULL PRIMARY KEY);

    INSERT INTO @AffectedKeys (SourceKey)
    SELECT DISTINCT LOWER(CONVERT(NVARCHAR(36), src.[ID]))
    FROM (
        SELECT [ID] FROM deleted
        UNION ALL
        SELECT [ID] FROM inserted
    ) AS src;

    DELETE rag
    FROM [${mjSchema}].[RecordAccessGrant] AS rag
    INNER JOIN @AffectedKeys AS ak
        ON rag.[SourceRecordKey] = ak.SourceKey
    WHERE rag.[SourceEntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616'
      AND rag.[SourceKind] = N'Team';

    IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO [${mjSchema}].[RecordAccessGrant]
            ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
             [CanRead], [CanUpdate], [CanDelete], [CanShare],
             [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
             [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
        SELECT
            u.[EntityID],
            u.[RecordUUID],
            u.[RecordKey],
            u.[PrincipalType],
            u.[PrincipalID],
            CAST(MAX(CAST(u.[CanRead] AS TINYINT)) AS BIT),
            CAST(MAX(CAST(u.[CanUpdate] AS TINYINT)) AS BIT),
            CAST(MAX(CAST(u.[CanDelete] AS TINYINT)) AS BIT),
            CAST(MAX(CAST(u.[CanShare] AS TINYINT)) AS BIT),
            CAST(MAX(u.[MaxVisibilityTier]) AS TINYINT),
            CAST(MAX(CAST(u.[InheritUpHierarchy] AS TINYINT)) AS BIT),
            CAST(MAX(CAST(u.[PropagatesToLinked] AS TINYINT)) AS BIT),
            u.[SourceKind],
            u.[SourceEntityID],
            u.[SourceRecordKey],
            MAX(u.[ExpiresAt])
        FROM (
            SELECT
                CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER) AS [EntityID],
                i.[DealID] AS [RecordUUID],
                LOWER(CONVERT(NVARCHAR(36), i.[DealID])) AS [RecordKey],
                CAST(N'Employee' AS NVARCHAR(50)) AS [PrincipalType],
                i.[EmployeeID] AS [PrincipalID],
                CAST(1 AS BIT) AS [CanRead],
                CAST(1 AS BIT) AS [CanUpdate],
                CAST(0 AS BIT) AS [CanDelete],
                CAST(0 AS BIT) AS [CanShare],
                CAST(1 AS TINYINT) AS [MaxVisibilityTier],
                CAST(1 AS BIT) AS [InheritUpHierarchy],
                CAST(1 AS BIT) AS [PropagatesToLinked],
                CAST(N'Team' AS NVARCHAR(30)) AS [SourceKind],
                CAST('A5BC9EE5-4C4E-408B-BB07-3C718227B616' AS UNIQUEIDENTIFIER) AS [SourceEntityID],
                LOWER(CONVERT(NVARCHAR(36), i.[ID])) AS [SourceRecordKey],
                CAST(NULL AS DATETIMEOFFSET(7)) AS [ExpiresAt]
            FROM inserted AS i
            WHERE i.[IsActive] = 1
              AND i.[DealID] IS NOT NULL
              AND i.[EmployeeID] IS NOT NULL

            UNION ALL

            SELECT
                CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER),
                i.[DealID],
                LOWER(CONVERT(NVARCHAR(36), i.[DealID])),
                CAST(N'Person' AS NVARCHAR(50)),
                i.[PersonID],
                CAST(1 AS BIT),
                CAST(1 AS BIT),
                CAST(0 AS BIT),
                CAST(0 AS BIT),
                CAST(1 AS TINYINT),
                CAST(1 AS BIT),
                CAST(1 AS BIT),
                CAST(N'Team' AS NVARCHAR(30)),
                CAST('A5BC9EE5-4C4E-408B-BB07-3C718227B616' AS UNIQUEIDENTIFIER),
                LOWER(CONVERT(NVARCHAR(36), i.[ID])),
                CAST(NULL AS DATETIMEOFFSET(7))
            FROM inserted AS i
            WHERE i.[IsActive] = 1
              AND i.[DealID] IS NOT NULL
              AND i.[PersonID] IS NOT NULL
        ) AS u
        GROUP BY u.[EntityID], u.[RecordUUID], u.[RecordKey], u.[PrincipalType], u.[PrincipalID], u.[SourceKind], u.[SourceEntityID], u.[SourceRecordKey];
    END;
END;
GO

-- -----------------------------------------------------------------------------
-- 2c. Trigger: SalesAccount -> RecordAccessGrant (Owner)
-- -----------------------------------------------------------------------------
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER TRIGGER [${flyway:defaultSchema}].[trgSalesAccount_ProjectEntityAccessPolicy]
ON [${flyway:defaultSchema}].[SalesAccount]
WITH EXECUTE AS N'mj_rls_trigger_exec'
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        IF NOT (UPDATE([ID]) OR UPDATE([OwnerEmployeeID]))
            RETURN;
    END;

    DECLARE @AffectedKeys TABLE (SourceKey NVARCHAR(250) NOT NULL PRIMARY KEY);

    INSERT INTO @AffectedKeys (SourceKey)
    SELECT DISTINCT LOWER(CONVERT(NVARCHAR(36), src.[ID]))
    FROM (
        SELECT [ID] FROM deleted
        UNION ALL
        SELECT [ID] FROM inserted
    ) AS src;

    DELETE rag
    FROM [${mjSchema}].[RecordAccessGrant] AS rag
    INNER JOIN @AffectedKeys AS ak
        ON rag.[SourceRecordKey] = ak.SourceKey
    WHERE rag.[SourceEntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'
      AND rag.[SourceKind] = N'Owner';

    IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO [${mjSchema}].[RecordAccessGrant]
            ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
             [CanRead], [CanUpdate], [CanDelete], [CanShare],
             [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
             [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
        SELECT
            CAST('15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AS UNIQUEIDENTIFIER),
            i.[ID],
            LOWER(CONVERT(NVARCHAR(36), i.[ID])),
            CAST(N'Employee' AS NVARCHAR(50)),
            i.[OwnerEmployeeID],
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(0 AS TINYINT),
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(N'Owner' AS NVARCHAR(30)),
            CAST('15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AS UNIQUEIDENTIFIER),
            LOWER(CONVERT(NVARCHAR(36), i.[ID])),
            CAST(NULL AS DATETIMEOFFSET(7))
        FROM inserted AS i
        WHERE i.[OwnerEmployeeID] IS NOT NULL;
    END;
END;
GO

-- -----------------------------------------------------------------------------
-- 2d. Trigger: SalesContact -> RecordAccessGrant (Owner)
-- -----------------------------------------------------------------------------
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER TRIGGER [${flyway:defaultSchema}].[trgSalesContact_ProjectEntityAccessPolicy]
ON [${flyway:defaultSchema}].[SalesContact]
WITH EXECUTE AS N'mj_rls_trigger_exec'
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        IF NOT (UPDATE([ID]) OR UPDATE([OwnerEmployeeID]))
            RETURN;
    END;

    DECLARE @AffectedKeys TABLE (SourceKey NVARCHAR(250) NOT NULL PRIMARY KEY);

    INSERT INTO @AffectedKeys (SourceKey)
    SELECT DISTINCT LOWER(CONVERT(NVARCHAR(36), src.[ID]))
    FROM (
        SELECT [ID] FROM deleted
        UNION ALL
        SELECT [ID] FROM inserted
    ) AS src;

    DELETE rag
    FROM [${mjSchema}].[RecordAccessGrant] AS rag
    INNER JOIN @AffectedKeys AS ak
        ON rag.[SourceRecordKey] = ak.SourceKey
    WHERE rag.[SourceEntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D'
      AND rag.[SourceKind] = N'Owner';

    IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO [${mjSchema}].[RecordAccessGrant]
            ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
             [CanRead], [CanUpdate], [CanDelete], [CanShare],
             [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
             [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
        SELECT
            CAST('530174B2-654E-4E14-BF28-3EF29AC9833D' AS UNIQUEIDENTIFIER),
            i.[ID],
            LOWER(CONVERT(NVARCHAR(36), i.[ID])),
            CAST(N'Employee' AS NVARCHAR(50)),
            i.[OwnerEmployeeID],
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(0 AS TINYINT),
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(N'Owner' AS NVARCHAR(30)),
            CAST('530174B2-654E-4E14-BF28-3EF29AC9833D' AS UNIQUEIDENTIFIER),
            LOWER(CONVERT(NVARCHAR(36), i.[ID])),
            CAST(NULL AS DATETIMEOFFSET(7))
        FROM inserted AS i
        WHERE i.[OwnerEmployeeID] IS NOT NULL;
    END;
END;
GO

-- -----------------------------------------------------------------------------
-- 2e. Trigger: ForecastSnapshot -> RecordAccessGrant (Owner + Company-Wide)
-- -----------------------------------------------------------------------------
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER TRIGGER [${flyway:defaultSchema}].[trgForecastSnapshot_ProjectEntityAccessPolicy]
ON [${flyway:defaultSchema}].[ForecastSnapshot]
WITH EXECUTE AS N'mj_rls_trigger_exec'
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        IF NOT (UPDATE([ID]) OR UPDATE([OwnerEmployeeID]) OR UPDATE([CompanyID]))
            RETURN;
    END;

    DECLARE @AffectedKeys TABLE (SourceKey NVARCHAR(250) NOT NULL PRIMARY KEY);

    INSERT INTO @AffectedKeys (SourceKey)
    SELECT DISTINCT LOWER(CONVERT(NVARCHAR(36), src.[ID]))
    FROM (
        SELECT [ID] FROM deleted
        UNION ALL
        SELECT [ID] FROM inserted
    ) AS src;

    DELETE rag
    FROM [${mjSchema}].[RecordAccessGrant] AS rag
    INNER JOIN @AffectedKeys AS ak
        ON rag.[SourceRecordKey] = ak.SourceKey
    WHERE rag.[SourceEntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98'
      AND rag.[SourceKind] IN (N'Owner', N'Company');

    IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO [${mjSchema}].[RecordAccessGrant]
            ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
             [CanRead], [CanUpdate], [CanDelete], [CanShare],
             [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
             [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
        SELECT
            CAST('4697F309-CD43-42DD-A2B5-2747473E5B98' AS UNIQUEIDENTIFIER),
            i.[ID],
            LOWER(CONVERT(NVARCHAR(36), i.[ID])),
            CAST(N'Employee' AS NVARCHAR(50)),
            i.[OwnerEmployeeID],
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(1 AS BIT),
            CAST(0 AS TINYINT),
            CAST(1 AS BIT),
            CAST(0 AS BIT),
            CAST(N'Owner' AS NVARCHAR(30)),
            CAST('4697F309-CD43-42DD-A2B5-2747473E5B98' AS UNIQUEIDENTIFIER),
            LOWER(CONVERT(NVARCHAR(36), i.[ID])),
            CAST(NULL AS DATETIMEOFFSET(7))
        FROM inserted AS i
        WHERE i.[OwnerEmployeeID] IS NOT NULL

        UNION ALL

        SELECT
            CAST('4697F309-CD43-42DD-A2B5-2747473E5B98' AS UNIQUEIDENTIFIER),
            i.[ID],
            LOWER(CONVERT(NVARCHAR(36), i.[ID])),
            CAST(N'Company' AS NVARCHAR(50)),
            i.[CompanyID],
            CAST(1 AS BIT),
            CAST(0 AS BIT),
            CAST(0 AS BIT),
            CAST(0 AS BIT),
            CAST(1 AS TINYINT),
            CAST(0 AS BIT),
            CAST(0 AS BIT),
            CAST(N'Company' AS NVARCHAR(30)),
            CAST('4697F309-CD43-42DD-A2B5-2747473E5B98' AS UNIQUEIDENTIFIER),
            LOWER(CONVERT(NVARCHAR(36), i.[ID])),
            CAST(NULL AS DATETIMEOFFSET(7))
        FROM inserted AS i
        WHERE i.[OwnerEmployeeID] IS NULL
          AND i.[CompanyID] IS NOT NULL;
    END;
END;
GO

-- -----------------------------------------------------------------------------
-- 3. Upsert declarative MJ: Entity Access Policies metadata
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = '701335CF-1519-485D-9737-ED0EB8B3E320')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [Name] = N'Sales: Deal Owner',
           [Description] = N'Grants full access on a Deal to its OwnerEmployeeID and propagates up the employee reporting chain and to linked polymorphic records (Activities, Comments, Files, Artifacts, Tasks, Meetings).',
           [PolicyKind] = N'Owner',
           [SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = N'Employee',
           [PrincipalIDField] = N'OwnerEmployeeID',
           [DefaultMaxVisibilityTier] = 0,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 1,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 1,
           [CanShare] = 1,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 10
     WHERE [ID] = '701335CF-1519-485D-9737-ED0EB8B3E320';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('701335CF-1519-485D-9737-ED0EB8B3E320', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'Sales: Deal Owner', N'Grants full access on a Deal to its OwnerEmployeeID and propagates up the employee reporting chain and to linked polymorphic records (Activities, Comments, Files, Artifacts, Tasks, Meetings).', N'Owner',
         '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'ID', N'Employee',
         N'OwnerEmployeeID', 0, 1,
         1, 1, 1,
         1, 1, NULL,
         NULL, 1, 10);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = '3778E439-768D-43C4-B07A-A73608249BC6')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [Name] = N'Sales: Deal Team Member (Employee)',
           [Description] = N'Grants read/update access on a Deal to active internal Employee DealTeamMember rows (Tier 1), inheriting up the reporting chain and propagating to internal linked records.',
           [PolicyKind] = N'TeamJoin',
           [SourceEntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616',
           [TargetRecordField] = N'DealID',
           [PrincipalSourceType] = N'Employee',
           [PrincipalIDField] = N'EmployeeID',
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 1,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = N'[{"Field":"IsActive","Op":"=","Values":[true]}]',
           [IsActive] = 1,
           [Sequence] = 20
     WHERE [ID] = '3778E439-768D-43C4-B07A-A73608249BC6';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('3778E439-768D-43C4-B07A-A73608249BC6', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'Sales: Deal Team Member (Employee)', N'Grants read/update access on a Deal to active internal Employee DealTeamMember rows (Tier 1), inheriting up the reporting chain and propagating to internal linked records.', N'TeamJoin',
         'A5BC9EE5-4C4E-408B-BB07-3C718227B616', N'DealID', N'Employee',
         N'EmployeeID', 1, 1,
         1, 1, 1,
         0, 0, NULL,
         N'[{"Field":"IsActive","Op":"=","Values":[true]}]', 1, 20);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = 'C78F993E-3DAC-403C-9D48-7E3914B08C43')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [Name] = N'Sales: Deal Team Member (Person)',
           [Description] = N'Grants read/update access on a Deal to active Person DealTeamMember rows (Tier 1), inheriting up the Person reporting chain and propagating to internal linked records.',
           [PolicyKind] = N'TeamJoin',
           [SourceEntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616',
           [TargetRecordField] = N'DealID',
           [PrincipalSourceType] = N'Person',
           [PrincipalIDField] = N'PersonID',
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 1,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = N'[{"Field":"IsActive","Op":"=","Values":[true]}]',
           [IsActive] = 1,
           [Sequence] = 30
     WHERE [ID] = 'C78F993E-3DAC-403C-9D48-7E3914B08C43';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('C78F993E-3DAC-403C-9D48-7E3914B08C43', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'Sales: Deal Team Member (Person)', N'Grants read/update access on a Deal to active Person DealTeamMember rows (Tier 1), inheriting up the Person reporting chain and propagating to internal linked records.', N'TeamJoin',
         'A5BC9EE5-4C4E-408B-BB07-3C718227B616', N'DealID', N'Person',
         N'PersonID', 1, 1,
         1, 1, 1,
         0, 0, NULL,
         N'[{"Field":"IsActive","Op":"=","Values":[true]}]', 1, 30);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = 'F0CDE110-9B76-4960-AC25-0915D929375C')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616',
           [Name] = N'Sales: Deal Team Members Inherit Deal',
           [Description] = N'Inherits record access on DealTeamMember rows from the parent Deal via DealID.',
           [PolicyKind] = N'ParentInherit',
           [SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = NULL,
           [PrincipalIDField] = NULL,
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 0,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = N'DealID',
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 10
     WHERE [ID] = 'F0CDE110-9B76-4960-AC25-0915D929375C';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('F0CDE110-9B76-4960-AC25-0915D929375C', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', N'Sales: Deal Team Members Inherit Deal', N'Inherits record access on DealTeamMember rows from the parent Deal via DealID.', N'ParentInherit',
         '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'ID', NULL,
         NULL, 1, 1,
         0, 1, 1,
         0, 0, N'DealID',
         NULL, 1, 10);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = 'CF75BF67-6D66-4012-9A1A-D931B3FDF250')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349',
           [Name] = N'Sales: Deal Payment Schedules Inherit Deal',
           [Description] = N'Inherits record access on DealPaymentSchedule rows from the parent Deal via DealID.',
           [PolicyKind] = N'ParentInherit',
           [SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = NULL,
           [PrincipalIDField] = NULL,
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 0,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = N'DealID',
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 10
     WHERE [ID] = 'CF75BF67-6D66-4012-9A1A-D931B3FDF250';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('CF75BF67-6D66-4012-9A1A-D931B3FDF250', '69B5DBE6-F0A4-4291-9947-0B2B8129F349', N'Sales: Deal Payment Schedules Inherit Deal', N'Inherits record access on DealPaymentSchedule rows from the parent Deal via DealID.', N'ParentInherit',
         '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'ID', NULL,
         NULL, 1, 1,
         0, 1, 1,
         0, 0, N'DealID',
         NULL, 1, 10);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = '4F385490-C757-4657-A0B4-8AF0B2F3BD12')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F',
           [Name] = N'Sales: Deal Contact Roles Inherit Deal',
           [Description] = N'Inherits record access on DealContactRole rows from the parent Deal via DealID.',
           [PolicyKind] = N'ParentInherit',
           [SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = NULL,
           [PrincipalIDField] = NULL,
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 0,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = N'DealID',
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 10
     WHERE [ID] = '4F385490-C757-4657-A0B4-8AF0B2F3BD12';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('4F385490-C757-4657-A0B4-8AF0B2F3BD12', '862535EB-36DD-4434-8B4E-E256363E781F', N'Sales: Deal Contact Roles Inherit Deal', N'Inherits record access on DealContactRole rows from the parent Deal via DealID.', N'ParentInherit',
         '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'ID', NULL,
         NULL, 1, 1,
         0, 1, 1,
         0, 0, N'DealID',
         NULL, 1, 10);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = 'CC8CFA45-1975-4E92-915B-DB748B30A996')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF',
           [Name] = N'Sales: Deal Stage Events Inherit Deal',
           [Description] = N'Inherits read access on append-only DealStageEvent rows from the parent Deal via DealID.',
           [PolicyKind] = N'ParentInherit',
           [SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = NULL,
           [PrincipalIDField] = NULL,
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 0,
           [CanRead] = 1,
           [CanUpdate] = 0,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = N'DealID',
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 10
     WHERE [ID] = 'CC8CFA45-1975-4E92-915B-DB748B30A996';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('CC8CFA45-1975-4E92-915B-DB748B30A996', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', N'Sales: Deal Stage Events Inherit Deal', N'Inherits read access on append-only DealStageEvent rows from the parent Deal via DealID.', N'ParentInherit',
         '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'ID', NULL,
         NULL, 1, 1,
         0, 1, 0,
         0, 0, N'DealID',
         NULL, 1, 10);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = '3965D246-98E6-4DD6-A7BA-3A5615790FDA')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A',
           [Name] = N'Sales: Sales Account Owner',
           [Description] = N'Grants full access on a SalesAccount to its OwnerEmployeeID, inheriting up the employee reporting chain and propagating to linked records.',
           [PolicyKind] = N'Owner',
           [SourceEntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = N'Employee',
           [PrincipalIDField] = N'OwnerEmployeeID',
           [DefaultMaxVisibilityTier] = 0,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 1,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 1,
           [CanShare] = 1,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 10
     WHERE [ID] = '3965D246-98E6-4DD6-A7BA-3A5615790FDA';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('3965D246-98E6-4DD6-A7BA-3A5615790FDA', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', N'Sales: Sales Account Owner', N'Grants full access on a SalesAccount to its OwnerEmployeeID, inheriting up the employee reporting chain and propagating to linked records.', N'Owner',
         '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', N'ID', N'Employee',
         N'OwnerEmployeeID', 0, 1,
         1, 1, 1,
         1, 1, NULL,
         NULL, 1, 10);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = '86B42F3B-B7F0-49B0-BBAE-27F88E33AFA7')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A',
           [Name] = N'Sales: Sales Account via Deal Owner',
           [Description] = N'Grants read access on a SalesAccount to the OwnerEmployeeID (and reporting chain) of any Deal referencing it via AccountID.',
           [PolicyKind] = N'TeamJoin',
           [SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [TargetRecordField] = N'AccountID',
           [PrincipalSourceType] = N'Employee',
           [PrincipalIDField] = N'OwnerEmployeeID',
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 0,
           [CanRead] = 1,
           [CanUpdate] = 0,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 20
     WHERE [ID] = '86B42F3B-B7F0-49B0-BBAE-27F88E33AFA7';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('86B42F3B-B7F0-49B0-BBAE-27F88E33AFA7', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', N'Sales: Sales Account via Deal Owner', N'Grants read access on a SalesAccount to the OwnerEmployeeID (and reporting chain) of any Deal referencing it via AccountID.', N'TeamJoin',
         '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'AccountID', N'Employee',
         N'OwnerEmployeeID', 1, 1,
         0, 1, 0,
         0, 0, NULL,
         NULL, 1, 20);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = '5533F427-F0E0-4787-BA70-AA7EC85928A6')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D',
           [Name] = N'Sales: Sales Contact Owner',
           [Description] = N'Grants full access on a SalesContact to its OwnerEmployeeID, inheriting up the employee reporting chain and propagating to linked records.',
           [PolicyKind] = N'Owner',
           [SourceEntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = N'Employee',
           [PrincipalIDField] = N'OwnerEmployeeID',
           [DefaultMaxVisibilityTier] = 0,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 1,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 1,
           [CanShare] = 1,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 10
     WHERE [ID] = '5533F427-F0E0-4787-BA70-AA7EC85928A6';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('5533F427-F0E0-4787-BA70-AA7EC85928A6', '530174B2-654E-4E14-BF28-3EF29AC9833D', N'Sales: Sales Contact Owner', N'Grants full access on a SalesContact to its OwnerEmployeeID, inheriting up the employee reporting chain and propagating to linked records.', N'Owner',
         '530174B2-654E-4E14-BF28-3EF29AC9833D', N'ID', N'Employee',
         N'OwnerEmployeeID', 0, 1,
         1, 1, 1,
         1, 1, NULL,
         NULL, 1, 10);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = 'E1EBAF8E-099C-46C4-A5D6-AAA35E5C2780')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D',
           [Name] = N'Sales: Sales Contact via Deal Owner',
           [Description] = N'Grants read access on a SalesContact to the OwnerEmployeeID (and reporting chain) of any Deal referencing it via PrimaryContactID.',
           [PolicyKind] = N'TeamJoin',
           [SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
           [TargetRecordField] = N'PrimaryContactID',
           [PrincipalSourceType] = N'Employee',
           [PrincipalIDField] = N'OwnerEmployeeID',
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 0,
           [CanRead] = 1,
           [CanUpdate] = 0,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 20
     WHERE [ID] = 'E1EBAF8E-099C-46C4-A5D6-AAA35E5C2780';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('E1EBAF8E-099C-46C4-A5D6-AAA35E5C2780', '530174B2-654E-4E14-BF28-3EF29AC9833D', N'Sales: Sales Contact via Deal Owner', N'Grants read access on a SalesContact to the OwnerEmployeeID (and reporting chain) of any Deal referencing it via PrimaryContactID.', N'TeamJoin',
         '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', N'PrimaryContactID', N'Employee',
         N'OwnerEmployeeID', 1, 1,
         0, 1, 0,
         0, 0, NULL,
         NULL, 1, 20);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = 'C156E629-D995-42B1-A6E3-F7B77473BD30')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98',
           [Name] = N'Sales: Forecast Snapshot Owner',
           [Description] = N'Grants access on rep-scoped ForecastSnapshot rows to OwnerEmployeeID and their reporting chain.',
           [PolicyKind] = N'Owner',
           [SourceEntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = N'Employee',
           [PrincipalIDField] = N'OwnerEmployeeID',
           [DefaultMaxVisibilityTier] = 0,
           [InheritUpHierarchy] = 1,
           [PropagatesToLinked] = 0,
           [CanRead] = 1,
           [CanUpdate] = 1,
           [CanDelete] = 1,
           [CanShare] = 1,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = NULL,
           [IsActive] = 1,
           [Sequence] = 10
     WHERE [ID] = 'C156E629-D995-42B1-A6E3-F7B77473BD30';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('C156E629-D995-42B1-A6E3-F7B77473BD30', '4697F309-CD43-42DD-A2B5-2747473E5B98', N'Sales: Forecast Snapshot Owner', N'Grants access on rep-scoped ForecastSnapshot rows to OwnerEmployeeID and their reporting chain.', N'Owner',
         '4697F309-CD43-42DD-A2B5-2747473E5B98', N'ID', N'Employee',
         N'OwnerEmployeeID', 0, 1,
         0, 1, 1,
         1, 1, NULL,
         NULL, 1, 10);
IF EXISTS (SELECT 1 FROM [${mjSchema}].[EntityAccessPolicy] WHERE [ID] = 'B8B1BFE2-C0A7-44E7-AD1B-FFDF023AD3CE')
    UPDATE [${mjSchema}].[EntityAccessPolicy]
       SET [EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98',
           [Name] = N'Sales: Forecast Snapshot Company-Wide',
           [Description] = N'Grants read access on company-level ForecastSnapshot rows (where OwnerEmployeeID IS NULL) to active employees of CompanyID.',
           [PolicyKind] = N'Company',
           [SourceEntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98',
           [TargetRecordField] = N'ID',
           [PrincipalSourceType] = N'Company',
           [PrincipalIDField] = N'CompanyID',
           [DefaultMaxVisibilityTier] = 1,
           [InheritUpHierarchy] = 0,
           [PropagatesToLinked] = 0,
           [CanRead] = 1,
           [CanUpdate] = 0,
           [CanDelete] = 0,
           [CanShare] = 0,
           [ParentEntityField] = NULL,
           [ConditionRulesJSON] = N'[{"Field":"OwnerEmployeeID","Op":"IS NULL"}]',
           [IsActive] = 1,
           [Sequence] = 20
     WHERE [ID] = 'B8B1BFE2-C0A7-44E7-AD1B-FFDF023AD3CE';
ELSE
    INSERT INTO [${mjSchema}].[EntityAccessPolicy]
        ([ID], [EntityID], [Name], [Description], [PolicyKind], [SourceEntityID], [TargetRecordField],
         [PrincipalSourceType], [PrincipalIDField], [DefaultMaxVisibilityTier], [InheritUpHierarchy],
         [PropagatesToLinked], [CanRead], [CanUpdate], [CanDelete], [CanShare],
         [ParentEntityField], [ConditionRulesJSON], [IsActive], [Sequence])
    VALUES
        ('B8B1BFE2-C0A7-44E7-AD1B-FFDF023AD3CE', '4697F309-CD43-42DD-A2B5-2747473E5B98', N'Sales: Forecast Snapshot Company-Wide', N'Grants read access on company-level ForecastSnapshot rows (where OwnerEmployeeID IS NULL) to active employees of CompanyID.', N'Company',
         '4697F309-CD43-42DD-A2B5-2747473E5B98', N'ID', N'Company',
         N'CompanyID', 1, 0,
         0, 1, 0,
         0, 0, NULL,
         N'[{"Field":"OwnerEmployeeID","Op":"IS NULL"}]', 1, 20);
GO

-- -----------------------------------------------------------------------------
-- 4. Upsert Native / Native RowLevelSecurityFilter rows & bind EntityPermission
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM [${mjSchema}].[RowLevelSecurityFilter] WHERE [ID] = '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B')
    UPDATE [${mjSchema}].[RowLevelSecurityFilter]
       SET [Name] = N'Sales: Record Access - Deals',
           [Description] = N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deals (Owner, active DealTeamMember Employee/Person, employee/person reporting chain, and broadcast grants).',
           [FilterText] = N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))',
           [PlatformVariants] = N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}'
     WHERE [ID] = '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B';
ELSE
    INSERT INTO [${mjSchema}].[RowLevelSecurityFilter]
        ([ID], [Name], [Description], [FilterText], [PlatformVariants])
    VALUES
        ('2F27D3D9-E76E-4E31-AC9B-8002DBF6044B', N'Sales: Record Access - Deals', N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deals (Owner, active DealTeamMember Employee/Person, employee/person reporting chain, and broadcast grants).', N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))', N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}');
IF EXISTS (SELECT 1 FROM [${mjSchema}].[RowLevelSecurityFilter] WHERE [ID] = '8EFF5DC7-EF41-4D5D-8B6E-1B1E5198822E')
    UPDATE [${mjSchema}].[RowLevelSecurityFilter]
       SET [Name] = N'Sales: Record Access - Deal Team Members',
           [Description] = N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Team Members inheriting from parent Deal via DealID.',
           [FilterText] = N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))',
           [PlatformVariants] = N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}'
     WHERE [ID] = '8EFF5DC7-EF41-4D5D-8B6E-1B1E5198822E';
ELSE
    INSERT INTO [${mjSchema}].[RowLevelSecurityFilter]
        ([ID], [Name], [Description], [FilterText], [PlatformVariants])
    VALUES
        ('8EFF5DC7-EF41-4D5D-8B6E-1B1E5198822E', N'Sales: Record Access - Deal Team Members', N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Team Members inheriting from parent Deal via DealID.', N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))', N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''A5BC9EE5-4C4E-408B-BB07-3C718227B616'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}');
IF EXISTS (SELECT 1 FROM [${mjSchema}].[RowLevelSecurityFilter] WHERE [ID] = 'E5D6D495-AD49-41EF-A508-82B67D1E0689')
    UPDATE [${mjSchema}].[RowLevelSecurityFilter]
       SET [Name] = N'Sales: Record Access - Deal Payment Schedules',
           [Description] = N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Payment Schedules inheriting from parent Deal via DealID.',
           [FilterText] = N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))',
           [PlatformVariants] = N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}'
     WHERE [ID] = 'E5D6D495-AD49-41EF-A508-82B67D1E0689';
ELSE
    INSERT INTO [${mjSchema}].[RowLevelSecurityFilter]
        ([ID], [Name], [Description], [FilterText], [PlatformVariants])
    VALUES
        ('E5D6D495-AD49-41EF-A508-82B67D1E0689', N'Sales: Record Access - Deal Payment Schedules', N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Payment Schedules inheriting from parent Deal via DealID.', N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))', N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''69B5DBE6-F0A4-4291-9947-0B2B8129F349'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}');
IF EXISTS (SELECT 1 FROM [${mjSchema}].[RowLevelSecurityFilter] WHERE [ID] = 'F870D02B-8B53-4C77-B5FF-60FB0ACD17FA')
    UPDATE [${mjSchema}].[RowLevelSecurityFilter]
       SET [Name] = N'Sales: Record Access - Deal Contact Roles',
           [Description] = N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Contact Roles inheriting from parent Deal via DealID.',
           [FilterText] = N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))',
           [PlatformVariants] = N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}'
     WHERE [ID] = 'F870D02B-8B53-4C77-B5FF-60FB0ACD17FA';
ELSE
    INSERT INTO [${mjSchema}].[RowLevelSecurityFilter]
        ([ID], [Name], [Description], [FilterText], [PlatformVariants])
    VALUES
        ('F870D02B-8B53-4C77-B5FF-60FB0ACD17FA', N'Sales: Record Access - Deal Contact Roles', N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Contact Roles inheriting from parent Deal via DealID.', N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))', N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''862535EB-36DD-4434-8B4E-E256363E781F'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}');
IF EXISTS (SELECT 1 FROM [${mjSchema}].[RowLevelSecurityFilter] WHERE [ID] = 'D58D8F44-01EB-4872-97F3-56697E19911F')
    UPDATE [${mjSchema}].[RowLevelSecurityFilter]
       SET [Name] = N'Sales: Record Access - Deal Stage Events',
           [Description] = N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Stage Events inheriting from parent Deal via DealID.',
           [FilterText] = N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))',
           [PlatformVariants] = N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}'
     WHERE [ID] = 'D58D8F44-01EB-4872-97F3-56697E19911F';
ELSE
    INSERT INTO [${mjSchema}].[RowLevelSecurityFilter]
        ([ID], [Name], [Description], [FilterText], [PlatformVariants])
    VALUES
        ('D58D8F44-01EB-4872-97F3-56697E19911F', N'Sales: Record Access - Deal Stage Events', N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Deal Stage Events inheriting from parent Deal via DealID.', N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE()))) OR ([DealID] IS NOT NULL AND [DealID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))', N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''5AC3D14E-A9BA-4667-AF73-5928DAE446BF'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW()))) OR (\"DealID\" IS NOT NULL AND \"DealID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''79148DE5-7F99-44AC-ACD4-5EE7BA93D354'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1''))))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}');
IF EXISTS (SELECT 1 FROM [${mjSchema}].[RowLevelSecurityFilter] WHERE [ID] = 'E985980C-2472-4BA1-89DE-BFACE5F8DAD8')
    UPDATE [${mjSchema}].[RowLevelSecurityFilter]
       SET [Name] = N'Sales: Record Access - Sales Accounts',
           [Description] = N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Sales Accounts (OwnerEmployeeID, reporting chain, and Deal owners).',
           [FilterText] = N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))',
           [PlatformVariants] = N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}'
     WHERE [ID] = 'E985980C-2472-4BA1-89DE-BFACE5F8DAD8';
ELSE
    INSERT INTO [${mjSchema}].[RowLevelSecurityFilter]
        ([ID], [Name], [Description], [FilterText], [PlatformVariants])
    VALUES
        ('E985980C-2472-4BA1-89DE-BFACE5F8DAD8', N'Sales: Record Access - Sales Accounts', N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Sales Accounts (OwnerEmployeeID, reporting chain, and Deal owners).', N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))', N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}');
IF EXISTS (SELECT 1 FROM [${mjSchema}].[RowLevelSecurityFilter] WHERE [ID] = '456A486A-AF84-44C8-A2E1-5751215DDA13')
    UPDATE [${mjSchema}].[RowLevelSecurityFilter]
       SET [Name] = N'Sales: Record Access - Sales Contacts',
           [Description] = N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Sales Contacts (OwnerEmployeeID, reporting chain, and Deal owners).',
           [FilterText] = N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))',
           [PlatformVariants] = N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}'
     WHERE [ID] = '456A486A-AF84-44C8-A2E1-5751215DDA13';
ELSE
    INSERT INTO [${mjSchema}].[RowLevelSecurityFilter]
        ([ID], [Name], [Description], [FilterText], [PlatformVariants])
    VALUES
        ('456A486A-AF84-44C8-A2E1-5751215DDA13', N'Sales: Record Access - Sales Contacts', N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Sales Contacts (OwnerEmployeeID, reporting chain, and Deal owners).', N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))', N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''530174B2-654E-4E14-BF28-3EF29AC9833D'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}');
IF EXISTS (SELECT 1 FROM [${mjSchema}].[RowLevelSecurityFilter] WHERE [ID] = 'C0D75767-DABB-4C92-87F4-A29B24AF6A7E')
    UPDATE [${mjSchema}].[RowLevelSecurityFilter]
       SET [Name] = N'Sales: Record Access - Forecast Snapshots',
           [Description] = N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Forecast Snapshots (OwnerEmployeeID + reporting chain, or company-wide snapshots where OwnerEmployeeID IS NULL).',
           [FilterText] = N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))',
           [PlatformVariants] = N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}'
     WHERE [ID] = 'C0D75767-DABB-4C92-87F4-A29B24AF6A7E';
ELSE
    INSERT INTO [${mjSchema}].[RowLevelSecurityFilter]
        ([ID], [Name], [Description], [FilterText], [PlatformVariants])
    VALUES
        ('C0D75767-DABB-4C92-87F4-A29B24AF6A7E', N'Sales: Record Access - Forecast Snapshots', N'Native RecordAccessGrant RLS filter for MJ_BizApps_Sales: Forecast Snapshots (OwnerEmployeeID + reporting chain, or company-wide snapshots where OwnerEmployeeID IS NULL).', N'([ID] IN (SELECT [rag].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag] INNER JOIN [__mj].[vwUserEffectivePrincipals] AS [uep] ON [uep].[PrincipalType] = [rag].[PrincipalType] AND [uep].[PrincipalID] = [rag].[PrincipalID] WHERE [rag].[EntityID] = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND [rag].[RecordUUID] IS NOT NULL AND [uep].[UserID] = ''{{UserID}}'' AND [rag].[CanRead] = 1 AND [uep].[MaxVisibilityTier] <= [rag].[MaxVisibilityTier] AND ([rag].[InheritUpHierarchy] = 1 OR [uep].[ViaHierarchy] = 0) AND ([rag].[ExpiresAt] IS NULL OR [rag].[ExpiresAt] > GETUTCDATE())) OR [ID] IN (SELECT [rag_b].[RecordUUID] FROM [__mj].[RecordAccessGrant] AS [rag_b] WHERE [rag_b].[EntityID] = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND [rag_b].[RecordUUID] IS NOT NULL AND [rag_b].[CanRead] = 1 AND ([rag_b].[ExpiresAt] IS NULL OR [rag_b].[ExpiresAt] > GETUTCDATE()) AND ([rag_b].[PrincipalType] = N''Public'' OR ([rag_b].[PrincipalType] = N''Everyone'' AND EXISTS (SELECT 1 FROM [__mj].[User] AS [eu] WHERE [eu].[ID] = ''{{UserID}}'' AND [eu].[ID] <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))', N'{"FilterText":{"postgresql":"(\"ID\" IN (SELECT rag.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag INNER JOIN \"__mj\".\"vwUserEffectivePrincipals\" AS uep ON uep.\"PrincipalType\" = rag.\"PrincipalType\" AND uep.\"PrincipalID\" = rag.\"PrincipalID\" WHERE rag.\"EntityID\" = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND rag.\"RecordUUID\" IS NOT NULL AND uep.\"UserID\" = ''{{UserID}}'' AND rag.\"CanRead\" = TRUE AND uep.\"MaxVisibilityTier\" <= rag.\"MaxVisibilityTier\" AND (rag.\"InheritUpHierarchy\" = TRUE OR uep.\"ViaHierarchy\" = FALSE) AND (rag.\"ExpiresAt\" IS NULL OR rag.\"ExpiresAt\" > NOW())) OR \"ID\" IN (SELECT rag_b.\"RecordUUID\" FROM \"__mj\".\"RecordAccessGrant\" AS rag_b WHERE rag_b.\"EntityID\" = ''4697F309-CD43-42DD-A2B5-2747473E5B98'' AND rag_b.\"RecordUUID\" IS NOT NULL AND rag_b.\"CanRead\" = TRUE AND (rag_b.\"ExpiresAt\" IS NULL OR rag_b.\"ExpiresAt\" > NOW()) AND (rag_b.\"PrincipalType\" = ''Public'' OR (rag_b.\"PrincipalType\" = ''Everyone'' AND EXISTS (SELECT 1 FROM \"__mj\".\"User\" AS eu WHERE eu.\"ID\" = ''{{UserID}}'' AND eu.\"ID\" <> ''273910DF-28F1-45C1-A8F8-6E9AD8E5F008'' AND ''{{IsAnonymous}}'' <> ''1'')))))"},"_meta":{"translatedBy":"record-access-compiler","sourceDialect":"sqlserver","verified":true}}');
UPDATE ep
   SET ep.[ReadRLSFilterID] = '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'
   AND r.[Name] = N'UI'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
UPDATE ep
   SET ep.[ReadRLSFilterID] = '2F27D3D9-E76E-4E31-AC9B-8002DBF6044B'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354'
   AND r.[Name] = N'Sales User'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
UPDATE ep
   SET ep.[ReadRLSFilterID] = '8EFF5DC7-EF41-4D5D-8B6E-1B1E5198822E'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616'
   AND r.[Name] = N'UI'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
UPDATE ep
   SET ep.[ReadRLSFilterID] = 'E5D6D495-AD49-41EF-A508-82B67D1E0689'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349'
   AND r.[Name] = N'UI'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
UPDATE ep
   SET ep.[ReadRLSFilterID] = 'F870D02B-8B53-4C77-B5FF-60FB0ACD17FA'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F'
   AND r.[Name] = N'UI'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
UPDATE ep
   SET ep.[ReadRLSFilterID] = 'D58D8F44-01EB-4872-97F3-56697E19911F'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF'
   AND r.[Name] = N'UI'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
UPDATE ep
   SET ep.[ReadRLSFilterID] = 'E985980C-2472-4BA1-89DE-BFACE5F8DAD8'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'
   AND r.[Name] = N'UI'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
UPDATE ep
   SET ep.[ReadRLSFilterID] = '456A486A-AF84-44C8-A2E1-5751215DDA13'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D'
   AND r.[Name] = N'UI'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
UPDATE ep
   SET ep.[ReadRLSFilterID] = 'C0D75767-DABB-4C92-87F4-A29B24AF6A7E'
  FROM [${mjSchema}].[EntityPermission] AS ep
  INNER JOIN [${mjSchema}].[Role] AS r ON r.[ID] = ep.[RoleID]
 WHERE ep.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98'
   AND r.[Name] = N'UI'
   AND (ep.[Type] IS NULL OR ep.[Type] = N'Allow');
GO

-- -----------------------------------------------------------------------------
-- 5. Atomic Backfill-Before-Flip (RecordAccessGrant backfill -> RecordGrant)
-- -----------------------------------------------------------------------------
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DELETE FROM [${mjSchema}].[RecordAccessGrant]
WHERE ([SourceEntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND [SourceKind] IN (N'Owner', N'Team'))
   OR ([SourceEntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND [SourceKind] = N'Team')
   OR ([SourceEntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND [SourceKind] = N'Owner')
   OR ([SourceEntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND [SourceKind] = N'Owner')
   OR ([SourceEntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND [SourceKind] IN (N'Owner', N'Company'));

-- Backfill 1: Deal (Owner -> Deal; TeamJoin -> SalesAccount & SalesContact)
INSERT INTO [${mjSchema}].[RecordAccessGrant]
    ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
     [CanRead], [CanUpdate], [CanDelete], [CanShare],
     [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
     [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
SELECT
    u.[EntityID], u.[RecordUUID], u.[RecordKey], u.[PrincipalType], u.[PrincipalID],
    CAST(MAX(CAST(u.[CanRead] AS TINYINT)) AS BIT),
    CAST(MAX(CAST(u.[CanUpdate] AS TINYINT)) AS BIT),
    CAST(MAX(CAST(u.[CanDelete] AS TINYINT)) AS BIT),
    CAST(MAX(CAST(u.[CanShare] AS TINYINT)) AS BIT),
    CAST(MAX(u.[MaxVisibilityTier]) AS TINYINT),
    CAST(MAX(CAST(u.[InheritUpHierarchy] AS TINYINT)) AS BIT),
    CAST(MAX(CAST(u.[PropagatesToLinked] AS TINYINT)) AS BIT),
    u.[SourceKind], u.[SourceEntityID], u.[SourceRecordKey], MAX(u.[ExpiresAt])
FROM (
    SELECT
        CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER) AS [EntityID],
        d.[ID] AS [RecordUUID],
        LOWER(CONVERT(NVARCHAR(36), d.[ID])) AS [RecordKey],
        CAST(N'Employee' AS NVARCHAR(50)) AS [PrincipalType],
        d.[OwnerEmployeeID] AS [PrincipalID],
        CAST(1 AS BIT) AS [CanRead], CAST(1 AS BIT) AS [CanUpdate], CAST(1 AS BIT) AS [CanDelete], CAST(1 AS BIT) AS [CanShare],
        CAST(0 AS TINYINT) AS [MaxVisibilityTier], CAST(1 AS BIT) AS [InheritUpHierarchy], CAST(1 AS BIT) AS [PropagatesToLinked],
        CAST(N'Owner' AS NVARCHAR(30)) AS [SourceKind],
        CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER) AS [SourceEntityID],
        LOWER(CONVERT(NVARCHAR(36), d.[ID])) AS [SourceRecordKey],
        CAST(NULL AS DATETIMEOFFSET(7)) AS [ExpiresAt]
    FROM [${flyway:defaultSchema}].[Deal] AS d
    WHERE d.[OwnerEmployeeID] IS NOT NULL

    UNION ALL

    SELECT
        CAST('15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AS UNIQUEIDENTIFIER),
        d.[AccountID], LOWER(CONVERT(NVARCHAR(36), d.[AccountID])),
        CAST(N'Employee' AS NVARCHAR(50)), d.[OwnerEmployeeID],
        CAST(1 AS BIT), CAST(0 AS BIT), CAST(0 AS BIT), CAST(0 AS BIT),
        CAST(1 AS TINYINT), CAST(1 AS BIT), CAST(0 AS BIT),
        CAST(N'Team' AS NVARCHAR(30)),
        CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER),
        LOWER(CONVERT(NVARCHAR(36), d.[ID])), CAST(NULL AS DATETIMEOFFSET(7))
    FROM [${flyway:defaultSchema}].[Deal] AS d
    WHERE d.[AccountID] IS NOT NULL AND d.[OwnerEmployeeID] IS NOT NULL

    UNION ALL

    SELECT
        CAST('530174B2-654E-4E14-BF28-3EF29AC9833D' AS UNIQUEIDENTIFIER),
        d.[PrimaryContactID], LOWER(CONVERT(NVARCHAR(36), d.[PrimaryContactID])),
        CAST(N'Employee' AS NVARCHAR(50)), d.[OwnerEmployeeID],
        CAST(1 AS BIT), CAST(0 AS BIT), CAST(0 AS BIT), CAST(0 AS BIT),
        CAST(1 AS TINYINT), CAST(1 AS BIT), CAST(0 AS BIT),
        CAST(N'Team' AS NVARCHAR(30)),
        CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER),
        LOWER(CONVERT(NVARCHAR(36), d.[ID])), CAST(NULL AS DATETIMEOFFSET(7))
    FROM [${flyway:defaultSchema}].[Deal] AS d
    WHERE d.[PrimaryContactID] IS NOT NULL AND d.[OwnerEmployeeID] IS NOT NULL
) AS u
GROUP BY u.[EntityID], u.[RecordUUID], u.[RecordKey], u.[PrincipalType], u.[PrincipalID], u.[SourceKind], u.[SourceEntityID], u.[SourceRecordKey];

-- Backfill 2: DealTeamMember (Active Employee & Person -> Deal)
INSERT INTO [${mjSchema}].[RecordAccessGrant]
    ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
     [CanRead], [CanUpdate], [CanDelete], [CanShare],
     [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
     [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
SELECT
    u.[EntityID], u.[RecordUUID], u.[RecordKey], u.[PrincipalType], u.[PrincipalID],
    CAST(MAX(CAST(u.[CanRead] AS TINYINT)) AS BIT),
    CAST(MAX(CAST(u.[CanUpdate] AS TINYINT)) AS BIT),
    CAST(MAX(CAST(u.[CanDelete] AS TINYINT)) AS BIT),
    CAST(MAX(CAST(u.[CanShare] AS TINYINT)) AS BIT),
    CAST(MAX(u.[MaxVisibilityTier]) AS TINYINT),
    CAST(MAX(CAST(u.[InheritUpHierarchy] AS TINYINT)) AS BIT),
    CAST(MAX(CAST(u.[PropagatesToLinked] AS TINYINT)) AS BIT),
    u.[SourceKind], u.[SourceEntityID], u.[SourceRecordKey], MAX(u.[ExpiresAt])
FROM (
    SELECT
        CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER) AS [EntityID],
        dtm.[DealID] AS [RecordUUID], LOWER(CONVERT(NVARCHAR(36), dtm.[DealID])) AS [RecordKey],
        CAST(N'Employee' AS NVARCHAR(50)) AS [PrincipalType], dtm.[EmployeeID] AS [PrincipalID],
        CAST(1 AS BIT) AS [CanRead], CAST(1 AS BIT) AS [CanUpdate], CAST(0 AS BIT) AS [CanDelete], CAST(0 AS BIT) AS [CanShare],
        CAST(1 AS TINYINT) AS [MaxVisibilityTier], CAST(1 AS BIT) AS [InheritUpHierarchy], CAST(1 AS BIT) AS [PropagatesToLinked],
        CAST(N'Team' AS NVARCHAR(30)) AS [SourceKind],
        CAST('A5BC9EE5-4C4E-408B-BB07-3C718227B616' AS UNIQUEIDENTIFIER) AS [SourceEntityID],
        LOWER(CONVERT(NVARCHAR(36), dtm.[ID])) AS [SourceRecordKey],
        CAST(NULL AS DATETIMEOFFSET(7)) AS [ExpiresAt]
    FROM [${flyway:defaultSchema}].[DealTeamMember] AS dtm
    WHERE dtm.[IsActive] = 1 AND dtm.[DealID] IS NOT NULL AND dtm.[EmployeeID] IS NOT NULL

    UNION ALL

    SELECT
        CAST('79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AS UNIQUEIDENTIFIER),
        dtm.[DealID], LOWER(CONVERT(NVARCHAR(36), dtm.[DealID])),
        CAST(N'Person' AS NVARCHAR(50)), dtm.[PersonID],
        CAST(1 AS BIT), CAST(1 AS BIT), CAST(0 AS BIT), CAST(0 AS BIT),
        CAST(1 AS TINYINT), CAST(1 AS BIT), CAST(1 AS BIT),
        CAST(N'Team' AS NVARCHAR(30)),
        CAST('A5BC9EE5-4C4E-408B-BB07-3C718227B616' AS UNIQUEIDENTIFIER),
        LOWER(CONVERT(NVARCHAR(36), dtm.[ID])), CAST(NULL AS DATETIMEOFFSET(7))
    FROM [${flyway:defaultSchema}].[DealTeamMember] AS dtm
    WHERE dtm.[IsActive] = 1 AND dtm.[DealID] IS NOT NULL AND dtm.[PersonID] IS NOT NULL
) AS u
GROUP BY u.[EntityID], u.[RecordUUID], u.[RecordKey], u.[PrincipalType], u.[PrincipalID], u.[SourceKind], u.[SourceEntityID], u.[SourceRecordKey];

-- Backfill 3: SalesAccount (Owner)
INSERT INTO [${mjSchema}].[RecordAccessGrant]
    ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
     [CanRead], [CanUpdate], [CanDelete], [CanShare],
     [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
     [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
SELECT
    CAST('15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AS UNIQUEIDENTIFIER),
    sa.[ID], LOWER(CONVERT(NVARCHAR(36), sa.[ID])),
    CAST(N'Employee' AS NVARCHAR(50)), sa.[OwnerEmployeeID],
    CAST(1 AS BIT), CAST(1 AS BIT), CAST(1 AS BIT), CAST(1 AS BIT),
    CAST(0 AS TINYINT), CAST(1 AS BIT), CAST(1 AS BIT),
    CAST(N'Owner' AS NVARCHAR(30)),
    CAST('15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AS UNIQUEIDENTIFIER),
    LOWER(CONVERT(NVARCHAR(36), sa.[ID])), CAST(NULL AS DATETIMEOFFSET(7))
FROM [${flyway:defaultSchema}].[SalesAccount] AS sa
WHERE sa.[OwnerEmployeeID] IS NOT NULL;

-- Backfill 4: SalesContact (Owner)
INSERT INTO [${mjSchema}].[RecordAccessGrant]
    ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
     [CanRead], [CanUpdate], [CanDelete], [CanShare],
     [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
     [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
SELECT
    CAST('530174B2-654E-4E14-BF28-3EF29AC9833D' AS UNIQUEIDENTIFIER),
    sc.[ID], LOWER(CONVERT(NVARCHAR(36), sc.[ID])),
    CAST(N'Employee' AS NVARCHAR(50)), sc.[OwnerEmployeeID],
    CAST(1 AS BIT), CAST(1 AS BIT), CAST(1 AS BIT), CAST(1 AS BIT),
    CAST(0 AS TINYINT), CAST(1 AS BIT), CAST(1 AS BIT),
    CAST(N'Owner' AS NVARCHAR(30)),
    CAST('530174B2-654E-4E14-BF28-3EF29AC9833D' AS UNIQUEIDENTIFIER),
    LOWER(CONVERT(NVARCHAR(36), sc.[ID])), CAST(NULL AS DATETIMEOFFSET(7))
FROM [${flyway:defaultSchema}].[SalesContact] AS sc
WHERE sc.[OwnerEmployeeID] IS NOT NULL;

-- Backfill 5: ForecastSnapshot (Owner + Company-Wide)
INSERT INTO [${mjSchema}].[RecordAccessGrant]
    ([EntityID], [RecordUUID], [RecordKey], [PrincipalType], [PrincipalID],
     [CanRead], [CanUpdate], [CanDelete], [CanShare],
     [MaxVisibilityTier], [InheritUpHierarchy], [PropagatesToLinked],
     [SourceKind], [SourceEntityID], [SourceRecordKey], [ExpiresAt])
SELECT
    CAST('4697F309-CD43-42DD-A2B5-2747473E5B98' AS UNIQUEIDENTIFIER),
    fs.[ID], LOWER(CONVERT(NVARCHAR(36), fs.[ID])),
    CAST(N'Employee' AS NVARCHAR(50)), fs.[OwnerEmployeeID],
    CAST(1 AS BIT), CAST(1 AS BIT), CAST(1 AS BIT), CAST(1 AS BIT),
    CAST(0 AS TINYINT), CAST(1 AS BIT), CAST(0 AS BIT),
    CAST(N'Owner' AS NVARCHAR(30)),
    CAST('4697F309-CD43-42DD-A2B5-2747473E5B98' AS UNIQUEIDENTIFIER),
    LOWER(CONVERT(NVARCHAR(36), fs.[ID])), CAST(NULL AS DATETIMEOFFSET(7))
FROM [${flyway:defaultSchema}].[ForecastSnapshot] AS fs
WHERE fs.[OwnerEmployeeID] IS NOT NULL

UNION ALL

SELECT
    CAST('4697F309-CD43-42DD-A2B5-2747473E5B98' AS UNIQUEIDENTIFIER),
    fs.[ID], LOWER(CONVERT(NVARCHAR(36), fs.[ID])),
    CAST(N'Company' AS NVARCHAR(50)), fs.[CompanyID],
    CAST(1 AS BIT), CAST(0 AS BIT), CAST(0 AS BIT), CAST(0 AS BIT),
    CAST(1 AS TINYINT), CAST(0 AS BIT), CAST(0 AS BIT),
    CAST(N'Company' AS NVARCHAR(30)),
    CAST('4697F309-CD43-42DD-A2B5-2747473E5B98' AS UNIQUEIDENTIFIER),
    LOWER(CONVERT(NVARCHAR(36), fs.[ID])), CAST(NULL AS DATETIMEOFFSET(7))
FROM [${flyway:defaultSchema}].[ForecastSnapshot] AS fs
WHERE fs.[OwnerEmployeeID] IS NULL AND fs.[CompanyID] IS NOT NULL;

-- Atomic model flip AFTER backfill completes
UPDATE [${mjSchema}].[Entity]
   SET [RecordAccessModel] = N'RecordGrant'
 WHERE [ID] IN (
     '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
     'A5BC9EE5-4C4E-408B-BB07-3C718227B616',
     '69B5DBE6-F0A4-4291-9947-0B2B8129F349',
     '862535EB-36DD-4434-8B4E-E256363E781F',
     '5AC3D14E-A9BA-4667-AF73-5928DAE446BF',
     '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A',
     '530174B2-654E-4E14-BF28-3EF29AC9833D',
     '4697F309-CD43-42DD-A2B5-2747473E5B98'
 );

COMMIT TRANSACTION;
GO
