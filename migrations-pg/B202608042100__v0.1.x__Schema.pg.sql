-- @mj-pg-provenance: split-bake v1 source=B202608042100__v0.1.x__Schema.sql source-sha256=21fc79cb3599313753a8f37c870ff37d92b66018940e05860a85ac4e1871d7dd mode=baked
-- =============================================================================
--  BizApps Sales — schema creation and CodeGen schema registration (PostgreSQL).
--  Counterpart of B202608042100__v0.1.x__Schema.sql.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. SCHEMA (unquoted so PostgreSQL folds to lowercase __mj_bizappssales)
CREATE SCHEMA IF NOT EXISTS __mj_BizAppsSales;
SET search_path TO __mj_BizAppsSales, public;
SET standard_conforming_strings = on;

-- 2. SCHEMA INFO — entity-name prefix for CodeGen (matches folded PG schema name)
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM "__mj"."SchemaInfo" WHERE "SchemaName" = '__mj_bizappssales') THEN
    INSERT INTO "__mj"."SchemaInfo"
    (
      "ID",
      "SchemaName",
      "CanonicalSchemaName",
      "EntityIDMin",
      "EntityIDMax",
      "Comments",
      "Description",
      "EntityNamePrefix",
      "EntityNameSuffix"
    )
    VALUES
    (
      'D4F1C86B-3A57-4E09-B21D-7C5E8F0A9B43',
      '__mj_bizappssales',
      '__mj_BizAppsSales',
      1,
      1000000,
      NULL,
      'MemberJunction: BizApps Sales — deal pipeline management',
      'MJ_BizApps_Sales: ',
      NULL
    );
  ELSE
    UPDATE "__mj"."SchemaInfo"
    SET "CanonicalSchemaName" = '__mj_BizAppsSales'
    WHERE "SchemaName" = '__mj_bizappssales'
      AND "CanonicalSchemaName" IS DISTINCT FROM '__mj_BizAppsSales';
  END IF;
END $$;
