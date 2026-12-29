-- @mj-pg-provenance: split-bake v1 source=migrations/V202612221300__v7.2.x__Metadata_Sync.sql sha256=61c8344771f2fb597825eed60991900e396fbbaf199ef8edc2177018c7e80134 mode=hand-authored
-- =============================================================================
-- BizApps Sales v7.2.x (MJ 6.3) -- Metadata_Sync (PostgreSQL counterpart)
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
INSERT INTO ${mjSchema}."Component" (
    "ID",
    "ApplicationID",
    "Name",
    "Namespace",
    "Version",
    "VersionSequence",
    "Title",
    "Description",
    "Type",
    "Status",
    "ApprovalStatus",
    "ExecutionMode",
    "DriverClass",
    "Icon",
    "Category",
    "SupportedSurfaces",
    "Specification",
    "HasCustomProps",
    "HasCustomEvents",
    "RequiresData",
    "DependencyCount",
    "HasRequiredCustomProps"
)
VALUES (
    '7b1c5056-b511-4da1-a0a5-94c5f90061f1'::uuid,
    'd4f8a162-a001-4e71-b0a8-3f17c5e2d803'::uuid,
    'SalesPipelineSummaryWidget',
    'Sales/Widgets',
    '1.0.0',
    1,
    'Deal Pipeline Summary',
    'SQL-aggregated open, weighted, commit, and won pipeline figures with open-book attention counts.',
    'Widget',
    'Published',
    'Approved',
    'Compiled',
    'SalesPipelineSummaryWidget',
    'fa-solid fa-chart-column',
    'Sales',
    'home,dashboard,companion',
    '{"name":"SalesPipelineSummaryWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Deal Pipeline Summary","description":"SQL-aggregated open, weighted, commit, and won pipeline figures with open-book attention counts.","type":"widget","driverClass":"SalesPipelineSummaryWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}',
    FALSE,
    FALSE,
    FALSE,
    0,
    FALSE
)
ON CONFLICT ("ID") DO UPDATE SET
    "ApplicationID" = EXCLUDED."ApplicationID",
    "Name" = EXCLUDED."Name",
    "Namespace" = EXCLUDED."Namespace",
    "Version" = EXCLUDED."Version",
    "Title" = EXCLUDED."Title",
    "Description" = EXCLUDED."Description",
    "Type" = EXCLUDED."Type",
    "Status" = EXCLUDED."Status",
    "ApprovalStatus" = EXCLUDED."ApprovalStatus",
    "ExecutionMode" = EXCLUDED."ExecutionMode",
    "DriverClass" = EXCLUDED."DriverClass",
    "Icon" = EXCLUDED."Icon",
    "Category" = EXCLUDED."Category",
    "SupportedSurfaces" = EXCLUDED."SupportedSurfaces",
    "Specification" = EXCLUDED."Specification";

-- 2. Component: SalesMyOpenDealsWidget
INSERT INTO ${mjSchema}."Component" (
    "ID",
    "ApplicationID",
    "Name",
    "Namespace",
    "Version",
    "VersionSequence",
    "Title",
    "Description",
    "Type",
    "Status",
    "ApprovalStatus",
    "ExecutionMode",
    "DriverClass",
    "Icon",
    "Category",
    "SupportedSurfaces",
    "Specification",
    "HasCustomProps",
    "HasCustomEvents",
    "RequiresData",
    "DependencyCount",
    "HasRequiredCustomProps"
)
VALUES (
    'd7ce0c2d-70f7-4c53-8d1a-7f3c815dcbfb'::uuid,
    'd4f8a162-a001-4e71-b0a8-3f17c5e2d803'::uuid,
    'SalesMyOpenDealsWidget',
    'Sales/Widgets',
    '1.0.0',
    1,
    'My Open Deals',
    'Open deals owned by the current user with stage, account, stored amount, and expected close date.',
    'Widget',
    'Published',
    'Approved',
    'Compiled',
    'SalesMyOpenDealsWidget',
    'fa-solid fa-handshake',
    'Sales',
    'home,dashboard,companion',
    '{"name":"SalesMyOpenDealsWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"My Open Deals","description":"Open deals owned by the current user with stage, account, stored amount, and expected close date.","type":"widget","driverClass":"SalesMyOpenDealsWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}',
    FALSE,
    FALSE,
    FALSE,
    0,
    FALSE
)
ON CONFLICT ("ID") DO UPDATE SET
    "ApplicationID" = EXCLUDED."ApplicationID",
    "Name" = EXCLUDED."Name",
    "Namespace" = EXCLUDED."Namespace",
    "Version" = EXCLUDED."Version",
    "Title" = EXCLUDED."Title",
    "Description" = EXCLUDED."Description",
    "Type" = EXCLUDED."Type",
    "Status" = EXCLUDED."Status",
    "ApprovalStatus" = EXCLUDED."ApprovalStatus",
    "ExecutionMode" = EXCLUDED."ExecutionMode",
    "DriverClass" = EXCLUDED."DriverClass",
    "Icon" = EXCLUDED."Icon",
    "Category" = EXCLUDED."Category",
    "SupportedSurfaces" = EXCLUDED."SupportedSurfaces",
    "Specification" = EXCLUDED."Specification";

-- 3. Component: SalesRecentDealActivityWidget
INSERT INTO ${mjSchema}."Component" (
    "ID",
    "ApplicationID",
    "Name",
    "Namespace",
    "Version",
    "VersionSequence",
    "Title",
    "Description",
    "Type",
    "Status",
    "ApprovalStatus",
    "ExecutionMode",
    "DriverClass",
    "Icon",
    "Category",
    "SupportedSurfaces",
    "Specification",
    "HasCustomProps",
    "HasCustomEvents",
    "RequiresData",
    "DependencyCount",
    "HasRequiredCustomProps"
)
VALUES (
    '229684a7-5850-4f18-974d-4bd0f7a1c2b0'::uuid,
    'd4f8a162-a001-4e71-b0a8-3f17c5e2d803'::uuid,
    'SalesRecentDealActivityWidget',
    'Sales/Widgets',
    '1.0.0',
    1,
    'Recent Deal Activity',
    'Latest immutable stage and status transitions across deals with actor and dwell time.',
    'Widget',
    'Published',
    'Approved',
    'Compiled',
    'SalesRecentDealActivityWidget',
    'fa-solid fa-clock-rotate-left',
    'Sales',
    'home,dashboard,desktop-widget',
    '{"name":"SalesRecentDealActivityWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Recent Deal Activity","description":"Latest immutable stage and status transitions across deals with actor and dwell time.","type":"widget","driverClass":"SalesRecentDealActivityWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","desktop-widget"],"selfHeaded":false}',
    FALSE,
    FALSE,
    FALSE,
    0,
    FALSE
)
ON CONFLICT ("ID") DO UPDATE SET
    "ApplicationID" = EXCLUDED."ApplicationID",
    "Name" = EXCLUDED."Name",
    "Namespace" = EXCLUDED."Namespace",
    "Version" = EXCLUDED."Version",
    "Title" = EXCLUDED."Title",
    "Description" = EXCLUDED."Description",
    "Type" = EXCLUDED."Type",
    "Status" = EXCLUDED."Status",
    "ApprovalStatus" = EXCLUDED."ApprovalStatus",
    "ExecutionMode" = EXCLUDED."ExecutionMode",
    "DriverClass" = EXCLUDED."DriverClass",
    "Icon" = EXCLUDED."Icon",
    "Category" = EXCLUDED."Category",
    "SupportedSurfaces" = EXCLUDED."SupportedSurfaces",
    "Specification" = EXCLUDED."Specification";

-- 4. Component: SalesClosingSoonDealsWidget
INSERT INTO ${mjSchema}."Component" (
    "ID",
    "ApplicationID",
    "Name",
    "Namespace",
    "Version",
    "VersionSequence",
    "Title",
    "Description",
    "Type",
    "Status",
    "ApprovalStatus",
    "ExecutionMode",
    "DriverClass",
    "Icon",
    "Category",
    "SupportedSurfaces",
    "Specification",
    "HasCustomProps",
    "HasCustomEvents",
    "RequiresData",
    "DependencyCount",
    "HasRequiredCustomProps"
)
VALUES (
    '23ccc08c-369a-4aab-8c93-7fb7f0f1a4f9'::uuid,
    'd4f8a162-a001-4e71-b0a8-3f17c5e2d803'::uuid,
    'SalesClosingSoonDealsWidget',
    'Sales/Widgets',
    '1.0.0',
    1,
    'Closing Soon & At-Risk Deals',
    'Overdue and soon-closing forecastable deals with business-day countdowns and win-risk flags.',
    'Widget',
    'Published',
    'Approved',
    'Compiled',
    'SalesClosingSoonDealsWidget',
    'fa-solid fa-triangle-exclamation',
    'Sales',
    'home,dashboard,companion',
    '{"name":"SalesClosingSoonDealsWidget","namespace":"Sales/Widgets","version":"1.0.0","title":"Closing Soon & At-Risk Deals","description":"Overdue and soon-closing forecastable deals with business-day countdowns and win-risk flags.","type":"widget","driverClass":"SalesClosingSoonDealsWidget","defaultColSpan":6,"defaultRowSpan":2,"supportedSurfaces":["home","dashboard","companion"],"selfHeaded":false}',
    FALSE,
    FALSE,
    FALSE,
    0,
    FALSE
)
ON CONFLICT ("ID") DO UPDATE SET
    "ApplicationID" = EXCLUDED."ApplicationID",
    "Name" = EXCLUDED."Name",
    "Namespace" = EXCLUDED."Namespace",
    "Version" = EXCLUDED."Version",
    "Title" = EXCLUDED."Title",
    "Description" = EXCLUDED."Description",
    "Type" = EXCLUDED."Type",
    "Status" = EXCLUDED."Status",
    "ApprovalStatus" = EXCLUDED."ApprovalStatus",
    "ExecutionMode" = EXCLUDED."ExecutionMode",
    "DriverClass" = EXCLUDED."DriverClass",
    "Icon" = EXCLUDED."Icon",
    "Category" = EXCLUDED."Category",
    "SupportedSurfaces" = EXCLUDED."SupportedSurfaces",
    "Specification" = EXCLUDED."Specification";
