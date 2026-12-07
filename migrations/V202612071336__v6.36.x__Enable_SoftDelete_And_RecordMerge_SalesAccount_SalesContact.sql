-- =============================================================================
-- v6.36.x — Enable Soft Delete & Record Merge on Sales Accounts & Sales Contacts
-- =============================================================================
-- Enables MJ soft delete and record merging on the two IS-A subtypes extending
-- MJ_BizApps_Common: Organizations and MJ_BizApps_Common: People:
--   - MJ_BizApps_Sales: Sales Accounts ([${flyway:defaultSchema}].[SalesAccount])
--   - MJ_BizApps_Sales: Sales Contacts ([${flyway:defaultSchema}].[SalesContact])
--
-- Both parent and IS-A child entities must use DeleteType = 'Soft' and
-- AllowRecordMerge = 1 to participate in IS-A-aware MergeRecords.
--
-- Post-migration step:
--   Run `mj codegen` on `next` (after bizapps-common's soft-delete migration
--   and MJ #7122 / #7322) to regenerate vwSalesAccounts,
--   vwSalesContactsGenerated (+ sp_refreshview vwSalesContacts), EntityField
--   rows for __mj_DeletedAt, and Entities/GraphQL/Angular files.
-- =============================================================================

-- 1. Add __mj_DeletedAt to SalesAccount and SalesContact
IF COL_LENGTH(N'[${flyway:defaultSchema}].[SalesAccount]', N'__mj_DeletedAt') IS NULL
BEGIN
    ALTER TABLE [${flyway:defaultSchema}].[SalesAccount]
        ADD [__mj_DeletedAt] DATETIMEOFFSET NULL;
END
GO

IF COL_LENGTH(N'[${flyway:defaultSchema}].[SalesContact]', N'__mj_DeletedAt') IS NULL
BEGIN
    ALTER TABLE [${flyway:defaultSchema}].[SalesContact]
        ADD [__mj_DeletedAt] DATETIMEOFFSET NULL;
END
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

-- 3. Update spDeleteSalesAccount and spDeleteSalesContact to soft-delete
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteSalesAccount]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesAccount];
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

GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccount] TO [cdp_Integration];
GO

IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteSalesContact]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesContact];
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

GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesContact] TO [cdp_Integration];
GO
