-- =============================================================================
-- Migration: V202612171210__v7.2.x__AccountDocuments_And_ContactDossier.sql
-- Description: Add AccountDocumentType lookup, SalesAccountDocument (linking
--              SalesAccount + AccountDocumentType to MJ Docs Artifact with one
--              active document per account/type), and nullable
--              SalesContact.DossierArtifactID (mirroring Deal.ProposalArtifactID).
-- =============================================================================

CREATE TABLE [${flyway:defaultSchema}].[AccountDocumentType] (
    [ID] UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    [Code] NVARCHAR(40) NOT NULL,
    [Name] NVARCHAR(100) NOT NULL,
    [Description] NVARCHAR(MAX) NULL,
    [DisplayRank] INT NOT NULL DEFAULT 0,
    [IsActive] BIT NOT NULL DEFAULT 1,
    CONSTRAINT [PK_AccountDocumentType] PRIMARY KEY ([ID]),
    CONSTRAINT [UQ_AccountDocumentType_Code] UNIQUE ([Code])
);
GO

CREATE TABLE [${flyway:defaultSchema}].[SalesAccountDocument] (
    [ID] UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    [SalesAccountID] UNIQUEIDENTIFIER NOT NULL,
    [AccountDocumentTypeID] UNIQUEIDENTIFIER NOT NULL,
    [ArtifactID] UNIQUEIDENTIFIER NOT NULL,
    [Title] NVARCHAR(255) NOT NULL,
    [IsActive] BIT NOT NULL DEFAULT 1,
    [LastResearchedAt] DATETIMEOFFSET NULL,
    CONSTRAINT [PK_SalesAccountDocument] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_SalesAccountDocument_SalesAccount] FOREIGN KEY ([SalesAccountID])
        REFERENCES [${flyway:defaultSchema}].[SalesAccount]([ID]),
    CONSTRAINT [FK_SalesAccountDocument_AccountDocumentType] FOREIGN KEY ([AccountDocumentTypeID])
        REFERENCES [${flyway:defaultSchema}].[AccountDocumentType]([ID]),
    CONSTRAINT [FK_SalesAccountDocument_Artifact] FOREIGN KEY ([ArtifactID])
        REFERENCES [${mjSchema}].[Artifact]([ID])
);
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_SalesAccountDocument_AccountType_Active]
    ON [${flyway:defaultSchema}].[SalesAccountDocument] ([SalesAccountID], [AccountDocumentTypeID])
    WHERE [IsActive] = 1;
GO

ALTER TABLE [${flyway:defaultSchema}].[SalesContact]
    ADD [DossierArtifactID] UNIQUEIDENTIFIER NULL
        CONSTRAINT [FK_SalesContact_DossierArtifact] FOREIGN KEY REFERENCES [${mjSchema}].[Artifact]([ID]);
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Lookup taxonomy for living account-level documents (Account Plan, Account Dossier, Strawman). Managed via metadata rather than hardcoded enum checks.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'AccountDocumentType';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier for the account document type.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'AccountDocumentType',
    @level2type = N'COLUMN', @level2name = N'ID';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Short lookup code for the account document type (e.g., ACCOUNT_PLAN, ACCOUNT_DOSSIER, STRAWMAN). Code never branches on this column; callers select types by configured AccountDocumentTypeID or display metadata.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'AccountDocumentType',
    @level2type = N'COLUMN', @level2name = N'Code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Human-readable display name for the account document type.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'AccountDocumentType',
    @level2type = N'COLUMN', @level2name = N'Name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Optional description explaining the purpose and lifecycle of this account document type.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'AccountDocumentType',
    @level2type = N'COLUMN', @level2name = N'Description';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Sort order for rendering account document types in selectors and lists.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'AccountDocumentType',
    @level2type = N'COLUMN', @level2name = N'DisplayRank';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Whether this account document type is active and selectable for new documents.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'AccountDocumentType',
    @level2type = N'COLUMN', @level2name = N'IsActive';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Links a SalesAccount to an MJ Docs (MJ: Artifacts) document classified by AccountDocumentType. At most one active row per (SalesAccountID, AccountDocumentTypeID).',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesAccountDocument';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier for the sales account document link.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesAccountDocument',
    @level2type = N'COLUMN', @level2name = N'ID';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Foreign key referencing the SalesAccount this document belongs to. Record access inherits from this parent account.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesAccountDocument',
    @level2type = N'COLUMN', @level2name = N'SalesAccountID';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Foreign key referencing AccountDocumentType classifying this document.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesAccountDocument',
    @level2type = N'COLUMN', @level2name = N'AccountDocumentTypeID';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Foreign key referencing the backing MJ Docs (MJ: Artifacts) record.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesAccountDocument',
    @level2type = N'COLUMN', @level2name = N'ArtifactID';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Display title of the account document.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesAccountDocument',
    @level2type = N'COLUMN', @level2name = N'Title';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'True for the single active document per (SalesAccountID, AccountDocumentTypeID); set to false when superseded.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesAccountDocument',
    @level2type = N'COLUMN', @level2name = N'IsActive';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'UTC timestamp when this document was last refreshed or researched.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesAccountDocument',
    @level2type = N'COLUMN', @level2name = N'LastResearchedAt';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Optional foreign key referencing the MJ Docs (MJ: Artifacts) individual person dossier for this SalesContact.',
    @level0type = N'SCHEMA', @level0name = N'${flyway:defaultSchema}',
    @level1type = N'TABLE', @level1name = N'SalesContact',
    @level2type = N'COLUMN', @level2name = N'DossierArtifactID';
GO


















































-- =============================================================================
-- CODEGEN OUTPUT — GENERATED CODE BELOW THIS LINE. DO NOT EDIT BY HAND.
-- =============================================================================
-- Captured from canonical `mj codegen` (MJ CLI 6.3.0-edge.4) scoped strictly to
-- __mj_BizAppsSales after applying the additive DDL above.
-- =============================================================================

/* SQL generated to create new entity MJ_BizApps_Sales: Sales Account Documents */

      INSERT INTO [${mjSchema}].[Entity] (
         [ID],
         [Name],
         [DisplayName],
         [Description],
         [NameSuffix],
         [BaseTable],
         [BaseView],
         [SchemaName],
         [IncludeInAPI],
         [AllowUserSearchAPI],
         [AllowCaching],
         [TrackRecordChanges],
         [AuditRecordAccess],
         [AuditViewRuns],
         [AllowAllRowsAPI],
         [AllowCreateAPI],
         [AllowUpdateAPI],
         [AllowDeleteAPI],
         [UserViewMaxRows]
         , [__mj_CreatedAt]
         , [__mj_UpdatedAt]
      )
      VALUES (
         '214a2ff7-f3b3-4ae7-b24a-98a7b09a85b9',
         'MJ_BizApps_Sales: Sales Account Documents',
         'Sales Account Documents',
         'Links a SalesAccount to an MJ Docs (MJ: Artifacts) document classified by AccountDocumentType. At most one active row per (SalesAccountID, AccountDocumentTypeID).',
         NULL,
         'SalesAccountDocument',
         'vwSalesAccountDocuments',
         '${flyway:defaultSchema}',
         1,
         1,
         0,
         1,
         0,
         0,
         0,
         1,
         1,
         1,
         1000
         , GETUTCDATE()
         , GETUTCDATE()
      );

/* SQL generated to add entity MJ_BizApps_Sales: Sales Account Documents to application ID: '60EE99AB-09D0-4A6C-98AB-5CD0F3E9738D' */
INSERT INTO [${mjSchema}].[ApplicationEntity]
                                    ([ApplicationID], [EntityID], [Sequence], [__mj_CreatedAt], [__mj_UpdatedAt]) VALUES
                                    ('60EE99AB-09D0-4A6C-98AB-5CD0F3E9738D', '214a2ff7-f3b3-4ae7-b24a-98a7b09a85b9', (SELECT COALESCE(MAX([Sequence]),0)+1 FROM [${mjSchema}].[ApplicationEntity] WHERE [ApplicationID] = '60EE99AB-09D0-4A6C-98AB-5CD0F3E9738D'), GETUTCDATE(), GETUTCDATE());

/* SQL generated to add new permission for entity MJ_BizApps_Sales: Sales Account Documents for role UI */
INSERT INTO [${mjSchema}].[EntityPermission]
                ([EntityID], [RoleID], [Type], [CanRead], [CanCreate], [CanUpdate], [CanDelete], [__mj_CreatedAt], [__mj_UpdatedAt])
              SELECT CAST('214a2ff7-f3b3-4ae7-b24a-98a7b09a85b9' AS uniqueidentifier), CAST('E0AFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier), 'Allow', 1, 0, 0, 0, GETUTCDATE(), GETUTCDATE()
              WHERE NOT EXISTS (
                SELECT 1 FROM [${mjSchema}].[EntityPermission]
                WHERE [EntityID] = CAST('214a2ff7-f3b3-4ae7-b24a-98a7b09a85b9' AS uniqueidentifier) AND [RoleID] = CAST('E0AFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier) AND [Type] = 'Allow'
              );

/* SQL generated to add new permission for entity MJ_BizApps_Sales: Sales Account Documents for role Developer */
INSERT INTO [${mjSchema}].[EntityPermission]
                ([EntityID], [RoleID], [Type], [CanRead], [CanCreate], [CanUpdate], [CanDelete], [__mj_CreatedAt], [__mj_UpdatedAt])
              SELECT CAST('214a2ff7-f3b3-4ae7-b24a-98a7b09a85b9' AS uniqueidentifier), CAST('DEAFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier), 'Allow', 1, 1, 1, 1, GETUTCDATE(), GETUTCDATE()
              WHERE NOT EXISTS (
                SELECT 1 FROM [${mjSchema}].[EntityPermission]
                WHERE [EntityID] = CAST('214a2ff7-f3b3-4ae7-b24a-98a7b09a85b9' AS uniqueidentifier) AND [RoleID] = CAST('DEAFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier) AND [Type] = 'Allow'
              );

/* SQL generated to add new permission for entity MJ_BizApps_Sales: Sales Account Documents for role Integration */
INSERT INTO [${mjSchema}].[EntityPermission]
                ([EntityID], [RoleID], [Type], [CanRead], [CanCreate], [CanUpdate], [CanDelete], [__mj_CreatedAt], [__mj_UpdatedAt])
              SELECT CAST('214a2ff7-f3b3-4ae7-b24a-98a7b09a85b9' AS uniqueidentifier), CAST('DFAFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier), 'Allow', 1, 1, 1, 1, GETUTCDATE(), GETUTCDATE()
              WHERE NOT EXISTS (
                SELECT 1 FROM [${mjSchema}].[EntityPermission]
                WHERE [EntityID] = CAST('214a2ff7-f3b3-4ae7-b24a-98a7b09a85b9' AS uniqueidentifier) AND [RoleID] = CAST('DFAFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier) AND [Type] = 'Allow'
              );

/* SQL generated to create new entity MJ_BizApps_Sales: Account Document Types */

      INSERT INTO [${mjSchema}].[Entity] (
         [ID],
         [Name],
         [DisplayName],
         [Description],
         [NameSuffix],
         [BaseTable],
         [BaseView],
         [SchemaName],
         [IncludeInAPI],
         [AllowUserSearchAPI],
         [AllowCaching],
         [TrackRecordChanges],
         [AuditRecordAccess],
         [AuditViewRuns],
         [AllowAllRowsAPI],
         [AllowCreateAPI],
         [AllowUpdateAPI],
         [AllowDeleteAPI],
         [UserViewMaxRows]
         , [__mj_CreatedAt]
         , [__mj_UpdatedAt]
      )
      VALUES (
         '32f5cf3f-5369-40f3-b579-238f0d55ce2d',
         'MJ_BizApps_Sales: Account Document Types',
         'Account Document Types',
         'Lookup taxonomy for living account-level documents (Account Plan, Account Dossier, Strawman). Managed via metadata rather than hardcoded enum checks.',
         NULL,
         'AccountDocumentType',
         'vwAccountDocumentTypes',
         '${flyway:defaultSchema}',
         1,
         1,
         0,
         1,
         0,
         0,
         0,
         1,
         1,
         1,
         1000
         , GETUTCDATE()
         , GETUTCDATE()
      );

/* SQL generated to add entity MJ_BizApps_Sales: Account Document Types to application ID: '60EE99AB-09D0-4A6C-98AB-5CD0F3E9738D' */
INSERT INTO [${mjSchema}].[ApplicationEntity]
                                    ([ApplicationID], [EntityID], [Sequence], [__mj_CreatedAt], [__mj_UpdatedAt]) VALUES
                                    ('60EE99AB-09D0-4A6C-98AB-5CD0F3E9738D', '32f5cf3f-5369-40f3-b579-238f0d55ce2d', (SELECT COALESCE(MAX([Sequence]),0)+1 FROM [${mjSchema}].[ApplicationEntity] WHERE [ApplicationID] = '60EE99AB-09D0-4A6C-98AB-5CD0F3E9738D'), GETUTCDATE(), GETUTCDATE());

/* SQL generated to add new permission for entity MJ_BizApps_Sales: Account Document Types for role UI */
INSERT INTO [${mjSchema}].[EntityPermission]
                ([EntityID], [RoleID], [Type], [CanRead], [CanCreate], [CanUpdate], [CanDelete], [__mj_CreatedAt], [__mj_UpdatedAt])
              SELECT CAST('32f5cf3f-5369-40f3-b579-238f0d55ce2d' AS uniqueidentifier), CAST('E0AFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier), 'Allow', 1, 0, 0, 0, GETUTCDATE(), GETUTCDATE()
              WHERE NOT EXISTS (
                SELECT 1 FROM [${mjSchema}].[EntityPermission]
                WHERE [EntityID] = CAST('32f5cf3f-5369-40f3-b579-238f0d55ce2d' AS uniqueidentifier) AND [RoleID] = CAST('E0AFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier) AND [Type] = 'Allow'
              );

/* SQL generated to add new permission for entity MJ_BizApps_Sales: Account Document Types for role Developer */
INSERT INTO [${mjSchema}].[EntityPermission]
                ([EntityID], [RoleID], [Type], [CanRead], [CanCreate], [CanUpdate], [CanDelete], [__mj_CreatedAt], [__mj_UpdatedAt])
              SELECT CAST('32f5cf3f-5369-40f3-b579-238f0d55ce2d' AS uniqueidentifier), CAST('DEAFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier), 'Allow', 1, 1, 1, 1, GETUTCDATE(), GETUTCDATE()
              WHERE NOT EXISTS (
                SELECT 1 FROM [${mjSchema}].[EntityPermission]
                WHERE [EntityID] = CAST('32f5cf3f-5369-40f3-b579-238f0d55ce2d' AS uniqueidentifier) AND [RoleID] = CAST('DEAFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier) AND [Type] = 'Allow'
              );

/* SQL generated to add new permission for entity MJ_BizApps_Sales: Account Document Types for role Integration */
INSERT INTO [${mjSchema}].[EntityPermission]
                ([EntityID], [RoleID], [Type], [CanRead], [CanCreate], [CanUpdate], [CanDelete], [__mj_CreatedAt], [__mj_UpdatedAt])
              SELECT CAST('32f5cf3f-5369-40f3-b579-238f0d55ce2d' AS uniqueidentifier), CAST('DFAFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier), 'Allow', 1, 1, 1, 1, GETUTCDATE(), GETUTCDATE()
              WHERE NOT EXISTS (
                SELECT 1 FROM [${mjSchema}].[EntityPermission]
                WHERE [EntityID] = CAST('32f5cf3f-5369-40f3-b579-238f0d55ce2d' AS uniqueidentifier) AND [RoleID] = CAST('DFAFCCEC-6A37-EF11-86D4-000D3A4E707E' AS uniqueidentifier) AND [Type] = 'Allow'
              );

/* SQL text to add special date field __mj_CreatedAt to entity ${flyway:defaultSchema}.AccountDocumentType */
ALTER TABLE [${flyway:defaultSchema}].[AccountDocumentType] ADD [__mj_CreatedAt] DATETIMEOFFSET NULL;
GO

/* SQL text to add special date field __mj_CreatedAt to entity ${flyway:defaultSchema}.AccountDocumentType */
UPDATE [${flyway:defaultSchema}].[AccountDocumentType] SET [__mj_CreatedAt] = GETUTCDATE() WHERE [__mj_CreatedAt] IS NULL;
GO

/* SQL text to add special date field __mj_CreatedAt to entity ${flyway:defaultSchema}.AccountDocumentType */
ALTER TABLE [${flyway:defaultSchema}].[AccountDocumentType] ALTER COLUMN [__mj_CreatedAt] DATETIMEOFFSET NOT NULL;
GO

/* SQL text to add special date field __mj_CreatedAt to entity ${flyway:defaultSchema}.AccountDocumentType */
ALTER TABLE [${flyway:defaultSchema}].[AccountDocumentType] ADD CONSTRAINT [DF___mj_BizAppsSales_AccountDocumentType___mj_CreatedAt] DEFAULT GETUTCDATE() FOR [__mj_CreatedAt];
GO

/* SQL text to add special date field __mj_UpdatedAt to entity ${flyway:defaultSchema}.AccountDocumentType */
ALTER TABLE [${flyway:defaultSchema}].[AccountDocumentType] ADD [__mj_UpdatedAt] DATETIMEOFFSET NULL;
GO

/* SQL text to add special date field __mj_UpdatedAt to entity ${flyway:defaultSchema}.AccountDocumentType */
UPDATE [${flyway:defaultSchema}].[AccountDocumentType] SET [__mj_UpdatedAt] = GETUTCDATE() WHERE [__mj_UpdatedAt] IS NULL;
GO

/* SQL text to add special date field __mj_UpdatedAt to entity ${flyway:defaultSchema}.AccountDocumentType */
ALTER TABLE [${flyway:defaultSchema}].[AccountDocumentType] ALTER COLUMN [__mj_UpdatedAt] DATETIMEOFFSET NOT NULL;
GO

/* SQL text to add special date field __mj_UpdatedAt to entity ${flyway:defaultSchema}.AccountDocumentType */
ALTER TABLE [${flyway:defaultSchema}].[AccountDocumentType] ADD CONSTRAINT [DF___mj_BizAppsSales_AccountDocumentType___mj_UpdatedAt] DEFAULT GETUTCDATE() FOR [__mj_UpdatedAt];
GO

/* SQL text to add special date field __mj_CreatedAt to entity ${flyway:defaultSchema}.SalesAccountDocument */
ALTER TABLE [${flyway:defaultSchema}].[SalesAccountDocument] ADD [__mj_CreatedAt] DATETIMEOFFSET NULL;
GO

/* SQL text to add special date field __mj_CreatedAt to entity ${flyway:defaultSchema}.SalesAccountDocument */
UPDATE [${flyway:defaultSchema}].[SalesAccountDocument] SET [__mj_CreatedAt] = GETUTCDATE() WHERE [__mj_CreatedAt] IS NULL;
GO

/* SQL text to add special date field __mj_CreatedAt to entity ${flyway:defaultSchema}.SalesAccountDocument */
ALTER TABLE [${flyway:defaultSchema}].[SalesAccountDocument] ALTER COLUMN [__mj_CreatedAt] DATETIMEOFFSET NOT NULL;
GO

/* SQL text to add special date field __mj_CreatedAt to entity ${flyway:defaultSchema}.SalesAccountDocument */
ALTER TABLE [${flyway:defaultSchema}].[SalesAccountDocument] ADD CONSTRAINT [DF___mj_BizAppsSales_SalesAccountDocument___mj_CreatedAt] DEFAULT GETUTCDATE() FOR [__mj_CreatedAt];
GO

/* SQL text to add special date field __mj_UpdatedAt to entity ${flyway:defaultSchema}.SalesAccountDocument */
ALTER TABLE [${flyway:defaultSchema}].[SalesAccountDocument] ADD [__mj_UpdatedAt] DATETIMEOFFSET NULL;
GO

/* SQL text to add special date field __mj_UpdatedAt to entity ${flyway:defaultSchema}.SalesAccountDocument */
UPDATE [${flyway:defaultSchema}].[SalesAccountDocument] SET [__mj_UpdatedAt] = GETUTCDATE() WHERE [__mj_UpdatedAt] IS NULL;
GO

/* SQL text to add special date field __mj_UpdatedAt to entity ${flyway:defaultSchema}.SalesAccountDocument */
ALTER TABLE [${flyway:defaultSchema}].[SalesAccountDocument] ALTER COLUMN [__mj_UpdatedAt] DATETIMEOFFSET NOT NULL;
GO

/* SQL text to add special date field __mj_UpdatedAt to entity ${flyway:defaultSchema}.SalesAccountDocument */
ALTER TABLE [${flyway:defaultSchema}].[SalesAccountDocument] ADD CONSTRAINT [DF___mj_BizAppsSales_SalesAccountDocument___mj_UpdatedAt] DEFAULT GETUTCDATE() FOR [__mj_UpdatedAt];
GO

/* SQL text to insert 18 new entity field(s) */

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '57ba89cb-0a7f-486e-9a16-655783542dcb' OR (EntityID = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND Name = 'ID')) BEGIN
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
            '57ba89cb-0a7f-486e-9a16-655783542dcb',
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D', -- Entity: MJ_BizApps_Sales: Account Document Types
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D'),
            'ID',
            'ID',
            'Unique identifier for the account document type.',
            'uniqueidentifier',
            16,
            0,
            0,
            0,
            'newsequentialid()',
            0,
            0,
            0,
            0,
            NULL,
            NULL,
            0,
            0,
            0,
            0,
            1,
            1,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = 'e9ac8c67-545f-494a-8627-087b5baeb270' OR (EntityID = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND Name = 'Code')) BEGIN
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
            'e9ac8c67-545f-494a-8627-087b5baeb270',
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D', -- Entity: MJ_BizApps_Sales: Account Document Types
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D'),
            'Code',
            'Code',
            'Short lookup code for the account document type (e.g., ACCOUNT_PLAN, ACCOUNT_DOSSIER, STRAWMAN). Code never branches on this column; callers select types by configured AccountDocumentTypeID or display metadata.',
            'nvarchar',
            80,
            0,
            0,
            0,
            NULL,
            0,
            1,
            0,
            0,
            NULL,
            NULL,
            0,
            0,
            0,
            1,
            0,
            1,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '367f2e40-56fb-4337-aa51-0160aabf4883' OR (EntityID = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND Name = 'Name')) BEGIN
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
            '367f2e40-56fb-4337-aa51-0160aabf4883',
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D', -- Entity: MJ_BizApps_Sales: Account Document Types
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D'),
            'Name',
            'Name',
            'Human-readable display name for the account document type.',
            'nvarchar',
            200,
            0,
            0,
            0,
            NULL,
            0,
            1,
            0,
            0,
            NULL,
            NULL,
            1,
            1,
            0,
            1,
            0,
            0,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '11f942b0-1225-441d-a85b-037552ba7c93' OR (EntityID = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND Name = 'Description')) BEGIN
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
            '11f942b0-1225-441d-a85b-037552ba7c93',
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D', -- Entity: MJ_BizApps_Sales: Account Document Types
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D'),
            'Description',
            'Description',
            'Optional description explaining the purpose and lifecycle of this account document type.',
            'nvarchar',
            -1,
            0,
            0,
            1,
            NULL,
            0,
            1,
            0,
            0,
            NULL,
            NULL,
            0,
            0,
            0,
            1,
            0,
            0,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '1d6f3b55-6452-4030-9232-2ff685788b9a' OR (EntityID = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND Name = 'DisplayRank')) BEGIN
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
            '1d6f3b55-6452-4030-9232-2ff685788b9a',
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D', -- Entity: MJ_BizApps_Sales: Account Document Types
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D'),
            'DisplayRank',
            'Display Rank',
            'Sort order for rendering account document types in selectors and lists.',
            'int',
            4,
            10,
            0,
            0,
            '(0)',
            0,
            1,
            0,
            0,
            NULL,
            NULL,
            0,
            0,
            0,
            1,
            0,
            0,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = 'bb927a91-29a9-4ffe-9695-562c2f79c1ff' OR (EntityID = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND Name = 'IsActive')) BEGIN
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
            'bb927a91-29a9-4ffe-9695-562c2f79c1ff',
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D', -- Entity: MJ_BizApps_Sales: Account Document Types
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D'),
            'IsActive',
            'Is Active',
            'Whether this account document type is active and selectable for new documents.',
            'bit',
            1,
            1,
            0,
            0,
            '(1)',
            0,
            1,
            0,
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '67588a52-e3e6-4d27-bfa1-032a92a4d752' OR (EntityID = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND Name = '__mj_CreatedAt')) BEGIN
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
            '67588a52-e3e6-4d27-bfa1-032a92a4d752',
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D', -- Entity: MJ_BizApps_Sales: Account Document Types
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D'),
            '__mj_CreatedAt',
            'Created At',
            NULL,
            'datetimeoffset',
            10,
            34,
            7,
            0,
            'getutcdate()',
            0,
            0,
            0,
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '83b436e8-c946-419f-a917-072f1e4a43d5' OR (EntityID = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND Name = '__mj_UpdatedAt')) BEGIN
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
            '83b436e8-c946-419f-a917-072f1e4a43d5',
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D', -- Entity: MJ_BizApps_Sales: Account Document Types
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D'),
            '__mj_UpdatedAt',
            'Updated At',
            NULL,
            'datetimeoffset',
            10,
            34,
            7,
            0,
            'getutcdate()',
            0,
            0,
            0,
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '9055ee28-b394-40f6-b3d1-f38d2af96a59' OR (EntityID = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND Name = 'DossierArtifactID')) BEGIN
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
            '9055ee28-b394-40f6-b3d1-f38d2af96a59',
            '530174B2-654E-4E14-BF28-3EF29AC9833D', -- Entity: MJ_BizApps_Sales: Sales Contacts
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D'),
            'DossierArtifactID',
            'Dossier Artifact ID',
            'Optional foreign key referencing the MJ Docs (MJ: Artifacts) individual person dossier for this SalesContact.',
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '2e73d55a-2e05-4494-81bc-17ecebe67d7d' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'ID')) BEGIN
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
            '2e73d55a-2e05-4494-81bc-17ecebe67d7d',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'ID',
            'ID',
            'Unique identifier for the sales account document link.',
            'uniqueidentifier',
            16,
            0,
            0,
            0,
            'newsequentialid()',
            0,
            0,
            0,
            0,
            NULL,
            NULL,
            0,
            0,
            0,
            0,
            1,
            1,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '7a08bf6c-4bcf-439c-8c27-33740ef44a64' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'SalesAccountID')) BEGIN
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
            '7a08bf6c-4bcf-439c-8c27-33740ef44a64',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'SalesAccountID',
            'Sales Account ID',
            'Foreign key referencing the SalesAccount this document belongs to. Record access inherits from this parent account.',
            'uniqueidentifier',
            16,
            0,
            0,
            0,
            NULL,
            0,
            1,
            0,
            0,
            '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A',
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '1039fdde-0c78-4e6f-b73d-05dab63bc784' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'AccountDocumentTypeID')) BEGIN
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
            '1039fdde-0c78-4e6f-b73d-05dab63bc784',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'AccountDocumentTypeID',
            'Account Document Type ID',
            'Foreign key referencing AccountDocumentType classifying this document.',
            'uniqueidentifier',
            16,
            0,
            0,
            0,
            NULL,
            0,
            1,
            0,
            0,
            '32F5CF3F-5369-40F3-B579-238F0D55CE2D',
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = 'd72f7153-7678-445d-8943-6c9dabcbbaf0' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'ArtifactID')) BEGIN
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
            'd72f7153-7678-445d-8943-6c9dabcbbaf0',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'ArtifactID',
            'Artifact ID',
            'Foreign key referencing the backing MJ Docs (MJ: Artifacts) record.',
            'uniqueidentifier',
            16,
            0,
            0,
            0,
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = 'bc6be95b-adb8-4ec1-be9b-9adeed9113ac' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'Title')) BEGIN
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
            'bc6be95b-adb8-4ec1-be9b-9adeed9113ac',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'Title',
            'Title',
            'Display title of the account document.',
            'nvarchar',
            510,
            0,
            0,
            0,
            NULL,
            0,
            1,
            0,
            0,
            NULL,
            NULL,
            0,
            0,
            0,
            1,
            0,
            0,
            'Search',
            GETUTCDATE(),
            GETUTCDATE()
         )
      END;

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '4f8edb1d-d370-4df8-8b5b-315abbdd2f36' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'IsActive')) BEGIN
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
            '4f8edb1d-d370-4df8-8b5b-315abbdd2f36',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'IsActive',
            'Is Active',
            'True for the single active document per (SalesAccountID, AccountDocumentTypeID); set to false when superseded.',
            'bit',
            1,
            1,
            0,
            0,
            '(1)',
            0,
            1,
            0,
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = 'e3df350d-d38f-4524-a47a-e3879272f4ee' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'LastResearchedAt')) BEGIN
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
            'e3df350d-d38f-4524-a47a-e3879272f4ee',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'LastResearchedAt',
            'Last Researched At',
            'UTC timestamp when this document was last refreshed or researched.',
            'datetimeoffset',
            10,
            34,
            7,
            1,
            NULL,
            0,
            1,
            0,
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = 'bee21d0d-37e9-42b8-8507-522a4c09bae1' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = '__mj_CreatedAt')) BEGIN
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
            'bee21d0d-37e9-42b8-8507-522a4c09bae1',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            '__mj_CreatedAt',
            'Created At',
            NULL,
            'datetimeoffset',
            10,
            34,
            7,
            0,
            'getutcdate()',
            0,
            0,
            0,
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '5ce19250-cf72-4630-ad1c-92330157c62c' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = '__mj_UpdatedAt')) BEGIN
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
            '5ce19250-cf72-4630-ad1c-92330157c62c',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            '__mj_UpdatedAt',
            'Updated At',
            NULL,
            'datetimeoffset',
            10,
            34,
            7,
            0,
            'getutcdate()',
            0,
            0,
            0,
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

/* SQL text to sync entity unique keys (2 added, 0 updated, 0 removed) */
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('ddfadf48-70aa-44b3-abb6-3448bacad431', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'UX_SalesAccountDocument_AccountType_Active', 'SalesAccountID,AccountDocumentTypeID', '([IsActive]=(1))');
INSERT INTO [${mjSchema}].[EntityUniqueKey] ([ID], [EntityID], [Name], [FieldNames], [FilterDefinition]) VALUES ('6f071057-9399-4fa4-9090-74744f89d93a', '32F5CF3F-5369-40F3-B579-238F0D55CE2D', 'UQ_AccountDocumentType_Code', 'Code', NULL);

/* SQL text to sync entity indexes (4 added, 0 updated, 0 removed) */
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '402bb9e6-cc59-404c-bd54-aa5bda0aae22', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'PK_SalesAccountDocument', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND existing.[Name] = 'PK_SalesAccountDocument');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '84d9c451-44f1-4554-ad5e-53ee1a7d5b20', ei.[ID], '2E73D55A-2E05-4494-81BC-17ECEBE67D7D', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND ei.[Name] = 'PK_SalesAccountDocument' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'c460b6bf-56bc-4c94-890d-06e87f1f6056', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'UX_SalesAccountDocument_AccountType_Active', 'BTree', 'NONCLUSTERED', 1, 0, 0, '([IsActive]=(1))', 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND existing.[Name] = 'UX_SalesAccountDocument_AccountType_Active');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '12c9082c-4a7d-4802-bc9d-46e4520aaef2', ei.[ID], '7A08BF6C-4BCF-439C-8C27-33740EF44A64', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND ei.[Name] = 'UX_SalesAccountDocument_AccountType_Active' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '5f6a72c3-475f-4c86-ae18-10f78977cad3', ei.[ID], '1039FDDE-0C78-4E6F-B73D-05DAB63BC784', NULL, 2, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND ei.[Name] = 'UX_SalesAccountDocument_AccountType_Active' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 2);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '288935c4-431f-4b00-8eee-4a1a1595caf1', '32F5CF3F-5369-40F3-B579-238F0D55CE2D', 'PK_AccountDocumentType', 'BTree', 'CLUSTERED', 1, 1, 1, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND existing.[Name] = 'PK_AccountDocumentType');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b80cea4f-5ba7-45a6-bcdd-c69f03e5f97c', ei.[ID], '57BA89CB-0A7F-486E-9A16-655783542DCB', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND ei.[Name] = 'PK_AccountDocumentType' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '4a62e7fc-4644-493e-acbd-ae116dacf844', '32F5CF3F-5369-40F3-B579-238F0D55CE2D', 'UQ_AccountDocumentType_Code', 'BTree', 'NONCLUSTERED', 1, 0, 0, NULL, 0, 'Database', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND existing.[Name] = 'UQ_AccountDocumentType_Code');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'dfc4c4fb-beba-4546-9b39-45343fd93315', ei.[ID], 'E9AC8C67-545F-494A-8627-087B5BAEB270', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND ei.[Name] = 'UQ_AccountDocumentType_Code' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);

/* Deterministic search-flag hygiene — seed name fields */

         UPDATE [${mjSchema}].[EntityField]
         SET [IncludeInUserSearchAPI] = 1,
             [UserSearchPredicateAPI] = 'BeginsWith'
         WHERE [ID] IN (
            SELECT ranked.[ID] FROM (
               SELECT f.[ID],
                      ROW_NUMBER() OVER (
                         PARTITION BY f.[EntityID]
                         ORDER BY f.[Sequence], f.[Name]
                      ) AS rn
               FROM [${mjSchema}].[EntityField] f
               INNER JOIN [${mjSchema}].[Entity] e ON e.[ID] = f.[EntityID]
               WHERE LOWER(f.[Name]) IN ('name','title','firstname','lastname','middlename','displayname','fullname','label')
                 AND f.[AutoUpdateIncludeInUserSearchAPI] = 1
                 AND f.[IncludeInUserSearchAPI] = 0
                 AND ISNULL(f.[IsPrimaryKey], 0) = 0
                 AND ISNULL(f.[IsVirtual], 0) = 0
                 AND LOWER(f.[Type]) IN ('nvarchar','varchar','char','nchar')
                 AND ISNULL(f.[Length], 0) <> -1
                 AND e.[VirtualEntity] = 0
                 AND e.[AllowUserSearchAPI] = 1
                 AND ISNULL(e.[FullTextSearchEnabled], 0) = 0
                 AND NOT ((e.[Name] = 'Logs' OR e.[Name] LIKE '% Logs') OR (e.[Name] = 'Log' OR e.[Name] LIKE '% Log') OR (e.[Name] = 'Runs' OR e.[Name] LIKE '% Runs') OR (e.[Name] = 'Run' OR e.[Name] LIKE '% Run') OR (e.[Name] = 'Run History' OR e.[Name] LIKE '% Run History') OR (e.[Name] = 'Run Steps' OR e.[Name] LIKE '% Run Steps') OR (e.[Name] = 'Run Messages' OR e.[Name] LIKE '% Run Messages') OR (e.[Name] = 'Execution Logs' OR e.[Name] LIKE '% Execution Logs') OR (e.[Name] = 'Details' OR e.[Name] LIKE '% Details') OR (e.[Name] = 'Detail' OR e.[Name] LIKE '% Detail') OR (e.[Name] = 'Lines' OR e.[Name] LIKE '% Lines') OR (e.[Name] = 'Line' OR e.[Name] LIKE '% Line') OR (e.[Name] = 'Items' OR e.[Name] LIKE '% Items') OR (e.[Name] = 'Item' OR e.[Name] LIKE '% Item') OR (e.[Name] = 'Steps' OR e.[Name] LIKE '% Steps') OR (e.[Name] = 'Step' OR e.[Name] LIKE '% Step') OR (e.[Name] = 'Params' OR e.[Name] LIKE '% Params') OR (e.[Name] = 'Param' OR e.[Name] LIKE '% Param') OR (e.[Name] = 'Mappings' OR e.[Name] LIKE '% Mappings') OR (e.[Name] = 'Mapping' OR e.[Name] LIKE '% Mapping') OR (e.[Name] = 'Audit' OR e.[Name] LIKE 'Audit %' OR e.[Name] LIKE '% Audit' OR e.[Name] LIKE '% Audit %') OR (e.[Name] = 'Record Change' OR e.[Name] LIKE 'Record Change %' OR e.[Name] LIKE '% Record Change' OR e.[Name] LIKE '% Record Change %'))
                 AND e.[SchemaName] IN ('${flyway:defaultSchema}')
                 AND NOT EXISTS (
               SELECT 1 FROM [${mjSchema}].[EntityField] f2
               WHERE f2.[EntityID] = e.[ID]
                 AND f2.[IncludeInUserSearchAPI] = 1
            )
            ) ranked
            WHERE ranked.rn <= 3
         );


/* Create Entity Relationship: MJ_BizApps_Sales: Account Document Types -> MJ_BizApps_Sales: Sales Account Documents (One To Many via AccountDocumentTypeID) */
   IF NOT EXISTS (
      SELECT 1 FROM [${mjSchema}].[EntityRelationship] WHERE [ID] = '7fbc4711-5d73-4ed7-a025-5c08a9d5253d' OR ([EntityID] = '32F5CF3F-5369-40F3-B579-238F0D55CE2D' AND [RelatedEntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND [RelatedEntityJoinField] = 'AccountDocumentTypeID')
   )
   BEGIN
      INSERT INTO [${mjSchema}].[EntityRelationship] ([ID], [EntityID], [RelatedEntityID], [RelatedEntityJoinField], [Type], [BundleInAPI], [DisplayInForm], [Sequence], [__mj_CreatedAt], [__mj_UpdatedAt])
                    VALUES ('7fbc4711-5d73-4ed7-a025-5c08a9d5253d', '32F5CF3F-5369-40F3-B579-238F0D55CE2D', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'AccountDocumentTypeID', 'One To Many', 1, 1, 1, GETUTCDATE(), GETUTCDATE())
   END;


/* Create Entity Relationship: MJ_BizApps_Sales: Sales Accounts -> MJ_BizApps_Sales: Sales Account Documents (One To Many via SalesAccountID) */
   IF NOT EXISTS (
      SELECT 1 FROM [${mjSchema}].[EntityRelationship] WHERE [ID] = '6cd2c36c-0941-434e-b0c5-c31a9bbb92e8' OR ([EntityID] = '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A' AND [RelatedEntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND [RelatedEntityJoinField] = 'SalesAccountID')
   )
   BEGIN
      INSERT INTO [${mjSchema}].[EntityRelationship] ([ID], [EntityID], [RelatedEntityID], [RelatedEntityJoinField], [Type], [BundleInAPI], [DisplayInForm], [Sequence], [__mj_CreatedAt], [__mj_UpdatedAt])
                    VALUES ('6cd2c36c-0941-434e-b0c5-c31a9bbb92e8', '15A9B6F8-9566-4A37-8588-2D00E8F1CB9A', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'SalesAccountID', 'One To Many', 1, 1, 2, GETUTCDATE(), GETUTCDATE())
   END;


/* Create Entity Relationship: MJ: Artifacts -> MJ_BizApps_Sales: Sales Contacts (One To Many via DossierArtifactID) */
   IF NOT EXISTS (
      SELECT 1 FROM [${mjSchema}].[EntityRelationship] WHERE [ID] = 'b2ee2e72-56c1-4885-8d14-138b65340b7d' OR ([EntityID] = 'F48D2341-8667-40BB-BCA8-87D7F80E16CD' AND [RelatedEntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND [RelatedEntityJoinField] = 'DossierArtifactID')
   )
   BEGIN
      INSERT INTO [${mjSchema}].[EntityRelationship] ([ID], [EntityID], [RelatedEntityID], [RelatedEntityJoinField], [Type], [BundleInAPI], [DisplayInForm], [Sequence], [__mj_CreatedAt], [__mj_UpdatedAt])
                    VALUES ('b2ee2e72-56c1-4885-8d14-138b65340b7d', 'F48D2341-8667-40BB-BCA8-87D7F80E16CD', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'DossierArtifactID', 'One To Many', 1, 1, 13, GETUTCDATE(), GETUTCDATE())
   END;


/* Create Entity Relationship: MJ: Artifacts -> MJ_BizApps_Sales: Sales Account Documents (One To Many via ArtifactID) */
   IF NOT EXISTS (
      SELECT 1 FROM [${mjSchema}].[EntityRelationship] WHERE [ID] = '624d5df5-1aff-410f-b321-9665f1380ccc' OR ([EntityID] = 'F48D2341-8667-40BB-BCA8-87D7F80E16CD' AND [RelatedEntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND [RelatedEntityJoinField] = 'ArtifactID')
   )
   BEGIN
      INSERT INTO [${mjSchema}].[EntityRelationship] ([ID], [EntityID], [RelatedEntityID], [RelatedEntityJoinField], [Type], [BundleInAPI], [DisplayInForm], [Sequence], [__mj_CreatedAt], [__mj_UpdatedAt])
                    VALUES ('624d5df5-1aff-410f-b321-9665f1380ccc', 'F48D2341-8667-40BB-BCA8-87D7F80E16CD', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'ArtifactID', 'One To Many', 1, 1, 14, GETUTCDATE(), GETUTCDATE())
   END;

/* Index for Foreign Keys for AccountDocumentType */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Account Document Types
-- Item: Index for Foreign Keys
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------;

/* Base View SQL for MJ_BizApps_Sales: Account Document Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Account Document Types
-- Item: vwAccountDocumentTypes
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Account Document Types
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  AccountDocumentType
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwAccountDocumentTypes]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwAccountDocumentTypes];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwAccountDocumentTypes]
AS
SELECT
    a.*
FROM
    [${flyway:defaultSchema}].[AccountDocumentType] AS a
GO
GRANT SELECT ON [${flyway:defaultSchema}].[vwAccountDocumentTypes] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Account Document Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Account Document Types
-- Item: Permissions for vwAccountDocumentTypes
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

GRANT SELECT ON [${flyway:defaultSchema}].[vwAccountDocumentTypes] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Account Document Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Account Document Types
-- Item: spCreateAccountDocumentType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR AccountDocumentType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateAccountDocumentType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateAccountDocumentType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateAccountDocumentType]
    @ID uniqueidentifier = NULL,
    @Code nvarchar(40),
    @Name nvarchar(100),
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[AccountDocumentType]
            (
                [ID],
                [Code],
                [Name],
                [Description],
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
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[AccountDocumentType]
            (
                [Code],
                [Name],
                [Description],
                [DisplayRank],
                [IsActive]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @Code,
                @Name,
                CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, NULL) END,
                ISNULL(@DisplayRank, 0),
                ISNULL(@IsActive, 1)
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwAccountDocumentTypes] WHERE [ID] = @__mj_InsertedID
END
GO
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateAccountDocumentType] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Account Document Types */

GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateAccountDocumentType] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Account Document Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Account Document Types
-- Item: spUpdateAccountDocumentType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR AccountDocumentType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateAccountDocumentType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateAccountDocumentType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateAccountDocumentType]
    @ID uniqueidentifier,
    @Code nvarchar(40) = NULL,
    @Name nvarchar(100) = NULL,
    @Description_Clear bit = 0,
    @Description nvarchar(MAX) = NULL,
    @DisplayRank int = NULL,
    @IsActive bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[AccountDocumentType]
    SET
        [Code] = ISNULL(@Code, [Code]),
        [Name] = ISNULL(@Name, [Name]),
        [Description] = CASE WHEN @Description_Clear = 1 THEN NULL ELSE ISNULL(@Description, [Description]) END,
        [DisplayRank] = ISNULL(@DisplayRank, [DisplayRank]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwAccountDocumentTypes] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwAccountDocumentTypes]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateAccountDocumentType] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the AccountDocumentType table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateAccountDocumentType]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateAccountDocumentType];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateAccountDocumentType
ON [${flyway:defaultSchema}].[AccountDocumentType]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[AccountDocumentType]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[AccountDocumentType] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Account Document Types */

GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateAccountDocumentType] TO [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Account Document Types */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Account Document Types
-- Item: spDeleteAccountDocumentType
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR AccountDocumentType
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteAccountDocumentType]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteAccountDocumentType];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteAccountDocumentType]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[AccountDocumentType]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteAccountDocumentType] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Account Document Types */

GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteAccountDocumentType] TO [cdp_Developer], [cdp_Integration];

/* SQL text to update entity field related entity name field map for entity field ID 7A08BF6C-4BCF-439C-8C27-33740EF44A64 */
EXEC [${mjSchema}].[spUpdateEntityFieldRelatedEntityNameFieldMap] @EntityFieldID='7A08BF6C-4BCF-439C-8C27-33740EF44A64', @RelatedEntityNameFieldMap='SalesAccount';

/* SQL text to update entity field related entity name field map for entity field ID 1039FDDE-0C78-4E6F-B73D-05DAB63BC784 */
EXEC [${mjSchema}].[spUpdateEntityFieldRelatedEntityNameFieldMap] @EntityFieldID='1039FDDE-0C78-4E6F-B73D-05DAB63BC784', @RelatedEntityNameFieldMap='AccountDocumentType';

/* SQL text to update entity field related entity name field map for entity field ID D72F7153-7678-445D-8943-6C9DABCBBAF0 */
EXEC [${mjSchema}].[spUpdateEntityFieldRelatedEntityNameFieldMap] @EntityFieldID='D72F7153-7678-445D-8943-6C9DABCBBAF0', @RelatedEntityNameFieldMap='Artifact';

/* Index for Foreign Keys for SalesAccountDocument */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Account Documents
-- Item: Index for Foreign Keys
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------
-- Index for foreign key SalesAccountID in table SalesAccountDocument
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_SalesAccountID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccountDocument]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccountDocument]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'SalesAccountID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccountDocument_SalesAccountID ON [${flyway:defaultSchema}].[SalesAccountDocument] ([SalesAccountID]);

-- Index for foreign key AccountDocumentTypeID in table SalesAccountDocument
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_AccountDocumentTypeID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccountDocument]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccountDocument]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'AccountDocumentTypeID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccountDocument_AccountDocumentTypeID ON [${flyway:defaultSchema}].[SalesAccountDocument] ([AccountDocumentTypeID]);

-- Index for foreign key ArtifactID in table SalesAccountDocument
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_ArtifactID'
    AND object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccountDocument]')
    UNION ALL
    SELECT 1
    FROM sys.indexes i
    WHERE i.object_id = OBJECT_ID('[${flyway:defaultSchema}].[SalesAccountDocument]')
    AND i.has_filter = 0
    AND i.is_disabled = 0
    AND i.is_hypothetical = 0
    AND (
        SELECT COUNT(*)
        FROM sys.index_columns ic
        WHERE ic.object_id = i.object_id
        AND ic.index_id = i.index_id
        AND ic.is_included_column = 0
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'ArtifactID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesAccountDocument_ArtifactID ON [${flyway:defaultSchema}].[SalesAccountDocument] ([ArtifactID]);

/* Base View SQL for MJ_BizApps_Sales: Sales Account Documents */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Account Documents
-- Item: vwSalesAccountDocuments
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- BASE VIEW FOR ENTITY:      MJ_BizApps_Sales: Sales Account Documents
-----               SCHEMA:      ${flyway:defaultSchema}
-----               BASE TABLE:  SalesAccountDocument
-----               PRIMARY KEY: ID
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[vwSalesAccountDocuments]', 'V') IS NOT NULL
    DROP VIEW [${flyway:defaultSchema}].[vwSalesAccountDocuments];
GO

CREATE VIEW [${flyway:defaultSchema}].[vwSalesAccountDocuments]
AS
SELECT
    s.*,
    mjBizAppsSalesSalesAccount_SalesAccountID.[Name] AS [SalesAccount],
    mjBizAppsSalesAccountDocumentType_AccountDocumentTypeID.[Name] AS [AccountDocumentType],
    MJArtifact_ArtifactID.[Name] AS [Artifact]
FROM
    [${flyway:defaultSchema}].[SalesAccountDocument] AS s
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[vwSalesAccounts] AS mjBizAppsSalesSalesAccount_SalesAccountID
  ON
    [s].[SalesAccountID] = mjBizAppsSalesSalesAccount_SalesAccountID.[ID]
LEFT OUTER JOIN
    [${flyway:defaultSchema}].[AccountDocumentType] AS mjBizAppsSalesAccountDocumentType_AccountDocumentTypeID
  ON
    [s].[AccountDocumentTypeID] = mjBizAppsSalesAccountDocumentType_AccountDocumentTypeID.[ID]
LEFT OUTER JOIN
    [${mjSchema}].[Artifact] AS MJArtifact_ArtifactID
  ON
    [s].[ArtifactID] = MJArtifact_ArtifactID.[ID]
GO
GRANT SELECT ON [${flyway:defaultSchema}].[vwSalesAccountDocuments] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* Base View Permissions SQL for MJ_BizApps_Sales: Sales Account Documents */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Account Documents
-- Item: Permissions for vwSalesAccountDocuments
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

GRANT SELECT ON [${flyway:defaultSchema}].[vwSalesAccountDocuments] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate SQL for MJ_BizApps_Sales: Sales Account Documents */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Account Documents
-- Item: spCreateSalesAccountDocument
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- CREATE PROCEDURE FOR SalesAccountDocument
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spCreateSalesAccountDocument]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spCreateSalesAccountDocument];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spCreateSalesAccountDocument]
    @ID uniqueidentifier = NULL,
    @SalesAccountID uniqueidentifier,
    @AccountDocumentTypeID uniqueidentifier,
    @ArtifactID uniqueidentifier,
    @Title nvarchar(255),
    @IsActive bit = NULL,
    @LastResearchedAt_Clear bit = 0,
    @LastResearchedAt datetimeoffset = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InsertedRow TABLE ([ID] UNIQUEIDENTIFIER)

    IF @ID IS NOT NULL
    BEGIN
        -- User provided a value, use it
        INSERT INTO [${flyway:defaultSchema}].[SalesAccountDocument]
            (
                [ID],
                [SalesAccountID],
                [AccountDocumentTypeID],
                [ArtifactID],
                [Title],
                [IsActive],
                [LastResearchedAt]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @ID,
                @SalesAccountID,
                @AccountDocumentTypeID,
                @ArtifactID,
                @Title,
                ISNULL(@IsActive, 1),
                CASE WHEN @LastResearchedAt_Clear = 1 THEN NULL ELSE ISNULL(@LastResearchedAt, NULL) END
            )
    END
    ELSE
    BEGIN
        -- No value provided, let database use its default (e.g., NEWSEQUENTIALID())
        INSERT INTO [${flyway:defaultSchema}].[SalesAccountDocument]
            (
                [SalesAccountID],
                [AccountDocumentTypeID],
                [ArtifactID],
                [Title],
                [IsActive],
                [LastResearchedAt]
            )
        OUTPUT INSERTED.[ID] INTO @InsertedRow
        VALUES
            (
                @SalesAccountID,
                @AccountDocumentTypeID,
                @ArtifactID,
                @Title,
                ISNULL(@IsActive, 1),
                CASE WHEN @LastResearchedAt_Clear = 1 THEN NULL ELSE ISNULL(@LastResearchedAt, NULL) END
            )
    END
    -- return the new record from the base view, which might have some calculated fields
    DECLARE @__mj_InsertedID UNIQUEIDENTIFIER = (SELECT TOP (1) [ID] FROM @InsertedRow);
    SELECT * FROM [${flyway:defaultSchema}].[vwSalesAccountDocuments] WHERE [ID] = @__mj_InsertedID
END
GO
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesAccountDocument] TO [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Sales Account Documents */

GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesAccountDocument] TO [cdp_Developer], [cdp_Integration];

/* spUpdate SQL for MJ_BizApps_Sales: Sales Account Documents */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Account Documents
-- Item: spUpdateSalesAccountDocument
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- UPDATE PROCEDURE FOR SalesAccountDocument
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spUpdateSalesAccountDocument]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spUpdateSalesAccountDocument];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spUpdateSalesAccountDocument]
    @ID uniqueidentifier,
    @SalesAccountID uniqueidentifier = NULL,
    @AccountDocumentTypeID uniqueidentifier = NULL,
    @ArtifactID uniqueidentifier = NULL,
    @Title nvarchar(255) = NULL,
    @IsActive bit = NULL,
    @LastResearchedAt_Clear bit = 0,
    @LastResearchedAt datetimeoffset = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE
        [${flyway:defaultSchema}].[SalesAccountDocument]
    SET
        [SalesAccountID] = ISNULL(@SalesAccountID, [SalesAccountID]),
        [AccountDocumentTypeID] = ISNULL(@AccountDocumentTypeID, [AccountDocumentTypeID]),
        [ArtifactID] = ISNULL(@ArtifactID, [ArtifactID]),
        [Title] = ISNULL(@Title, [Title]),
        [IsActive] = ISNULL(@IsActive, [IsActive]),
        [LastResearchedAt] = CASE WHEN @LastResearchedAt_Clear = 1 THEN NULL ELSE ISNULL(@LastResearchedAt, [LastResearchedAt]) END,
        [__mj_UpdatedAt] = GETUTCDATE()
    WHERE
        [ID] = @ID

    -- Check if the update was successful
    IF @@ROWCOUNT = 0
        -- Nothing was updated, return no rows, but column structure from base view intact, semantically correct this way.
        SELECT TOP 0 * FROM [${flyway:defaultSchema}].[vwSalesAccountDocuments] WHERE 1=0
    ELSE
        -- Return the updated record so the caller can see the updated values and any calculated fields
        SELECT
                                        *
                                    FROM
                                        [${flyway:defaultSchema}].[vwSalesAccountDocuments]
                                    WHERE
                                        [ID] = @ID
                                    
END
GO

GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesAccountDocument] TO [cdp_Developer], [cdp_Integration]
GO

------------------------------------------------------------
----- TRIGGER FOR __mj_UpdatedAt field for the SalesAccountDocument table
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[trgUpdateSalesAccountDocument]', 'TR') IS NOT NULL
    DROP TRIGGER [${flyway:defaultSchema}].[trgUpdateSalesAccountDocument];
GO
CREATE TRIGGER [${flyway:defaultSchema}].trgUpdateSalesAccountDocument
ON [${flyway:defaultSchema}].[SalesAccountDocument]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE([__mj_UpdatedAt])
    BEGIN
        UPDATE
            [${flyway:defaultSchema}].[SalesAccountDocument]
        SET
            __mj_UpdatedAt = GETUTCDATE()
        FROM
            [${flyway:defaultSchema}].[SalesAccountDocument] AS _organicTable
        INNER JOIN
            INSERTED AS I ON
            _organicTable.[ID] = I.[ID];
    END
END;
GO

/* spUpdate Permissions for MJ_BizApps_Sales: Sales Account Documents */

GRANT EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesAccountDocument] TO [cdp_Developer], [cdp_Integration];

/* spDelete SQL for MJ_BizApps_Sales: Sales Account Documents */
-----------------------------------------------------------------
-- SQL Code Generation
-- Entity: MJ_BizApps_Sales: Sales Account Documents
-- Item: spDeleteSalesAccountDocument
--
-- This was generated by the MemberJunction CodeGen tool.
-- This file should NOT be edited by hand.
-----------------------------------------------------------------

------------------------------------------------------------
----- DELETE PROCEDURE FOR SalesAccountDocument
------------------------------------------------------------
IF OBJECT_ID('[${flyway:defaultSchema}].[spDeleteSalesAccountDocument]', 'P') IS NOT NULL
    DROP PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesAccountDocument];
GO

CREATE PROCEDURE [${flyway:defaultSchema}].[spDeleteSalesAccountDocument]
    @ID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM
        [${flyway:defaultSchema}].[SalesAccountDocument]
    WHERE
        [ID] = @ID


    -- Check if the delete was successful
    IF @@ROWCOUNT = 0
        SELECT NULL AS [ID] -- Return NULL for all primary key fields to indicate no record was deleted
    ELSE
        SELECT @ID AS [ID] -- Return the primary key values to indicate we successfully deleted the record
END
GO
GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccountDocument] TO [cdp_Developer], [cdp_Integration];

/* spDelete Permissions for MJ_BizApps_Sales: Sales Account Documents */

GRANT EXECUTE ON [${flyway:defaultSchema}].[spDeleteSalesAccountDocument] TO [cdp_Developer], [cdp_Integration];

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

-- Index for foreign key DossierArtifactID in table SalesContact
-- Skipped when the index exists or another unfiltered index already leads with the column.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IDX_AUTO_MJ_FKEY_SalesContact_DossierArtifactID'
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
        AND ((ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'DossierArtifactID'))
    ) = 1
)
CREATE INDEX IDX_AUTO_MJ_FKEY_SalesContact_DossierArtifactID ON [${flyway:defaultSchema}].[SalesContact] ([DossierArtifactID]);

/* SQL text to update entity field related entity name field map for entity field ID 9055EE28-B394-40F6-B3D1-F38D2AF96A59 */
EXEC [${mjSchema}].[spUpdateEntityFieldRelatedEntityNameFieldMap] @EntityFieldID='9055EE28-B394-40F6-B3D1-F38D2AF96A59', @RelatedEntityNameFieldMap='DossierArtifact';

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
    mjBizAppsSalesLeadSourceType_LeadSourceTypeID.[Name] AS [LeadSourceType],
    MJArtifact_DossierArtifactID.[Name] AS [DossierArtifact]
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
LEFT OUTER JOIN
    [${mjSchema}].[Artifact] AS MJArtifact_DossierArtifactID
  ON
    [s].[DossierArtifactID] = MJArtifact_DossierArtifactID.[ID]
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
    @LastEngagedAt datetimeoffset = NULL,
    @DossierArtifactID_Clear bit = 0,
    @DossierArtifactID uniqueidentifier = NULL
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
                [DossierArtifactID],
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
                CASE WHEN @DossierArtifactID_Clear = 1 THEN NULL ELSE ISNULL(@DossierArtifactID, NULL) END,
                @ActualID
        )
    -- return the new record from the base view, which might have some calculated fields
    SELECT * FROM [${flyway:defaultSchema}].[vwSalesContacts] WHERE [ID] = @ActualID
END
GO
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_Integration]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_UI]
GRANT EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] TO [cdp_UI], [cdp_Developer], [cdp_Integration];

/* spCreate Permissions for MJ_BizApps_Sales: Sales Contacts */

REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_Developer]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_Integration]
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spCreateSalesContact] FROM [cdp_UI]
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
    @LastEngagedAt datetimeoffset = NULL,
    @DossierArtifactID_Clear bit = 0,
    @DossierArtifactID uniqueidentifier = NULL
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
        [DossierArtifactID] = CASE WHEN @DossierArtifactID_Clear = 1 THEN NULL ELSE ISNULL(@DossierArtifactID, [DossierArtifactID]) END,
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
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesContact] FROM [cdp_UI]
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
REVOKE EXECUTE ON [${flyway:defaultSchema}].[spUpdateSalesContact] FROM [cdp_UI]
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

/* SQL text to insert 4 new entity field(s) */

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '1691a0e9-ec13-43de-9d35-3d2d2d27ed15' OR (EntityID = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND Name = 'DossierArtifact')) BEGIN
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
            '1691a0e9-ec13-43de-9d35-3d2d2d27ed15',
            '530174B2-654E-4E14-BF28-3EF29AC9833D', -- Entity: MJ_BizApps_Sales: Sales Contacts
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D'),
            'DossierArtifact',
            'Dossier Artifact',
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = 'ac8eb369-f380-4e49-ad9b-cae3000adb44' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'SalesAccount')) BEGIN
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
            'ac8eb369-f380-4e49-ad9b-cae3000adb44',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'SalesAccount',
            'Sales Account',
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '4799eeb1-7226-4bce-acbc-61babe4aa044' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'AccountDocumentType')) BEGIN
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
            '4799eeb1-7226-4bce-acbc-61babe4aa044',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'AccountDocumentType',
            'Account Document Type',
            NULL,
            'nvarchar',
            200,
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

      IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityField] WHERE ID = '2e4c5909-3837-49da-b3f4-46e8e3042e61' OR (EntityID = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND Name = 'Artifact')) BEGIN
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
            '2e4c5909-3837-49da-b3f4-46e8e3042e61',
            '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', -- Entity: MJ_BizApps_Sales: Sales Account Documents
            (SELECT COALESCE(MAX([Sequence]), 0) + 1 FROM [${mjSchema}].[EntityField] WHERE [EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9'),
            'Artifact',
            'Artifact',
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

/* SQL text to sync entity indexes (4 added, 0 updated, 0 removed) */
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'ab445f0b-0b57-4670-90a3-0d23b3cf6f94', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_AccountDocumentTypeID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_AccountDocumentTypeID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'f7b5ff97-9942-479d-9412-6ac020bb02a7', ei.[ID], '1039FDDE-0C78-4E6F-B73D-05DAB63BC784', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_AccountDocumentTypeID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '03b597b2-f7b7-455d-b17b-500806e2f6f9', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_ArtifactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_ArtifactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '1a76c002-f153-409b-97b0-9834bc6a1204', ei.[ID], 'D72F7153-7678-445D-8943-6C9DABCBBAF0', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_ArtifactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT '076fd425-df48-4007-b955-a787165d48d0', '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_SalesAccountID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_SalesAccountID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT '169592dd-78b9-461b-a440-cc2ab3a1af36', ei.[ID], '7A08BF6C-4BCF-439C-8C27-33740EF44A64', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesAccountDocument_SalesAccountID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);
INSERT INTO [${mjSchema}].[EntityIndex] ([ID], [EntityID], [Name], [IndexType], [NativeType], [IsUnique], [IsPrimaryKey], [IsClustered], [FilterDefinition], [HasExpressions], [Source], [Status], [Description]) SELECT 'cd6e05b5-c1e2-40e1-9ae9-29f09a1d010f', '530174B2-654E-4E14-BF28-3EF29AC9833D', 'IDX_AUTO_MJ_FKEY_SalesContact_DossierArtifactID', 'BTree', 'NONCLUSTERED', 0, 0, 0, NULL, 0, 'CodeGen', 'Active', NULL WHERE NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndex] existing WHERE existing.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND existing.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_DossierArtifactID');
INSERT INTO [${mjSchema}].[EntityIndexField] ([ID], [EntityIndexID], [EntityFieldID], [Expression], [Sequence], [Role], [SortDirection]) SELECT 'b02cd82a-87ad-44a0-9edf-1bcaf349780b', ei.[ID], '9055EE28-B394-40F6-B3D1-F38D2AF96A59', NULL, 1, 'Key', 'ASC' FROM [${mjSchema}].[EntityIndex] ei WHERE ei.[EntityID] = '530174B2-654E-4E14-BF28-3EF29AC9833D' AND ei.[Name] = 'IDX_AUTO_MJ_FKEY_SalesContact_DossierArtifactID' AND ei.[Status] = 'Active' AND NOT EXISTS (SELECT 1 FROM [${mjSchema}].[EntityIndexField] existingField WHERE existingField.[EntityIndexID] = ei.[ID] AND existingField.[Sequence] = 1);

/* Refresh custom base views for modified entities so schema changes are picked up */
EXEC sp_refreshview '${flyway:defaultSchema}.vwSalesContactsGenerated';
IF OBJECT_ID('[${flyway:defaultSchema}].[vwSalesContacts]', 'V') IS NOT NULL
BEGIN
    EXEC sp_executesql N'EXEC sp_refreshview ''${flyway:defaultSchema}.vwSalesContacts'';';
END;


-- =============================================================================
-- END OF CODEGEN OUTPUT. Hand-written from here.
-- =============================================================================
-- Entity-scoped metadata sync for the two new entities (AccountDocumentType and
-- SalesAccountDocument) so __mj_CreatedAt / __mj_UpdatedAt NOT NULL nullability
-- updates from the CodeGen run log above are reflected in __mj.EntityField.
EXEC [${mjSchema}].[spUpdateExistingEntityFieldsFromSchema] @ExcludedSchemaNames='', @EntityIDs='32F5CF3F-5369-40F3-B579-238F0D55CE2D,214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9', @IncludedSchemaNames='${flyway:defaultSchema}';
GO
