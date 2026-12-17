---
"@mj-biz-apps/sales-core-entities-server": patch
---

Deleting an open deal with a draft order no longer hangs for 30 seconds and fails. The deal delete removes the deal row inside a transaction and then deletes the order, whose line deletes ask `DealLockOrderLineVeto`; the veto's read ran on another connection and, with READ_COMMITTED_SNAPSHOT off, waited on the deleted row until the request timed out (a 504 in the browser, a false "deleted by another user" banner, nothing deleted).

- While a deal deletes its own order, the line veto answers that order's line deletes without a read (`RunWhileDeletingDealOrder`, scoped to the delete's own async chain). The delete has already refused a closed or once-closed deal, so there is nothing for the veto to guard.
- `DealLockOrderLineVeto` and `DealNotWonConfirmVeto` read through the caller's provider when the Orders seam context carries one (`Provider`), so their reads join the caller's transaction. Without the field (current orders releases) they read on the default provider as before.
