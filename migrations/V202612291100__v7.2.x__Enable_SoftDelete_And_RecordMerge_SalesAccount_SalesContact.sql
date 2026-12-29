-- =============================================================================
-- v7.2.x — Enable Soft Delete & Record Merge on Sales Accounts & Sales Contacts
-- =============================================================================
-- Enables MJ soft delete and record merging on the two IS-A subtypes extending
-- MJ_BizApps_Common: Organizations and MJ_BizApps_Common: People:
--   - MJ_BizApps_Sales: Sales Accounts ([${flyway:defaultSchema}].[SalesAccount])
--   - MJ_BizApps_Sales: Sales Contacts ([${flyway:defaultSchema}].[SalesContact])
--
-- Both parent and IS-A child entities must use DeleteType = 'Soft' and
-- AllowRecordMerge = 1 to participate in IS-A-aware MergeRecords.
--
-- Note on ancestor soft-delete filter: vwSalesAccounts and vwSalesContactsGenerated
-- filter s.[__mj_DeletedAt] IS NULL so soft-deleted child rows are immediately
-- excluded from RunView and IS-A subtype discovery. Once bizapps-common#582 adds
-- __mj_DeletedAt to Organization and Person, a follow-up CodeGen pass will add
-- AND __mj_isa_p1.[__mj_DeletedAt] IS NULL as well.
-- =============================================================================

-- 1. Add __mj_DeletedAt to SalesAccount and SalesContact
ALTER TABLE [${flyway:defaultSchema}].[SalesAccount]
    ADD [__mj_DeletedAt] DATETIMEOFFSET NULL;
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Timestamp when this record was soft-deleted (NULL when active).',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE',  @level1name = N'SalesAccount',
    @level2type = N'COLUMN', @level2name = N'__mj_DeletedAt';
GO

ALTER TABLE [${flyway:defaultSchema}].[SalesContact]
    ADD [__mj_DeletedAt] DATETIMEOFFSET NULL;
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Timestamp when this record was soft-deleted (NULL when active).',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE',  @level1name = N'SalesContact',
    @level2type = N'COLUMN', @level2name = N'__mj_DeletedAt';
GO

-- 2. Enable Soft Delete + Record Merge on Sales Accounts and Sales Contacts entities
UPDATE [${mjSchema}].[Entity]
SET [DeleteType] = N'Soft',
    [AllowDeleteAPI] = 1,
    [AllowRecordMerge] = 1,
    [AllowDirectSQLDelete] = 0,
    [__mj_UpdatedAt] = GETUTCDATE()
WHERE [Name] IN (
    N'MJ_BizApps_Sales: Sales Accounts',
    N'MJ_BizApps_Sales: Sales Contacts'
);
GO

-- 3. Insert __mj_DeletedAt EntityField metadata rows & keep Sequences contiguous
INSERT INTO [${mjSchema}].[EntityField]
(
    [ID], [EntityID], [Sequence], [Name], [DisplayName], [Description],
    [Type], [Length], [Precision], [Scale], [AllowsNull], [DefaultValue],
    [AutoIncrement], [AllowUpdateAPI], [IsVirtual], [RelatedEntityID],
    [RelatedEntityFieldName], [IsNameField], [IncludeInUserSearchAPI],
    [IncludeRelatedEntityNameFieldInBaseView], [DefaultInView], [IsPrimaryKey],
    [IsUnique], [RelatedEntityDisplayType], [IncludeInGeneratedForm]
)
VALUES
(
    'ac6e7b43-8052-4eb4-bd9c-3fa06b2c4d33',
    '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A',
    (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A'),
    N'__mj_DeletedAt', N'Deleted At',
    N'Timestamp when this record was soft-deleted (NULL when active).',
    N'datetimeoffset', 10, 34, 7, 1, NULL,
    0, 0, 0, NULL, NULL, 0, 0, 0, 0, 0, 0, N'Search', 1
);
GO

INSERT INTO [${mjSchema}].[EntityField]
(
    [ID], [EntityID], [Sequence], [Name], [DisplayName], [Description],
    [Type], [Length], [Precision], [Scale], [AllowsNull], [DefaultValue],
    [AutoIncrement], [AllowUpdateAPI], [IsVirtual], [RelatedEntityID],
    [RelatedEntityFieldName], [IsNameField], [IncludeInUserSearchAPI],
    [IncludeRelatedEntityNameFieldInBaseView], [DefaultInView], [IsPrimaryKey],
    [IsUnique], [RelatedEntityDisplayType], [IncludeInGeneratedForm]
)
VALUES
(
    'bd7f8c54-9163-4fc5-cead-40b17c3d5e44',
    '530174B2-654E-4E14-BF28-3EF29AC9833D',
    (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D'),
    N'__mj_DeletedAt', N'Deleted At',
    N'Timestamp when this record was soft-deleted (NULL when active).',
    N'datetimeoffset', 10, 34, 7, 1, NULL,
    0, 0, 0, NULL, NULL, 0, 0, 0, 0, 0, 0, N'Search', 1
);
GO

-- 4. Recreate base views with soft-delete filter and refreshed s.* column list
DROP VIEW IF EXISTS [${flyway:defaultSchema}].[vwSalesAccounts];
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
WHERE
    [s].[__mj_DeletedAt] IS NULL;
GO

GRANT SELECT ON [${flyway:defaultSchema}].[vwSalesAccounts] TO [cdp_UI], [cdp_Developer], [cdp_Integration];
GO

DROP VIEW IF EXISTS [${flyway:defaultSchema}].[vwSalesContactsGenerated];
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
WHERE
    [s].[__mj_DeletedAt] IS NULL;
GO

EXEC sp_refreshview '${flyway:defaultSchema}.vwSalesContactsGenerated';
EXEC sp_refreshview '${flyway:defaultSchema}.vwSalesContacts';
GO

GRANT SELECT ON [${flyway:defaultSchema}].[vwSalesContacts] TO [cdp_UI], [cdp_Developer], [cdp_Integration];
GO

-- 5. Update spDeleteSalesAccount and spDeleteSalesContact to soft-delete
DROP PROCEDURE IF EXISTS [${flyway:defaultSchema}].[spDeleteSalesAccount];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesAccount]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE
        [${flyway:defaultSchema}].[SalesAccount]
    SET
        __mj_DeletedAt = GETUTCDATE()
    WHERE
        [ID] = @ID
        AND __mj_DeletedAt IS NULL;

    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID];
    ELSE
        SELECT @ID AS [ID];
END
GO

GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccount] TO [cdp_Developer], [cdp_Integration];
GO

DROP PROCEDURE IF EXISTS [${flyway:defaultSchema}].[spDeleteSalesContact];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesContact]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE
        [${flyway:defaultSchema}].[SalesContact]
    SET
        __mj_DeletedAt = GETUTCDATE()
    WHERE
        [ID] = @ID
        AND __mj_DeletedAt IS NULL;

    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID];
    ELSE
        SELECT @ID AS [ID];
END
GO

GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesContact] TO [cdp_Developer], [cdp_Integration];
GO
