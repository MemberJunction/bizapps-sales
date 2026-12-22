-- =============================================================================
-- BizApps Sales v7.2.x (MJ 6.3) -- Metadata_Sync
-- =============================================================================
-- Synchronizes the metadata changes landed since V202612170200__v7.0.x__Metadata_Sync.sql
-- (PR #705, PR #706):
--   1. Seeds the four compiled Sales dashboard widgets in MJ: Components under
--      Namespace = 'Sales/Widgets' and ApplicationID = BizApps Sales:
--        - SalesPipelineSummaryWidget  (7B1C5056-B511-4DA1-A0A5-94C5F90061F1)
--        - SalesMyOpenDealsWidget      (D7CE0C2D-70F7-4C53-8D1A-7F3C815DCBFB)
--        - SalesRecentDealActivityWidget (229684A7-5850-4F18-974D-4BD0F7A1C2B0)
--        - SalesClosingSoonDealsWidget (23CCC08C-369A-4AAB-8C93-7FB7F0F1A4F9)
--
-- Hand-authored and idempotent, generated directly from
-- metadata/applications/.bizapps-sales-application.json.
-- =============================================================================

-- 1. Component: SalesPipelineSummaryWidget
IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[Component] WHERE [ID] = '7B1C5056-B511-4DA1-A0A5-94C5F90061F1')
BEGIN
    INSERT INTO [${mjSchema}].[Component] (
        [ID],
        [ApplicationID],
        [Name],
        [Namespace],
        [Version],
        [VersionSequence],
        [Title],
        [Description],
        [Type],
        [Status],
        [ApprovalStatus],
        [ExecutionMode],
        [DriverClass],
        [Icon],
        [Category],
        [SupportedSurfaces],
        [Specification],
        [HasCustomProps],
        [HasCustomEvents],
        [RequiresData],
        [DependencyCount],
        [HasRequiredCustomProps]
    )
    VALUES (
        '7B1C5056-B511-4DA1-A0A5-94C5F90061F1',
        'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
        N'SalesPipelineSummaryWidget',
        N'Sales/Widgets',
        N'1.0.0',
        1,
        N'Deal Pipeline Summary',
        N'SQL-aggregated open, weighted, commit, and won pipeline figures with open-book attention counts.',
        N'Widget',
        N'Published',
        N'Approved',
        N'Compiled',
        N'SalesPipelineSummaryWidget',
        N'fa-solid fa-chart-column',
        N'Sales',
        N'home,dashboard,companion',
        N'{"name":"SalesPipelineSummaryWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Deal Pipeline Summary","description":"SQL-aggregated open, weighted, commit, and won pipeline figures with open-book attention counts.","type":"widget","driverClass":"SalesPipelineSummaryWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}',
        0,
        0,
        0,
        0,
        0
    );
END
ELSE
BEGIN
    UPDATE [${mjSchema}].[Component]
    SET [ApplicationID] = 'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
        [Name] = N'SalesPipelineSummaryWidget',
        [Namespace] = N'Sales/Widgets',
        [Version] = N'1.0.0',
        [Title] = N'Deal Pipeline Summary',
        [Description] = N'SQL-aggregated open, weighted, commit, and won pipeline figures with open-book attention counts.',
        [Type] = N'Widget',
        [Status] = N'Published',
        [ApprovalStatus] = N'Approved',
        [ExecutionMode] = N'Compiled',
        [DriverClass] = N'SalesPipelineSummaryWidget',
        [Icon] = N'fa-solid fa-chart-column',
        [Category] = N'Sales',
        [SupportedSurfaces] = N'home,dashboard,companion',
        [Specification] = N'{"name":"SalesPipelineSummaryWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Deal Pipeline Summary","description":"SQL-aggregated open, weighted, commit, and won pipeline figures with open-book attention counts.","type":"widget","driverClass":"SalesPipelineSummaryWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}'
    WHERE [ID] = '7B1C5056-B511-4DA1-A0A5-94C5F90061F1';
END
GO

-- 2. Component: SalesMyOpenDealsWidget
IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[Component] WHERE [ID] = 'D7CE0C2D-70F7-4C53-8D1A-7F3C815DCBFB')
BEGIN
    INSERT INTO [${mjSchema}].[Component] (
        [ID],
        [ApplicationID],
        [Name],
        [Namespace],
        [Version],
        [VersionSequence],
        [Title],
        [Description],
        [Type],
        [Status],
        [ApprovalStatus],
        [ExecutionMode],
        [DriverClass],
        [Icon],
        [Category],
        [SupportedSurfaces],
        [Specification],
        [HasCustomProps],
        [HasCustomEvents],
        [RequiresData],
        [DependencyCount],
        [HasRequiredCustomProps]
    )
    VALUES (
        'D7CE0C2D-70F7-4C53-8D1A-7F3C815DCBFB',
        'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
        N'SalesMyOpenDealsWidget',
        N'Sales/Widgets',
        N'1.0.0',
        1,
        N'My Open Deals',
        N'Open deals owned by the current user with stage, account, stored amount, and expected close date.',
        N'Widget',
        N'Published',
        N'Approved',
        N'Compiled',
        N'SalesMyOpenDealsWidget',
        N'fa-solid fa-handshake',
        N'Sales',
        N'home,dashboard,companion',
        N'{"name":"SalesMyOpenDealsWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"My Open Deals","description":"Open deals owned by the current user with stage, account, stored amount, and expected close date.","type":"widget","driverClass":"SalesMyOpenDealsWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}',
        0,
        0,
        0,
        0,
        0
    );
END
ELSE
BEGIN
    UPDATE [${mjSchema}].[Component]
    SET [ApplicationID] = 'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
        [Name] = N'SalesMyOpenDealsWidget',
        [Namespace] = N'Sales/Widgets',
        [Version] = N'1.0.0',
        [Title] = N'My Open Deals',
        [Description] = N'Open deals owned by the current user with stage, account, stored amount, and expected close date.',
        [Type] = N'Widget',
        [Status] = N'Published',
        [ApprovalStatus] = N'Approved',
        [ExecutionMode] = N'Compiled',
        [DriverClass] = N'SalesMyOpenDealsWidget',
        [Icon] = N'fa-solid fa-handshake',
        [Category] = N'Sales',
        [SupportedSurfaces] = N'home,dashboard,companion',
        [Specification] = N'{"name":"SalesMyOpenDealsWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"My Open Deals","description":"Open deals owned by the current user with stage, account, stored amount, and expected close date.","type":"widget","driverClass":"SalesMyOpenDealsWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}'
    WHERE [ID] = 'D7CE0C2D-70F7-4C53-8D1A-7F3C815DCBFB';
END
GO

-- 3. Component: SalesRecentDealActivityWidget
IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[Component] WHERE [ID] = '229684A7-5850-4F18-974D-4BD0F7A1C2B0')
BEGIN
    INSERT INTO [${mjSchema}].[Component] (
        [ID],
        [ApplicationID],
        [Name],
        [Namespace],
        [Version],
        [VersionSequence],
        [Title],
        [Description],
        [Type],
        [Status],
        [ApprovalStatus],
        [ExecutionMode],
        [DriverClass],
        [Icon],
        [Category],
        [SupportedSurfaces],
        [Specification],
        [HasCustomProps],
        [HasCustomEvents],
        [RequiresData],
        [DependencyCount],
        [HasRequiredCustomProps]
    )
    VALUES (
        '229684A7-5850-4F18-974D-4BD0F7A1C2B0',
        'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
        N'SalesRecentDealActivityWidget',
        N'Sales/Widgets',
        N'1.0.0',
        1,
        N'Recent Deal Activity',
        N'Latest immutable stage and status transitions across deals with actor and dwell time.',
        N'Widget',
        N'Published',
        N'Approved',
        N'Compiled',
        N'SalesRecentDealActivityWidget',
        N'fa-solid fa-clock-rotate-left',
        N'Sales',
        N'home,dashboard,desktop-widget',
        N'{"name":"SalesRecentDealActivityWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Recent Deal Activity","description":"Latest immutable stage and status transitions across deals with actor and dwell time.","type":"widget","driverClass":"SalesRecentDealActivityWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","desktop-widget"],"selfHeaded":false}',
        0,
        0,
        0,
        0,
        0
    );
END
ELSE
BEGIN
    UPDATE [${mjSchema}].[Component]
    SET [ApplicationID] = 'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
        [Name] = N'SalesRecentDealActivityWidget',
        [Namespace] = N'Sales/Widgets',
        [Version] = N'1.0.0',
        [Title] = N'Recent Deal Activity',
        [Description] = N'Latest immutable stage and status transitions across deals with actor and dwell time.',
        [Type] = N'Widget',
        [Status] = N'Published',
        [ApprovalStatus] = N'Approved',
        [ExecutionMode] = N'Compiled',
        [DriverClass] = N'SalesRecentDealActivityWidget',
        [Icon] = N'fa-solid fa-clock-rotate-left',
        [Category] = N'Sales',
        [SupportedSurfaces] = N'home,dashboard,desktop-widget',
        [Specification] = N'{"name":"SalesRecentDealActivityWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Recent Deal Activity","description":"Latest immutable stage and status transitions across deals with actor and dwell time.","type":"widget","driverClass":"SalesRecentDealActivityWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","desktop-widget"],"selfHeaded":false}'
    WHERE [ID] = '229684A7-5850-4F18-974D-4BD0F7A1C2B0';
END
GO

-- 4. Component: SalesClosingSoonDealsWidget
IF NOT EXISTS (SELECT 1 FROM [${mjSchema}].[Component] WHERE [ID] = '23CCC08C-369A-4AAB-8C93-7FB7F0F1A4F9')
BEGIN
    INSERT INTO [${mjSchema}].[Component] (
        [ID],
        [ApplicationID],
        [Name],
        [Namespace],
        [Version],
        [VersionSequence],
        [Title],
        [Description],
        [Type],
        [Status],
        [ApprovalStatus],
        [ExecutionMode],
        [DriverClass],
        [Icon],
        [Category],
        [SupportedSurfaces],
        [Specification],
        [HasCustomProps],
        [HasCustomEvents],
        [RequiresData],
        [DependencyCount],
        [HasRequiredCustomProps]
    )
    VALUES (
        '23CCC08C-369A-4AAB-8C93-7FB7F0F1A4F9',
        'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
        N'SalesClosingSoonDealsWidget',
        N'Sales/Widgets',
        N'1.0.0',
        1,
        N'Closing Soon & At-Risk Deals',
        N'Overdue and soon-closing forecastable deals with business-day countdowns and win-risk flags.',
        N'Widget',
        N'Published',
        N'Approved',
        N'Compiled',
        N'SalesClosingSoonDealsWidget',
        N'fa-solid fa-triangle-exclamation',
        N'Sales',
        N'home,dashboard,companion',
        N'{"name":"SalesClosingSoonDealsWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Closing Soon & At-Risk Deals","description":"Overdue and soon-closing forecastable deals with business-day countdowns and win-risk flags.","type":"widget","driverClass":"SalesClosingSoonDealsWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}',
        0,
        0,
        0,
        0,
        0
    );
END
ELSE
BEGIN
    UPDATE [${mjSchema}].[Component]
    SET [ApplicationID] = 'D4F8A162-A001-4E71-B0A8-3F17C5E2D803',
        [Name] = N'SalesClosingSoonDealsWidget',
        [Namespace] = N'Sales/Widgets',
        [Version] = N'1.0.0',
        [Title] = N'Closing Soon & At-Risk Deals',
        [Description] = N'Overdue and soon-closing forecastable deals with business-day countdowns and win-risk flags.',
        [Type] = N'Widget',
        [Status] = N'Published',
        [ApprovalStatus] = N'Approved',
        [ExecutionMode] = N'Compiled',
        [DriverClass] = N'SalesClosingSoonDealsWidget',
        [Icon] = N'fa-solid fa-triangle-exclamation',
        [Category] = N'Sales',
        [SupportedSurfaces] = N'home,dashboard,companion',
        [Specification] = N'{"name":"SalesClosingSoonDealsWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Closing Soon & At-Risk Deals","description":"Overdue and soon-closing forecastable deals with business-day countdowns and win-risk flags.","type":"widget","driverClass":"SalesClosingSoonDealsWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}'
    WHERE [ID] = '23CCC08C-369A-4AAB-8C93-7FB7F0F1A4F9';
END
GO
