---
"@mj-biz-apps/sales-entities": minor
---

Regeneration-only `@memberjunction/cli@6.3.0-edge.4` CodeGen catch-up on `next` (no schema DDL changes):
- Captures verbatim `EntityUniqueKey`, `EntityIndex`, inherited IS-A fields (`SalesAccount.LinkedCompanyID`, `SalesContact.SupervisorPersonID` — both present in Common `v7.0.0`), `EntityFieldValue`, base view, FK index, `sp_refreshview`, and CRUD stored-procedure updates emitted by `6.3.0-edge.4` in `migrations/V202612171200__v7.2.x__MJ_6_3_Edge4_CodeGen_Regen.sql`, with its baked PostgreSQL counterpart in `migrations-pg/V202612171200__v7.2.x__MJ_6_3_Edge4_CodeGen_Regen.pg.sql` (generated via `mj migrate convert --split --bake-codegen`, zero hand-edited lines).
- Regenerates `packages/Server/src/generated/graphql-schemas/__mj_BizAppsSales.ts` (removes legacy per-entity `Run<E>View*` / `<E>(pk)` read operations and `Run<E>ViewResult` wrapper types dropped by `@memberjunction/codegen-lib@6.3.0-edge.4`; zero hand-written callers found in Common, Sales, Marketing, `aidp-next`, or `edge5-browser-host`).
- Regenerates entity/schema/remote-operation outputs and generated Angular form templates from the same CLI run, and appends an entity-scoped `spUpdateExistingEntityFieldsFromSchema` call for the 7 entities whose virtual view-joined columns became nullable (`AllowsNull` 0 → 1) after base-view regeneration (10 fields total; `generated/queries/` was not emitted because Sales has 0 approved reusable queries).
