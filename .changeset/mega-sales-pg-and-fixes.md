---
"@mj-biz-apps/sales-core-entities-server": minor
"@mj-biz-apps/sales-ng": patch
---

- Add PostgreSQL `MJ: Query SQLs` variants for all 23 Sales saved queries under `metadata/queries/SQL/pg/` (#352).
- Make `SequenceService.getNextDealNumber` and `DealEntityServer.refreshAmountFromOrder` dialect-aware for PostgreSQL (#378).
- Surface `OwnerStampWarnings` on `DealEntityServer.LatestResult.Message` after committed saves and in `Sales.CloseDeal`/`Sales.ReopenDeal` issues (#410).
- Clear stale displayed unit price/total on product change in `MJSDealLineEditorComponent` while keeping `UnitPrice` clean so Orders re-prices the new product (#407).
