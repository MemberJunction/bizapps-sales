---
"@mj-biz-apps/sales-entities": patch
---

Move `@mj-biz-apps/sales-actions` from `packages.shared` to `packages.server` in `mj-app.json`. Because it imports `@memberjunction/actions` and depends on `@mj-biz-apps/sales-core-entities-server` (server-only), listing it under `shared` caused MJExplorer's browser build to pull in server-only dependencies.
