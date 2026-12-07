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

-- 3. Insert __mj_DeletedAt EntityField metadata rows & keep Sequences contiguous
IF NOT EXISTS (
    SELECT 1 FROM [${mjSchema}].[EntityField]
    WHERE [EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND [Name] = N'__mj_DeletedAt'
)
BEGIN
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
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [${mjSchema}].[EntityField]
    WHERE [EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND [Name] = N'__mj_DeletedAt'
)
BEGIN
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
END
GO

;WITH Ordered AS (
    SELECT
        [ID],
        ROW_NUMBER() OVER (
            PARTITION BY [EntityID]
            ORDER BY CASE WHEN [IsVirtual] = 0 THEN 0 ELSE 1 END, [Sequence], [Name]
        ) AS NewSeq
    FROM [${mjSchema}].[EntityField]
    WHERE [EntityID] IN (
        '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A',
        '530174B2-654E-4E14-BF28-3EF29AC9833D'
    )
)
UPDATE ef
SET ef.[Sequence] = o.NewSeq
FROM [${mjSchema}].[EntityField] ef
INNER JOIN Ordered o ON ef.[ID] = o.[ID]
WHERE ef.[Sequence] <> o.NewSeq;
GO

-- 4. Update spDeleteSalesAccount and spDeleteSalesContact to soft-delete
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
