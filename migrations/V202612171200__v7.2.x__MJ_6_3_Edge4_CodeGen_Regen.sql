-- =============================================================================
-- Migration: V202612171200__v7.2.x__MJ_6_3_Edge4_CodeGen_Regen.sql
-- Description: Regeneration-only CodeGen catch-up for @memberjunction/cli
--              6.3.0-edge.7 against BizApps Sales v7.1.0 on a virgin MJ
--              6.3.0-edge.7 database (no schema DDL changes).
-- Precedent:   V202612170000__v7.0.x__MJ_6_3_Consolidated_Edge.sql
-- =============================================================================

-- =============================================================================
-- CODEGEN OUTPUT — GENERATED CODE BELOW THIS LINE. DO NOT EDIT BY HAND.
-- =============================================================================
-- Source: CodeGen_Run_2026-12-23_04-30-45.sql (captured with mj codegen on @memberjunction/cli@6.3.0-edge.7)
-- =============================================================================
/* SQL text to sync entity unique keys (17 added, 0 updated, 0 removed) */
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('91c1f6c6-dc6a-4566-ae48-c7c16c99983f', '27E8D79F-A8E2-4AC1-B208-5A0F11416197', 'UQ_DealStatusType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('aa8ef42e-c13a-4060-a8ba-0619b2010838', '49B11108-EDB9-41F8-AE0F-959FFB95285B', 'UQ_AccountType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('2d17b3ff-c4d3-43bc-8a30-61833011162f', '4C180A97-7A9A-4277-8A97-1632A19CB22D', 'UQ_BuyingRoleType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('347f2426-b527-47d7-aa82-15c67f03a637', '521B0001-BBDC-4E58-9140-84684053E091', 'UQ_PipelineCompany_Pipeline_Company', 'PipelineID,CompanyID', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('683e854d-220e-492d-8343-3abea9ef39e3', '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07', 'UQ_DealType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('068a2c95-6cb6-4fed-af56-51a696223c3c', '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212', 'UQ_LeadSourceType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('54413f2a-f524-41b9-b283-0b78055bcf14', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'UQ_Deal_DealNumber', 'DealNumber', '([DealNumber] IS NOT NULL)');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('ecb1d112-e8a5-4c99-a8a9-96fc5ed9a136', '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A', 'UQ_LifecycleStageType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('ea432c11-fce5-4017-a833-71e7a6a51dc1', '827FE4A6-F190-4D4C-A042-9A31FD695886', 'UQ_LossReason_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('2ef6f234-c690-4f28-97e7-c72739e0bbd7', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'UQ_DealDigestRecipient', 'DealDigestAudienceTypeID,CompanyID,EmployeeID', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('6ab5793c-2386-497e-a049-e3dc6e2a3ef6', '862535EB-36DD-4434-8B4E-E256363E781F', 'UQ_DealContactRole_Deal_Contact_Role', 'DealID,SalesContactID,BuyingRoleTypeID', '([BuyingRoleTypeID] IS NOT NULL)');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('3102b0c1-4e53-4cf1-9a63-9ac3b895204e', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'UQ_DealTeamMember_Deal_Employee_Role', 'DealID,EmployeeID,DealRoleID', '([EmployeeID] IS NOT NULL)');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('d50b7ce6-8102-4a51-a3f4-62255cf20221', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'UQ_DealTeamMember_Deal_Person_Role', 'DealID,PersonID,DealRoleID', '([PersonID] IS NOT NULL)');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('fdfd7f7f-d9f5-4da9-a7b8-6abb377b817c', 'B16A4047-9415-4F1B-9F6C-59104E788C53', 'UQ_DealDigestAudienceType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('f602dc34-1b23-4748-a51e-e0fb4f20896d', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'UQ_PipelineStage_Pipeline_Code', 'PipelineID,Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('aacd70ca-7c91-422a-a572-849ea23d9a8b', 'DF087A57-A6C1-4EDC-9C52-EB784D95287C', 'UQ_ForecastCategoryType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('56c1e528-beaa-4df9-9c71-1f42c651e637', 'F1C22449-8F48-42A8-945C-CBE2EFD9E847', 'UQ_DealRole_Code', 'Code', NULL);

/* SQL text to sync entity indexes (99 added, 0 updated, 0 removed) */
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'cb4fd457-2add-45c7-9f2e-eb32613f8b5d', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_AccountTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_AccountTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '8f1f9718-98ad-46f2-828d-505ae37e1d2f', ei.[ID], 'E99F61DF-5A33-4DE9-B58A-FAEA31F00307', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_AccountTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '5940f8d2-4edd-4d70-9ed2-79659178b30c', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultBillingContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultBillingContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4a3e6974-9093-42e3-8278-138ba36a289e', ei.[ID], 'CD977001-3C58-4A59-86BF-EB81AB9EC2FE', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultBillingContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '2b823616-cdde-4515-a107-e9ff7740588f', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultPrimaryContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultPrimaryContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '478a9c4c-f36a-4cca-90de-fae17c1a81c4', ei.[ID], 'F32701F4-7647-4560-BE0C-990D3ED1DF85', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultPrimaryContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '81bde612-f588-4f57-bcc5-35ccb34b5699', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_LeadSourceTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_LeadSourceTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'f335aa05-9505-4b9d-a2c1-f0235db31b6f', ei.[ID], 'F20F2DD4-555D-487E-B5B7-9D02F36DC73D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_LeadSourceTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a41fac18-b976-4b09-883f-085159dbe666', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_LifecycleStageTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_LifecycleStageTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '6783fe1b-ce49-4644-a3f7-64a0e0a10ef4', ei.[ID], '6FB01808-E192-4DC3-A7AB-F380B17299B0', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_LifecycleStageTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '7bc4efef-d479-4d72-b8d6-179c4748daa0', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_OwnerEmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_OwnerEmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '10fdf07b-de69-44eb-9a27-91e754f5de9a', ei.[ID], '2B55D30F-7FB3-4B63-A268-338C2F129C07', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_OwnerEmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'bb92fdc7-c510-4a71-a8b1-97f66b693281', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'PK_SalesAccount', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'PK_SalesAccount');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1c88dc5b-2326-47e0-812f-6ce53c47752d', ei.[ID], '1AFC3C88-35B4-4EA3-910E-5217F648EE21', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'PK_SalesAccount' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b87ba698-74d5-4003-9499-53f0592f7130', '27E8D79F-A8E2-4AC1-B208-5A0F11416197', 'PK_DealStatusType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '27E8D79F-A8E2-4AC1-B208-5A0F11416197' AND existing.[Name] = 'PK_DealStatusType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2ba554dc-a817-4c7b-8ad6-e0be8b7e0336', ei.[ID], 'B07BC7DB-C41C-47F2-96FA-C67DF7A9BCE7', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '27E8D79F-A8E2-4AC1-B208-5A0F11416197' AND ei.[Name] = 'PK_DealStatusType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8ae85bae-c0ca-4802-bd24-81aa1b58afce', '27E8D79F-A8E2-4AC1-B208-5A0F11416197', 'UQ_DealStatusType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '27E8D79F-A8E2-4AC1-B208-5A0F11416197' AND existing.[Name] = 'UQ_DealStatusType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'ea53b080-6f32-4ca3-8b6d-388629742637', ei.[ID], '035CD103-7408-44CB-A7C9-AA47EE4C2C31', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '27E8D79F-A8E2-4AC1-B208-5A0F11416197' AND ei.[Name] = 'UQ_DealStatusType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'ce35e17b-5ce4-4384-97b9-760124db4bdc', '4697F309-CD43-42DD-A2B5-2747473E5B98', 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_CompanyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_CompanyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '76a7e9c8-8bcb-4d16-b586-b124c7fa5d43', ei.[ID], 'B5A1DFDB-C8ED-4C73-9B36-89FEEDA2CA7C', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_CompanyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'e4875bf0-e9c6-431d-a64b-82dbd1d68ae1', '4697F309-CD43-42DD-A2B5-2747473E5B98', 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_OwnerEmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_OwnerEmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '87707d60-e255-4062-91d1-36d7b4ab2ea5', ei.[ID], 'E1EB3322-9C5D-434A-BA67-9D80FD42B6E2', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_OwnerEmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '9fc77788-ba03-4a5e-ab36-30498cd63699', '4697F309-CD43-42DD-A2B5-2747473E5B98', 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_PipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_PipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '3d1be43f-9e96-4447-94c5-782ab273eef3', ei.[ID], 'E312648F-26D1-4935-AE68-A2122F05648C', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_PipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '6c2b9306-a23a-4ab8-9ed3-1f672ca74376', '4697F309-CD43-42DD-A2B5-2747473E5B98', 'PK_ForecastSnapshot', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND existing.[Name] = 'PK_ForecastSnapshot');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'af564151-b35d-46b0-a3d9-f5034715ae99', ei.[ID], 'B0B9F712-25E9-4C08-AB2A-6528E7B5A33C', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND ei.[Name] = 'PK_ForecastSnapshot' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a529408b-4e99-41a5-ab89-082365741b3d', '49B11108-EDB9-41F8-AE0F-959FFB95285B', 'PK_AccountType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '49B11108-EDB9-41F8-AE0F-959FFB95285B' AND existing.[Name] = 'PK_AccountType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'd75d2b12-eb2f-4479-9cea-33443cf47518', ei.[ID], 'FB298584-BB0C-4B59-9777-E9914D05B68C', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '49B11108-EDB9-41F8-AE0F-959FFB95285B' AND ei.[Name] = 'PK_AccountType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a9d13444-ec37-4f17-a6fa-6380eba8725e', '49B11108-EDB9-41F8-AE0F-959FFB95285B', 'UQ_AccountType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '49B11108-EDB9-41F8-AE0F-959FFB95285B' AND existing.[Name] = 'UQ_AccountType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c3a8c8f7-41ad-409f-930f-ab56b1c16b7a', ei.[ID], 'D089ED23-EA69-48A4-B43A-D633CCBD04EC', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '49B11108-EDB9-41F8-AE0F-959FFB95285B' AND ei.[Name] = 'UQ_AccountType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '5706fdd9-e66c-4215-9aca-988e93c4b4a2', '4C180A97-7A9A-4277-8A97-1632A19CB22D', 'PK_BuyingRoleType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4C180A97-7A9A-4277-8A97-1632A19CB22D' AND existing.[Name] = 'PK_BuyingRoleType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '41c1b775-16c0-474f-afc3-a36c9469efce', ei.[ID], 'E451433A-3564-4DFD-9787-2B7793B42818', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4C180A97-7A9A-4277-8A97-1632A19CB22D' AND ei.[Name] = 'PK_BuyingRoleType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b46ba881-8c1e-4642-8e51-5f12704472b2', '4C180A97-7A9A-4277-8A97-1632A19CB22D', 'UQ_BuyingRoleType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4C180A97-7A9A-4277-8A97-1632A19CB22D' AND existing.[Name] = 'UQ_BuyingRoleType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4c56205e-1821-4725-88c8-bcb8d8802874', ei.[ID], 'ED556C35-5205-4F09-98E2-BCFA356474D6', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4C180A97-7A9A-4277-8A97-1632A19CB22D' AND ei.[Name] = 'UQ_BuyingRoleType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '9684ce72-02fd-4b8c-b266-ae4d6396ee94', '521B0001-BBDC-4E58-9140-84684053E091', 'IDX_AUTO_MJ_FKEY_PipelineCompany_CompanyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineCompany_CompanyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '8ee93aad-56e7-468e-9624-0fade1ef2fd7', ei.[ID], 'A40A7C69-895D-4FF3-9F73-7E5CE26014E7', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineCompany_CompanyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8aff9e47-9bb3-451d-8dd0-6888f2c12e99', '521B0001-BBDC-4E58-9140-84684053E091', 'IDX_AUTO_MJ_FKEY_PipelineCompany_PipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineCompany_PipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c1fabc96-ddc3-4451-b150-1fd6a9304017', ei.[ID], 'BE0AE21A-E34E-475E-AB64-736786C1B6ED', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineCompany_PipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '2d46963e-53cc-408b-8bd4-234f82e0e18e', '521B0001-BBDC-4E58-9140-84684053E091', 'PK_PipelineCompany', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND existing.[Name] = 'PK_PipelineCompany');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'bd707716-d9b4-4ab7-89ab-3d43342cf40f', ei.[ID], '3E69C865-0F3A-4C4E-9AAD-B3EBD07E9B4B', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'PK_PipelineCompany' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '592c25b8-b706-4c45-b72e-c243a2396c56', '521B0001-BBDC-4E58-9140-84684053E091', 'UQ_PipelineCompany_Pipeline_Company', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND existing.[Name] = 'UQ_PipelineCompany_Pipeline_Company');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '80ede7e0-9aa8-4767-9bcc-b1982c97615b', ei.[ID], 'BE0AE21A-E34E-475E-AB64-736786C1B6ED', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'UQ_PipelineCompany_Pipeline_Company' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '86636102-8c75-4a12-972b-990b9eb2e8c6', ei.[ID], 'A40A7C69-895D-4FF3-9F73-7E5CE26014E7', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'UQ_PipelineCompany_Pipeline_Company' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'd31d8aff-91a7-4179-9360-1a49fb47f458', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_BuyingRoleTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_BuyingRoleTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'a2ce238e-89f0-43c1-8818-d8de7ef9cc23', ei.[ID], '24ACC083-5F20-4C7C-B71A-900A524D42DC', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_BuyingRoleTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'c976a985-3db4-4638-98a7-7a19498e4aae', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_LeadSourceTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_LeadSourceTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '8b535b29-ea45-48d4-b25c-3a010173d3be', ei.[ID], 'BD342BE3-CA2E-496C-8C8E-6AFF70BC62A9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_LeadSourceTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '852415d4-87b0-4faa-bff8-ebb7e4718fb0', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_LifecycleStageTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_LifecycleStageTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '28e4bd0c-baa0-4e07-9469-0700a5e87f3f', ei.[ID], '61651CE0-2DFD-4B70-A354-D00089C121B8', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_LifecycleStageTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '25c2aba5-5b5d-46f6-93d3-1de2bb13f191', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_OwnerEmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_OwnerEmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '5d262fc4-2e9e-4458-a9b0-a7e0612ef6e5', ei.[ID], 'D1B8C35F-730E-4421-B45A-A4F7F0C1AC62', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_OwnerEmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '96818b5a-a3ce-455b-b605-5faffc2b5112', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'PK_SalesContact', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'PK_SalesContact');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '346705b3-6816-4642-8cff-ae61ebafe2a1', ei.[ID], '4EB983C7-243C-45C3-B800-9A1197FABAC1', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'PK_SalesContact' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'c99deaa8-5a45-4e35-9374-e6740997de31', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_ChangedByUserID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ChangedByUserID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b35dd1ab-4883-4c2e-808d-dca58afc8c43', ei.[ID], 'D2E9820E-2985-416A-BD6B-C037C1DEF697', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ChangedByUserID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '667e2d05-fb88-442c-b0df-4c78bc394ca1', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_DealID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_DealID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '13039c98-ef25-44c3-870d-147196d72965', ei.[ID], '4C6C0DF7-FC4D-4E90-B753-0FC4265BB566', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_DealID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '4f8b3ace-87ef-427e-bb28-21a367a95491', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromDealStatusTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromDealStatusTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2fd1daab-8dcc-4145-ab49-e889f57c7e3c', ei.[ID], 'F86AFD35-678E-4E26-880A-0D14EF6EDAF9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromDealStatusTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'bd3b02b9-e01c-4d46-ae15-1ee8a0acf029', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromStageID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromStageID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '467d9699-d9b7-4cea-abe8-b64e93ce3170', ei.[ID], 'EC8C7822-8208-4AF8-98CF-4BD19CB7B5D8', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromStageID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'f4bba709-c613-4a87-aff7-ce20ce23140c', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToDealStatusTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToDealStatusTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '9c15bd23-b61a-474b-b008-3d01c30f1e9e', ei.[ID], '840C2113-CCC2-40DF-8D98-E50F9DC962AF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToDealStatusTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'ff5830ef-2849-43c9-ab40-6aa14e6908c0', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToStageID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToStageID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4e752bbb-c85a-4211-82f3-4f9485cd88dd', ei.[ID], 'AC8CD315-8FE5-437D-9A73-7EFBE51986BD', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToStageID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'feb947ba-133a-4592-bd62-9d8bb9842804', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'PK_DealStageEvent', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'PK_DealStageEvent');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '9bb48369-ef68-4acb-a763-ed5cea35a5ea', ei.[ID], '10A4676A-E4A8-4493-A402-6EE437DC27AC', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'PK_DealStageEvent' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '585937b1-970b-4b70-be34-099bd56edc0c', '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07', 'IDX_AUTO_MJ_FKEY_DealType_DefaultPipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealType_DefaultPipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'a6b1c34b-2435-4fa1-a942-85f7819aefba', ei.[ID], 'B4422E44-1D01-4FD7-B181-3D8023C75870', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealType_DefaultPipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b461fe26-ca36-4db2-a1b2-3d68aedd904f', '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07', 'PK_DealType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND existing.[Name] = 'PK_DealType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2c3f24f2-5fde-424e-8157-e25cc5069a8c', ei.[ID], 'F2190A26-B0CB-4411-9ED9-66B124AD0390', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND ei.[Name] = 'PK_DealType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '630b9ace-9d13-49a3-91db-f2520e10228f', '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07', 'UQ_DealType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND existing.[Name] = 'UQ_DealType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2ee53c47-3a6b-4524-8a60-d2705dcdbb31', ei.[ID], '83BA89C2-9780-4D9F-BE44-19511BDA0D4D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND ei.[Name] = 'UQ_DealType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '7103a20b-c6a3-47d0-adc2-c061476d5a9a', '69B5DBE6-F0A4-4291-9947-0B2B8129F349', 'IDX_AUTO_MJ_FKEY_DealPaymentSchedule_DealID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealPaymentSchedule_DealID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'ce4b1930-2a20-4142-81f9-202d1f366249', ei.[ID], 'B651353F-55E4-4DC9-9A93-8A2E9F34D5C2', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealPaymentSchedule_DealID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'c2b25efb-58ca-4ef1-98b4-b2905eebd61b', '69B5DBE6-F0A4-4291-9947-0B2B8129F349', 'PK_DealPaymentSchedule', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349' AND existing.[Name] = 'PK_DealPaymentSchedule');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1038167a-3505-4769-af0f-ccb15ad67fb0', ei.[ID], 'CB16E9CE-DBBA-4EA2-B545-30D10B0EF2EA', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349' AND ei.[Name] = 'PK_DealPaymentSchedule' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '12617c8b-220f-4d8a-b787-85b5fc9141b4', '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212', 'PK_LeadSourceType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212' AND existing.[Name] = 'PK_LeadSourceType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b77b17e6-c776-4be4-95b2-44b9e00fc968', ei.[ID], 'D0B332C9-D291-4FEA-88CB-68E02583F7A9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212' AND ei.[Name] = 'PK_LeadSourceType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'f6faa900-d4d1-4f73-88b8-8378b30426e8', '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212', 'UQ_LeadSourceType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212' AND existing.[Name] = 'UQ_LeadSourceType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'cef7d428-41a9-4c8f-8b2f-973a031a2051', ei.[ID], 'B7A8F067-8E74-428F-9B10-3648FFDC0C5F', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212' AND ei.[Name] = 'UQ_LeadSourceType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '90ae43d1-69a4-4684-9b58-75df197f865e', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_AccountID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_AccountID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'bbbd20cc-bfd8-4c2e-82b4-7e1b12cc324b', ei.[ID], '67A21862-5E5A-4597-AF82-32CB0C4CF1C4', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_AccountID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a483ebb4-5a88-4558-bb67-c19b023aafa2', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_BillingContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_BillingContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '83f27473-f880-4bdd-9f98-86369600b109', ei.[ID], '95BFECF9-D5DF-415D-955C-890F48086E91', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_BillingContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'd5e30ad5-eea1-4433-9fba-170fb8c4449c', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'fd3ed94c-fce1-4e04-97d6-a908edf34dff', ei.[ID], '5AF08107-39E1-480C-A468-5F4045E9766D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '2477ede0-90ad-4309-8b0c-b9dd5077e5a9', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_CompanyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_CompanyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '9b4857f8-7bf5-467a-8ada-3a93d2e9f057', ei.[ID], 'A4B19A26-071E-4BA8-8ADD-43317EF70061', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_CompanyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '86b58e10-5eb7-4aca-b960-4a2a4ed2ffe5', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_ContractID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ContractID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1821b7c4-793e-4e97-a893-04f35d0f0b24', ei.[ID], '61862F6F-2A93-4EA1-B828-3772CC49E197', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ContractID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '06c342b2-39cd-47e6-b2f0-babd572ffcd5', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_CurrencyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_CurrencyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1836e333-280b-4ee6-957a-117cdb846b58', ei.[ID], '56E0AEA4-670E-4362-9854-3925B1FB215A', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_CurrencyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b522049b-679f-4add-8495-65f5b24d6081', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '0d52ee9d-7f89-4b31-ac1a-6cda59461c0e', ei.[ID], '75BF53E1-5672-4EA9-967D-2F7FA88295B4', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '84c5eeff-fb5e-4de1-bba5-7609f54beea7', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_DealTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_DealTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1620924a-cb56-47cc-bcb6-34ee479dfc45', ei.[ID], '0BDEAB6B-9097-4642-9729-8A844D3C5234', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_DealTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '3f4237cc-33cb-49e6-848f-fc55287c554a', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'e3361977-72d7-475a-8a3a-531da8eccb82', ei.[ID], 'DA3030D4-6116-486F-8D17-D82FE5B0A897', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '5b83e8fb-bb46-4b1e-ae0b-e342f8415c86', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '419985dc-6f67-41a1-9382-b42d83d06905', ei.[ID], '9189D6FA-01DB-4BF1-A2E0-72754545FF89', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '7d972628-d5fe-4094-b528-72afc22662d8', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_LossReasonID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_LossReasonID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'cafca86a-f076-450e-bd6f-b9db054f5ec0', ei.[ID], '29249262-815C-4409-8064-485FA9BBD09A', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_LossReasonID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '03acf4f2-444a-4017-a046-72ca6dc7d9d6', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_OrderID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_OrderID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '788cdd14-c949-4404-a78b-be90d5f2aca1', ei.[ID], '34BB232D-184C-4233-8E37-92AF616EEDC7', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_OrderID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'e00dbeea-d2d3-4392-8e76-351aed5d1b7b', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'df9821d0-a518-432d-b254-14dc7adf2bd8', ei.[ID], 'C9F4CB38-D4FA-4C5B-9CF0-EBA5571AB52D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a69eb7c3-8ec0-485f-bd80-3619778e51c9', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_PipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'f3f6e30e-6e77-4820-81b1-5652d20f4a9a', ei.[ID], '35BA5F17-3D6F-473D-AC3B-6B0FC38F7312', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '3ffbf2dc-ab92-43d6-bdc6-79c1edd28513', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_PipelineStageID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PipelineStageID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '3422e62e-9517-49c9-b5b4-e6b4add8eea1', ei.[ID], 'ED9DE568-D306-491D-8926-26B8209BB360', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PipelineStageID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '68709d28-ab9d-43f5-be0d-ca62243d3684', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'cef3963a-92bf-4dcf-8b39-707942c2136e', ei.[ID], '15EE2878-83D2-4D3F-8010-E53132678BBC', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '4dbdad9e-d039-46a4-ae1a-0c0dff616c16', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'ace94de0-16ac-43f6-bea0-095669fda6e8', ei.[ID], '109A68CB-0A14-4ABC-B9EC-779CDD159B7A', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '24eb62ba-a6dc-401d-b30a-fe552a4e72ff', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_RenewsContractID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_RenewsContractID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '9b4a4cb6-caa4-4080-b28c-6e8ea8c787d3', ei.[ID], '8023C8F2-325E-4C73-8305-075D89227E12', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_RenewsContractID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'f6336abc-8fad-4f84-b5d4-f848f35cd507', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IX_Deal_ProposalArtifactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, '([ProposalArtifactID] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IX_Deal_ProposalArtifactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '78e6fb6a-e591-4d3e-a027-6d79c2f7bed1', ei.[ID], '109A68CB-0A14-4ABC-B9EC-779CDD159B7A', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IX_Deal_ProposalArtifactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8340fa3d-d1b5-48f3-bf88-b2ae0239e174', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'PK_Deal', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'PK_Deal');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '30476ea2-6e0d-40b1-bb83-865a26c27818', ei.[ID], '3D52AFFE-C851-46F7-8C49-5263BECB0C9B', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'PK_Deal' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8085fc17-4147-4167-a9e3-c23a56a54e41', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'UQ_Deal_DealNumber', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([DealNumber] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'UQ_Deal_DealNumber');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'd21191c6-391d-4d62-881d-a3e0b2c4862e', ei.[ID], '939FFD49-39DA-4200-BE2E-906F14FE50E1', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'UQ_Deal_DealNumber' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'e9d8b2f5-964a-4341-a015-479151ddc704', '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A', 'PK_LifecycleStageType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A' AND existing.[Name] = 'PK_LifecycleStageType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '24a6b981-2b70-4872-a9f7-c7554137fab5', ei.[ID], '0E9718DB-D7A4-4558-BFEB-9E8AB57157B9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A' AND ei.[Name] = 'PK_LifecycleStageType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'f625585f-973d-470c-b8f1-56d61333ac7a', '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A', 'UQ_LifecycleStageType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A' AND existing.[Name] = 'UQ_LifecycleStageType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1059dad7-1a19-49a1-9890-f0d16135d68a', ei.[ID], '6C6F94B0-1679-4042-9F1E-BFAE7E833C2F', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A' AND ei.[Name] = 'UQ_LifecycleStageType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'ac91a2f7-ce68-464f-93ce-d468d5360c95', '827FE4A6-F190-4D4C-A042-9A31FD695886', 'PK_LossReason', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '827FE4A6-F190-4D4C-A042-9A31FD695886' AND existing.[Name] = 'PK_LossReason');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'd583ea59-2901-4095-ad0c-5fb58ed98c85', ei.[ID], '2F313073-9122-49FF-95BF-B298CD1ACB1E', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '827FE4A6-F190-4D4C-A042-9A31FD695886' AND ei.[Name] = 'PK_LossReason' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a9e7bd0c-6df3-42bd-b0a6-de61455628fa', '827FE4A6-F190-4D4C-A042-9A31FD695886', 'UQ_LossReason_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '827FE4A6-F190-4D4C-A042-9A31FD695886' AND existing.[Name] = 'UQ_LossReason_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '298e4756-4b99-445f-9dee-546eb461f9b8', ei.[ID], '0381B815-BE60-4CBA-951A-963A3A5CB10D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '827FE4A6-F190-4D4C-A042-9A31FD695886' AND ei.[Name] = 'UQ_LossReason_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b13b0384-7b69-45d5-9615-0917b7e7515f', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_CompanyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_CompanyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '3263a793-8bf1-4aff-991a-00d1f6b08805', ei.[ID], '0621F6C2-AB9D-4FEC-A43B-E30D04DE8510', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_CompanyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8b4634cc-be6a-4013-8705-616c5bdb8327', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_DealDigestAudienceTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_DealDigestAudienceTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '64d91aff-8553-4b53-a5fa-54fdcc80e1d2', ei.[ID], '89CCCBE5-36DB-4DA6-BD69-EAC1819CD304', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_DealDigestAudienceTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '76d3a343-5110-4bd9-9034-6c7ca4205c30', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_EmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_EmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '013a57fe-0aed-444b-8937-ef65f85baa7b', ei.[ID], '1AEDE892-EC14-4FD6-AFF4-CFEA9FEBA337', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_EmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '57dd3455-ebbc-415f-a591-b0edfeb8c2fd', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'PK_DealDigestRecipient', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'PK_DealDigestRecipient');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '7fb1bd0f-2bd9-4b23-95c3-acd5771c01ed', ei.[ID], 'A55DA574-D8CD-40A3-B21C-C5C36C587470', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'PK_DealDigestRecipient' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a8455435-94fa-4f08-8898-54babf1b7b63', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'UQ_DealDigestRecipient', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'UQ_DealDigestRecipient');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '16c6572f-307a-43c6-817c-ec324ef525e0', ei.[ID], '89CCCBE5-36DB-4DA6-BD69-EAC1819CD304', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'UQ_DealDigestRecipient' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '41ba1d5d-d529-461f-aaf1-a232b78ed8c2', ei.[ID], '0621F6C2-AB9D-4FEC-A43B-E30D04DE8510', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'UQ_DealDigestRecipient' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'da04f026-cec2-4c4c-809d-ca7e002ad703', ei.[ID], '1AEDE892-EC14-4FD6-AFF4-CFEA9FEBA337', NULL, 3, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'UQ_DealDigestRecipient' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 3);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '13161e29-6b4d-4bfd-980c-304a71a06905', '862535EB-36DD-4434-8B4E-E256363E781F', 'IDX_AUTO_MJ_FKEY_DealContactRole_BuyingRoleTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_BuyingRoleTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '02bdf0dd-6c65-44e8-a012-3eabc46d46e8', ei.[ID], 'A9C8C155-969C-4ED9-BA66-0B8FE92EC0DF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_BuyingRoleTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '40b74d2a-f7c6-463d-9ae5-bf3f12837a0f', '862535EB-36DD-4434-8B4E-E256363E781F', 'IDX_AUTO_MJ_FKEY_DealContactRole_DealID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_DealID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'aa547f81-59a4-4e1d-bafa-4ac896d0f4f6', ei.[ID], 'C1721890-7366-43D2-AF96-2DB77CCB5EBF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_DealID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'bc10f446-03fd-40ec-b663-183657e4c782', '862535EB-36DD-4434-8B4E-E256363E781F', 'IDX_AUTO_MJ_FKEY_DealContactRole_SalesContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_SalesContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '62b781a4-9faf-4b5a-8772-f51b10e55482', ei.[ID], '9BC78A7F-4FF8-4707-8613-C0A960B71814', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_SalesContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '3179ba82-b7cb-4c30-be1a-b00dcb8b455d', '862535EB-36DD-4434-8B4E-E256363E781F', 'PK_DealContactRole', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'PK_DealContactRole');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'e29fe6ac-65a4-4a7c-a274-0e76bb723017', ei.[ID], '1020CC8D-B098-4B35-A5FB-610F9AB91531', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'PK_DealContactRole' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'c2042660-835f-4182-952c-db622d13b1da', '862535EB-36DD-4434-8B4E-E256363E781F', 'UQ_DealContactRole_Deal_Contact_Role', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([BuyingRoleTypeID] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'UQ_DealContactRole_Deal_Contact_Role');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'ed6dc29c-c318-4a6d-b262-fb2d0d94e296', ei.[ID], 'C1721890-7366-43D2-AF96-2DB77CCB5EBF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'UQ_DealContactRole_Deal_Contact_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '9ef4708e-af0b-4098-a58d-3fe0510fd851', ei.[ID], '9BC78A7F-4FF8-4707-8613-C0A960B71814', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'UQ_DealContactRole_Deal_Contact_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '06a2ffcd-dde9-4f1e-915e-9ed6afab6b80', ei.[ID], 'A9C8C155-969C-4ED9-BA66-0B8FE92EC0DF', NULL, 3, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'UQ_DealContactRole_Deal_Contact_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 3);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'cdcd1de6-e51c-424a-95f2-8d0b044ce880', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b4303f5d-f170-4421-b1ce-0a6b2816902f', ei.[ID], '0D529B08-FBB3-4A99-A670-55C517E27F97', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '5677d308-fb20-42b4-834a-c00930581d03', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealRoleID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealRoleID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '5892fa89-c328-472f-9f02-d7977887a7e0', ei.[ID], '2D29B870-916F-4DD2-A499-E7AD018DFEED', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealRoleID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '88b7b0e5-01fc-4824-a10f-85dcad2e41d9', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'IDX_AUTO_MJ_FKEY_DealTeamMember_EmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_EmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '26ed6eb9-87e8-440a-a191-1a3261ddd231', ei.[ID], 'D5C7EF81-EFD5-46CE-ABCC-B76C7F39D5C3', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_EmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '71affa2b-73e0-4bb6-b4b5-4b8aa9813fcc', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'IDX_AUTO_MJ_FKEY_DealTeamMember_PersonID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_PersonID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'bd6190cc-d4ef-418e-adc9-f945a2d04968', ei.[ID], '6ADB00D1-C166-43D8-815E-7A458CD79DBF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_PersonID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a6fbcb89-9898-40ee-bf3e-c5b597b5ce69', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'PK_DealTeamMember', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'PK_DealTeamMember');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'ccc0bfee-a259-48ea-8fc8-9b60b7060147', ei.[ID], '53E3C210-F294-4A2B-9B9D-A69C5D0796D8', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'PK_DealTeamMember' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8635606a-db95-428f-94e9-49fd49f19fd4', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'UQ_DealTeamMember_Deal_Employee_Role', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([EmployeeID] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'UQ_DealTeamMember_Deal_Employee_Role');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'fcfc8bfe-9a9c-43f9-b222-5cba949a7daa', ei.[ID], '0D529B08-FBB3-4A99-A670-55C517E27F97', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Employee_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b9cda613-2981-4435-b550-0bf08791f0d7', ei.[ID], 'D5C7EF81-EFD5-46CE-ABCC-B76C7F39D5C3', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Employee_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '5409eb3f-1481-4df3-b604-60c16ceba877', ei.[ID], '2D29B870-916F-4DD2-A499-E7AD018DFEED', NULL, 3, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Employee_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 3);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'efeee11c-1db1-499e-ab37-12e26594cc78', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'UQ_DealTeamMember_Deal_Person_Role', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([PersonID] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'UQ_DealTeamMember_Deal_Person_Role');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '0c758956-9ec3-420d-a027-4f058d0c9187', ei.[ID], '0D529B08-FBB3-4A99-A670-55C517E27F97', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Person_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1aea1bd0-5561-4597-a68c-2121ea962afa', ei.[ID], '6ADB00D1-C166-43D8-815E-7A458CD79DBF', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Person_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4621ec5f-3639-4057-8905-eaffb1ef04ec', ei.[ID], '2D29B870-916F-4DD2-A499-E7AD018DFEED', NULL, 3, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Person_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 3);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '1e2d97f0-0a23-4da5-a6bc-7bd2c77d0241', 'B16A4047-9415-4F1B-9F6C-59104E788C53', 'PK_DealDigestAudienceType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'B16A4047-9415-4F1B-9F6C-59104E788C53' AND existing.[Name] = 'PK_DealDigestAudienceType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '8ca6a49b-2fea-4c49-aaa3-a228f32cbd26', ei.[ID], 'AD7259CD-C7E9-4599-B118-2748BEB3B1B4', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'B16A4047-9415-4F1B-9F6C-59104E788C53' AND ei.[Name] = 'PK_DealDigestAudienceType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'e88c589e-7f39-4da0-a6f9-df262d0adc78', 'B16A4047-9415-4F1B-9F6C-59104E788C53', 'UQ_DealDigestAudienceType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'B16A4047-9415-4F1B-9F6C-59104E788C53' AND existing.[Name] = 'UQ_DealDigestAudienceType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'bb8f46ca-e13c-454e-aa1e-064a306359f1', ei.[ID], '413E6BB6-7AB6-4987-9149-B6CE0D9A8729', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'B16A4047-9415-4F1B-9F6C-59104E788C53' AND ei.[Name] = 'UQ_DealDigestAudienceType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'fb65bbdd-64df-410b-9cc6-912d9a580082', 'B3CC65A2-DF0B-4AD8-8749-152329A2C27B', 'PK_DealSequence', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'B3CC65A2-DF0B-4AD8-8749-152329A2C27B' AND existing.[Name] = 'PK_DealSequence');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '948d0932-643c-457f-833d-ba5a2317ed47', ei.[ID], '77300090-4072-4057-943F-9F7EB3DD32B9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'B3CC65A2-DF0B-4AD8-8749-152329A2C27B' AND ei.[Name] = 'PK_DealSequence' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'bd64b726-11c4-4b89-bbcb-3194ebeaaa32', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'IDX_AUTO_MJ_FKEY_PipelineStage_DealStatusTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_DealStatusTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '8cd281c6-0883-458a-b55e-8ecbe4d0255a', ei.[ID], '6253588B-74EA-40D9-8570-DF7598707CE5', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_DealStatusTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '96887988-f7f3-4625-8cd5-41921017967b', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'IDX_AUTO_MJ_FKEY_PipelineStage_ForecastCategoryTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_ForecastCategoryTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b5075b01-a5c1-4593-9121-38c2e4699cda', ei.[ID], '4B223671-577D-46EA-B2FB-45ADE476F20E', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_ForecastCategoryTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '0ad1ec33-f784-4cc1-abc8-de79932ed97f', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'IDX_AUTO_MJ_FKEY_PipelineStage_PipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_PipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '21205cb8-86b1-4abf-a988-2f4510f8bd88', ei.[ID], '9831CCCA-264C-4A90-BD2A-E454D50F4399', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_PipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '52ba63fc-c19a-4eb1-bedf-365de73ecca3', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'PK_PipelineStage', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'PK_PipelineStage');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '95870f25-2663-4bd1-ac10-85ebf139d641', ei.[ID], '6CD18772-D751-4E59-AD22-239CC68555B6', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'PK_PipelineStage' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '59241bcc-7200-4e16-86e3-0e5ac2e454ec', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'UQ_PipelineStage_Pipeline_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'UQ_PipelineStage_Pipeline_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '9680b263-8814-4a4b-98a3-b0be9d6fa64b', ei.[ID], '9831CCCA-264C-4A90-BD2A-E454D50F4399', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'UQ_PipelineStage_Pipeline_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'e9eb2aab-08a5-457d-af22-c871f3174487', ei.[ID], '631533C1-1C08-41D1-95A0-361213F67464', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'UQ_PipelineStage_Pipeline_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '0815fe91-1258-460e-a4f2-e079d0829326', 'DF087A57-A6C1-4EDC-9C52-EB784D95287C', 'PK_ForecastCategoryType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'DF087A57-A6C1-4EDC-9C52-EB784D95287C' AND existing.[Name] = 'PK_ForecastCategoryType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '61a5a248-0525-4b71-a031-90e58ff6bb15', ei.[ID], '1CA6636C-7338-4FCC-8999-FAE3F19D0177', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'DF087A57-A6C1-4EDC-9C52-EB784D95287C' AND ei.[Name] = 'PK_ForecastCategoryType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8b2fddc9-50d3-4e1b-b4d1-8efd0a21034d', 'DF087A57-A6C1-4EDC-9C52-EB784D95287C', 'UQ_ForecastCategoryType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'DF087A57-A6C1-4EDC-9C52-EB784D95287C' AND existing.[Name] = 'UQ_ForecastCategoryType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'a849b8e7-e44e-4ea6-8086-fb17949a619c', ei.[ID], '3D82385D-F861-4327-8C10-94C0C6735807', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'DF087A57-A6C1-4EDC-9C52-EB784D95287C' AND ei.[Name] = 'UQ_ForecastCategoryType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '32cdc0ca-f75e-4d17-b5d0-9e95572a0115', 'F1C22449-8F48-42A8-945C-CBE2EFD9E847', 'PK_DealRole', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F1C22449-8F48-42A8-945C-CBE2EFD9E847' AND existing.[Name] = 'PK_DealRole');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '360d32de-923a-4829-ac76-324609631eb6', ei.[ID], '04B57698-4FBA-49BE-9B6C-197B73AA515F', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F1C22449-8F48-42A8-945C-CBE2EFD9E847' AND ei.[Name] = 'PK_DealRole' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'dc2709e3-a5d3-4e7c-9c89-dbdaf5078f33', 'F1C22449-8F48-42A8-945C-CBE2EFD9E847', 'UQ_DealRole_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F1C22449-8F48-42A8-945C-CBE2EFD9E847' AND existing.[Name] = 'UQ_DealRole_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '0ca5bec0-e3d4-4fc1-bbfa-9f1f6b08da73', ei.[ID], 'D50F03B2-5145-497F-AA7A-82762092BE88', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F1C22449-8F48-42A8-945C-CBE2EFD9E847' AND ei.[Name] = 'UQ_DealRole_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8ceb5b1c-39c1-49f8-b8c7-dcb91844468e', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneePersonID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneePersonID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '46f842b9-2902-4816-8613-d27d34fb3a75', ei.[ID], '7492F4EC-A889-4CC7-9082-29652DA221F4', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneePersonID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '0544506f-ff42-4c75-becf-99e4c4c2d97f', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneeRoleID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneeRoleID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'a5c02372-c503-434c-a254-bedda663fb01', ei.[ID], 'C4A1A7E3-F222-4D37-9DC4-409BCA411C4F', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneeRoleID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b9d3aa9d-9826-4c50-b5fe-07facbcb16bb', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'IDX_AUTO_MJ_FKEY_Pipeline_DealTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_DealTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'dae9ceb7-b75f-4dde-b7c5-e5947205dbd1', ei.[ID], 'FD9BD0BD-1DE1-43AC-8508-059304F8B362', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_DealTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'cacdf59c-1fdc-4dc6-b03e-fe44f9b04893', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'IDX_AUTO_MJ_FKEY_Pipeline_DefaultForecastCategoryTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_DefaultForecastCategoryTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'cb296763-cdb2-41b9-8274-77e06e162c35', ei.[ID], '66FD46A6-1AAF-4DD2-A4B0-F1B6B5C9D9D2', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_DefaultForecastCategoryTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'd530dc01-c55c-4c3a-90ef-f3e1c95cbb69', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'PK_Pipeline', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'PK_Pipeline');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '876ef902-8b58-481b-9a86-695f685e7394', ei.[ID], '84FBEAAC-5A75-47C3-A025-5A4A7589A62D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'PK_Pipeline' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);

/* Create IS-A parent field LinkedCompanyID on MJ_BizApps_Sales: Sales Accounts */
IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE [ID] = '1dd65ef9-2509-4068-a10e-94a75f427f42' OR ([EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND [Name] = 'LinkedCompanyID')) BEGIN
               INSERT INTO [${mjSchema}].[EntityField] (
                  [ID], [EntityID], [Name], [Type], [AllowsNull],
                  [Length], [Precision], [Scale],
                  [Sequence], [IsVirtual], [AllowUpdateAPI],
                  [IsPrimaryKey], [IsUnique],
                  [RelatedEntityID], [RelatedEntityFieldName], [RelatedEntityDisplayType],
                  [IncludeRelatedEntityNameFieldInBaseView],
                  [__mj_CreatedAt], [__mj_UpdatedAt])
               VALUES (
                  '1dd65ef9-2509-4068-a10e-94a75f427f42', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'LinkedCompanyID',
                  'uniqueidentifier', 1,
                  16, 0, 0,
                  (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'), 1, 1, 0, 0,
                  'D4238F34-2837-EF11-86D4-6045BDEE16E6', 'ID', 'Search',
                  0,
                  GETUTCDATE(), GETUTCDATE())
               END;

/* Update entity timestamp for MJ_BizApps_Sales: Sales Accounts after IS-A field sync */
UPDATE [${mjSchema}].[Entity] SET [__mj_UpdatedAt]=GETUTCDATE() WHERE ID='15A9B6F8-9566-4A37-8588-2D00E8F1CB9A';

/* Create IS-A parent field SupervisorPersonID on MJ_BizApps_Sales: Sales Contacts */
IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE [ID] = 'a163affa-5505-46b1-9639-c200762ad978' OR ([EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND [Name] = 'SupervisorPersonID')) BEGIN
               INSERT INTO [${mjSchema}].[EntityField] (
                  [ID], [EntityID], [Name], [Type], [AllowsNull],
                  [Length], [Precision], [Scale],
                  [Sequence], [IsVirtual], [AllowUpdateAPI],
                  [IsPrimaryKey], [IsUnique],
                  [RelatedEntityID], [RelatedEntityFieldName], [RelatedEntityDisplayType],
                  [IncludeRelatedEntityNameFieldInBaseView],
                  [__mj_CreatedAt], [__mj_UpdatedAt])
               VALUES (
                  'a163affa-5505-46b1-9639-c200762ad978', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'SupervisorPersonID',
                  'uniqueidentifier', 1,
                  16, 0, 0,
                  (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D'), 1, 1, 0, 0,
                  '7A94ADA9-7880-4FAE-97D8-DB0E934C3F5F', 'ID', 'Search',
                  0,
                  GETUTCDATE(), GETUTCDATE())
               END;

/* Update entity timestamp for MJ_BizApps_Sales: Sales Contacts after IS-A field sync */
UPDATE [${mjSchema}].[Entity] SET [__mj_UpdatedAt]=GETUTCDATE() WHERE ID='530174B2-654E-4E14-BF28-3EF29AC9833D';

/* SQL text to update display name for field LinkedCompanyID */
UPDATE [${mjSchema}].[EntityField] SET [__mj_UpdatedAt]=GETUTCDATE(), DisplayName = 'Linked Company' WHERE ID = '1DD65EF9-2509-4068-A10E-94A75F427F42';

/* SQL text to update display name for field SupervisorPersonID */
UPDATE [${mjSchema}].[EntityField] SET [__mj_UpdatedAt]=GETUTCDATE(), DisplayName = 'Supervisor Person' WHERE ID = 'A163AFFA-5505-46B1-9639-C200762AD978';

/* SQL text to sync 4 entity field value row(s) for entity field ID 7C778BDC-EC7E-4275-B8BE-49792D542D0B */
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='BDF041E3-97E2-4F6A-B569-5BF9DAFAF7AF';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='344436F1-0B9E-4DBD-8CDA-E433B15C6FA3';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='B39AA5A0-5BF0-435D-B222-AD21E1E52B37';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='85305867-7BA6-48DC-8969-F6A93BB0B974';

/* SQL text to sync 4 entity field value row(s) for entity field ID 005D9CB1-80EB-45BA-B003-83C130881BB3 */
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='E36B0B84-421E-4467-81B1-87CF6469D6BE';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='6E4B51A5-0FEA-4E22-BE05-BC1589E3AC41';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='4E5E1052-ACBA-4DF7-BAD8-D9A77F1DA72D';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='10D95271-FB6A-4433-89AC-ADA9762BF476';

/* spCreate SQL for MJ_BizApps_Sales: Account Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Account Types
-- Item: spCreateAccountType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR AccountType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateAccountType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateAccountType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateAccountType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsCustomer bit = NULL,
    @IsProspect bit = NULL,
    @IsPartner bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[AccountType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [IsCustomer],
                [IsProspect],
                [IsPartner],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsCustomer, 0),
                ISNULL(@IsProspect, 0),
                ISNULL(@IsPartner, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[AccountType]
            (
                [Code],
                [Name],
                [Description],
                [IsCustomer],
                [IsProspect],
                [IsPartner],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsCustomer, 0),
                ISNULL(@IsProspect, 0),
                ISNULL(@IsPartner, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwAccountTypes] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateAccountType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateAccountType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateAccountType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Account Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateAccountType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateAccountType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateAccountType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Account Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Account Types
-- Item: spUpdateAccountType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR AccountType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateAccountType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateAccountType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateAccountType]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsCustomer bit = NULL,
    @IsProspect bit = NULL,
    @IsPartner bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[AccountType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [IsCustomer] = ISNULL(@IsCustomer, [IsCustomer]),
        [IsProspect] = ISNULL(@IsProspect, [IsProspect]),
        [IsPartner] = ISNULL(@IsPartner, [IsPartner]),
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwAccountTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwAccountTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateAccountType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateAccountType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateAccountType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the AccountType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateAccountType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateAccountType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateAccountType
ON [${flyway:defaultSchema}].[AccountType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[AccountType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[AccountType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Account Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateAccountType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateAccountType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateAccountType] TO [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Buying Role Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Buying Role Types
-- Item: spCreateBuyingRoleType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR BuyingRoleType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateBuyingRoleType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateBuyingRoleType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateBuyingRoleType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsDecisionMaker bit = NULL,
    @IsBlocker bit = NULL,
    @InfluenceWeight_Clear bit = 0,
    @InfluenceWeight decimal(5, 2) = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[BuyingRoleType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [IsDecisionMaker],
                [IsBlocker],
                [InfluenceWeight],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsDecisionMaker, 0),
                ISNULL(@IsBlocker, 0),
                CASE WHEN @InfluenceWeight_Clear = 1 THEN NULL ELSE ISNULL(@InfluenceWeight, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[BuyingRoleType]
            (
                [Code],
                [Name],
                [Description],
                [IsDecisionMaker],
                [IsBlocker],
                [InfluenceWeight],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsDecisionMaker, 0),
                ISNULL(@IsBlocker, 0),
                CASE WHEN @InfluenceWeight_Clear = 1 THEN NULL ELSE ISNULL(@InfluenceWeight, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwBuyingRoleTypes] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateBuyingRoleType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateBuyingRoleType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateBuyingRoleType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Buying Role Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateBuyingRoleType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateBuyingRoleType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateBuyingRoleType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Buying Role Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Buying Role Types
-- Item: spUpdateBuyingRoleType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR BuyingRoleType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateBuyingRoleType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateBuyingRoleType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateBuyingRoleType]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsDecisionMaker bit = NULL,
    @IsBlocker bit = NULL,
    @InfluenceWeight_Clear bit = 0,
    @InfluenceWeight decimal(5, 2) = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[BuyingRoleType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [IsDecisionMaker] = ISNULL(@IsDecisionMaker, [IsDecisionMaker]),
        [IsBlocker] = ISNULL(@IsBlocker, [IsBlocker]),
        [InfluenceWeight] = CASE WHEN @InfluenceWeight_Clear = 1 THEN NULL ELSE ISNULL(@InfluenceWeight, [InfluenceWeight]) END,
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwBuyingRoleTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwBuyingRoleTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateBuyingRoleType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateBuyingRoleType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateBuyingRoleType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the BuyingRoleType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateBuyingRoleType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateBuyingRoleType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateBuyingRoleType
ON [${flyway:defaultSchema}].[BuyingRoleType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[BuyingRoleType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[BuyingRoleType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Buying Role Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateBuyingRoleType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateBuyingRoleType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateBuyingRoleType] TO [cdp_Developer], [cdp_Integration];

/* Base View SQL for MJ_BizApps_Sales: Deal Contact Roles */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Contact Roles
-- Item: vwDealContactRoles
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Deal Contact Roles
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  DealContactRole
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDealContactRoles]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwDealContactRoles];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwDealContactRoles]
AS
SELECT
    d.*,
    mjBizAppsSalesDeal_DealID.[Name] AS [Deal],
    mjBizAppsSalesSalesContact_SalesContactID.[DisplayNameAndEmail] AS [SalesContact],
    mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID.[Name] AS [BuyingRoleType]
FROM
    [${flyway:defaultSchema}].[DealContactRole] AS d
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[Deal] AS mjBizAppsSalesDeal_DealID
  ON
    [d].[DealID] = mjBizAppsSalesDeal_DealID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[vwSalesContacts] AS mjBizAppsSalesSalesContact_SalesContactID
  ON
    [d].[SalesContactID] = mjBizAppsSalesSalesContact_SalesContactID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[BuyingRoleType] AS mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID
  ON
    [d].[BuyingRoleTypeID] = mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealContactRoles] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealContactRoles] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealContactRoles] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealContactRoles] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Deal Contact Roles */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Contact Roles
-- Item: Permissions for vwDealContactRoles
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealContactRoles] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealContactRoles] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealContactRoles] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealContactRoles] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Contact Roles */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Contact Roles
-- Item: spCreateDealContactRole
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealContactRole
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealContactRole]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealContactRole];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealContactRole]
    @ID uniqueidentifier = NULL,
    @DealID uniqueidentifier,
    @SalesContactID uniqueidentifier,
    @BuyingRoleTypeID_Clear bit = 0,
    @BuyingRoleTypeID uniqueidentifier = NULL,
    @Influence_Clear bit = 0,
    @Influence decimal(5, 2) = NULL,
    @Notes_Clear bit = 0,
    @Notes nvarchar(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealContactRole]
            (
                [ID],
                [DealID],
                [SalesContactID],
                [BuyingRoleTypeID],
                [Influence],
                [Notes]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @DealID,
                @SalesContactID,
                CASE WHEN @BuyingRoleTypeID_Clear = 1 THEN NULL ELSE ISNULL(@BuyingRoleTypeID, NULL) END,
                CASE WHEN @Influence_Clear = 1 THEN NULL ELSE ISNULL(@Influence, NULL) END,
                CASE WHEN @Notes_Clear = 1 THEN NULL ELSE ISNULL(@Notes, NULL) END
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealContactRole]
            (
                [DealID],
                [SalesContactID],
                [BuyingRoleTypeID],
                [Influence],
                [Notes]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @DealID,
                @SalesContactID,
                CASE WHEN @BuyingRoleTypeID_Clear = 1 THEN NULL ELSE ISNULL(@BuyingRoleTypeID, NULL) END,
                CASE WHEN @Influence_Clear = 1 THEN NULL ELSE ISNULL(@Influence, NULL) END,
                CASE WHEN @Notes_Clear = 1 THEN NULL ELSE ISNULL(@Notes, NULL) END
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealContactRoles] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealContactRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealContactRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealContactRole] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Contact Roles */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealContactRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealContactRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealContactRole] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Contact Roles */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Contact Roles
-- Item: spUpdateDealContactRole
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealContactRole
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealContactRole]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealContactRole];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealContactRole]
    @ID uniqueidentifier,
    @DealID uniqueidentifier = NULL,
    @SalesContactID uniqueidentifier = NULL,
    @BuyingRoleTypeID_Clear bit = 0,
    @BuyingRoleTypeID uniqueidentifier = NULL,
    @Influence_Clear bit = 0,
    @Influence decimal(5, 2) = NULL,
    @Notes_Clear bit = 0,
    @Notes nvarchar(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealContactRole]
    SET
        [DealID] = ISNULL(@DealID, [DealID]),
        [SalesContactID] = ISNULL(@SalesContactID, [SalesContactID]),
        [BuyingRoleTypeID] = CASE WHEN @BuyingRoleTypeID_Clear = 1 THEN NULL ELSE ISNULL(@BuyingRoleTypeID, [BuyingRoleTypeID]) END,
        [Influence] = CASE WHEN @Influence_Clear = 1 THEN NULL ELSE ISNULL(@Influence, [Influence]) END,
        [Notes] = CASE WHEN @Notes_Clear = 1 THEN NULL ELSE ISNULL(@Notes, [Notes]) END,
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealContactRoles] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealContactRoles]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealContactRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealContactRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealContactRole] TO [cdp_UI], [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealContactRole table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealContactRole]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealContactRole];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealContactRole
ON [${flyway:defaultSchema}].[DealContactRole]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealContactRole]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealContactRole] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Contact Roles */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealContactRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealContactRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealContactRole] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Deal Contact Roles */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Contact Roles
-- Item: spDeleteDealContactRole
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR DealContactRole
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteDealContactRole]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteDealContactRole];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteDealContactRole]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[DealContactRole]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealContactRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealContactRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealContactRole] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Deal Contact Roles */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealContactRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealContactRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealContactRole] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Digest Audience Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Digest Audience Types
-- Item: spCreateDealDigestAudienceType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealDigestAudienceType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealDigestAudienceType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealDigestAudienceType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealDigestAudienceType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(50),
    @Name nvarchar(100),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsPortfolioWide bit = NULL,
    @MinDaysLapsed_Clear bit = 0,
    @MinDaysLapsed int = NULL,
    @IncludeMissingCloseDate bit = NULL,
    @SendWhenEmpty bit = NULL,
    @GroupByCompany bit = NULL,
    @SubjectTemplate_Clear bit = 0,
    @SubjectTemplate nvarchar(255) = NULL,
    @IntroTemplate_Clear bit = 0,
    @IntroTemplate nvarchar(MAX) = NULL,
    @EmptyMessage_Clear bit = 0,
    @EmptyMessage nvarchar(500) = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealDigestAudienceType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [IsPortfolioWide],
                [MinDaysLapsed],
                [IncludeMissingCloseDate],
                [SendWhenEmpty],
                [GroupByCompany],
                [SubjectTemplate],
                [IntroTemplate],
                [EmptyMessage],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsPortfolioWide, 0),
                CASE WHEN @MinDaysLapsed_Clear = 1 THEN NULL ELSE ISNULL(@MinDaysLapsed, NULL) END,
                ISNULL(@IncludeMissingCloseDate, 1),
                ISNULL(@SendWhenEmpty, 0),
                ISNULL(@GroupByCompany, 1),
                CASE WHEN @SubjectTemplate_Clear = 1 THEN NULL ELSE ISNULL(@SubjectTemplate, NULL) END,
                CASE WHEN @IntroTemplate_Clear = 1 THEN NULL ELSE ISNULL(@IntroTemplate, NULL) END,
                CASE WHEN @EmptyMessage_Clear = 1 THEN NULL ELSE ISNULL(@EmptyMessage, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealDigestAudienceType]
            (
                [Code],
                [Name],
                [Description],
                [IsPortfolioWide],
                [MinDaysLapsed],
                [IncludeMissingCloseDate],
                [SendWhenEmpty],
                [GroupByCompany],
                [SubjectTemplate],
                [IntroTemplate],
                [EmptyMessage],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsPortfolioWide, 0),
                CASE WHEN @MinDaysLapsed_Clear = 1 THEN NULL ELSE ISNULL(@MinDaysLapsed, NULL) END,
                ISNULL(@IncludeMissingCloseDate, 1),
                ISNULL(@SendWhenEmpty, 0),
                ISNULL(@GroupByCompany, 1),
                CASE WHEN @SubjectTemplate_Clear = 1 THEN NULL ELSE ISNULL(@SubjectTemplate, NULL) END,
                CASE WHEN @IntroTemplate_Clear = 1 THEN NULL ELSE ISNULL(@IntroTemplate, NULL) END,
                CASE WHEN @EmptyMessage_Clear = 1 THEN NULL ELSE ISNULL(@EmptyMessage, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealDigestAudienceTypes] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestAudienceType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestAudienceType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestAudienceType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Digest Audience Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestAudienceType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestAudienceType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestAudienceType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Digest Audience Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Digest Audience Types
-- Item: spUpdateDealDigestAudienceType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealDigestAudienceType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealDigestAudienceType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealDigestAudienceType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealDigestAudienceType]
    @ID uniqueidentifier,
    @Code nvarchar(50) = NULL,
    @Name nvarchar(100) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsPortfolioWide bit = NULL,
    @MinDaysLapsed_Clear bit = 0,
    @MinDaysLapsed int = NULL,
    @IncludeMissingCloseDate bit = NULL,
    @SendWhenEmpty bit = NULL,
    @GroupByCompany bit = NULL,
    @SubjectTemplate_Clear bit = 0,
    @SubjectTemplate nvarchar(255) = NULL,
    @IntroTemplate_Clear bit = 0,
    @IntroTemplate nvarchar(MAX) = NULL,
    @EmptyMessage_Clear bit = 0,
    @EmptyMessage nvarchar(500) = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealDigestAudienceType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [IsPortfolioWide] = ISNULL(@IsPortfolioWide, [IsPortfolioWide]),
        [MinDaysLapsed] = CASE WHEN @MinDaysLapsed_Clear = 1 THEN NULL ELSE ISNULL(@MinDaysLapsed, [MinDaysLapsed]) END,
        [IncludeMissingCloseDate] = ISNULL(@IncludeMissingCloseDate, [IncludeMissingCloseDate]),
        [SendWhenEmpty] = ISNULL(@SendWhenEmpty, [SendWhenEmpty]),
        [GroupByCompany] = ISNULL(@GroupByCompany, [GroupByCompany]),
        [SubjectTemplate] = CASE WHEN @SubjectTemplate_Clear = 1 THEN NULL ELSE ISNULL(@SubjectTemplate, [SubjectTemplate]) END,
        [IntroTemplate] = CASE WHEN @IntroTemplate_Clear = 1 THEN NULL ELSE ISNULL(@IntroTemplate, [IntroTemplate]) END,
        [EmptyMessage] = CASE WHEN @EmptyMessage_Clear = 1 THEN NULL ELSE ISNULL(@EmptyMessage, [EmptyMessage]) END,
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealDigestAudienceTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealDigestAudienceTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestAudienceType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestAudienceType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestAudienceType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealDigestAudienceType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealDigestAudienceType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealDigestAudienceType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealDigestAudienceType
ON [${flyway:defaultSchema}].[DealDigestAudienceType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealDigestAudienceType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealDigestAudienceType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Digest Audience Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestAudienceType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestAudienceType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestAudienceType] TO [cdp_Developer], [cdp_Integration];

/* Base View SQL for MJ_BizApps_Sales: Deal Digest Recipients */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Digest Recipients
-- Item: vwDealDigestRecipients
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Deal Digest Recipients
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  DealDigestRecipient
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDealDigestRecipients]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwDealDigestRecipients];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwDealDigestRecipients]
AS
SELECT
    d.*,
    mjBizAppsSalesDealDigestAudienceType_DealDigestAudienceTypeID.[Name] AS [DealDigestAudienceType],
    MJCompany_CompanyID.[Name] AS [Company],
    MJEmployee_EmployeeID.[FirstLast] AS [Employee]
FROM
    [${flyway:defaultSchema}].[DealDigestRecipient] AS d
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[DealDigestAudienceType] AS mjBizAppsSalesDealDigestAudienceType_DealDigestAudienceTypeID
  ON
    [d].[DealDigestAudienceTypeID] = mjBizAppsSalesDealDigestAudienceType_DealDigestAudienceTypeID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[Company] AS MJCompany_CompanyID
  ON
    [d].[CompanyID] = MJCompany_CompanyID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[vwEmployees] AS MJEmployee_EmployeeID
  ON
    [d].[EmployeeID] = MJEmployee_EmployeeID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealDigestRecipients] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealDigestRecipients] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealDigestRecipients] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealDigestRecipients] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Deal Digest Recipients */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Digest Recipients
-- Item: Permissions for vwDealDigestRecipients
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealDigestRecipients] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealDigestRecipients] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealDigestRecipients] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealDigestRecipients] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Digest Recipients */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Digest Recipients
-- Item: spCreateDealDigestRecipient
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealDigestRecipient
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealDigestRecipient]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealDigestRecipient];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealDigestRecipient]
    @ID uniqueidentifier = NULL,
    @DealDigestAudienceTypeID uniqueidentifier,
    @CompanyID_Clear bit = 0,
    @CompanyID uniqueidentifier = NULL,
    @EmployeeID uniqueidentifier,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealDigestRecipient]
            (
                [ID],
                [DealDigestAudienceTypeID],
                [CompanyID],
                [EmployeeID],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @DealDigestAudienceTypeID,
                CASE WHEN @CompanyID_Clear = 1 THEN NULL ELSE ISNULL(@CompanyID, NULL) END,
                @EmployeeID,
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealDigestRecipient]
            (
                [DealDigestAudienceTypeID],
                [CompanyID],
                [EmployeeID],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @DealDigestAudienceTypeID,
                CASE WHEN @CompanyID_Clear = 1 THEN NULL ELSE ISNULL(@CompanyID, NULL) END,
                @EmployeeID,
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealDigestRecipients] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestRecipient] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestRecipient] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestRecipient] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Digest Recipients */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestRecipient] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestRecipient] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealDigestRecipient] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Digest Recipients */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Digest Recipients
-- Item: spUpdateDealDigestRecipient
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealDigestRecipient
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealDigestRecipient]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealDigestRecipient];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealDigestRecipient]
    @ID uniqueidentifier,
    @DealDigestAudienceTypeID uniqueidentifier = NULL,
    @CompanyID_Clear bit = 0,
    @CompanyID uniqueidentifier = NULL,
    @EmployeeID uniqueidentifier = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealDigestRecipient]
    SET
        [DealDigestAudienceTypeID] = ISNULL(@DealDigestAudienceTypeID, [DealDigestAudienceTypeID]),
        [CompanyID] = CASE WHEN @CompanyID_Clear = 1 THEN NULL ELSE ISNULL(@CompanyID, [CompanyID]) END,
        [EmployeeID] = ISNULL(@EmployeeID, [EmployeeID]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealDigestRecipients] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealDigestRecipients]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestRecipient] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestRecipient] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestRecipient] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealDigestRecipient table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealDigestRecipient]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealDigestRecipient];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealDigestRecipient
ON [${flyway:defaultSchema}].[DealDigestRecipient]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealDigestRecipient]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealDigestRecipient] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Digest Recipients */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestRecipient] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestRecipient] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealDigestRecipient] TO [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Deal Digest Recipients */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Digest Recipients
-- Item: spDeleteDealDigestRecipient
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR DealDigestRecipient
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteDealDigestRecipient]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteDealDigestRecipient];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteDealDigestRecipient]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[DealDigestRecipient]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealDigestRecipient] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealDigestRecipient] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealDigestRecipient] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Deal Digest Recipients */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealDigestRecipient] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealDigestRecipient] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealDigestRecipient] TO [cdp_Developer], [cdp_Integration];

/* Base View SQL for MJ_BizApps_Sales: Deal Payment Schedules */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Payment Schedules
-- Item: vwDealPaymentSchedules
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Deal Payment Schedules
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  DealPaymentSchedule
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDealPaymentSchedules]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwDealPaymentSchedules];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwDealPaymentSchedules]
AS
SELECT
    d.*,
    mjBizAppsSalesDeal_DealID.[Name] AS [Deal]
FROM
    [${flyway:defaultSchema}].[DealPaymentSchedule] AS d
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[Deal] AS mjBizAppsSalesDeal_DealID
  ON
    [d].[DealID] = mjBizAppsSalesDeal_DealID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_UI]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_Integration]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Deal Payment Schedules */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Payment Schedules
-- Item: Permissions for vwDealPaymentSchedules
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_UI]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_Integration]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Payment Schedules */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Payment Schedules
-- Item: spCreateDealPaymentSchedule
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealPaymentSchedule
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealPaymentSchedule]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealPaymentSchedule];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealPaymentSchedule]
    @ID uniqueidentifier = NULL,
    @DealID uniqueidentifier,
    @PaymentDate_Clear bit = 0,
    @PaymentDate date = NULL,
    @Amount_Clear bit = 0,
    @Amount decimal(19, 4) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(1000) = NULL,
    @DisplayOrder int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealPaymentSchedule]
            (
                [ID],
                [DealID],
                [PaymentDate],
                [Amount],
                [Description],
                [DisplayOrder]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @DealID,
                CASE WHEN @PaymentDate_Clear = 1 THEN NULL ELSE ISNULL(@PaymentDate, NULL) END,
                CASE WHEN @Amount_Clear = 1 THEN NULL ELSE ISNULL(@Amount, NULL) END,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@DisplayOrder, 0)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealPaymentSchedule]
            (
                [DealID],
                [PaymentDate],
                [Amount],
                [Description],
                [DisplayOrder]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @DealID,
                CASE WHEN @PaymentDate_Clear = 1 THEN NULL ELSE ISNULL(@PaymentDate, NULL) END,
                CASE WHEN @Amount_Clear = 1 THEN NULL ELSE ISNULL(@Amount, NULL) END,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@DisplayOrder, 0)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealPaymentSchedules] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealPaymentSchedule] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealPaymentSchedule] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealPaymentSchedule] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Payment Schedules */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealPaymentSchedule] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealPaymentSchedule] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealPaymentSchedule] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Payment Schedules */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Payment Schedules
-- Item: spUpdateDealPaymentSchedule
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealPaymentSchedule
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealPaymentSchedule]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealPaymentSchedule];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealPaymentSchedule]
    @ID uniqueidentifier,
    @DealID uniqueidentifier = NULL,
    @PaymentDate_Clear bit = 0,
    @PaymentDate date = NULL,
    @Amount_Clear bit = 0,
    @Amount decimal(19, 4) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(1000) = NULL,
    @DisplayOrder int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealPaymentSchedule]
    SET
        [DealID] = ISNULL(@DealID, [DealID]),
        [PaymentDate] = CASE WHEN @PaymentDate_Clear = 1 THEN NULL ELSE ISNULL(@PaymentDate, [PaymentDate]) END,
        [Amount] = CASE WHEN @Amount_Clear = 1 THEN NULL ELSE ISNULL(@Amount, [Amount]) END,
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [DisplayOrder] = ISNULL(@DisplayOrder, [DisplayOrder]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealPaymentSchedules] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealPaymentSchedules]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealPaymentSchedule] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealPaymentSchedule] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealPaymentSchedule] TO [cdp_UI], [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealPaymentSchedule table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealPaymentSchedule]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealPaymentSchedule];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealPaymentSchedule
ON [${flyway:defaultSchema}].[DealPaymentSchedule]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealPaymentSchedule]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealPaymentSchedule] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Payment Schedules */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealPaymentSchedule] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealPaymentSchedule] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealPaymentSchedule] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Deal Payment Schedules */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Payment Schedules
-- Item: spDeleteDealPaymentSchedule
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR DealPaymentSchedule
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteDealPaymentSchedule]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteDealPaymentSchedule];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteDealPaymentSchedule]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[DealPaymentSchedule]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealPaymentSchedule] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealPaymentSchedule] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealPaymentSchedule] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Deal Payment Schedules */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealPaymentSchedule] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealPaymentSchedule] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealPaymentSchedule] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Roles */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Roles
-- Item: spCreateDealRole
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealRole
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealRole]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealRole];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealRole]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsOwnerRole bit = NULL,
    @AllowsMultiplePerDeal bit = NULL,
    @DefaultAttributionPct_Clear bit = 0,
    @DefaultAttributionPct decimal(5, 2) = NULL,
    @IsQuotaCarrying bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealRole]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [IsOwnerRole],
                [AllowsMultiplePerDeal],
                [DefaultAttributionPct],
                [IsQuotaCarrying],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsOwnerRole, 0),
                ISNULL(@AllowsMultiplePerDeal, 1),
                CASE WHEN @DefaultAttributionPct_Clear = 1 THEN NULL ELSE ISNULL(@DefaultAttributionPct, NULL) END,
                ISNULL(@IsQuotaCarrying, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealRole]
            (
                [Code],
                [Name],
                [Description],
                [IsOwnerRole],
                [AllowsMultiplePerDeal],
                [DefaultAttributionPct],
                [IsQuotaCarrying],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsOwnerRole, 0),
                ISNULL(@AllowsMultiplePerDeal, 1),
                CASE WHEN @DefaultAttributionPct_Clear = 1 THEN NULL ELSE ISNULL(@DefaultAttributionPct, NULL) END,
                ISNULL(@IsQuotaCarrying, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealRoles] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealRole] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Roles */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealRole] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Roles */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Roles
-- Item: spUpdateDealRole
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealRole
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealRole]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealRole];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealRole]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsOwnerRole bit = NULL,
    @AllowsMultiplePerDeal bit = NULL,
    @DefaultAttributionPct_Clear bit = 0,
    @DefaultAttributionPct decimal(5, 2) = NULL,
    @IsQuotaCarrying bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealRole]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [IsOwnerRole] = ISNULL(@IsOwnerRole, [IsOwnerRole]),
        [AllowsMultiplePerDeal] = ISNULL(@AllowsMultiplePerDeal, [AllowsMultiplePerDeal]),
        [DefaultAttributionPct] = CASE WHEN @DefaultAttributionPct_Clear = 1 THEN NULL ELSE ISNULL(@DefaultAttributionPct, [DefaultAttributionPct]) END,
        [IsQuotaCarrying] = ISNULL(@IsQuotaCarrying, [IsQuotaCarrying]),
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealRoles] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealRoles]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealRole] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealRole table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealRole]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealRole];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealRole
ON [${flyway:defaultSchema}].[DealRole]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealRole]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealRole] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Roles */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealRole] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealRole] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealRole] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Sequences */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Sequences
-- Item: spUpdateDealSequence
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealSequence
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealSequence]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealSequence];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealSequence]
    @ID int,
    @NextSequenceNumber int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealSequence]
    SET
        [NextSequenceNumber] = ISNULL(@NextSequenceNumber, [NextSequenceNumber]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealSequences] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealSequences]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealSequence] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealSequence] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealSequence] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealSequence table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealSequence]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealSequence];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealSequence
ON [${flyway:defaultSchema}].[DealSequence]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealSequence]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealSequence] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Sequences */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealSequence] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealSequence] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealSequence] TO [cdp_Developer], [cdp_Integration];

/* Base View SQL for MJ_BizApps_Sales: Deal Stage Events */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Stage Events
-- Item: vwDealStageEvents
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Deal Stage Events
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  DealStageEvent
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDealStageEvents]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwDealStageEvents];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwDealStageEvents]
AS
SELECT
    d.*,
    mjBizAppsSalesDeal_DealID.[Name] AS [Deal],
    mjBizAppsSalesPipelineStage_FromStageID.[Name] AS [FromStage],
    mjBizAppsSalesPipelineStage_ToStageID.[Name] AS [ToStage],
    mjBizAppsSalesDealStatusType_FromDealStatusTypeID.[Name] AS [FromDealStatusType],
    mjBizAppsSalesDealStatusType_ToDealStatusTypeID.[Name] AS [ToDealStatusType],
    MJUser_ChangedByUserID.[Name] AS [ChangedByUser]
FROM
    [${flyway:defaultSchema}].[DealStageEvent] AS d
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[Deal] AS mjBizAppsSalesDeal_DealID
  ON
    [d].[DealID] = mjBizAppsSalesDeal_DealID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[PipelineStage] AS mjBizAppsSalesPipelineStage_FromStageID
  ON
    [d].[FromStageID] = mjBizAppsSalesPipelineStage_FromStageID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[PipelineStage] AS mjBizAppsSalesPipelineStage_ToStageID
  ON
    [d].[ToStageID] = mjBizAppsSalesPipelineStage_ToStageID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[DealStatusType] AS mjBizAppsSalesDealStatusType_FromDealStatusTypeID
  ON
    [d].[FromDealStatusTypeID] = mjBizAppsSalesDealStatusType_FromDealStatusTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[DealStatusType] AS mjBizAppsSalesDealStatusType_ToDealStatusTypeID
  ON
    [d].[ToDealStatusTypeID] = mjBizAppsSalesDealStatusType_ToDealStatusTypeID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[User] AS MJUser_ChangedByUserID
  ON
    [d].[ChangedByUserID] = MJUser_ChangedByUserID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealStageEvents] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealStageEvents] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealStageEvents] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealStageEvents] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Deal Stage Events */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Stage Events
-- Item: Permissions for vwDealStageEvents
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealStageEvents] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealStageEvents] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealStageEvents] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealStageEvents] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Stage Events */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Stage Events
-- Item: spCreateDealStageEvent
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealStageEvent
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealStageEvent]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealStageEvent];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealStageEvent]
    @ID uniqueidentifier = NULL,
    @DealID uniqueidentifier,
    @FromStageID_Clear bit = 0,
    @FromStageID uniqueidentifier = NULL,
    @ToStageID_Clear bit = 0,
    @ToStageID uniqueidentifier = NULL,
    @FromDealStatusTypeID_Clear bit = 0,
    @FromDealStatusTypeID uniqueidentifier = NULL,
    @ToDealStatusTypeID_Clear bit = 0,
    @ToDealStatusTypeID uniqueidentifier = NULL,
    @ChangedByUserID_Clear bit = 0,
    @ChangedByUserID uniqueidentifier = NULL,
    @ChangedAt datetimeoffset = NULL,
    @DaysInPreviousStage_Clear bit = 0,
    @DaysInPreviousStage int = NULL,
    @AmountAtTransition_Clear bit = 0,
    @AmountAtTransition decimal(19, 4) = NULL,
    @AmountAtTransitionIsComputed_Clear bit = 0,
    @AmountAtTransitionIsComputed bit = NULL,
    @ProbabilityAtTransition_Clear bit = 0,
    @ProbabilityAtTransition decimal(5, 2) = NULL,
    @Notes_Clear bit = 0,
    @Notes nvarchar(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealStageEvent]
            (
                [ID],
                [DealID],
                [FromStageID],
                [ToStageID],
                [FromDealStatusTypeID],
                [ToDealStatusTypeID],
                [ChangedByUserID],
                [ChangedAt],
                [DaysInPreviousStage],
                [AmountAtTransition],
                [AmountAtTransitionIsComputed],
                [ProbabilityAtTransition],
                [Notes]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @DealID,
                CASE WHEN @FromStageID_Clear = 1 THEN NULL ELSE ISNULL(@FromStageID, NULL) END,
                CASE WHEN @ToStageID_Clear = 1 THEN NULL ELSE ISNULL(@ToStageID, NULL) END,
                CASE WHEN @FromDealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@FromDealStatusTypeID, NULL) END,
                CASE WHEN @ToDealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@ToDealStatusTypeID, NULL) END,
                CASE WHEN @ChangedByUserID_Clear = 1 THEN NULL ELSE ISNULL(@ChangedByUserID, NULL) END,
                ISNULL(@ChangedAt, sysutcdatetime()),
                CASE WHEN @DaysInPreviousStage_Clear = 1 THEN NULL ELSE ISNULL(@DaysInPreviousStage, NULL) END,
                CASE WHEN @AmountAtTransition_Clear = 1 THEN NULL ELSE ISNULL(@AmountAtTransition, NULL) END,
                CASE WHEN @AmountAtTransitionIsComputed_Clear = 1 THEN NULL ELSE ISNULL(@AmountAtTransitionIsComputed, NULL) END,
                CASE WHEN @ProbabilityAtTransition_Clear = 1 THEN NULL ELSE ISNULL(@ProbabilityAtTransition, NULL) END,
                CASE WHEN @Notes_Clear = 1 THEN NULL ELSE ISNULL(@Notes, NULL) END
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealStageEvent]
            (
                [DealID],
                [FromStageID],
                [ToStageID],
                [FromDealStatusTypeID],
                [ToDealStatusTypeID],
                [ChangedByUserID],
                [ChangedAt],
                [DaysInPreviousStage],
                [AmountAtTransition],
                [AmountAtTransitionIsComputed],
                [ProbabilityAtTransition],
                [Notes]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @DealID,
                CASE WHEN @FromStageID_Clear = 1 THEN NULL ELSE ISNULL(@FromStageID, NULL) END,
                CASE WHEN @ToStageID_Clear = 1 THEN NULL ELSE ISNULL(@ToStageID, NULL) END,
                CASE WHEN @FromDealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@FromDealStatusTypeID, NULL) END,
                CASE WHEN @ToDealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@ToDealStatusTypeID, NULL) END,
                CASE WHEN @ChangedByUserID_Clear = 1 THEN NULL ELSE ISNULL(@ChangedByUserID, NULL) END,
                ISNULL(@ChangedAt, sysutcdatetime()),
                CASE WHEN @DaysInPreviousStage_Clear = 1 THEN NULL ELSE ISNULL(@DaysInPreviousStage, NULL) END,
                CASE WHEN @AmountAtTransition_Clear = 1 THEN NULL ELSE ISNULL(@AmountAtTransition, NULL) END,
                CASE WHEN @AmountAtTransitionIsComputed_Clear = 1 THEN NULL ELSE ISNULL(@AmountAtTransitionIsComputed, NULL) END,
                CASE WHEN @ProbabilityAtTransition_Clear = 1 THEN NULL ELSE ISNULL(@ProbabilityAtTransition, NULL) END,
                CASE WHEN @Notes_Clear = 1 THEN NULL ELSE ISNULL(@Notes, NULL) END
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealStageEvents] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStageEvent] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStageEvent] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStageEvent] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Stage Events */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStageEvent] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStageEvent] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStageEvent] TO [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Status Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Status Types
-- Item: spCreateDealStatusType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealStatusType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealStatusType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealStatusType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealStatusType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsOpen bit = NULL,
    @IsClosed bit = NULL,
    @IsWon bit = NULL,
    @IsLost bit = NULL,
    @LocksDeal bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealStatusType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [IsOpen],
                [IsClosed],
                [IsWon],
                [IsLost],
                [LocksDeal],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsOpen, 0),
                ISNULL(@IsClosed, 0),
                ISNULL(@IsWon, 0),
                ISNULL(@IsLost, 0),
                ISNULL(@LocksDeal, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealStatusType]
            (
                [Code],
                [Name],
                [Description],
                [IsOpen],
                [IsClosed],
                [IsWon],
                [IsLost],
                [LocksDeal],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsOpen, 0),
                ISNULL(@IsClosed, 0),
                ISNULL(@IsWon, 0),
                ISNULL(@IsLost, 0),
                ISNULL(@LocksDeal, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealStatusTypes] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStatusType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStatusType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStatusType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Status Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStatusType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStatusType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealStatusType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Status Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Status Types
-- Item: spUpdateDealStatusType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealStatusType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealStatusType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealStatusType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealStatusType]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsOpen bit = NULL,
    @IsClosed bit = NULL,
    @IsWon bit = NULL,
    @IsLost bit = NULL,
    @LocksDeal bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealStatusType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [IsOpen] = ISNULL(@IsOpen, [IsOpen]),
        [IsClosed] = ISNULL(@IsClosed, [IsClosed]),
        [IsWon] = ISNULL(@IsWon, [IsWon]),
        [IsLost] = ISNULL(@IsLost, [IsLost]),
        [LocksDeal] = ISNULL(@LocksDeal, [LocksDeal]),
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealStatusTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealStatusTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealStatusType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealStatusType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealStatusType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealStatusType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealStatusType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealStatusType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealStatusType
ON [${flyway:defaultSchema}].[DealStatusType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealStatusType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealStatusType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Status Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealStatusType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealStatusType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealStatusType] TO [cdp_Developer], [cdp_Integration];

/* Base View SQL for MJ_BizApps_Sales: Deal Team Members */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Team Members
-- Item: vwDealTeamMembers
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Deal Team Members
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  DealTeamMember
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDealTeamMembers]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwDealTeamMembers];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwDealTeamMembers]
AS
SELECT
    d.*,
    mjBizAppsSalesDeal_DealID.[Name] AS [Deal],
    MJEmployee_EmployeeID.[FirstLast] AS [Employee],
    mjBizAppsCommonPerson_PersonID.[DisplayName] AS [Person],
    mjBizAppsSalesDealRole_DealRoleID.[Name] AS [DealRole]
FROM
    [${flyway:defaultSchema}].[DealTeamMember] AS d
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[Deal] AS mjBizAppsSalesDeal_DealID
  ON
    [d].[DealID] = mjBizAppsSalesDeal_DealID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[vwEmployees] AS MJEmployee_EmployeeID
  ON
    [d].[EmployeeID] = MJEmployee_EmployeeID.[ID]
LEFT OUTER JOIN
    [__mj_BizAppsCommon].[Person] AS mjBizAppsCommonPerson_PersonID
  ON
    [d].[PersonID] = mjBizAppsCommonPerson_PersonID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[DealRole] AS mjBizAppsSalesDealRole_DealRoleID
  ON
    [d].[DealRoleID] = mjBizAppsSalesDealRole_DealRoleID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealTeamMembers] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealTeamMembers] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealTeamMembers] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealTeamMembers] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Deal Team Members */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Team Members
-- Item: Permissions for vwDealTeamMembers
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealTeamMembers] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealTeamMembers] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealTeamMembers] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwDealTeamMembers] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Team Members */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Team Members
-- Item: spCreateDealTeamMember
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealTeamMember
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealTeamMember]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealTeamMember];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealTeamMember]
    @ID uniqueidentifier = NULL,
    @DealID uniqueidentifier,
    @EmployeeID_Clear bit = 0,
    @EmployeeID uniqueidentifier = NULL,
    @PersonID_Clear bit = 0,
    @PersonID uniqueidentifier = NULL,
    @DealRoleID uniqueidentifier,
    @AttributionPct_Clear bit = 0,
    @AttributionPct decimal(5, 2) = NULL,
    @StartDate_Clear bit = 0,
    @StartDate date = NULL,
    @EndDate_Clear bit = 0,
    @EndDate date = NULL,
    @IsActive bit = NULL,
    @Notes_Clear bit = 0,
    @Notes nvarchar(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealTeamMember]
            (
                [ID],
                [DealID],
                [EmployeeID],
                [PersonID],
                [DealRoleID],
                [AttributionPct],
                [StartDate],
                [EndDate],
                [IsActive],
                [Notes]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @DealID,
                CASE WHEN @EmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@EmployeeID, NULL) END,
                CASE WHEN @PersonID_Clear = 1 THEN NULL ELSE ISNULL(@PersonID, NULL) END,
                @DealRoleID,
                CASE WHEN @AttributionPct_Clear = 1 THEN NULL ELSE ISNULL(@AttributionPct, NULL) END,
                CASE WHEN @StartDate_Clear = 1 THEN NULL ELSE ISNULL(@StartDate, NULL) END,
                CASE WHEN @EndDate_Clear = 1 THEN NULL ELSE ISNULL(@EndDate, NULL) END,
                ISNULL(@IsActive, 1),
                CASE WHEN @Notes_Clear = 1 THEN NULL ELSE ISNULL(@Notes, NULL) END
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealTeamMember]
            (
                [DealID],
                [EmployeeID],
                [PersonID],
                [DealRoleID],
                [AttributionPct],
                [StartDate],
                [EndDate],
                [IsActive],
                [Notes]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @DealID,
                CASE WHEN @EmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@EmployeeID, NULL) END,
                CASE WHEN @PersonID_Clear = 1 THEN NULL ELSE ISNULL(@PersonID, NULL) END,
                @DealRoleID,
                CASE WHEN @AttributionPct_Clear = 1 THEN NULL ELSE ISNULL(@AttributionPct, NULL) END,
                CASE WHEN @StartDate_Clear = 1 THEN NULL ELSE ISNULL(@StartDate, NULL) END,
                CASE WHEN @EndDate_Clear = 1 THEN NULL ELSE ISNULL(@EndDate, NULL) END,
                ISNULL(@IsActive, 1),
                CASE WHEN @Notes_Clear = 1 THEN NULL ELSE ISNULL(@Notes, NULL) END
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealTeamMembers] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealTeamMember] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealTeamMember] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealTeamMember] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Team Members */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealTeamMember] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealTeamMember] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealTeamMember] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Team Members */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Team Members
-- Item: spUpdateDealTeamMember
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealTeamMember
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealTeamMember]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealTeamMember];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealTeamMember]
    @ID uniqueidentifier,
    @DealID uniqueidentifier = NULL,
    @EmployeeID_Clear bit = 0,
    @EmployeeID uniqueidentifier = NULL,
    @PersonID_Clear bit = 0,
    @PersonID uniqueidentifier = NULL,
    @DealRoleID uniqueidentifier = NULL,
    @AttributionPct_Clear bit = 0,
    @AttributionPct decimal(5, 2) = NULL,
    @StartDate_Clear bit = 0,
    @StartDate date = NULL,
    @EndDate_Clear bit = 0,
    @EndDate date = NULL,
    @IsActive bit = NULL,
    @Notes_Clear bit = 0,
    @Notes nvarchar(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealTeamMember]
    SET
        [DealID] = ISNULL(@DealID, [DealID]),
        [EmployeeID] = CASE WHEN @EmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@EmployeeID, [EmployeeID]) END,
        [PersonID] = CASE WHEN @PersonID_Clear = 1 THEN NULL ELSE ISNULL(@PersonID, [PersonID]) END,
        [DealRoleID] = ISNULL(@DealRoleID, [DealRoleID]),
        [AttributionPct] = CASE WHEN @AttributionPct_Clear = 1 THEN NULL ELSE ISNULL(@AttributionPct, [AttributionPct]) END,
        [StartDate] = CASE WHEN @StartDate_Clear = 1 THEN NULL ELSE ISNULL(@StartDate, [StartDate]) END,
        [EndDate] = CASE WHEN @EndDate_Clear = 1 THEN NULL ELSE ISNULL(@EndDate, [EndDate]) END,
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [Notes] = CASE WHEN @Notes_Clear = 1 THEN NULL ELSE ISNULL(@Notes, [Notes]) END,
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealTeamMembers] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealTeamMembers]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealTeamMember] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealTeamMember] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealTeamMember] TO [cdp_UI], [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealTeamMember table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealTeamMember]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealTeamMember];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealTeamMember
ON [${flyway:defaultSchema}].[DealTeamMember]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealTeamMember]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealTeamMember] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Team Members */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealTeamMember] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealTeamMember] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealTeamMember] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Deal Team Members */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Team Members
-- Item: spDeleteDealTeamMember
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR DealTeamMember
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteDealTeamMember]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteDealTeamMember];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteDealTeamMember]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[DealTeamMember]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] FROM [cdp_Integration]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] FROM [cdp_Developer]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Deal Team Members */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] FROM [cdp_Integration]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] FROM [cdp_Developer]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Deal Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Types
-- Item: spCreateDealType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR DealType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateDealType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateDealType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateDealType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @RequiresContract bit = NULL,
    @RequiresRenewalSource bit = NULL,
    @DefaultPipelineID_Clear bit = 0,
    @DefaultPipelineID uniqueidentifier = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[DealType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [RequiresContract],
                [RequiresRenewalSource],
                [DefaultPipelineID],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@RequiresContract, 0),
                ISNULL(@RequiresRenewalSource, 0),
                CASE WHEN @DefaultPipelineID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultPipelineID, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[DealType]
            (
                [Code],
                [Name],
                [Description],
                [RequiresContract],
                [RequiresRenewalSource],
                [DefaultPipelineID],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@RequiresContract, 0),
                ISNULL(@RequiresRenewalSource, 0),
                CASE WHEN @DefaultPipelineID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultPipelineID, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDealTypes] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deal Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDealType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDealType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Deal Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deal Types
-- Item: spUpdateDealType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR DealType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateDealType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateDealType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateDealType]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @RequiresContract bit = NULL,
    @RequiresRenewalSource bit = NULL,
    @DefaultPipelineID_Clear bit = 0,
    @DefaultPipelineID uniqueidentifier = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[DealType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [RequiresContract] = ISNULL(@RequiresContract, [RequiresContract]),
        [RequiresRenewalSource] = ISNULL(@RequiresRenewalSource, [RequiresRenewalSource]),
        [DefaultPipelineID] = CASE WHEN @DefaultPipelineID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultPipelineID, [DefaultPipelineID]) END,
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwDealTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwDealTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the DealType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateDealType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateDealType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateDealType
ON [${flyway:defaultSchema}].[DealType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[DealType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[DealType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Deal Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDealType] TO [cdp_Developer], [cdp_Integration];

/* Index for Foreign Keys for Deal */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Deals
-- Item: Index for Foreign Keys
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------
-- Index for foreign key PipelineID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_PipelineID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'PipelineID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_PipelineID ON [${flyway:defaultSchema}].[Deal] ([PipelineID]);

-- Index for foreign key PipelineStageID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_PipelineStageID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'PipelineStageID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_PipelineStageID ON [${flyway:defaultSchema}].[Deal] ([PipelineStageID]);

-- Index for foreign key DealTypeID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_DealTypeID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'DealTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_DealTypeID ON [${flyway:defaultSchema}].[Deal] ([DealTypeID]);

-- Index for foreign key DealStatusTypeID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'DealStatusTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID ON [${flyway:defaultSchema}].[Deal] ([DealStatusTypeID]);

-- Index for foreign key AccountID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_AccountID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'AccountID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_AccountID ON [${flyway:defaultSchema}].[Deal] ([AccountID]);

-- Index for foreign key PrimaryContactID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'PrimaryContactID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID ON [${flyway:defaultSchema}].[Deal] ([PrimaryContactID]);

-- Index for foreign key BillingContactID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_BillingContactID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'BillingContactID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_BillingContactID ON [${flyway:defaultSchema}].[Deal] ([BillingContactID]);

-- Index for foreign key CompanyID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_CompanyID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'CompanyID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_CompanyID ON [${flyway:defaultSchema}].[Deal] ([CompanyID]);

-- Index for foreign key OwnerEmployeeID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'OwnerEmployeeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID ON [${flyway:defaultSchema}].[Deal] ([OwnerEmployeeID]);

-- Index for foreign key CurrencyID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_CurrencyID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'CurrencyID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_CurrencyID ON [${flyway:defaultSchema}].[Deal] ([CurrencyID]);

-- Index for foreign key ForecastCategoryTypeID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'ForecastCategoryTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID ON [${flyway:defaultSchema}].[Deal] ([ForecastCategoryTypeID]);

-- Index for foreign key LossReasonID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_LossReasonID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'LossReasonID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_LossReasonID ON [${flyway:defaultSchema}].[Deal] ([LossReasonID]);

-- Index for foreign key LeadSourceTypeID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'LeadSourceTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID ON [${flyway:defaultSchema}].[Deal] ([LeadSourceTypeID]);

-- Index for foreign key ContractID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_ContractID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'ContractID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_ContractID ON [${flyway:defaultSchema}].[Deal] ([ContractID]);

-- Index for foreign key RenewsContractID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_RenewsContractID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'RenewsContractID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_RenewsContractID ON [${flyway:defaultSchema}].[Deal] ([RenewsContractID]);

-- Index for foreign key ClosedByUserID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'ClosedByUserID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID ON [${flyway:defaultSchema}].[Deal] ([ClosedByUserID]);

-- Index for foreign key OrderID in table Deal
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_Deal_OrderID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'OrderID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_Deal_OrderID ON [${flyway:defaultSchema}].[Deal] ([OrderID]);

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
    [__mj_BizAppsOrders].[OrderHeader] AS mjBizAppsOrdersOrderHeader_OrderID
  ON
    [d].[OrderID] = mjBizAppsOrdersOrderHeader_OrderID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[Artifact] AS MJArtifact_ProposalArtifactID
  ON
    [d].[ProposalArtifactID] = MJArtifact_ProposalArtifactID.[ID]
GO
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDeals]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_UI]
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
    EXEC sp_executesql N'REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDeals] FROM [cdp_UI]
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
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwDeals] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Deals */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateDeal] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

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
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDeal] TO [cdp_UI], [cdp_Developer], [cdp_Integration]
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
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateDeal] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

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

/* spCreate SQL for MJ_BizApps_Sales: Forecast Category Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Forecast Category Types
-- Item: spCreateForecastCategoryType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR ForecastCategoryType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateForecastCategoryType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateForecastCategoryType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateForecastCategoryType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IncludeInCommit bit = NULL,
    @IncludeInBestCase bit = NULL,
    @IncludeInPipeline bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[ForecastCategoryType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [IncludeInCommit],
                [IncludeInBestCase],
                [IncludeInPipeline],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IncludeInCommit, 0),
                ISNULL(@IncludeInBestCase, 0),
                ISNULL(@IncludeInPipeline, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[ForecastCategoryType]
            (
                [Code],
                [Name],
                [Description],
                [IncludeInCommit],
                [IncludeInBestCase],
                [IncludeInPipeline],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IncludeInCommit, 0),
                ISNULL(@IncludeInBestCase, 0),
                ISNULL(@IncludeInPipeline, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwForecastCategoryTypes] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] FROM [cdp_Integration]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] FROM [cdp_Developer]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Forecast Category Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] FROM [cdp_Integration]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] FROM [cdp_Developer]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Forecast Category Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Forecast Category Types
-- Item: spUpdateForecastCategoryType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR ForecastCategoryType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateForecastCategoryType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateForecastCategoryType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateForecastCategoryType]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IncludeInCommit bit = NULL,
    @IncludeInBestCase bit = NULL,
    @IncludeInPipeline bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[ForecastCategoryType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [IncludeInCommit] = ISNULL(@IncludeInCommit, [IncludeInCommit]),
        [IncludeInBestCase] = ISNULL(@IncludeInBestCase, [IncludeInBestCase]),
        [IncludeInPipeline] = ISNULL(@IncludeInPipeline, [IncludeInPipeline]),
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwForecastCategoryTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwForecastCategoryTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastCategoryType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastCategoryType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastCategoryType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the ForecastCategoryType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateForecastCategoryType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateForecastCategoryType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateForecastCategoryType
ON [${flyway:defaultSchema}].[ForecastCategoryType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[ForecastCategoryType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[ForecastCategoryType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Forecast Category Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastCategoryType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastCategoryType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastCategoryType] TO [cdp_Developer], [cdp_Integration];

/* Base View SQL for MJ_BizApps_Sales: Forecast Snapshots */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Forecast Snapshots
-- Item: vwForecastSnapshots
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Forecast Snapshots
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  ForecastSnapshot
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwForecastSnapshots]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwForecastSnapshots];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwForecastSnapshots]
AS
SELECT
    f.*,
    MJCompany_CompanyID.[Name] AS [Company],
    mjBizAppsSalesPipeline_PipelineID.[Name] AS [Pipeline],
    MJEmployee_OwnerEmployeeID.[FirstLast] AS [OwnerEmployee]
FROM
    [${flyway:defaultSchema}].[ForecastSnapshot] AS f
LEFT OUTER JOIN
    [${mjSchema}].[Company] AS MJCompany_CompanyID
  ON
    [f].[CompanyID] = MJCompany_CompanyID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[Pipeline] AS mjBizAppsSalesPipeline_PipelineID
  ON
    [f].[PipelineID] = mjBizAppsSalesPipeline_PipelineID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[vwEmployees] AS MJEmployee_OwnerEmployeeID
  ON
    [f].[OwnerEmployeeID] = MJEmployee_OwnerEmployeeID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwForecastSnapshots] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwForecastSnapshots] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwForecastSnapshots] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwForecastSnapshots] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Forecast Snapshots */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Forecast Snapshots
-- Item: Permissions for vwForecastSnapshots
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwForecastSnapshots] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwForecastSnapshots] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwForecastSnapshots] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwForecastSnapshots] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Forecast Snapshots */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Forecast Snapshots
-- Item: spCreateForecastSnapshot
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR ForecastSnapshot
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateForecastSnapshot]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateForecastSnapshot];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateForecastSnapshot]
    @ID uniqueidentifier = NULL,
    @CompanyID uniqueidentifier,
    @PipelineID_Clear bit = 0,
    @PipelineID uniqueidentifier = NULL,
    @OwnerEmployeeID_Clear bit = 0,
    @OwnerEmployeeID uniqueidentifier = NULL,
    @PeriodStart date,
    @PeriodEnd date,
    @CapturedAt datetimeoffset = NULL,
    @CommitAmount_Clear bit = 0,
    @CommitAmount decimal(19, 4) = NULL,
    @BestCaseAmount_Clear bit = 0,
    @BestCaseAmount decimal(19, 4) = NULL,
    @PipelineAmount_Clear bit = 0,
    @PipelineAmount decimal(19, 4) = NULL,
    @ClosedAmount_Clear bit = 0,
    @ClosedAmount decimal(19, 4) = NULL,
    @SnapshotJSON_Clear bit = 0,
    @SnapshotJSON nvarchar(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[ForecastSnapshot]
            (
                [ID],
                [CompanyID],
                [PipelineID],
                [OwnerEmployeeID],
                [PeriodStart],
                [PeriodEnd],
                [CapturedAt],
                [CommitAmount],
                [BestCaseAmount],
                [PipelineAmount],
                [ClosedAmount],
                [SnapshotJSON]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @CompanyID,
                CASE WHEN @PipelineID_Clear = 1 THEN NULL ELSE ISNULL(@PipelineID, NULL) END,
                CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, NULL) END,
                @PeriodStart,
                @PeriodEnd,
                ISNULL(@CapturedAt, sysutcdatetime()),
                CASE WHEN @CommitAmount_Clear = 1 THEN NULL ELSE ISNULL(@CommitAmount, NULL) END,
                CASE WHEN @BestCaseAmount_Clear = 1 THEN NULL ELSE ISNULL(@BestCaseAmount, NULL) END,
                CASE WHEN @PipelineAmount_Clear = 1 THEN NULL ELSE ISNULL(@PipelineAmount, NULL) END,
                CASE WHEN @ClosedAmount_Clear = 1 THEN NULL ELSE ISNULL(@ClosedAmount, NULL) END,
                CASE WHEN @SnapshotJSON_Clear = 1 THEN NULL ELSE ISNULL(@SnapshotJSON, NULL) END
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[ForecastSnapshot]
            (
                [CompanyID],
                [PipelineID],
                [OwnerEmployeeID],
                [PeriodStart],
                [PeriodEnd],
                [CapturedAt],
                [CommitAmount],
                [BestCaseAmount],
                [PipelineAmount],
                [ClosedAmount],
                [SnapshotJSON]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @CompanyID,
                CASE WHEN @PipelineID_Clear = 1 THEN NULL ELSE ISNULL(@PipelineID, NULL) END,
                CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, NULL) END,
                @PeriodStart,
                @PeriodEnd,
                ISNULL(@CapturedAt, sysutcdatetime()),
                CASE WHEN @CommitAmount_Clear = 1 THEN NULL ELSE ISNULL(@CommitAmount, NULL) END,
                CASE WHEN @BestCaseAmount_Clear = 1 THEN NULL ELSE ISNULL(@BestCaseAmount, NULL) END,
                CASE WHEN @PipelineAmount_Clear = 1 THEN NULL ELSE ISNULL(@PipelineAmount, NULL) END,
                CASE WHEN @ClosedAmount_Clear = 1 THEN NULL ELSE ISNULL(@ClosedAmount, NULL) END,
                CASE WHEN @SnapshotJSON_Clear = 1 THEN NULL ELSE ISNULL(@SnapshotJSON, NULL) END
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwForecastSnapshots] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastSnapshot] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastSnapshot] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastSnapshot] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Forecast Snapshots */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastSnapshot] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastSnapshot] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastSnapshot] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Forecast Snapshots */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Forecast Snapshots
-- Item: spUpdateForecastSnapshot
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR ForecastSnapshot
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateForecastSnapshot]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateForecastSnapshot];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateForecastSnapshot]
    @ID uniqueidentifier,
    @CompanyID uniqueidentifier = NULL,
    @PipelineID_Clear bit = 0,
    @PipelineID uniqueidentifier = NULL,
    @OwnerEmployeeID_Clear bit = 0,
    @OwnerEmployeeID uniqueidentifier = NULL,
    @PeriodStart date = NULL,
    @PeriodEnd date = NULL,
    @CapturedAt datetimeoffset = NULL,
    @CommitAmount_Clear bit = 0,
    @CommitAmount decimal(19, 4) = NULL,
    @BestCaseAmount_Clear bit = 0,
    @BestCaseAmount decimal(19, 4) = NULL,
    @PipelineAmount_Clear bit = 0,
    @PipelineAmount decimal(19, 4) = NULL,
    @ClosedAmount_Clear bit = 0,
    @ClosedAmount decimal(19, 4) = NULL,
    @SnapshotJSON_Clear bit = 0,
    @SnapshotJSON nvarchar(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[ForecastSnapshot]
    SET
        [CompanyID] = ISNULL(@CompanyID, [CompanyID]),
        [PipelineID] = CASE WHEN @PipelineID_Clear = 1 THEN NULL ELSE ISNULL(@PipelineID, [PipelineID]) END,
        [OwnerEmployeeID] = CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, [OwnerEmployeeID]) END,
        [PeriodStart] = ISNULL(@PeriodStart, [PeriodStart]),
        [PeriodEnd] = ISNULL(@PeriodEnd, [PeriodEnd]),
        [CapturedAt] = ISNULL(@CapturedAt, [CapturedAt]),
        [CommitAmount] = CASE WHEN @CommitAmount_Clear = 1 THEN NULL ELSE ISNULL(@CommitAmount, [CommitAmount]) END,
        [BestCaseAmount] = CASE WHEN @BestCaseAmount_Clear = 1 THEN NULL ELSE ISNULL(@BestCaseAmount, [BestCaseAmount]) END,
        [PipelineAmount] = CASE WHEN @PipelineAmount_Clear = 1 THEN NULL ELSE ISNULL(@PipelineAmount, [PipelineAmount]) END,
        [ClosedAmount] = CASE WHEN @ClosedAmount_Clear = 1 THEN NULL ELSE ISNULL(@ClosedAmount, [ClosedAmount]) END,
        [SnapshotJSON] = CASE WHEN @SnapshotJSON_Clear = 1 THEN NULL ELSE ISNULL(@SnapshotJSON, [SnapshotJSON]) END,
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwForecastSnapshots] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwForecastSnapshots]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastSnapshot] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastSnapshot] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastSnapshot] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the ForecastSnapshot table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateForecastSnapshot]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateForecastSnapshot];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateForecastSnapshot
ON [${flyway:defaultSchema}].[ForecastSnapshot]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[ForecastSnapshot]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[ForecastSnapshot] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Forecast Snapshots */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastSnapshot] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastSnapshot] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateForecastSnapshot] TO [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Forecast Snapshots */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Forecast Snapshots
-- Item: spDeleteForecastSnapshot
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR ForecastSnapshot
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteForecastSnapshot]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteForecastSnapshot];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteForecastSnapshot]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[ForecastSnapshot]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteForecastSnapshot] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteForecastSnapshot] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteForecastSnapshot] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Forecast Snapshots */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteForecastSnapshot] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteForecastSnapshot] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteForecastSnapshot] TO [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Lead Source Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Lead Source Types
-- Item: spCreateLeadSourceType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR LeadSourceType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateLeadSourceType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateLeadSourceType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateLeadSourceType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsInbound bit = NULL,
    @IsPaid bit = NULL,
    @AttributionWindowDays_Clear bit = 0,
    @AttributionWindowDays int = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[LeadSourceType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [IsInbound],
                [IsPaid],
                [AttributionWindowDays],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsInbound, 0),
                ISNULL(@IsPaid, 0),
                CASE WHEN @AttributionWindowDays_Clear = 1 THEN NULL ELSE ISNULL(@AttributionWindowDays, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[LeadSourceType]
            (
                [Code],
                [Name],
                [Description],
                [IsInbound],
                [IsPaid],
                [AttributionWindowDays],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsInbound, 0),
                ISNULL(@IsPaid, 0),
                CASE WHEN @AttributionWindowDays_Clear = 1 THEN NULL ELSE ISNULL(@AttributionWindowDays, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwLeadSourceTypes] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLeadSourceType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLeadSourceType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateLeadSourceType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Lead Source Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLeadSourceType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLeadSourceType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateLeadSourceType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Lead Source Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Lead Source Types
-- Item: spUpdateLeadSourceType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR LeadSourceType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateLeadSourceType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateLeadSourceType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateLeadSourceType]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsInbound bit = NULL,
    @IsPaid bit = NULL,
    @AttributionWindowDays_Clear bit = 0,
    @AttributionWindowDays int = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[LeadSourceType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [IsInbound] = ISNULL(@IsInbound, [IsInbound]),
        [IsPaid] = ISNULL(@IsPaid, [IsPaid]),
        [AttributionWindowDays] = CASE WHEN @AttributionWindowDays_Clear = 1 THEN NULL ELSE ISNULL(@AttributionWindowDays, [AttributionWindowDays]) END,
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwLeadSourceTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwLeadSourceTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLeadSourceType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLeadSourceType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateLeadSourceType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the LeadSourceType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateLeadSourceType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateLeadSourceType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateLeadSourceType
ON [${flyway:defaultSchema}].[LeadSourceType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[LeadSourceType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[LeadSourceType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Lead Source Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLeadSourceType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLeadSourceType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateLeadSourceType] TO [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Lifecycle Stage Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Lifecycle Stage Types
-- Item: spCreateLifecycleStageType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR LifecycleStageType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateLifecycleStageType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateLifecycleStageType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateLifecycleStageType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsMarketingQualified bit = NULL,
    @IsSalesQualified bit = NULL,
    @IsCustomer bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[LifecycleStageType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [IsMarketingQualified],
                [IsSalesQualified],
                [IsCustomer],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsMarketingQualified, 0),
                ISNULL(@IsSalesQualified, 0),
                ISNULL(@IsCustomer, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[LifecycleStageType]
            (
                [Code],
                [Name],
                [Description],
                [IsMarketingQualified],
                [IsSalesQualified],
                [IsCustomer],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@IsMarketingQualified, 0),
                ISNULL(@IsSalesQualified, 0),
                ISNULL(@IsCustomer, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwLifecycleStageTypes] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLifecycleStageType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLifecycleStageType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateLifecycleStageType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Lifecycle Stage Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLifecycleStageType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLifecycleStageType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateLifecycleStageType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Lifecycle Stage Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Lifecycle Stage Types
-- Item: spUpdateLifecycleStageType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR LifecycleStageType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateLifecycleStageType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateLifecycleStageType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateLifecycleStageType]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @IsMarketingQualified bit = NULL,
    @IsSalesQualified bit = NULL,
    @IsCustomer bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[LifecycleStageType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [IsMarketingQualified] = ISNULL(@IsMarketingQualified, [IsMarketingQualified]),
        [IsSalesQualified] = ISNULL(@IsSalesQualified, [IsSalesQualified]),
        [IsCustomer] = ISNULL(@IsCustomer, [IsCustomer]),
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwLifecycleStageTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwLifecycleStageTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLifecycleStageType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLifecycleStageType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateLifecycleStageType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the LifecycleStageType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateLifecycleStageType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateLifecycleStageType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateLifecycleStageType
ON [${flyway:defaultSchema}].[LifecycleStageType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[LifecycleStageType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[LifecycleStageType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Lifecycle Stage Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLifecycleStageType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLifecycleStageType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateLifecycleStageType] TO [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Loss Reasons */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Loss Reasons
-- Item: spCreateLossReason
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR LossReason
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateLossReason]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateLossReason];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateLossReason]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(200),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @Category_Clear bit = 0,
    @Category nvarchar(100) = NULL,
    @RequiresNotes bit = NULL,
    @IsCompetitive bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[LossReason]
            (
                [ID],
                [Code],
                [Name],
                [Description],
                [Category],
                [RequiresNotes],
                [IsCompetitive],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                CASE WHEN @Category_Clear = 1 THEN NULL ELSE ISNULL(@Category, NULL) END,
                ISNULL(@RequiresNotes, 0),
                ISNULL(@IsCompetitive, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[LossReason]
            (
                [Code],
                [Name],
                [Description],
                [Category],
                [RequiresNotes],
                [IsCompetitive],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                CASE WHEN @Category_Clear = 1 THEN NULL ELSE ISNULL(@Category, NULL) END,
                ISNULL(@RequiresNotes, 0),
                ISNULL(@IsCompetitive, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwLossReasons] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLossReason] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLossReason] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateLossReason] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Loss Reasons */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLossReason] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateLossReason] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateLossReason] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Loss Reasons */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Loss Reasons
-- Item: spUpdateLossReason
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR LossReason
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateLossReason]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateLossReason];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateLossReason]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(200) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @Category_Clear bit = 0,
    @Category nvarchar(100) = NULL,
    @RequiresNotes bit = NULL,
    @IsCompetitive bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[LossReason]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [Category] = CASE WHEN @Category_Clear = 1 THEN NULL ELSE ISNULL(@Category, [Category]) END,
        [RequiresNotes] = ISNULL(@RequiresNotes, [RequiresNotes]),
        [IsCompetitive] = ISNULL(@IsCompetitive, [IsCompetitive]),
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwLossReasons] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwLossReasons]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLossReason] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLossReason] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateLossReason] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the LossReason table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateLossReason]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateLossReason];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateLossReason
ON [${flyway:defaultSchema}].[LossReason]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[LossReason]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[LossReason] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Loss Reasons */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLossReason] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateLossReason] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateLossReason] TO [cdp_Developer], [cdp_Integration];

/* Base View SQL for MJ_BizApps_Sales: Pipeline Companies */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Companies
-- Item: vwPipelineCompanies
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Pipeline Companies
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  PipelineCompany
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwPipelineCompanies]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwPipelineCompanies];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwPipelineCompanies]
AS
SELECT
    p.*,
    mjBizAppsSalesPipeline_PipelineID.[Name] AS [Pipeline],
    MJCompany_CompanyID.[Name] AS [Company]
FROM
    [${flyway:defaultSchema}].[PipelineCompany] AS p
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[Pipeline] AS mjBizAppsSalesPipeline_PipelineID
  ON
    [p].[PipelineID] = mjBizAppsSalesPipeline_PipelineID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[Company] AS MJCompany_CompanyID
  ON
    [p].[CompanyID] = MJCompany_CompanyID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineCompanies] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineCompanies] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineCompanies] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwPipelineCompanies] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Pipeline Companies */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Companies
-- Item: Permissions for vwPipelineCompanies
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineCompanies] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineCompanies] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineCompanies] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwPipelineCompanies] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Pipeline Companies */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Companies
-- Item: spCreatePipelineCompany
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR PipelineCompany
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreatePipelineCompany]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreatePipelineCompany];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreatePipelineCompany]
    @ID uniqueidentifier = NULL,
    @PipelineID uniqueidentifier,
    @CompanyID uniqueidentifier,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[PipelineCompany]
            (
                [ID],
                [PipelineID],
                [CompanyID],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @PipelineID,
                @CompanyID,
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[PipelineCompany]
            (
                [PipelineID],
                [CompanyID],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @PipelineID,
                @CompanyID,
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwPipelineCompanies] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineCompany] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineCompany] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineCompany] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Pipeline Companies */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineCompany] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineCompany] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineCompany] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Pipeline Companies */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Companies
-- Item: spUpdatePipelineCompany
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR PipelineCompany
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdatePipelineCompany]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdatePipelineCompany];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdatePipelineCompany]
    @ID uniqueidentifier,
    @PipelineID uniqueidentifier = NULL,
    @CompanyID uniqueidentifier = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[PipelineCompany]
    SET
        [PipelineID] = ISNULL(@PipelineID, [PipelineID]),
        [CompanyID] = ISNULL(@CompanyID, [CompanyID]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwPipelineCompanies] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwPipelineCompanies]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineCompany] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineCompany] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineCompany] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the PipelineCompany table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdatePipelineCompany]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdatePipelineCompany];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdatePipelineCompany
ON [${flyway:defaultSchema}].[PipelineCompany]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[PipelineCompany]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[PipelineCompany] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Pipeline Companies */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineCompany] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineCompany] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineCompany] TO [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Pipeline Companies */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Companies
-- Item: spDeletePipelineCompany
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR PipelineCompany
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeletePipelineCompany]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeletePipelineCompany];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeletePipelineCompany]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[PipelineCompany]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineCompany] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineCompany] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineCompany] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Pipeline Companies */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineCompany] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineCompany] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineCompany] TO [cdp_Developer], [cdp_Integration];

/* Index for Foreign Keys for PipelineStage */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Stages
-- Item: Index for Foreign Keys
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------
-- Index for foreign key PipelineID in table PipelineStage
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_PipelineStage_PipelineID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[PipelineStage]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[PipelineStage]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'PipelineID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_PipelineStage_PipelineID ON [${flyway:defaultSchema}].[PipelineStage] ([PipelineID]);

-- Index for foreign key ForecastCategoryTypeID in table PipelineStage
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_PipelineStage_ForecastCategoryTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[PipelineStage]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[PipelineStage]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'ForecastCategoryTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_PipelineStage_ForecastCategoryTypeID ON [${flyway:defaultSchema}].[PipelineStage] ([ForecastCategoryTypeID]);

-- Index for foreign key DealStatusTypeID in table PipelineStage
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_PipelineStage_DealStatusTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[PipelineStage]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[PipelineStage]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'DealStatusTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_PipelineStage_DealStatusTypeID ON [${flyway:defaultSchema}].[PipelineStage] ([DealStatusTypeID]);

/* Base View SQL for MJ_BizApps_Sales: Pipeline Stages */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Stages
-- Item: vwPipelineStages
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Pipeline Stages
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  PipelineStage
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwPipelineStages]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwPipelineStages];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwPipelineStages]
AS
SELECT
    p.*,
    mjBizAppsSalesPipeline_PipelineID.[Name] AS [Pipeline],
    mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID.[Name] AS [ForecastCategoryType],
    mjBizAppsSalesDealStatusType_DealStatusTypeID.[Name] AS [DealStatusType]
FROM
    [${flyway:defaultSchema}].[PipelineStage] AS p
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[Pipeline] AS mjBizAppsSalesPipeline_PipelineID
  ON
    [p].[PipelineID] = mjBizAppsSalesPipeline_PipelineID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[ForecastCategoryType] AS mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID
  ON
    [p].[ForecastCategoryTypeID] = mjBizAppsSalesForecastCategoryType_ForecastCategoryTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[DealStatusType] AS mjBizAppsSalesDealStatusType_DealStatusTypeID
  ON
    [p].[DealStatusTypeID] = mjBizAppsSalesDealStatusType_DealStatusTypeID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineStages] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineStages] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineStages] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwPipelineStages] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Pipeline Stages */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Stages
-- Item: Permissions for vwPipelineStages
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineStages] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineStages] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwPipelineStages] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwPipelineStages] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Pipeline Stages */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Stages
-- Item: spCreatePipelineStage
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR PipelineStage
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreatePipelineStage]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreatePipelineStage];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreatePipelineStage]
    @ID uniqueidentifier = NULL,
    @PipelineID uniqueidentifier,
    @Name nvarchar(200),
    @Code nvarchar(40),
    @DisplayOrder int = NULL,
    @Probability_Clear bit = 0,
    @Probability decimal(5, 2) = NULL,
    @ForecastCategoryTypeID_Clear bit = 0,
    @ForecastCategoryTypeID uniqueidentifier = NULL,
    @DealStatusTypeID_Clear bit = 0,
    @DealStatusTypeID uniqueidentifier = NULL,
    @OrderStatusOnEntry_Clear bit = 0,
    @OrderStatusOnEntry nvarchar(20) = NULL,
    @RottingDays_Clear bit = 0,
    @RottingDays int = NULL,
    @EntryCriteria_Clear bit = 0,
    @EntryCriteria nvarchar(MAX) = NULL,
    @ExitCriteria_Clear bit = 0,
    @ExitCriteria nvarchar(MAX) = NULL,
    @RequiredFields_Clear bit = 0,
    @RequiredFields nvarchar(MAX) = NULL,
    @GuidanceMarkdown_Clear bit = 0,
    @GuidanceMarkdown nvarchar(MAX) = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[PipelineStage]
            (
                [ID],
                [PipelineID],
                [Name],
                [Code],
                [DisplayOrder],
                [Probability],
                [ForecastCategoryTypeID],
                [DealStatusTypeID],
                [OrderStatusOnEntry],
                [RottingDays],
                [EntryCriteria],
                [ExitCriteria],
                [RequiredFields],
                [GuidanceMarkdown],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @PipelineID,
                @Name,
                @Code,
                ISNULL(@DisplayOrder, 0),
                CASE WHEN @Probability_Clear = 1 THEN NULL ELSE ISNULL(@Probability, NULL) END,
                CASE WHEN @ForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@ForecastCategoryTypeID, NULL) END,
                CASE WHEN @DealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealStatusTypeID, NULL) END,
                CASE WHEN @OrderStatusOnEntry_Clear = 1 THEN NULL ELSE ISNULL(@OrderStatusOnEntry, NULL) END,
                CASE WHEN @RottingDays_Clear = 1 THEN NULL ELSE ISNULL(@RottingDays, NULL) END,
                CASE WHEN @EntryCriteria_Clear = 1 THEN NULL ELSE ISNULL(@EntryCriteria, NULL) END,
                CASE WHEN @ExitCriteria_Clear = 1 THEN NULL ELSE ISNULL(@ExitCriteria, NULL) END,
                CASE WHEN @RequiredFields_Clear = 1 THEN NULL ELSE ISNULL(@RequiredFields, NULL) END,
                CASE WHEN @GuidanceMarkdown_Clear = 1 THEN NULL ELSE ISNULL(@GuidanceMarkdown, NULL) END,
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[PipelineStage]
            (
                [PipelineID],
                [Name],
                [Code],
                [DisplayOrder],
                [Probability],
                [ForecastCategoryTypeID],
                [DealStatusTypeID],
                [OrderStatusOnEntry],
                [RottingDays],
                [EntryCriteria],
                [ExitCriteria],
                [RequiredFields],
                [GuidanceMarkdown],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @PipelineID,
                @Name,
                @Code,
                ISNULL(@DisplayOrder, 0),
                CASE WHEN @Probability_Clear = 1 THEN NULL ELSE ISNULL(@Probability, NULL) END,
                CASE WHEN @ForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@ForecastCategoryTypeID, NULL) END,
                CASE WHEN @DealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealStatusTypeID, NULL) END,
                CASE WHEN @OrderStatusOnEntry_Clear = 1 THEN NULL ELSE ISNULL(@OrderStatusOnEntry, NULL) END,
                CASE WHEN @RottingDays_Clear = 1 THEN NULL ELSE ISNULL(@RottingDays, NULL) END,
                CASE WHEN @EntryCriteria_Clear = 1 THEN NULL ELSE ISNULL(@EntryCriteria, NULL) END,
                CASE WHEN @ExitCriteria_Clear = 1 THEN NULL ELSE ISNULL(@ExitCriteria, NULL) END,
                CASE WHEN @RequiredFields_Clear = 1 THEN NULL ELSE ISNULL(@RequiredFields, NULL) END,
                CASE WHEN @GuidanceMarkdown_Clear = 1 THEN NULL ELSE ISNULL(@GuidanceMarkdown, NULL) END,
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwPipelineStages] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineStage] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineStage] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineStage] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Pipeline Stages */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineStage] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineStage] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreatePipelineStage] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Pipeline Stages */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Stages
-- Item: spUpdatePipelineStage
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR PipelineStage
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdatePipelineStage]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdatePipelineStage];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdatePipelineStage]
    @ID uniqueidentifier,
    @PipelineID uniqueidentifier = NULL,
    @Name nvarchar(200) = NULL,
    @Code nvarchar(40) = NULL,
    @DisplayOrder int = NULL,
    @Probability_Clear bit = 0,
    @Probability decimal(5, 2) = NULL,
    @ForecastCategoryTypeID_Clear bit = 0,
    @ForecastCategoryTypeID uniqueidentifier = NULL,
    @DealStatusTypeID_Clear bit = 0,
    @DealStatusTypeID uniqueidentifier = NULL,
    @OrderStatusOnEntry_Clear bit = 0,
    @OrderStatusOnEntry nvarchar(20) = NULL,
    @RottingDays_Clear bit = 0,
    @RottingDays int = NULL,
    @EntryCriteria_Clear bit = 0,
    @EntryCriteria nvarchar(MAX) = NULL,
    @ExitCriteria_Clear bit = 0,
    @ExitCriteria nvarchar(MAX) = NULL,
    @RequiredFields_Clear bit = 0,
    @RequiredFields nvarchar(MAX) = NULL,
    @GuidanceMarkdown_Clear bit = 0,
    @GuidanceMarkdown nvarchar(MAX) = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[PipelineStage]
    SET
        [PipelineID] = ISNULL(@PipelineID, [PipelineID]),
        [Name] = ISNULL(@Name, [Name]),
        [Code] = ISNULL(@Code, [Code]),
        [DisplayOrder] = ISNULL(@DisplayOrder, [DisplayOrder]),
        [Probability] = CASE WHEN @Probability_Clear = 1 THEN NULL ELSE ISNULL(@Probability, [Probability]) END,
        [ForecastCategoryTypeID] = CASE WHEN @ForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@ForecastCategoryTypeID, [ForecastCategoryTypeID]) END,
        [DealStatusTypeID] = CASE WHEN @DealStatusTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealStatusTypeID, [DealStatusTypeID]) END,
        [OrderStatusOnEntry] = CASE WHEN @OrderStatusOnEntry_Clear = 1 THEN NULL ELSE ISNULL(@OrderStatusOnEntry, [OrderStatusOnEntry]) END,
        [RottingDays] = CASE WHEN @RottingDays_Clear = 1 THEN NULL ELSE ISNULL(@RottingDays, [RottingDays]) END,
        [EntryCriteria] = CASE WHEN @EntryCriteria_Clear = 1 THEN NULL ELSE ISNULL(@EntryCriteria, [EntryCriteria]) END,
        [ExitCriteria] = CASE WHEN @ExitCriteria_Clear = 1 THEN NULL ELSE ISNULL(@ExitCriteria, [ExitCriteria]) END,
        [RequiredFields] = CASE WHEN @RequiredFields_Clear = 1 THEN NULL ELSE ISNULL(@RequiredFields, [RequiredFields]) END,
        [GuidanceMarkdown] = CASE WHEN @GuidanceMarkdown_Clear = 1 THEN NULL ELSE ISNULL(@GuidanceMarkdown, [GuidanceMarkdown]) END,
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwPipelineStages] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwPipelineStages]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineStage] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineStage] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineStage] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the PipelineStage table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdatePipelineStage]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdatePipelineStage];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdatePipelineStage
ON [${flyway:defaultSchema}].[PipelineStage]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[PipelineStage]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[PipelineStage] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Pipeline Stages */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineStage] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineStage] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipelineStage] TO [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Pipeline Stages */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipeline Stages
-- Item: spDeletePipelineStage
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR PipelineStage
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeletePipelineStage]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeletePipelineStage];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeletePipelineStage]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[PipelineStage]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineStage] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineStage] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineStage] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Pipeline Stages */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineStage] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineStage] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeletePipelineStage] TO [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Pipelines */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipelines
-- Item: spCreatePipeline
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR Pipeline
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreatePipeline]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreatePipeline];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreatePipeline]
    @ID uniqueidentifier = NULL,
    @Name nvarchar(200),
    @Code nvarchar(40),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @DealTypeID_Clear bit = 0,
    @DealTypeID uniqueidentifier = NULL,
    @DefaultForecastCategoryTypeID_Clear bit = 0,
    @DefaultForecastCategoryTypeID uniqueidentifier = NULL,
    @RequiresDealLines bit = NULL,
    @CloseWonPolicy_Clear bit = 0,
    @CloseWonPolicy nvarchar(MAX) = NULL,
    @IsDefault bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL,
    @IncludeInForecast bit = NULL,
    @CloseWonAssigneePersonID_Clear bit = 0,
    @CloseWonAssigneePersonID uniqueidentifier = NULL,
    @CloseWonAssigneeRoleID_Clear bit = 0,
    @CloseWonAssigneeRoleID uniqueidentifier = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[Pipeline]
            (
                [ID],
                [Name],
                [Code],
                [Description],
                [DealTypeID],
                [DefaultForecastCategoryTypeID],
                [RequiresDealLines],
                [CloseWonPolicy],
                [IsDefault],
                [DisplayRank],
                [IsActive],
                [IncludeInForecast],
                [CloseWonAssigneePersonID],
                [CloseWonAssigneeRoleID]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @Name,
                @Code,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                CASE WHEN @DealTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealTypeID, NULL) END,
                CASE WHEN @DefaultForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultForecastCategoryTypeID, NULL) END,
                ISNULL(@RequiresDealLines, 1),
                CASE WHEN @CloseWonPolicy_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonPolicy, NULL) END,
                ISNULL(@IsDefault, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1),
                ISNULL(@IncludeInForecast, 1),
                CASE WHEN @CloseWonAssigneePersonID_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonAssigneePersonID, NULL) END,
                CASE WHEN @CloseWonAssigneeRoleID_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonAssigneeRoleID, NULL) END
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[Pipeline]
            (
                [Name],
                [Code],
                [Description],
                [DealTypeID],
                [DefaultForecastCategoryTypeID],
                [RequiresDealLines],
                [CloseWonPolicy],
                [IsDefault],
                [DisplayRank],
                [IsActive],
                [IncludeInForecast],
                [CloseWonAssigneePersonID],
                [CloseWonAssigneeRoleID]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Name,
                @Code,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                CASE WHEN @DealTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealTypeID, NULL) END,
                CASE WHEN @DefaultForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultForecastCategoryTypeID, NULL) END,
                ISNULL(@RequiresDealLines, 1),
                CASE WHEN @CloseWonPolicy_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonPolicy, NULL) END,
                ISNULL(@IsDefault, 0),
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1),
                ISNULL(@IncludeInForecast, 1),
                CASE WHEN @CloseWonAssigneePersonID_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonAssigneePersonID, NULL) END,
                CASE WHEN @CloseWonAssigneeRoleID_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonAssigneeRoleID, NULL) END
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwPipelines] WHERE [ID] = @__mj_InsertedID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipeline] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipeline] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreatePipeline] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Pipelines */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipeline] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreatePipeline] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreatePipeline] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Pipelines */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Pipelines
-- Item: spUpdatePipeline
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR Pipeline
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdatePipeline]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdatePipeline];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdatePipeline]
    @ID uniqueidentifier,
    @Name nvarchar(200) = NULL,
    @Code nvarchar(40) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @DealTypeID_Clear bit = 0,
    @DealTypeID uniqueidentifier = NULL,
    @DefaultForecastCategoryTypeID_Clear bit = 0,
    @DefaultForecastCategoryTypeID uniqueidentifier = NULL,
    @RequiresDealLines bit = NULL,
    @CloseWonPolicy_Clear bit = 0,
    @CloseWonPolicy nvarchar(MAX) = NULL,
    @IsDefault bit = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL,
    @IncludeInForecast bit = NULL,
    @CloseWonAssigneePersonID_Clear bit = 0,
    @CloseWonAssigneePersonID uniqueidentifier = NULL,
    @CloseWonAssigneeRoleID_Clear bit = 0,
    @CloseWonAssigneeRoleID uniqueidentifier = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[Pipeline]
    SET
        [Name] = ISNULL(@Name, [Name]),
        [Code] = ISNULL(@Code, [Code]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [DealTypeID] = CASE WHEN @DealTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DealTypeID, [DealTypeID]) END,
        [DefaultForecastCategoryTypeID] = CASE WHEN @DefaultForecastCategoryTypeID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultForecastCategoryTypeID, [DefaultForecastCategoryTypeID]) END,
        [RequiresDealLines] = ISNULL(@RequiresDealLines, [RequiresDealLines]),
        [CloseWonPolicy] = CASE WHEN @CloseWonPolicy_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonPolicy, [CloseWonPolicy]) END,
        [IsDefault] = ISNULL(@IsDefault, [IsDefault]),
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [IncludeInForecast] = ISNULL(@IncludeInForecast, [IncludeInForecast]),
        [CloseWonAssigneePersonID] = CASE WHEN @CloseWonAssigneePersonID_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonAssigneePersonID, [CloseWonAssigneePersonID]) END,
        [CloseWonAssigneeRoleID] = CASE WHEN @CloseWonAssigneeRoleID_Clear = 1 THEN NULL ELSE ISNULL(@CloseWonAssigneeRoleID, [CloseWonAssigneeRoleID]) END,
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwPipelines] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwPipelines]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipeline] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipeline] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipeline] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the Pipeline table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdatePipeline]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdatePipeline];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdatePipeline
ON [${flyway:defaultSchema}].[Pipeline]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[Pipeline]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[Pipeline] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Pipelines */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipeline] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipeline] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdatePipeline] TO [cdp_Developer], [cdp_Integration];

/* Index for Foreign Keys for SalesAccount */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Accounts
-- Item: Index for Foreign Keys
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------
-- Index for foreign key OwnerEmployeeID in table SalesAccount
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccount_OwnerEmployeeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'OwnerEmployeeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccount_OwnerEmployeeID ON [${flyway:defaultSchema}].[SalesAccount] ([OwnerEmployeeID]);

-- Index for foreign key AccountTypeID in table SalesAccount
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccount_AccountTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'AccountTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccount_AccountTypeID ON [${flyway:defaultSchema}].[SalesAccount] ([AccountTypeID]);

-- Index for foreign key LifecycleStageTypeID in table SalesAccount
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccount_LifecycleStageTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'LifecycleStageTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccount_LifecycleStageTypeID ON [${flyway:defaultSchema}].[SalesAccount] ([LifecycleStageTypeID]);

-- Index for foreign key LeadSourceTypeID in table SalesAccount
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccount_LeadSourceTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'LeadSourceTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccount_LeadSourceTypeID ON [${flyway:defaultSchema}].[SalesAccount] ([LeadSourceTypeID]);

-- Index for foreign key DefaultPrimaryContactID in table SalesAccount
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultPrimaryContactID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'DefaultPrimaryContactID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccount_DefaultPrimaryContactID ON [${flyway:defaultSchema}].[SalesAccount] ([DefaultPrimaryContactID]);

-- Index for foreign key DefaultBillingContactID in table SalesAccount
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultBillingContactID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccount]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'DefaultBillingContactID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccount_DefaultBillingContactID ON [${flyway:defaultSchema}].[SalesAccount] ([DefaultBillingContactID]);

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
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  SalesAccount
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwSalesAccounts]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwSalesAccounts];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwSalesAccounts]
AS
SELECT
    s.*,
    __mj_isa_p1.[Name],
    __mj_isa_p1.[LegalName],
    __mj_isa_p1.[OrganizationTypeID],
    __mj_isa_p1.[ParentID],
    __mj_isa_p1.[Website],
    __mj_isa_p1.[LogoURL],
    __mj_isa_p1.[Description],
    __mj_isa_p1.[Email],
    __mj_isa_p1.[Phone],
    __mj_isa_p1.[FoundedDate],
    __mj_isa_p1.[TaxID],
    __mj_isa_p1.[Status],
    __mj_isa_p1.[WebsiteDomain],
    __mj_isa_p1.[Acronym],
    __mj_isa_p1.[LinkedCompanyID],
    MJEmployee_OwnerEmployeeID.[FirstLast] AS [OwnerEmployee],
    mjBizAppsSalesAccountType_AccountTypeID.[Name] AS [AccountType],
    mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID.[Name] AS [LifecycleStageType],
    mjBizAppsSalesLeadSourceType_LeadSourceTypeID.[Name] AS [LeadSourceType],
    mjBizAppsSalesSalesContact_DefaultPrimaryContactID.[DisplayNameAndEmail] AS [DefaultPrimaryContact],
    mjBizAppsSalesSalesContact_DefaultBillingContactID.[DisplayNameAndEmail] AS [DefaultBillingContact]
FROM
    [${flyway:defaultSchema}].[SalesAccount] AS s
INNER JOIN
    [__mj_BizAppsCommon].[Organization] AS __mj_isa_p1
  ON
    [s].[ID] = __mj_isa_p1.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[vwEmployees] AS MJEmployee_OwnerEmployeeID
  ON
    [s].[OwnerEmployeeID] = MJEmployee_OwnerEmployeeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[AccountType] AS mjBizAppsSalesAccountType_AccountTypeID
  ON
    [s].[AccountTypeID] = mjBizAppsSalesAccountType_AccountTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[LifecycleStageType] AS mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID
  ON
    [s].[LifecycleStageTypeID] = mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[LeadSourceType] AS mjBizAppsSalesLeadSourceType_LeadSourceTypeID
  ON
    [s].[LeadSourceTypeID] = mjBizAppsSalesLeadSourceType_LeadSourceTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[vwSalesContacts] AS mjBizAppsSalesSalesContact_DefaultPrimaryContactID
  ON
    [s].[DefaultPrimaryContactID] = mjBizAppsSalesSalesContact_DefaultPrimaryContactID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[vwSalesContacts] AS mjBizAppsSalesSalesContact_DefaultBillingContactID
  ON
    [s].[DefaultBillingContactID] = mjBizAppsSalesSalesContact_DefaultBillingContactID.[ID]
GO
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Sales Accounts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Accounts
-- Item: Permissions for vwSalesAccounts
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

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
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateSalesAccount]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateSalesAccount];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateSalesAccount]
    @ID uniqueidentifier = NULL,
    @OwnerEmployeeID_Clear bit = 0,
    @OwnerEmployeeID uniqueidentifier = NULL,
    @AccountTypeID_Clear bit = 0,
    @AccountTypeID uniqueidentifier = NULL,
    @LifecycleStageTypeID_Clear bit = 0,
    @LifecycleStageTypeID uniqueidentifier = NULL,
    @LeadSourceTypeID_Clear bit = 0,
    @LeadSourceTypeID uniqueidentifier = NULL,
    @Territory_Clear bit = 0,
    @Territory nvarchar(100) = NULL,
    @Tier_Clear bit = 0,
    @Tier nvarchar(50) = NULL,
    @ICPFitScore_Clear bit = 0,
    @ICPFitScore int = NULL,
    @IndustryCode_Clear bit = 0,
    @IndustryCode nvarchar(50) = NULL,
    @EmployeeCountBand_Clear bit = 0,
    @EmployeeCountBand nvarchar(50) = NULL,
    @AnnualRevenueBand_Clear bit = 0,
    @AnnualRevenueBand nvarchar(50) = NULL,
    @HealthStatus_Clear bit = 0,
    @HealthStatus nvarchar(50) = NULL,
    @FirstClosedWonDate_Clear bit = 0,
    @FirstClosedWonDate date = NULL,
    @IsActive bit = NULL,
    @DefaultPrimaryContactID_Clear bit = 0,
    @DefaultPrimaryContactID uniqueidentifier = NULL,
    @DefaultBillingContactID_Clear bit = 0,
    @DefaultBillingContactID uniqueidentifier = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ActualID UNIQUEIDENTIFIER = ISNULL(@ID, NEWID())
    INSERT INTO
    [${flyway:defaultSchema}].[SalesAccount]
        (
            [OwnerEmployeeID],
                [AccountTypeID],
                [LifecycleStageTypeID],
                [LeadSourceTypeID],
                [Territory],
                [Tier],
                [ICPFitScore],
                [IndustryCode],
                [EmployeeCountBand],
                [AnnualRevenueBand],
                [HealthStatus],
                [FirstClosedWonDate],
                [IsActive],
                [DefaultPrimaryContactID],
                [DefaultBillingContactID],
                [ID]
        )
    VALUES
        (
            CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, NULL) END,
                CASE WHEN @AccountTypeID_Clear = 1 THEN NULL ELSE ISNULL(@AccountTypeID, NULL) END,
                CASE WHEN @LifecycleStageTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LifecycleStageTypeID, NULL) END,
                CASE WHEN @LeadSourceTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceTypeID, NULL) END,
                CASE WHEN @Territory_Clear = 1 THEN NULL ELSE ISNULL(@Territory, NULL) END,
                CASE WHEN @Tier_Clear = 1 THEN NULL ELSE ISNULL(@Tier, NULL) END,
                CASE WHEN @ICPFitScore_Clear = 1 THEN NULL ELSE ISNULL(@ICPFitScore, NULL) END,
                CASE WHEN @IndustryCode_Clear = 1 THEN NULL ELSE ISNULL(@IndustryCode, NULL) END,
                CASE WHEN @EmployeeCountBand_Clear = 1 THEN NULL ELSE ISNULL(@EmployeeCountBand, NULL) END,
                CASE WHEN @AnnualRevenueBand_Clear = 1 THEN NULL ELSE ISNULL(@AnnualRevenueBand, NULL) END,
                CASE WHEN @HealthStatus_Clear = 1 THEN NULL ELSE ISNULL(@HealthStatus, NULL) END,
                CASE WHEN @FirstClosedWonDate_Clear = 1 THEN NULL ELSE ISNULL(@FirstClosedWonDate, NULL) END,
                ISNULL(@IsActive, 1),
                CASE WHEN @DefaultPrimaryContactID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultPrimaryContactID, NULL) END,
                CASE WHEN @DefaultBillingContactID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultBillingContactID, NULL) END,
                @ActualID
        )
    -- return the new record from the base view, which might have some calculated fields
    SELECT * FROM [${flyway:defaultSchema}].[vwSalesAccounts] WHERE [ID] = @ActualID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesAccount] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesAccount] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesAccount] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Sales Accounts */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesAccount] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesAccount] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesAccount] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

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
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateSalesAccount]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateSalesAccount];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateSalesAccount]
    @ID uniqueidentifier,
    @OwnerEmployeeID_Clear bit = 0,
    @OwnerEmployeeID uniqueidentifier = NULL,
    @AccountTypeID_Clear bit = 0,
    @AccountTypeID uniqueidentifier = NULL,
    @LifecycleStageTypeID_Clear bit = 0,
    @LifecycleStageTypeID uniqueidentifier = NULL,
    @LeadSourceTypeID_Clear bit = 0,
    @LeadSourceTypeID uniqueidentifier = NULL,
    @Territory_Clear bit = 0,
    @Territory nvarchar(100) = NULL,
    @Tier_Clear bit = 0,
    @Tier nvarchar(50) = NULL,
    @ICPFitScore_Clear bit = 0,
    @ICPFitScore int = NULL,
    @IndustryCode_Clear bit = 0,
    @IndustryCode nvarchar(50) = NULL,
    @EmployeeCountBand_Clear bit = 0,
    @EmployeeCountBand nvarchar(50) = NULL,
    @AnnualRevenueBand_Clear bit = 0,
    @AnnualRevenueBand nvarchar(50) = NULL,
    @HealthStatus_Clear bit = 0,
    @HealthStatus nvarchar(50) = NULL,
    @FirstClosedWonDate_Clear bit = 0,
    @FirstClosedWonDate date = NULL,
    @IsActive bit = NULL,
    @DefaultPrimaryContactID_Clear bit = 0,
    @DefaultPrimaryContactID uniqueidentifier = NULL,
    @DefaultBillingContactID_Clear bit = 0,
    @DefaultBillingContactID uniqueidentifier = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[SalesAccount]
    SET
        [OwnerEmployeeID] = CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, [OwnerEmployeeID]) END,
        [AccountTypeID] = CASE WHEN @AccountTypeID_Clear = 1 THEN NULL ELSE ISNULL(@AccountTypeID, [AccountTypeID]) END,
        [LifecycleStageTypeID] = CASE WHEN @LifecycleStageTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LifecycleStageTypeID, [LifecycleStageTypeID]) END,
        [LeadSourceTypeID] = CASE WHEN @LeadSourceTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceTypeID, [LeadSourceTypeID]) END,
        [Territory] = CASE WHEN @Territory_Clear = 1 THEN NULL ELSE ISNULL(@Territory, [Territory]) END,
        [Tier] = CASE WHEN @Tier_Clear = 1 THEN NULL ELSE ISNULL(@Tier, [Tier]) END,
        [ICPFitScore] = CASE WHEN @ICPFitScore_Clear = 1 THEN NULL ELSE ISNULL(@ICPFitScore, [ICPFitScore]) END,
        [IndustryCode] = CASE WHEN @IndustryCode_Clear = 1 THEN NULL ELSE ISNULL(@IndustryCode, [IndustryCode]) END,
        [EmployeeCountBand] = CASE WHEN @EmployeeCountBand_Clear = 1 THEN NULL ELSE ISNULL(@EmployeeCountBand, [EmployeeCountBand]) END,
        [AnnualRevenueBand] = CASE WHEN @AnnualRevenueBand_Clear = 1 THEN NULL ELSE ISNULL(@AnnualRevenueBand, [AnnualRevenueBand]) END,
        [HealthStatus] = CASE WHEN @HealthStatus_Clear = 1 THEN NULL ELSE ISNULL(@HealthStatus, [HealthStatus]) END,
        [FirstClosedWonDate] = CASE WHEN @FirstClosedWonDate_Clear = 1 THEN NULL ELSE ISNULL(@FirstClosedWonDate, [FirstClosedWonDate]) END,
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [DefaultPrimaryContactID] = CASE WHEN @DefaultPrimaryContactID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultPrimaryContactID, [DefaultPrimaryContactID]) END,
        [DefaultBillingContactID] = CASE WHEN @DefaultBillingContactID_Clear = 1 THEN NULL ELSE ISNULL(@DefaultBillingContactID, [DefaultBillingContactID]) END,
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwSalesAccounts] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwSalesAccounts]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesAccount] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesAccount] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesAccount] TO [cdp_UI], [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the SalesAccount table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateSalesAccount]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateSalesAccount];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateSalesAccount
ON [${flyway:defaultSchema}].[SalesAccount]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[SalesAccount]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[SalesAccount] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Sales Accounts */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesAccount] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesAccount] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesAccount] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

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
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteSalesAccount]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesAccount];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesAccount]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[SalesAccount]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccount] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccount] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccount] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Sales Accounts */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccount] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccount] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccount] TO [cdp_Developer], [cdp_Integration];

/* Index for Foreign Keys for SalesContact */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Contacts
-- Item: Index for Foreign Keys
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------
-- Index for foreign key OwnerEmployeeID in table SalesContact
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesContact_OwnerEmployeeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesContact]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesContact]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'OwnerEmployeeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesContact_OwnerEmployeeID ON [${flyway:defaultSchema}].[SalesContact] ([OwnerEmployeeID]);

-- Index for foreign key LifecycleStageTypeID in table SalesContact
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesContact_LifecycleStageTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesContact]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesContact]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'LifecycleStageTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesContact_LifecycleStageTypeID ON [${flyway:defaultSchema}].[SalesContact] ([LifecycleStageTypeID]);

-- Index for foreign key BuyingRoleTypeID in table SalesContact
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesContact_BuyingRoleTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesContact]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesContact]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'BuyingRoleTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesContact_BuyingRoleTypeID ON [${flyway:defaultSchema}].[SalesContact] ([BuyingRoleTypeID]);

-- Index for foreign key LeadSourceTypeID in table SalesContact
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesContact_LeadSourceTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesContact]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesContact]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'LeadSourceTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesContact_LeadSourceTypeID ON [${flyway:defaultSchema}].[SalesContact] ([LeadSourceTypeID]);

/* Base View SQL for MJ_BizApps_Sales: Sales Contacts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Contacts
-- Item: vwSalesContactsGenerated
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Sales Contacts
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  SalesContact
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwSalesContactsGenerated]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwSalesContactsGenerated];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwSalesContactsGenerated]
AS
SELECT
    s.*,
    __mj_isa_p1.[FirstName],
    __mj_isa_p1.[LastName],
    __mj_isa_p1.[MiddleName],
    __mj_isa_p1.[Prefix],
    __mj_isa_p1.[Suffix],
    __mj_isa_p1.[PreferredName],
    __mj_isa_p1.[Title],
    __mj_isa_p1.[Email],
    __mj_isa_p1.[Phone],
    __mj_isa_p1.[DateOfBirth],
    __mj_isa_p1.[Gender],
    __mj_isa_p1.[PhotoURL],
    __mj_isa_p1.[Bio],
    __mj_isa_p1.[LinkedUserID],
    __mj_isa_p1.[Status],
    __mj_isa_p1.[SeniorityLevelID],
    __mj_isa_p1.[DisplayName],
    __mj_isa_p1.[EmailDomain],
    __mj_isa_p1.[SupervisorPersonID],
    MJEmployee_OwnerEmployeeID.[FirstLast] AS [OwnerEmployee],
    mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID.[Name] AS [LifecycleStageType],
    mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID.[Name] AS [BuyingRoleType],
    mjBizAppsSalesLeadSourceType_LeadSourceTypeID.[Name] AS [LeadSourceType]
FROM
    [${flyway:defaultSchema}].[SalesContact] AS s
INNER JOIN
    [__mj_BizAppsCommon].[Person] AS __mj_isa_p1
  ON
    [s].[ID] = __mj_isa_p1.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[vwEmployees] AS MJEmployee_OwnerEmployeeID
  ON
    [s].[OwnerEmployeeID] = MJEmployee_OwnerEmployeeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[LifecycleStageType] AS mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID
  ON
    [s].[LifecycleStageTypeID] = mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[BuyingRoleType] AS mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID
  ON
    [s].[BuyingRoleTypeID] = mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[LeadSourceType] AS mjBizAppsSalesLeadSourceType_LeadSourceTypeID
  ON
    [s].[LeadSourceTypeID] = mjBizAppsSalesLeadSourceType_LeadSourceTypeID.[ID]
GO
IF OBJECT_ID('[${flyway:defaultSchema}].[vwSalesContacts]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] TO [cdp_UI], [cdp_Developer], [cdp_Integration]';
END;

/* Refresh layered base view for MJ_BizApps_Sales: Sales Contacts after its inner view changed */
EXEC sp_refreshview '${flyway:defaultSchema}.vwSalesContactsGenerated';
IF OBJECT_ID('[${flyway:defaultSchema}].[vwSalesContacts]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'EXEC sp_refreshview ''${flyway:defaultSchema}.vwSalesContacts'';';
END

GO

/* Base View Permissions SQL for MJ_BizApps_Sales: Sales Contacts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Contacts
-- Item: Permissions for vwSalesContacts
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

IF OBJECT_ID('[${flyway:defaultSchema}].[vwSalesContacts]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] FROM [cdp_UI]
GRANT SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] TO [cdp_UI], [cdp_Developer], [cdp_Integration]';
END;

/* spCreate SQL for MJ_BizApps_Sales: Sales Contacts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Contacts
-- Item: spCreateSalesContact
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR SalesContact
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateSalesContact]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateSalesContact];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateSalesContact]
    @ID uniqueidentifier = NULL,
    @OwnerEmployeeID_Clear bit = 0,
    @OwnerEmployeeID uniqueidentifier = NULL,
    @LifecycleStageTypeID_Clear bit = 0,
    @LifecycleStageTypeID uniqueidentifier = NULL,
    @BuyingRoleTypeID_Clear bit = 0,
    @BuyingRoleTypeID uniqueidentifier = NULL,
    @LeadSourceTypeID_Clear bit = 0,
    @LeadSourceTypeID uniqueidentifier = NULL,
    @Seniority_Clear bit = 0,
    @Seniority nvarchar(50) = NULL,
    @OptedOutOfOutreach bit = NULL,
    @DoNotContactReason_Clear bit = 0,
    @DoNotContactReason nvarchar(500) = NULL,
    @LastEngagedAt_Clear bit = 0,
    @LastEngagedAt datetimeoffset = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ActualID UNIQUEIDENTIFIER = ISNULL(@ID, NEWID())
    INSERT INTO
    [${flyway:defaultSchema}].[SalesContact]
        (
            [OwnerEmployeeID],
                [LifecycleStageTypeID],
                [BuyingRoleTypeID],
                [LeadSourceTypeID],
                [Seniority],
                [OptedOutOfOutreach],
                [DoNotContactReason],
                [LastEngagedAt],
                [ID]
        )
    VALUES
        (
            CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, NULL) END,
                CASE WHEN @LifecycleStageTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LifecycleStageTypeID, NULL) END,
                CASE WHEN @BuyingRoleTypeID_Clear = 1 THEN NULL ELSE ISNULL(@BuyingRoleTypeID, NULL) END,
                CASE WHEN @LeadSourceTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceTypeID, NULL) END,
                CASE WHEN @Seniority_Clear = 1 THEN NULL ELSE ISNULL(@Seniority, NULL) END,
                ISNULL(@OptedOutOfOutreach, 0),
                CASE WHEN @DoNotContactReason_Clear = 1 THEN NULL ELSE ISNULL(@DoNotContactReason, NULL) END,
                CASE WHEN @LastEngagedAt_Clear = 1 THEN NULL ELSE ISNULL(@LastEngagedAt, NULL) END,
                @ActualID
        )
    -- return the new record from the base view, which might have some calculated fields
    SELECT * FROM [${flyway:defaultSchema}].[vwSalesContacts] WHERE [ID] = @ActualID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Sales Contacts */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Sales Contacts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Contacts
-- Item: spUpdateSalesContact
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR SalesContact
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateSalesContact]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateSalesContact];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateSalesContact]
    @ID uniqueidentifier,
    @OwnerEmployeeID_Clear bit = 0,
    @OwnerEmployeeID uniqueidentifier = NULL,
    @LifecycleStageTypeID_Clear bit = 0,
    @LifecycleStageTypeID uniqueidentifier = NULL,
    @BuyingRoleTypeID_Clear bit = 0,
    @BuyingRoleTypeID uniqueidentifier = NULL,
    @LeadSourceTypeID_Clear bit = 0,
    @LeadSourceTypeID uniqueidentifier = NULL,
    @Seniority_Clear bit = 0,
    @Seniority nvarchar(50) = NULL,
    @OptedOutOfOutreach bit = NULL,
    @DoNotContactReason_Clear bit = 0,
    @DoNotContactReason nvarchar(500) = NULL,
    @LastEngagedAt_Clear bit = 0,
    @LastEngagedAt datetimeoffset = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[SalesContact]
    SET
        [OwnerEmployeeID] = CASE WHEN @OwnerEmployeeID_Clear = 1 THEN NULL ELSE ISNULL(@OwnerEmployeeID, [OwnerEmployeeID]) END,
        [LifecycleStageTypeID] = CASE WHEN @LifecycleStageTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LifecycleStageTypeID, [LifecycleStageTypeID]) END,
        [BuyingRoleTypeID] = CASE WHEN @BuyingRoleTypeID_Clear = 1 THEN NULL ELSE ISNULL(@BuyingRoleTypeID, [BuyingRoleTypeID]) END,
        [LeadSourceTypeID] = CASE WHEN @LeadSourceTypeID_Clear = 1 THEN NULL ELSE ISNULL(@LeadSourceTypeID, [LeadSourceTypeID]) END,
        [Seniority] = CASE WHEN @Seniority_Clear = 1 THEN NULL ELSE ISNULL(@Seniority, [Seniority]) END,
        [OptedOutOfOutreach] = ISNULL(@OptedOutOfOutreach, [OptedOutOfOutreach]),
        [DoNotContactReason] = CASE WHEN @DoNotContactReason_Clear = 1 THEN NULL ELSE ISNULL(@DoNotContactReason, [DoNotContactReason]) END,
        [LastEngagedAt] = CASE WHEN @LastEngagedAt_Clear = 1 THEN NULL ELSE ISNULL(@LastEngagedAt, [LastEngagedAt]) END,
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwSalesContacts] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwSalesContacts]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesContact] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesContact] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesContact] TO [cdp_UI], [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the SalesContact table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateSalesContact]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateSalesContact];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateSalesContact
ON [${flyway:defaultSchema}].[SalesContact]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[SalesContact]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[SalesContact] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Sales Contacts */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesContact] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesContact] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesContact] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Sales Contacts */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Contacts
-- Item: spDeleteSalesContact
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR SalesContact
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteSalesContact]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesContact];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesContact]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[SalesContact]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesContact] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesContact] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesContact] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Sales Contacts */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesContact] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesContact] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesContact] TO [cdp_Developer], [cdp_Integration];

/* Refresh custom base views for modified entities so schema changes are picked up */
EXEC sp_refreshview '${flyway:defaultSchema}.vwDealsGenerated';
IF OBJECT_ID('[${flyway:defaultSchema}].[vwDeals]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'EXEC sp_refreshview ''${flyway:defaultSchema}.vwDeals'';';
END

EXEC sp_refreshview '${flyway:defaultSchema}.vwSalesContactsGenerated';
IF OBJECT_ID('[${flyway:defaultSchema}].[vwSalesContacts]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'EXEC sp_refreshview ''${flyway:defaultSchema}.vwSalesContacts'';';
END;

-- =============================================================================
-- END OF CODEGEN OUTPUT. Hand-written from here.
-- =============================================================================

-- `omitRecurringScriptsFromLog: true` omits `spUpdateExistingEntityFieldsFromSchema`
-- from the CodeGen run log. After 6.3.0-edge.7 regenerates base views, re-sync the
-- 8 entities whose `IsVirtual = 1` view-joined columns changed nullability
-- (`AllowsNull` 0 -> 1) so a host built from migrations matches a second CodeGen pass:
--   - Deal Contact Roles: Deal, SalesContact
--   - Deal Digest Recipients: DealDigestAudienceType
--   - Deal Payment Schedules: Deal
--   - Deal Stage Events: Deal
--   - Deal Team Members: Deal, DealRole
--   - Forecast Snapshots: Company
--   - Pipeline Companies: Company, Pipeline
--   - Pipeline Stages: Pipeline
-- Entity-scoped, never schema-wide, so untouched entities are not reconciled here.
EXEC [${mjSchema}].[spUpdateExistingEntityFieldsFromSchema] @ExcludedSchemaNames='', @EntityIDs='862535EB-36DD-4434-8B4E-E256363E781F,84246B5D-4431-489A-9186-DF3C6DE711EA,69B5DBE6-F0A4-4291-9947-0B2B8129F349,5AC3D14E-A9BA-4667-AF73-5928DAE446BF,A5BC9EE5-4C4E-408B-BB07-3C718227B616,4697F309-CD43-42DD-A2B5-2747473E5B98,521B0001-BBDC-4E58-9140-84684053E091,D9B2404D-CA19-4339-8E87-CE62B1C30647', @IncludedSchemaNames='${flyway:defaultSchema}';
GO
