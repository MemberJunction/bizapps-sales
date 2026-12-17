-- =============================================================================
-- Migration: V202612171200__v7.2.x__MJ_6_3_Edge4_CodeGen_Regen.sql
-- Description: Regeneration-only CodeGen catch-up for @memberjunction/cli
--              6.3.0-edge.4 against BizApps Sales origin/next (f4479aaa) on a
--              virgin MJ 6.3.0-edge.4 database (no schema DDL changes).
-- Precedent:   V202612170000__v7.0.x__MJ_6_3_Consolidated_Edge.sql
-- =============================================================================

-- =============================================================================
-- CODEGEN OUTPUT — GENERATED CODE BELOW THIS LINE. DO NOT EDIT BY HAND.
-- =============================================================================
-- Source: CodeGen_Run_2026-12-17_17-17-38.sql (captured with mj codegen --skipfiles --no-ai)
-- =============================================================================

/* SQL text to sync entity unique keys (17 added, 0 updated, 0 removed) */
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('957aefc2-48bd-4c59-8461-24c3b7d6abe1', '27E8D79F-A8E2-4AC1-B208-5A0F11416197', 'UQ_DealStatusType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('585c203c-4df9-478f-93c6-16e13afa946e', '49B11108-EDB9-41F8-AE0F-959FFB95285B', 'UQ_AccountType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('e4a8d670-34e2-4a3c-a454-501b137e46e3', '4C180A97-7A9A-4277-8A97-1632A19CB22D', 'UQ_BuyingRoleType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('e149976d-5564-45a2-98a7-2f489d5edc94', '521B0001-BBDC-4E58-9140-84684053E091', 'UQ_PipelineCompany_Pipeline_Company', 'PipelineID,CompanyID', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('54993705-29f1-4f38-90e1-560a3d8ad3fd', '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07', 'UQ_DealType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('61bf20be-82ca-4e0a-97cb-cccaed3a6170', '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212', 'UQ_LeadSourceType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('39f34a5f-819d-46a2-ad66-0ee640d3e52d', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'UQ_Deal_DealNumber', 'DealNumber', '([DealNumber] IS NOT NULL)');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('9db3f94f-7df8-417a-9cc4-a573708572e6', '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A', 'UQ_LifecycleStageType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('de69af8d-84d2-48f1-8249-d38a03876efa', '827FE4A6-F190-4D4C-A042-9A31FD695886', 'UQ_LossReason_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('eb948124-53ed-42ac-b215-0acfa2b3c203', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'UQ_DealDigestRecipient', 'DealDigestAudienceTypeID,CompanyID,EmployeeID', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('c6bdbd9e-1e83-4657-b1f9-407ad5cb7e77', '862535EB-36DD-4434-8B4E-E256363E781F', 'UQ_DealContactRole_Deal_Contact_Role', 'DealID,SalesContactID,BuyingRoleTypeID', '([BuyingRoleTypeID] IS NOT NULL)');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('aa6904b8-9903-4799-9801-f8754c852cfa', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'UQ_DealTeamMember_Deal_Employee_Role', 'DealID,EmployeeID,DealRoleID', '([EmployeeID] IS NOT NULL)');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('d02ee32a-ab46-47d8-95f4-6a7a9c5d7fa2', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'UQ_DealTeamMember_Deal_Person_Role', 'DealID,PersonID,DealRoleID', '([PersonID] IS NOT NULL)');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('abb7fd69-88c9-4655-a215-c995d4eeba78', 'B16A4047-9415-4F1B-9F6C-59104E788C53', 'UQ_DealDigestAudienceType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('d59866f5-022f-4a39-bb3e-2209bd87a75a', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'UQ_PipelineStage_Pipeline_Code', 'PipelineID,Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('158af288-662f-4915-bc54-6d9dafe70f82', 'DF087A57-A6C1-4EDC-9C52-EB784D95287C', 'UQ_ForecastCategoryType_Code', 'Code', NULL);
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('84e06aef-105d-4434-a86b-b25259a7437a', 'F1C22449-8F48-42A8-945C-CBE2EFD9E847', 'UQ_DealRole_Code', 'Code', NULL);

/* SQL text to sync entity indexes (99 added, 0 updated, 0 removed) */
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '7c4c6133-5cd5-4644-82b1-64b543c948d3', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_AccountTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_AccountTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '6d62cd55-95ad-4a89-8cbf-e825db39e4da', ei.[ID], 'E99F61DF-5A33-4DE9-B58A-FAEA31F00307', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_AccountTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '5d1bf11b-70b6-4004-af88-8a52fd018e28', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultBillingContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultBillingContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2308c2b2-3d58-4f36-b0b6-db81c3853250', ei.[ID], 'CD977001-3C58-4A59-86BF-EB81AB9EC2FE', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultBillingContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'e807be6a-e76c-4a75-b8c0-1e0cd2ecb124', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultPrimaryContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultPrimaryContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'd7e68968-759a-4a36-a094-6462ed3d7199', ei.[ID], 'F32701F4-7647-4560-BE0C-990D3ED1DF85', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_DefaultPrimaryContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '71112741-6909-472e-ba94-06563c26bb4e', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_LeadSourceTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_LeadSourceTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'f0f4afd6-c9d5-4ec6-ba92-5fa2ab18d046', ei.[ID], 'F20F2DD4-555D-487E-B5B7-9D02F36DC73D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_LeadSourceTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'ad8de549-049b-4479-8cd9-9464e9d19b7b', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_LifecycleStageTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_LifecycleStageTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'dc71ba10-8cc5-474f-b7c0-2d42b7db528e', ei.[ID], '6FB01808-E192-4DC3-A7AB-F380B17299B0', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_LifecycleStageTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'dcfae8cf-2061-4b71-8c6c-1049ff52433a', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'IDX_AUTO_MJ_FKEY_SalesAccount_OwnerEmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_OwnerEmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'dcc52e91-a997-4ffb-aa70-ebdd3c449d62', ei.[ID], '2B55D30F-7FB3-4B63-A268-338C2F129C07', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccount_OwnerEmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'f8c56715-aa96-4691-9df7-28ec75c2c44e', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'PK_SalesAccount', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND existing.[Name] = 'PK_SalesAccount');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '8bd21bb2-272a-49cb-a9eb-870ca6faa7a5', ei.[ID], '1AFC3C88-35B4-4EA3-910E-5217F648EE21', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND ei.[Name] = 'PK_SalesAccount' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '50512ef7-7bb4-476d-ab76-29c48222bc47', '27E8D79F-A8E2-4AC1-B208-5A0F11416197', 'PK_DealStatusType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '27E8D79F-A8E2-4AC1-B208-5A0F11416197' AND existing.[Name] = 'PK_DealStatusType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c4e9e99e-f28c-4992-b6a2-d426e86fdda4', ei.[ID], 'B07BC7DB-C41C-47F2-96FA-C67DF7A9BCE7', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '27E8D79F-A8E2-4AC1-B208-5A0F11416197' AND ei.[Name] = 'PK_DealStatusType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '0d11c6e5-bd86-4b2e-a74a-17804ae4eccd', '27E8D79F-A8E2-4AC1-B208-5A0F11416197', 'UQ_DealStatusType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '27E8D79F-A8E2-4AC1-B208-5A0F11416197' AND existing.[Name] = 'UQ_DealStatusType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4d14019a-109f-486b-9a5e-6da4222cf5e9', ei.[ID], '035CD103-7408-44CB-A7C9-AA47EE4C2C31', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '27E8D79F-A8E2-4AC1-B208-5A0F11416197' AND ei.[Name] = 'UQ_DealStatusType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'ac7d601a-3cdd-4288-bf28-b4b81a57cfa5', '4697F309-CD43-42DD-A2B5-2747473E5B98', 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_CompanyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_CompanyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b6c01a9c-2cd8-4468-b295-cb42885a0f27', ei.[ID], 'B5A1DFDB-C8ED-4C73-9B36-89FEEDA2CA7C', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_CompanyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '682d8e76-167f-4862-98f0-120531496ca2', '4697F309-CD43-42DD-A2B5-2747473E5B98', 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_OwnerEmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_OwnerEmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '588e376c-6490-44cf-abb5-681710594343', ei.[ID], 'E1EB3322-9C5D-434A-BA67-9D80FD42B6E2', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_OwnerEmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8c2e36dd-7921-4d04-9258-f3d13976c41e', '4697F309-CD43-42DD-A2B5-2747473E5B98', 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_PipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_PipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '59b24455-ff4b-4632-9624-8ac43b5f32c2', ei.[ID], 'E312648F-26D1-4935-AE68-A2122F05648C', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_ForecastSnapshot_PipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '864122a2-8c32-4f4b-9cdf-59ae6dec811a', '4697F309-CD43-42DD-A2B5-2747473E5B98', 'PK_ForecastSnapshot', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND existing.[Name] = 'PK_ForecastSnapshot');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c2e4be6c-072f-4324-b661-d7816c436c8d', ei.[ID], 'B0B9F712-25E9-4C08-AB2A-6528E7B5A33C', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4697F309-CD43-42DD-A2B5-2747473E5B98' AND ei.[Name] = 'PK_ForecastSnapshot' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '3b51cfb4-4e75-4704-9155-71838bb05eb0', '49B11108-EDB9-41F8-AE0F-959FFB95285B', 'PK_AccountType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '49B11108-EDB9-41F8-AE0F-959FFB95285B' AND existing.[Name] = 'PK_AccountType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '021d030a-0761-4280-a070-5a6725340991', ei.[ID], 'FB298584-BB0C-4B59-9777-E9914D05B68C', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '49B11108-EDB9-41F8-AE0F-959FFB95285B' AND ei.[Name] = 'PK_AccountType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '4bb576ca-dc0e-4243-a8a5-37ca74a6e810', '49B11108-EDB9-41F8-AE0F-959FFB95285B', 'UQ_AccountType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '49B11108-EDB9-41F8-AE0F-959FFB95285B' AND existing.[Name] = 'UQ_AccountType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1278ba1a-3b6f-4a60-91e2-2e9943c1563b', ei.[ID], 'D089ED23-EA69-48A4-B43A-D633CCBD04EC', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '49B11108-EDB9-41F8-AE0F-959FFB95285B' AND ei.[Name] = 'UQ_AccountType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'f53f6487-6fde-4638-b86f-78107c972fdf', '4C180A97-7A9A-4277-8A97-1632A19CB22D', 'PK_BuyingRoleType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4C180A97-7A9A-4277-8A97-1632A19CB22D' AND existing.[Name] = 'PK_BuyingRoleType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2de1a248-8a8a-4037-9017-e7d18ca22726', ei.[ID], 'E451433A-3564-4DFD-9787-2B7793B42818', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4C180A97-7A9A-4277-8A97-1632A19CB22D' AND ei.[Name] = 'PK_BuyingRoleType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '692f2afb-8a3f-456f-90c4-3a6137bbcf6e', '4C180A97-7A9A-4277-8A97-1632A19CB22D', 'UQ_BuyingRoleType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '4C180A97-7A9A-4277-8A97-1632A19CB22D' AND existing.[Name] = 'UQ_BuyingRoleType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'eb15b776-5039-407c-9865-de9a0c3e48cd', ei.[ID], 'ED556C35-5205-4F09-98E2-BCFA356474D6', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '4C180A97-7A9A-4277-8A97-1632A19CB22D' AND ei.[Name] = 'UQ_BuyingRoleType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '4d0938e1-1bdb-42d5-aa53-7caee08c3cb5', '521B0001-BBDC-4E58-9140-84684053E091', 'IDX_AUTO_MJ_FKEY_PipelineCompany_CompanyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineCompany_CompanyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'e283e926-e2c4-4972-94d8-2068d21e1fa3', ei.[ID], 'A40A7C69-895D-4FF3-9F73-7E5CE26014E7', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineCompany_CompanyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'ca0a8a9d-002c-41ee-9bf7-c28e1718cd90', '521B0001-BBDC-4E58-9140-84684053E091', 'IDX_AUTO_MJ_FKEY_PipelineCompany_PipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineCompany_PipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '08a8c52f-c81d-40d7-810d-026aee7f7aac', ei.[ID], 'BE0AE21A-E34E-475E-AB64-736786C1B6ED', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineCompany_PipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '42d92259-47d0-4bbe-b112-3565c4bff752', '521B0001-BBDC-4E58-9140-84684053E091', 'PK_PipelineCompany', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND existing.[Name] = 'PK_PipelineCompany');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '887caf1c-4eb6-455f-b72a-0825160b92a0', ei.[ID], '3E69C865-0F3A-4C4E-9AAD-B3EBD07E9B4B', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'PK_PipelineCompany' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b9b08346-fe03-4561-9c74-da1b430cc1e3', '521B0001-BBDC-4E58-9140-84684053E091', 'UQ_PipelineCompany_Pipeline_Company', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND existing.[Name] = 'UQ_PipelineCompany_Pipeline_Company');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '87979938-76ef-4df5-8eb6-da3eb345d43c', ei.[ID], 'BE0AE21A-E34E-475E-AB64-736786C1B6ED', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'UQ_PipelineCompany_Pipeline_Company' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'd73c3f6d-32f8-49a2-8081-489c2d21fab1', ei.[ID], 'A40A7C69-895D-4FF3-9F73-7E5CE26014E7', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '521B0001-BBDC-4E58-9140-84684053E091' AND ei.[Name] = 'UQ_PipelineCompany_Pipeline_Company' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '85289be2-b689-4fbf-b567-4d9cc7e69696', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_BuyingRoleTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_BuyingRoleTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'fb7a231f-b163-42cd-8552-5153cf8f1719', ei.[ID], '24ACC083-5F20-4C7C-B71A-900A524D42DC', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_BuyingRoleTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'c8fcbfbe-d697-48b5-a248-f501269df852', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_LeadSourceTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_LeadSourceTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b2146ba8-fcfe-4ff0-8e30-873424dde95e', ei.[ID], 'BD342BE3-CA2E-496C-8C8E-6AFF70BC62A9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_LeadSourceTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '3ce76cf0-de8e-4285-9be9-61c2a2f4edb1', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_LifecycleStageTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_LifecycleStageTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '007a897e-b2c6-4a4b-9086-b10167d244be', ei.[ID], '61651CE0-2DFD-4B70-A354-D00089C121B8', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_LifecycleStageTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8c8a116c-ec24-4d30-8e9f-f599185ddaba', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_OwnerEmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_OwnerEmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '7790edf3-6409-4f81-b8a4-ebe89a831b50', ei.[ID], 'D1B8C35F-730E-4421-B45A-A4F7F0C1AC62', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_OwnerEmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '0498cf85-081a-4d3d-91ce-57ad35ceac8e', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'PK_SalesContact', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'PK_SalesContact');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'f50d12ba-8311-45b7-baf4-0b4c78bcf154', ei.[ID], '4EB983C7-243C-45C3-B800-9A1197FABAC1', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'PK_SalesContact' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'f3610132-f641-4462-88d1-72a2056bab3f', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_ChangedByUserID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ChangedByUserID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'db840104-f07e-4aac-8437-e0d54008ff6e', ei.[ID], 'D2E9820E-2985-416A-BD6B-C037C1DEF697', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ChangedByUserID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a9e86176-2428-471c-9610-54d2353412cd', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_DealID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_DealID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b1ebfd04-80c1-40cf-bac6-f04de4f13d7d', ei.[ID], '4C6C0DF7-FC4D-4E90-B753-0FC4265BB566', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_DealID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'dbb7c25d-3e05-4915-a1c2-157fc1a0bfb7', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromDealStatusTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromDealStatusTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '37ad0203-ca12-4241-a71c-0ca101b58d58', ei.[ID], 'F86AFD35-678E-4E26-880A-0D14EF6EDAF9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromDealStatusTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '46a2f065-57e3-43a1-8a53-bdb9db0fb9cb', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromStageID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromStageID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'f59608b6-6d8a-49b2-8080-def8d0e26c2e', ei.[ID], 'EC8C7822-8208-4AF8-98CF-4BD19CB7B5D8', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_FromStageID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '908145b3-a87c-4a5c-bb7d-bae9ce3aa8f2', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToDealStatusTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToDealStatusTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '10d6a4cd-edd5-433d-8ea1-b2bdf0a0f3ab', ei.[ID], '840C2113-CCC2-40DF-8D98-E50F9DC962AF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToDealStatusTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8b5c1fb1-4faa-40d8-8c79-9d33c245b73a', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToStageID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToStageID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4b83a8e8-5d6d-4791-a351-80d03f887c2b', ei.[ID], 'AC8CD315-8FE5-437D-9A73-7EFBE51986BD', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealStageEvent_ToStageID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '00aeccb5-79f8-4859-8dd1-12fbb924b747', '5AC3D14E-A9BA-4667-AF73-5928DAE446BF', 'PK_DealStageEvent', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND existing.[Name] = 'PK_DealStageEvent');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'fcfe6326-8a7f-49fc-ab4e-796a14d313d8', ei.[ID], '10A4676A-E4A8-4493-A402-6EE437DC27AC', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND ei.[Name] = 'PK_DealStageEvent' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '225f7a36-2dcd-4c19-8e6d-7e2427612d29', '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07', 'IDX_AUTO_MJ_FKEY_DealType_DefaultPipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealType_DefaultPipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'd75774f7-7188-428e-92da-7cffc3467364', ei.[ID], 'B4422E44-1D01-4FD7-B181-3D8023C75870', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealType_DefaultPipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '176dd9bd-6ba4-4637-8575-52ce76722704', '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07', 'PK_DealType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND existing.[Name] = 'PK_DealType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '73928aec-c2f4-4132-994b-3075b3db61d7', ei.[ID], 'F2190A26-B0CB-4411-9ED9-66B124AD0390', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND ei.[Name] = 'PK_DealType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'c980a4b9-ac4a-4281-ad3e-f80dcfdc84b7', '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07', 'UQ_DealType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND existing.[Name] = 'UQ_DealType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '558adba9-211f-4e0a-9f42-519dad5ccced', ei.[ID], '83BA89C2-9780-4D9F-BE44-19511BDA0D4D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '5F0A310E-94EE-47C2-9BBF-0F45FDC37E07' AND ei.[Name] = 'UQ_DealType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '6c857b65-6996-4297-9b35-362d84d7905b', '69B5DBE6-F0A4-4291-9947-0B2B8129F349', 'IDX_AUTO_MJ_FKEY_DealPaymentSchedule_DealID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealPaymentSchedule_DealID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '05200824-2ed3-4d0f-a8c1-e55d9ca39949', ei.[ID], 'B651353F-55E4-4DC9-9A93-8A2E9F34D5C2', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealPaymentSchedule_DealID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b65ba808-ed7a-4436-94ec-d42ca97442cb', '69B5DBE6-F0A4-4291-9947-0B2B8129F349', 'PK_DealPaymentSchedule', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349' AND existing.[Name] = 'PK_DealPaymentSchedule');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '6cc2ad65-4057-49c8-b180-2e81520b2f9e', ei.[ID], 'CB16E9CE-DBBA-4EA2-B545-30D10B0EF2EA', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '69B5DBE6-F0A4-4291-9947-0B2B8129F349' AND ei.[Name] = 'PK_DealPaymentSchedule' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'bf77cfd1-d459-49d5-a58b-48d6950b8a41', '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212', 'PK_LeadSourceType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212' AND existing.[Name] = 'PK_LeadSourceType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'cfb11d49-ccfa-4b5f-a12e-a584d07ddab5', ei.[ID], 'D0B332C9-D291-4FEA-88CB-68E02583F7A9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212' AND ei.[Name] = 'PK_LeadSourceType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '5e08dee3-3203-4928-a242-fc726d760a51', '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212', 'UQ_LeadSourceType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212' AND existing.[Name] = 'UQ_LeadSourceType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'd7d8b072-b1bf-4058-9766-c817785b1176', ei.[ID], 'B7A8F067-8E74-428F-9B10-3648FFDC0C5F', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '6F9CEC8B-ED51-40DF-9308-C6E8CF8D0212' AND ei.[Name] = 'UQ_LeadSourceType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'e8ffe80e-67ff-4eff-8694-3ad7f5646195', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_AccountID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_AccountID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '43563754-bebb-4795-8cf6-04e72fc4cb57', ei.[ID], '67A21862-5E5A-4597-AF82-32CB0C4CF1C4', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_AccountID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'e13b618e-10dd-46c9-bff1-889b46f4703b', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_BillingContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_BillingContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '6df0687c-28f7-41df-bec3-9a708595ec60', ei.[ID], '95BFECF9-D5DF-415D-955C-890F48086E91', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_BillingContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'abffd63e-4022-494d-97bc-47f9ce1e329a', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4d86498d-b33e-49c3-8a2f-b6cc51cea6d9', ei.[ID], '5AF08107-39E1-480C-A468-5F4045E9766D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ClosedByUserID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '13216a96-19f6-4c36-8d3d-8531d37c2787', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_CompanyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_CompanyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'd47052b1-2e0b-442b-a246-9c9e04cf04ab', ei.[ID], 'A4B19A26-071E-4BA8-8ADD-43317EF70061', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_CompanyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '1b8e5c4d-9f62-48b3-b3b2-5c665175d074', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_ContractID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ContractID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '80b9e289-bbc8-469f-8af4-39d518d5cb9d', ei.[ID], '61862F6F-2A93-4EA1-B828-3772CC49E197', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ContractID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8dc1db70-c0cf-41e5-b7aa-a050445d3f9b', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_CurrencyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_CurrencyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c5fc2276-f3f2-40ca-b52e-bd880b1b6555', ei.[ID], '56E0AEA4-670E-4362-9854-3925B1FB215A', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_CurrencyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '767592d6-a467-4291-a6cf-04d3601c782e', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '7b99e74a-2cb3-4534-afaa-a85298b7270f', ei.[ID], '75BF53E1-5672-4EA9-967D-2F7FA88295B4', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_DealStatusTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '460777f5-5365-4c83-a512-f11d8b3a4266', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_DealTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_DealTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '246280b7-4423-4794-a93b-caffd94182a5', ei.[ID], '0BDEAB6B-9097-4642-9729-8A844D3C5234', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_DealTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '7aab0c77-b28d-488d-b315-a6c3b76ada8e', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '615c51ca-ddf2-4bed-9787-4fb7f578c375', ei.[ID], 'DA3030D4-6116-486F-8D17-D82FE5B0A897', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ForecastCategoryTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'd40b8fd9-0d82-4f6d-9d53-1d8270aa58aa', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2a17bf58-54c9-483f-9721-1bada781c340', ei.[ID], '9189D6FA-01DB-4BF1-A2E0-72754545FF89', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_LeadSourceTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '6657633d-f0e7-4fd3-9568-1e3a1725e550', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_LossReasonID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_LossReasonID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '5033f967-e7fb-44e4-baca-cb820a67d8fd', ei.[ID], '29249262-815C-4409-8064-485FA9BBD09A', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_LossReasonID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '77855c87-2f46-4679-884a-a10907d00ac5', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_OrderID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_OrderID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '03fbe0ba-2fbd-4bdf-a601-1965529e90fa', ei.[ID], '34BB232D-184C-4233-8E37-92AF616EEDC7', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_OrderID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '171d703c-3c9e-4878-bf32-c0c94bee0c65', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c26e0953-b9b4-4921-8ab9-01eee2025060', ei.[ID], 'C9F4CB38-D4FA-4C5B-9CF0-EBA5571AB52D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_OwnerEmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '27b9ede7-b381-40dd-9d17-9416f8bb579d', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_PipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '8dd31518-d5f0-4040-8fae-0cc58c68237e', ei.[ID], '35BA5F17-3D6F-473D-AC3B-6B0FC38F7312', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '24e21c8e-c1a2-4b32-8a72-ed3862f88ceb', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_PipelineStageID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PipelineStageID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '15a57068-14fe-4ccd-a856-116ac41a1ec2', ei.[ID], 'ED9DE568-D306-491D-8926-26B8209BB360', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PipelineStageID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '444a301d-367f-4b17-8c01-79314ddf74a5', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1ec48f4f-b925-4c48-840b-06d99e7a0105', ei.[ID], '15EE2878-83D2-4D3F-8010-E53132678BBC', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_PrimaryContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '452fafe6-76b5-40ac-bf1c-b6069076b243', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'f07c77dd-af14-4879-a445-788308e4bd3b', ei.[ID], '109A68CB-0A14-4ABC-B9EC-779CDD159B7A', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_ProposalArtifactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '790d62d3-d43c-4e5f-a5f1-d528c1b9a77d', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IDX_AUTO_MJ_FKEY_Deal_RenewsContractID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_RenewsContractID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '36000f24-c585-4e13-ba26-2665caa213c5', ei.[ID], '8023C8F2-325E-4C73-8305-075D89227E12', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Deal_RenewsContractID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b10f1874-1ba8-40d3-9569-bcc8b0531e74', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'IX_Deal_ProposalArtifactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, '([ProposalArtifactID] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'IX_Deal_ProposalArtifactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'e4de7f55-0639-4826-835f-949db7a9f442', ei.[ID], '109A68CB-0A14-4ABC-B9EC-779CDD159B7A', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'IX_Deal_ProposalArtifactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '18d9a12e-16f7-45b1-b61d-060ba894f669', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'PK_Deal', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'PK_Deal');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'de984c11-d07d-46b6-89ee-5d30766d3702', ei.[ID], '3D52AFFE-C851-46F7-8C49-5263BECB0C9B', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'PK_Deal' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '4496c2b9-c001-4168-80d3-d939ec0e2f8d', '79148DE5-7F99-44AC-ACD4-5EE7BA93D354', 'UQ_Deal_DealNumber', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([DealNumber] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND existing.[Name] = 'UQ_Deal_DealNumber');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'ef3dbd00-12f6-45a0-b1bc-12631261f58b', ei.[ID], '939FFD49-39DA-4200-BE2E-906F14FE50E1', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '79148DE5-7F99-44AC-ACD4-5EE7BA93D354' AND ei.[Name] = 'UQ_Deal_DealNumber' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '2237fe94-7687-43d4-a52c-f90fbcba315e', '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A', 'PK_LifecycleStageType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A' AND existing.[Name] = 'PK_LifecycleStageType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '8fd16f66-f358-4e59-b7aa-472cface328e', ei.[ID], '0E9718DB-D7A4-4558-BFEB-9E8AB57157B9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A' AND ei.[Name] = 'PK_LifecycleStageType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'adde2b52-77f0-4621-8d79-e1efe0221e35', '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A', 'UQ_LifecycleStageType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A' AND existing.[Name] = 'UQ_LifecycleStageType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '953a41a9-a660-4ddb-a603-3bd59a751394', ei.[ID], '6C6F94B0-1679-4042-9F1E-BFAE7E833C2F', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '7E187729-0E0C-4ED6-AE5A-FFD14452BF2A' AND ei.[Name] = 'UQ_LifecycleStageType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '32a45cbf-6028-4d94-bf7a-bff03c5f8c8b', '827FE4A6-F190-4D4C-A042-9A31FD695886', 'PK_LossReason', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '827FE4A6-F190-4D4C-A042-9A31FD695886' AND existing.[Name] = 'PK_LossReason');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2c9df47a-7d5d-45f1-9583-81bc0d46bd8d', ei.[ID], '2F313073-9122-49FF-95BF-B298CD1ACB1E', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '827FE4A6-F190-4D4C-A042-9A31FD695886' AND ei.[Name] = 'PK_LossReason' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '9a0c7bd2-953e-4622-8929-3b3c9b8864a7', '827FE4A6-F190-4D4C-A042-9A31FD695886', 'UQ_LossReason_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '827FE4A6-F190-4D4C-A042-9A31FD695886' AND existing.[Name] = 'UQ_LossReason_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'cbb0d220-8442-40c1-9b5b-2e232685693c', ei.[ID], '0381B815-BE60-4CBA-951A-963A3A5CB10D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '827FE4A6-F190-4D4C-A042-9A31FD695886' AND ei.[Name] = 'UQ_LossReason_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'fedf584f-2339-4e14-8332-7f745fade152', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_CompanyID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_CompanyID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '72b96bd4-1f19-4556-8390-23744393b4e0', ei.[ID], '0621F6C2-AB9D-4FEC-A43B-E30D04DE8510', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_CompanyID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '91d5af65-e939-41bf-a362-2f57f8366882', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_DealDigestAudienceTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_DealDigestAudienceTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '5f5ffbcb-e2bd-49f9-81b9-75757f658b6b', ei.[ID], '89CCCBE5-36DB-4DA6-BD69-EAC1819CD304', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_DealDigestAudienceTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '0ab2b5b4-527c-42a1-a2e8-16d80c37c2b5', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_EmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_EmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '70c539fb-ac0a-44bb-bfe6-a471314f4251', ei.[ID], '1AEDE892-EC14-4FD6-AFF4-CFEA9FEBA337', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealDigestRecipient_EmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '2054c060-2cef-4fea-aba1-0002a6db7862', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'PK_DealDigestRecipient', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'PK_DealDigestRecipient');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '77becadb-28da-41b3-ace8-00893dff59a9', ei.[ID], 'A55DA574-D8CD-40A3-B21C-C5C36C587470', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'PK_DealDigestRecipient' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'fa8f740d-cec2-4e45-9174-231f0888085c', '84246B5D-4431-489A-9186-DF3C6DE711EA', 'UQ_DealDigestRecipient', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND existing.[Name] = 'UQ_DealDigestRecipient');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '9b097400-4720-446e-894f-abdbda4c1b28', ei.[ID], '89CCCBE5-36DB-4DA6-BD69-EAC1819CD304', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'UQ_DealDigestRecipient' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '26226d9c-306b-48c7-8e06-af12f34919bc', ei.[ID], '0621F6C2-AB9D-4FEC-A43B-E30D04DE8510', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'UQ_DealDigestRecipient' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'ca662dbd-3d03-42ef-9c3f-05be74378936', ei.[ID], '1AEDE892-EC14-4FD6-AFF4-CFEA9FEBA337', NULL, 3, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '84246B5D-4431-489A-9186-DF3C6DE711EA' AND ei.[Name] = 'UQ_DealDigestRecipient' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 3);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '175f78c7-fa42-4622-99a3-4621735367ac', '862535EB-36DD-4434-8B4E-E256363E781F', 'IDX_AUTO_MJ_FKEY_DealContactRole_BuyingRoleTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_BuyingRoleTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c559b3cf-7394-408d-9d52-a4c7f4962197', ei.[ID], 'A9C8C155-969C-4ED9-BA66-0B8FE92EC0DF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_BuyingRoleTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '42d98a57-6008-435b-bafa-9509b7e2f0b0', '862535EB-36DD-4434-8B4E-E256363E781F', 'IDX_AUTO_MJ_FKEY_DealContactRole_DealID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_DealID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '117d36f8-e40e-4ef2-adb7-08c2592b70b9', ei.[ID], 'C1721890-7366-43D2-AF96-2DB77CCB5EBF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_DealID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'a227dc62-7764-4791-8ad9-d3742ce7440b', '862535EB-36DD-4434-8B4E-E256363E781F', 'IDX_AUTO_MJ_FKEY_DealContactRole_SalesContactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_SalesContactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '6aa7cddd-ac67-41f7-9cf5-cdf261e64d4f', ei.[ID], '9BC78A7F-4FF8-4707-8613-C0A960B71814', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealContactRole_SalesContactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '589aaa40-2243-4c16-a088-0ad27fb334d5', '862535EB-36DD-4434-8B4E-E256363E781F', 'PK_DealContactRole', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'PK_DealContactRole');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4bc3d971-6b58-4541-8c02-109ffd73e4fc', ei.[ID], '1020CC8D-B098-4B35-A5FB-610F9AB91531', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'PK_DealContactRole' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '56812dbc-666b-4828-a789-fc1e73b344ba', '862535EB-36DD-4434-8B4E-E256363E781F', 'UQ_DealContactRole_Deal_Contact_Role', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([BuyingRoleTypeID] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND existing.[Name] = 'UQ_DealContactRole_Deal_Contact_Role');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '5fc81878-a33e-4ff1-83a2-10b9d1bcc0d7', ei.[ID], 'C1721890-7366-43D2-AF96-2DB77CCB5EBF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'UQ_DealContactRole_Deal_Contact_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'ccaf9830-1d3a-4baf-868d-0c3bfed0b2c4', ei.[ID], '9BC78A7F-4FF8-4707-8613-C0A960B71814', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'UQ_DealContactRole_Deal_Contact_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '7a6c3ff5-e23f-4e9f-b05a-eb2e11ab3c60', ei.[ID], 'A9C8C155-969C-4ED9-BA66-0B8FE92EC0DF', NULL, 3, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '862535EB-36DD-4434-8B4E-E256363E781F' AND ei.[Name] = 'UQ_DealContactRole_Deal_Contact_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 3);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'cc6953c1-317e-43ec-9a2b-28a7687870f8', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2361b2cd-e290-48b9-8a1d-88fd6c65d906', ei.[ID], '0D529B08-FBB3-4A99-A670-55C517E27F97', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'cac8855a-8565-4840-b377-1e1fa0cf6444', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealRoleID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealRoleID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4635dfc9-456b-4c97-9c5d-47c8c37bc005', ei.[ID], '2D29B870-916F-4DD2-A499-E7AD018DFEED', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_DealRoleID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'e9b13c36-4be0-41b3-8038-d141a83a578e', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'IDX_AUTO_MJ_FKEY_DealTeamMember_EmployeeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_EmployeeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'f2e982b6-3a5a-420a-b0ae-7d92c8c98e80', ei.[ID], 'D5C7EF81-EFD5-46CE-ABCC-B76C7F39D5C3', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_EmployeeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '68d0cb25-b5d0-431d-9b84-5465e3b8433f', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'IDX_AUTO_MJ_FKEY_DealTeamMember_PersonID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_PersonID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'efa475ee-6287-4ecf-a456-db732b33bb0e', ei.[ID], '6ADB00D1-C166-43D8-815E-7A458CD79DBF', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_DealTeamMember_PersonID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '4a8c5c57-3e4f-4b94-b51c-3cdc4a3ad0db', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'PK_DealTeamMember', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'PK_DealTeamMember');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '84ff840e-e75b-4673-a95b-1cae422760e0', ei.[ID], '53E3C210-F294-4A2B-9B9D-A69C5D0796D8', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'PK_DealTeamMember' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '9be3d46b-ec51-4249-a250-5f8c45ecc3e3', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'UQ_DealTeamMember_Deal_Employee_Role', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([EmployeeID] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'UQ_DealTeamMember_Deal_Employee_Role');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2dd272ee-4f9e-4977-8df7-1e30beba4796', ei.[ID], '0D529B08-FBB3-4A99-A670-55C517E27F97', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Employee_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '5046473a-65f8-4441-9e2d-752bb66c7b93', ei.[ID], 'D5C7EF81-EFD5-46CE-ABCC-B76C7F39D5C3', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Employee_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c1287e04-8bd5-4d10-bf40-dac2e2afc78f', ei.[ID], '2D29B870-916F-4DD2-A499-E7AD018DFEED', NULL, 3, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Employee_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 3);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b65d462f-6262-4516-8387-ad27bd4a3505', 'A5BC9EE5-4C4E-408B-BB07-3C718227B616', 'UQ_DealTeamMember_Deal_Person_Role', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([PersonID] IS NOT NULL)', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND existing.[Name] = 'UQ_DealTeamMember_Deal_Person_Role');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b54967ff-a4a3-41e6-994c-fd90c81c957e', ei.[ID], '0D529B08-FBB3-4A99-A670-55C517E27F97', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Person_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '2dca2c9d-8eb5-453b-b6db-3a094592c7f9', ei.[ID], '6ADB00D1-C166-43D8-815E-7A458CD79DBF', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Person_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '4e20d0a1-6e6a-4f07-adcb-9a61048cc205', ei.[ID], '2D29B870-916F-4DD2-A499-E7AD018DFEED', NULL, 3, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'A5BC9EE5-4C4E-408B-BB07-3C718227B616' AND ei.[Name] = 'UQ_DealTeamMember_Deal_Person_Role' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 3);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '7da833b4-68ca-406e-b044-3ba9dcc2901e', 'B16A4047-9415-4F1B-9F6C-59104E788C53', 'PK_DealDigestAudienceType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'B16A4047-9415-4F1B-9F6C-59104E788C53' AND existing.[Name] = 'PK_DealDigestAudienceType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'db645b88-9c30-497c-b757-400e31a0f81c', ei.[ID], 'AD7259CD-C7E9-4599-B118-2748BEB3B1B4', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'B16A4047-9415-4F1B-9F6C-59104E788C53' AND ei.[Name] = 'PK_DealDigestAudienceType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '9a76a7fa-12f6-4561-b16c-653a532ade53', 'B16A4047-9415-4F1B-9F6C-59104E788C53', 'UQ_DealDigestAudienceType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'B16A4047-9415-4F1B-9F6C-59104E788C53' AND existing.[Name] = 'UQ_DealDigestAudienceType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '13307839-2bcc-465b-92d9-dee257b0ed39', ei.[ID], '413E6BB6-7AB6-4987-9149-B6CE0D9A8729', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'B16A4047-9415-4F1B-9F6C-59104E788C53' AND ei.[Name] = 'UQ_DealDigestAudienceType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'b5e4b2d7-ce66-4c6d-b09a-8a864f376c74', 'B3CC65A2-DF0B-4AD8-8749-152329A2C27B', 'PK_DealSequence', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'B3CC65A2-DF0B-4AD8-8749-152329A2C27B' AND existing.[Name] = 'PK_DealSequence');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '438bd88b-172d-46ca-9242-36093c39ef35', ei.[ID], '77300090-4072-4057-943F-9F7EB3DD32B9', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'B3CC65A2-DF0B-4AD8-8749-152329A2C27B' AND ei.[Name] = 'PK_DealSequence' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '9648c437-3305-4591-8d82-5b1f77096fdb', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'IDX_AUTO_MJ_FKEY_PipelineStage_DealStatusTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_DealStatusTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '63ab9f19-3128-44bb-8c59-3d5d72cf86ff', ei.[ID], '6253588B-74EA-40D9-8570-DF7598707CE5', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_DealStatusTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'fe268e9b-5bac-42a4-8f50-19afa7a57a7a', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'IDX_AUTO_MJ_FKEY_PipelineStage_ForecastCategoryTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_ForecastCategoryTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'a9351d10-b923-4830-8eb4-98e25b8cbe62', ei.[ID], '4B223671-577D-46EA-B2FB-45ADE476F20E', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_ForecastCategoryTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '08d02383-d48b-408c-9e74-405c9b93e783', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'IDX_AUTO_MJ_FKEY_PipelineStage_PipelineID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_PipelineID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'c0dc3fef-a129-4628-bd30-6d3ca5061002', ei.[ID], '9831CCCA-264C-4A90-BD2A-E454D50F4399', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_PipelineStage_PipelineID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '954f6388-fd80-4313-b317-452a98ac3401', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'PK_PipelineStage', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'PK_PipelineStage');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '230ab01a-f712-4cb7-b5eb-f0fed09771ac', ei.[ID], '6CD18772-D751-4E59-AD22-239CC68555B6', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'PK_PipelineStage' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '86557e79-f224-4a6d-9ec1-14c644d3c44d', 'D9B2404D-CA19-4339-8E87-CE62B1C30647', 'UQ_PipelineStage_Pipeline_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND existing.[Name] = 'UQ_PipelineStage_Pipeline_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '69faeda7-f954-4327-9881-ce7fa0179abe', ei.[ID], '9831CCCA-264C-4A90-BD2A-E454D50F4399', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'UQ_PipelineStage_Pipeline_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '45041f3c-f9f3-434c-8109-30778379419e', ei.[ID], '631533C1-1C08-41D1-95A0-361213F67464', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'D9B2404D-CA19-4339-8E87-CE62B1C30647' AND ei.[Name] = 'UQ_PipelineStage_Pipeline_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '63780668-8643-44b5-9477-1bd4770bf51f', 'DF087A57-A6C1-4EDC-9C52-EB784D95287C', 'PK_ForecastCategoryType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'DF087A57-A6C1-4EDC-9C52-EB784D95287C' AND existing.[Name] = 'PK_ForecastCategoryType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '73c2e3fa-5342-4cfb-8ff3-0bb4b8fa67b9', ei.[ID], '1CA6636C-7338-4FCC-8999-FAE3F19D0177', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'DF087A57-A6C1-4EDC-9C52-EB784D95287C' AND ei.[Name] = 'PK_ForecastCategoryType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '9f74b49a-2a96-4987-bc13-b16f24caed68', 'DF087A57-A6C1-4EDC-9C52-EB784D95287C', 'UQ_ForecastCategoryType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'DF087A57-A6C1-4EDC-9C52-EB784D95287C' AND existing.[Name] = 'UQ_ForecastCategoryType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '580af0ab-76d3-436c-9350-bbb7cf0aeb59', ei.[ID], '3D82385D-F861-4327-8C10-94C0C6735807', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'DF087A57-A6C1-4EDC-9C52-EB784D95287C' AND ei.[Name] = 'UQ_ForecastCategoryType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'f243b920-5b31-47f9-a304-d6ea841d3b91', 'F1C22449-8F48-42A8-945C-CBE2EFD9E847', 'PK_DealRole', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F1C22449-8F48-42A8-945C-CBE2EFD9E847' AND existing.[Name] = 'PK_DealRole');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'de9a609d-8267-4436-b510-b8b19221b501', ei.[ID], '04B57698-4FBA-49BE-9B6C-197B73AA515F', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F1C22449-8F48-42A8-945C-CBE2EFD9E847' AND ei.[Name] = 'PK_DealRole' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '88fefcba-56a2-4926-b4a2-b3c9c26c7298', 'F1C22449-8F48-42A8-945C-CBE2EFD9E847', 'UQ_DealRole_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F1C22449-8F48-42A8-945C-CBE2EFD9E847' AND existing.[Name] = 'UQ_DealRole_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '153b4144-952c-44e8-8f7a-433b4b9ad8d2', ei.[ID], 'D50F03B2-5145-497F-AA7A-82762092BE88', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F1C22449-8F48-42A8-945C-CBE2EFD9E847' AND ei.[Name] = 'UQ_DealRole_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '25e5e848-590f-40f9-babe-ea5dbe5e4bb7', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneePersonID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneePersonID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'fd8ee749-a42d-4289-a519-acf98f5454cb', ei.[ID], '7492F4EC-A889-4CC7-9082-29652DA221F4', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneePersonID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '7062d549-ba33-4c9b-8314-84e21905230a', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneeRoleID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneeRoleID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'e45791ed-0c56-41ee-9734-cfb59f51014a', ei.[ID], 'C4A1A7E3-F222-4D37-9DC4-409BCA411C4F', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_CloseWonAssigneeRoleID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'bbf7f3bb-0427-481e-a082-482e4bd92a89', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'IDX_AUTO_MJ_FKEY_Pipeline_DealTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_DealTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '97091b9c-0996-4f8e-a89b-78cf6be2db13', ei.[ID], 'FD9BD0BD-1DE1-43AC-8508-059304F8B362', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_DealTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '2470f953-40d5-423c-92e1-6b3d044cabaa', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'IDX_AUTO_MJ_FKEY_Pipeline_DefaultForecastCategoryTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_DefaultForecastCategoryTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '630b6625-abdf-413d-977e-33d67f5fd7ab', ei.[ID], '66FD46A6-1AAF-4DD2-A4B0-F1B6B5C9D9D2', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_Pipeline_DefaultForecastCategoryTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '8e44aadf-de65-4720-87f5-744e0f37b342', 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2', 'PK_Pipeline', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND existing.[Name] = 'PK_Pipeline');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '12599c42-5256-4d67-a86c-57327be57f60', ei.[ID], '84FBEAAC-5A75-47C3-A025-5A4A7589A62D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = 'F363D8C9-FBDE-4DF5-99C6-D1543D3BD3B2' AND ei.[Name] = 'PK_Pipeline' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);

/* Create IS-A parent field LinkedCompanyID on MJ_BizApps_Sales: Sales Accounts */
IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE [ID] = '910c8d8b-b749-4649-b9bc-e29df87de1cc' OR ([EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND [Name] = 'LinkedCompanyID')) BEGIN
               INSERT INTO [${mjSchema}].[EntityField] (
                  [ID], [EntityID], [Name], [Type], [AllowsNull],
                  [Length], [Precision], [Scale],
                  [Sequence], [IsVirtual], [AllowUpdateAPI],
                  [IsPrimaryKey], [IsUnique],
                  [RelatedEntityID], [RelatedEntityFieldName], [RelatedEntityDisplayType],
                  [IncludeRelatedEntityNameFieldInBaseView],
                  [__mj_CreatedAt], [__mj_UpdatedAt])
               VALUES (
                  '910c8d8b-b749-4649-b9bc-e29df87de1cc', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', 'LinkedCompanyID',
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
IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE [ID] = 'd8fa1969-9525-4ccc-abe1-d26da3229e34' OR ([EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND [Name] = 'SupervisorPersonID')) BEGIN
               INSERT INTO [${mjSchema}].[EntityField] (
                  [ID], [EntityID], [Name], [Type], [AllowsNull],
                  [Length], [Precision], [Scale],
                  [Sequence], [IsVirtual], [AllowUpdateAPI],
                  [IsPrimaryKey], [IsUnique],
                  [RelatedEntityID], [RelatedEntityFieldName], [RelatedEntityDisplayType],
                  [IncludeRelatedEntityNameFieldInBaseView],
                  [__mj_CreatedAt], [__mj_UpdatedAt])
               VALUES (
                  'd8fa1969-9525-4ccc-abe1-d26da3229e34', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'SupervisorPersonID',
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
UPDATE [${mjSchema}].[EntityField] SET [__mj_UpdatedAt]=GETUTCDATE(), DisplayName = 'Linked Company' WHERE ID = '910C8D8B-B749-4649-B9BC-E29DF87DE1CC';

/* SQL text to update display name for field SupervisorPersonID */
UPDATE [${mjSchema}].[EntityField] SET [__mj_UpdatedAt]=GETUTCDATE(), DisplayName = 'Supervisor Person' WHERE ID = 'D8FA1969-9525-4CCC-ABE1-D26DA3229E34';

/* SQL text to sync 4 entity field value row(s) for entity field ID 005D9CB1-80EB-45BA-B003-83C130881BB3 */
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='E36B0B84-421E-4467-81B1-87CF6469D6BE';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='6E4B51A5-0FEA-4E22-BE05-BC1589E3AC41';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='4E5E1052-ACBA-4DF7-BAD8-D9A77F1DA72D';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='10D95271-FB6A-4433-89AC-ADA9762BF476';

/* SQL text to sync 4 entity field value row(s) for entity field ID 7C778BDC-EC7E-4275-B8BE-49792D542D0B */
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='BDF041E3-97E2-4F6A-B569-5BF9DAFAF7AF';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='344436F1-0B9E-4DBD-8CDA-E433B15C6FA3';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='B39AA5A0-5BF0-435D-B222-AD21E1E52B37';
UPDATE [${mjSchema}].[EntityFieldValue] SET [Source]='Check' WHERE ID='85305867-7BA6-48DC-8969-F6A93BB0B974';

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
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_UI]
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

REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_Developer]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_Integration]
REVOKE SELECT ON [${flyway:defaultSchema}].[vwDealPaymentSchedules] FROM [cdp_UI]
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
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Deal Team Members */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spDeleteDealTeamMember] FROM [cdp_Integration]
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
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] FROM [cdp_Integration]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Forecast Category Types */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateForecastCategoryType] FROM [cdp_Integration]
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
-- from the CodeGen run log. After 6.3.0-edge.4 regenerates base views, re-sync the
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
