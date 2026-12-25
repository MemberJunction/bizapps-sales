-- @mj-pg-provenance: split-bake v1 source=V202612071336__v6.36.x__Enable_SoftDelete_And_RecordMerge_SalesAccount_SalesContact.sql source-sha256=3a946598e7977c64053f3c1d1fd988f5353633e985fdd673f68e4b823c8a7941 mode=hand-authored
-- =============================================================================
-- PostgreSQL counterpart of V202612071336__v6.36.x__Enable_SoftDelete_And_RecordMerge_SalesAccount_SalesContact.sql
-- =============================================================================

CREATE SCHEMA IF NOT EXISTS "__mj_BizAppsSales";
SET search_path TO "__mj_BizAppsSales", public;
SET standard_conforming_strings = on;

ALTER TABLE "__mj_BizAppsSales"."SalesAccount"
    ADD COLUMN IF NOT EXISTS "__mj_DeletedAt" TIMESTAMPTZ NULL;

ALTER TABLE "__mj_BizAppsSales"."SalesContact"
    ADD COLUMN IF NOT EXISTS "__mj_DeletedAt" TIMESTAMPTZ NULL;

UPDATE "__mj"."Entity"
SET "DeleteType" = 'Soft',
    "AllowDeleteAPI" = TRUE,
    "AllowRecordMerge" = TRUE,
    "AllowDirectSQLDelete" = FALSE,
    "__mj_UpdatedAt" = NOW() AT TIME ZONE 'UTC'
WHERE "Name" IN (
    'MJ_BizApps_Sales: Sales Accounts',
    'MJ_BizApps_Sales: Sales Contacts'
);

INSERT INTO "__mj"."EntityField"
(
    "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description",
    "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue",
    "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "RelatedEntityID",
    "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI",
    "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey",
    "IsUnique", "RelatedEntityDisplayType", "IncludeInGeneratedForm"
)
SELECT
    'ac6e7b43-8052-4eb4-bd9c-3fa06b2c4d33'::uuid,
    '15a9b6f8-9566-4a37-8588-2d00e8f1cb9a'::uuid,
    COALESCE((SELECT MAX("Sequence") FROM "__mj"."EntityField" WHERE "EntityID" = '15a9b6f8-9566-4a37-8588-2d00e8f1cb9a'::uuid), 0) + 1,
    '__mj_DeletedAt', 'Deleted At',
    'Timestamp when this record was soft-deleted (NULL when active).',
    'timestamptz', 8, 0, 0, TRUE, NULL,
    FALSE, FALSE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', TRUE
WHERE NOT EXISTS (
    SELECT 1 FROM "__mj"."EntityField"
    WHERE "EntityID" = '15a9b6f8-9566-4a37-8588-2d00e8f1cb9a'::uuid AND "Name" = '__mj_DeletedAt'
);

INSERT INTO "__mj"."EntityField"
(
    "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description",
    "Type", "Length", "Precision", "Scale", "AllowsNull", "DefaultValue",
    "AutoIncrement", "AllowUpdateAPI", "IsVirtual", "RelatedEntityID",
    "RelatedEntityFieldName", "IsNameField", "IncludeInUserSearchAPI",
    "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView", "IsPrimaryKey",
    "IsUnique", "RelatedEntityDisplayType", "IncludeInGeneratedForm"
)
SELECT
    'bd7f8c54-9163-4fc5-cead-40b17c3d5e44'::uuid,
    '530174b2-654e-4e14-bf28-3ef29ac9833d'::uuid,
    COALESCE((SELECT MAX("Sequence") FROM "__mj"."EntityField" WHERE "EntityID" = '530174b2-654e-4e14-bf28-3ef29ac9833d'::uuid), 0) + 1,
    '__mj_DeletedAt', 'Deleted At',
    'Timestamp when this record was soft-deleted (NULL when active).',
    'timestamptz', 8, 0, 0, TRUE, NULL,
    FALSE, FALSE, FALSE, NULL, NULL, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 'Search', TRUE
WHERE NOT EXISTS (
    SELECT 1 FROM "__mj"."EntityField"
    WHERE "EntityID" = '530174b2-654e-4e14-bf28-3ef29ac9833d'::uuid AND "Name" = '__mj_DeletedAt'
);

WITH ordered AS (
    SELECT
        "ID",
        ROW_NUMBER() OVER (
            PARTITION BY "EntityID"
            ORDER BY CASE WHEN "IsVirtual" = FALSE THEN 0 ELSE 1 END, "Sequence", "Name"
        ) AS new_seq
    FROM "__mj"."EntityField"
    WHERE "EntityID" IN (
        '15a9b6f8-9566-4a37-8588-2d00e8f1cb9a'::uuid,
        '530174b2-654e-4e14-bf28-3ef29ac9833d'::uuid
    )
)
UPDATE "__mj"."EntityField" ef
SET "Sequence" = o.new_seq
FROM ordered o
WHERE ef."ID" = o."ID"
  AND ef."Sequence" <> o.new_seq;
