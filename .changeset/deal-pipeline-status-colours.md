---
"@mj-biz-apps/sales-ng": minor
---

Style every Deal status in the All deals and Inspect grids from `DealStatusType` flags (`IsWon`, `IsLost`, `IsOpen`) instead of hardcoded status names.

- Add `DisplayState` Grid `conditionalFormatRules` and updated `GridState` column rules to `Sales: Pipeline` (`metadata/user-views/.sales-pipeline-view.json`) and its fallback in `deal-views.ts` so `mj-entity-data-grid` renders semantic status badges for all five seeded statuses: `Won` (`success`), `Lost` and `Abandoned` (`error`), `Open` (`info`), and `On Hold` (`warning`).
- Add `WithDealStatusRules` and `ViewTypeConfigsOf` and wire `MJSSalesSectionComponent` (`[ViewTypeConfigs]` on both `<mj-entity-viewer>` instances) to derive `DealStatusType` badge and column rules at runtime from live `DealStatusTypes` flags (`IsWon`, `IsLost`, `IsOpen`), so renamed or custom tenant statuses, quiet refreshes, fallback views, and existing databases predating `DisplayState` all render with the right semantic badge on both All deals and Inspect grids.
