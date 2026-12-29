---
"@mj-biz-apps/sales-core-entities-server": patch
---

Closing a deal as Won no longer stalls for 30 seconds and returns a GraphQL 504. Inside `Sales.CloseDeal`'s transaction, `LinkOrderToContract` checked for an existing `ContractOrder` using a bare `new RunView()` on the global provider's connection pool; because `vwContractOrders` inner-joins `Contract` and `OrderHeader` — both holding uncommitted X-locks from the same transaction — SQL Server (with READ_COMMITTED_SNAPSHOT off) blocked until the request timed out.

- `LinkOrderToContract` and `LiveContractsSeam.resolveContractType` now pass the caller's transaction provider to `new RunView(provider)`.
- `CloseWonTaskService.resolveTaskType` and `CloseWonTaskService.assigneeExists` also pass the injected provider so every `RunView` inside `Sales.CloseDeal`'s transaction stays on its connection.
