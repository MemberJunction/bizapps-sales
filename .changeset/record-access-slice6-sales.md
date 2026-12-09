---
"@mj-biz-apps/sales-core-entities-server": minor
"@mj-biz-apps/sales-entities": minor
"@mj-biz-apps/sales-server": minor
---

Implement Record Access Slice 6A for BizApps Sales: declare `MJ: Entity Access Policies` on Deals, Deal Team Members, Deal Payment Schedules, Deal Contact Roles, Deal Stage Events, Sales Accounts, Sales Contacts, and Forecast Snapshots; emit dual-DB (SQL Server + PostgreSQL) projection triggers, atomic backfill-before-flip (`RecordAccessModel = 'RecordGrant'`), and `Native / Native` RLS filters satisfying the Section 5.2 reporting-chain and deal-peer matrix; retire `DealArtifactPermissionDelegate`.
