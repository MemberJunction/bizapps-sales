---
"@mj-biz-apps/sales-entities": patch
---

Enforce lowercase/unquoted PostgreSQL schema casing across `migrations-pg/` and `scripts/*.pg.sql`, and unquote `"__mj_BizAppsSales"` schema references in `scripts/seed-sales-deals.pg.sql` so PostgreSQL installs do not fail with `relation "__mj_BizAppsSales.<Table>" does not exist` (#647).
