-- @mj-pg-provenance: split-bake v1 source=V202612231220__v7.2.x__SalesAccountDocument_RecordGrant.sql source-sha256=4f2c23d000bad822d6e49928a6295819680c22fa296bab1cc72504298558da98 mode=baked
-- ============================================================================
-- MemberJunction PostgreSQL Migration — V202612231220__v7.2.x__SalesAccountDocument_RecordGrant.sql
-- Split-and-regenerate with INLINE NATIVE CodeGen baking: hand-written DDL transpiled
-- (AST dialect), metadata DML inline, and CodeGen objects (views/sprocs/triggers/grants)
-- baked natively from `mj codegen`. Applies standalone via `mj migrate` — no deploy codegen.
-- ============================================================================

-- None required: UUID defaults use the built-in gen_random_uuid() (PostgreSQL 13+).
CREATE SCHEMA IF NOT EXISTS __mj_bizappssales;
SET search_path TO __mj_bizappssales, public;
SET standard_conforming_strings = on;

/* ============================================================================= */
/* Migration: V202612171220__v7.2.x__SalesAccountDocument_RecordGrant.sql */
/* Description: Flip MJ_BizApps_Sales: Sales Account Documents to RecordGrant */
/*              by entity ID (inherits from SalesAccount via ParentInherit). */
/* ============================================================================= */
UPDATE __mj."Entity" SET "RecordAccessModel" = 'RecordGrant'
WHERE
  "ID" = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9';
