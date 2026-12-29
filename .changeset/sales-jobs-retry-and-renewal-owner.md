---
"@mj-biz-apps/sales-core-entities-server": patch
---

Retry transient SQL timeouts/deadlocks and paginate reads past 1000 rows in the Relink Won Deal Orders job (#703), retry transient SQL errors and surface `RunQuery` error details in the Forecast Snapshot job (#702), and default a renewal deal's owner from the original deal's owner before falling back to creator or account owner (#598).
