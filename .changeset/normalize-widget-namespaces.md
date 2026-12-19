---
"@mj-biz-apps/sales-ng": patch
---

Normalize the Sales widget `Namespace` from `BizApps/Sales` to `Sales/Widgets` across `metadata/applications/.bizapps-sales-application.json` (both `fields.Namespace` and `Specification.namespace` for all 4 widgets) and `SALES_WIDGET_NAMESPACE` in `packages/Angular/src/lib/widgets/sales-widget-helpers.ts` to match the `<App>/Widgets` BizApps convention.
