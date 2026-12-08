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
