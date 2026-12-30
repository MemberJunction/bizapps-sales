---
"@mj-biz-apps/sales-ng": minor
---

Style every Deal status in the All deals and Inspect grids from `DealStatusType` flags (`IsWon`, `IsLost`, `IsOpen`) instead of hardcoded status names.

- Add `DisplayState` Grid `conditionalFormatRules` and updated `GridState` column rules to `Sales: Pipeline` (`metadata/user-views/.sales-pipeline-view.json`) and its fallback in `deal-views.ts` so `mj-entity-data-grid` renders semantic status badges for all five seeded statuses: `Won` (`success`), `Lost` and `Abandoned` (`error`), `Open` (`info`), and `On Hold` (`warning`).
- Add `WithDealStatusRules`, `ViewTypeConfigsOf`, `ViewTypeConfigsKey`, and `MergeLiveViewTypeConfigs`, and wire `MJSSalesSectionComponent` (`[ViewTypeConfigs]` on both `<mj-entity-viewer>` instances) to derive `DealStatusType` badge and column rules at runtime from live `DealStatusTypes` flags (`IsWon`, `IsLost`, `IsOpen`) while keeping `[ViewTypeConfigs]` references stable across filter/slice/save refreshes and merging status-rule updates into each mounted viewer's live config so in-session grid customizations (`showTotalsFooter`, custom conditional formatting rules, column pins) are preserved.
