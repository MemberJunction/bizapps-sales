---
"@mj-biz-apps/sales-server": patch
---

Add Axis 5 `BindMessageToOpenDealAction` (`Sales.BindMessageToOpenDeal`) registered via `LoadBizAppsSalesServer()` so MJ Inbox automatically surfaces 1-click (1–3 deals) or picker (>3 deals) actions to bind threads linked to People/Organizations to caller-readable open deals (`DealStatusType.IsOpen = 1`).
