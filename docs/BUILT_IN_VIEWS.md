# BizApps Sales — Built-In Views Guide

BizApps Sales ships **5 Layer 2 built-in `MJ: User Views`** plus the **Deal Room 360 Entity-Bound Record Dashboard** (backed by 4 parameterized companion views) out of the box so revenue teams, sales managers, and executives have immediate pipeline boards, inline side-by-side Deal Room 360 analytics inside Grid Row Expansion, Master-Detail deal consoles, forecast heatmaps, revenue trends, and account portfolios without hand-configuring views first.

> **Platform Architecture & Governance:** See the MemberJunction [Built-In Views Architecture & Governance Guide (`guides/BUILT_IN_VIEWS_GUIDE.md`)](https://github.com/MemberJunction/MJ/blob/next/guides/BUILT_IN_VIEWS_GUIDE.md) for the 3-layer ownership model, security enforcement, and authoring rules.

---

## Built-In Views Catalog

Shipped declaratively in `metadata/user-views/.builtin-views.json` with 1:1 `UI`-role `View` grants in `metadata/resource-permissions/.builtin-views-permissions.json`:

| # | Entity | View Name | Modality | Interactive Features Enabled | Business Workflow | Stable View ID |
|---|---|---|---|---|---|---|
| 1 | `MJ_BizApps_Sales: Deals` | **Deals — Visual Pipeline Board** | `Kanban` | Stage columns (`Discovery` → `Lost`), `DealType` swimlanes, `Amount` sum rollups, `Probability` progress bars, `PredictedWinRiskBand` indicators, `ExpectedCloseDate`, plus full `GridState` | Run weekly pipeline reviews and spot stage bottlenecks across New, Upsell, and Renewal motions | `42FFA6CB-BE5C-4770-85DA-E22CD2C84670` |
| 2 | `MJ_BizApps_Sales: Deals` | **Deals — Master-Detail Deal Console** | `Grid` | Sticky `Amount`/`ARR`/`MRR` totals, status & risk badges, inline Master-Detail with **Deal Room 360** Record Dashboard, live `Deal Overview` & `Catalog Lines & Pricing` Form Contributions, plus `Buying Committee`, `Deal Team`, `Stage History` Timeline, and `Payment Schedule` | Inspect stage velocity, payment milestones, stakeholders, and deal economics end-to-end without leaving the deals grid | `99975CBB-F621-4F25-981D-7C7A161FCAB1` |
| 3 | `MJ_BizApps_Sales: Deals` | **Deals — Forecast & Stage Pivot Heatmap** | `Pivot` | Multi-level `ForecastCategoryType → PipelineStage × OwnerEmployee` heatmap (`cool-blue`, `dots`) with `Amount`, `ARR`, avg `Probability`, deal counts, subtotals, grand totals, and drill-down `GridState` | Evaluate rep-by-rep Commit, Best Case, and Pipeline coverage during forecast calls | `FAE33E54-B0A6-4C36-BBEC-B135741AF7B2` |
| 4 | `MJ_BizApps_Sales: Deals` | **Deals — Pipeline & Bookings Revenue Trend** | `Chart` | Dual-axis `combo` Bar (`Amount` sum) + Line (Deal Count) bucketed monthly by `ExpectedCloseDate` with click-to-drill-down `GridState` | Monitor expected close distribution across months and drill directly into peak periods | `7F08A617-FC51-48E9-93D6-DC232A4CF9E8` |
| 5 | `MJ_BizApps_Sales: Sales Accounts` | **Sales Accounts — Portfolio & Active Deals** | `Grid` | Active filter, sticky account count & avg fit score, `HealthStatus` badges, fit-score progress bars, and Master-Detail expansion (`Account Summary` + child `Deals`) | Review customer and prospect health by territory and tier while expanding active deals inline | `6E274063-1E39-435F-BEA5-97DDA9D80186` |

> **Companion App-Bound View:** BizApps Sales also continues to ship its existing `Sales: Pipeline` grid view (`A11DEA15-0001-4E71-B0A8-3F17C5E2D803`, `metadata/user-views/.sales-pipeline-view.json`) used by the Sales dashboard Inspect strip and All Deals rail.

---

## Entity-Bound Record Dashboards (Inline Row Expansion)

Shipped declaratively in `metadata/dashboards/.record-dashboards.json` alongside parameterized companion views in `metadata/user-views/.record-dashboard-views.json` and 1:1 `UI`-role grants in `metadata/resource-permissions/.record-dashboards-permissions.json`. Renders side-by-side in a 12-column Card Grid directly inside Grid Row Expansion (`type: 'dashboard'`) and supports full-screen popout via **Open Full Dashboard**:

| Record Dashboard | Bound Entity | Host Master-Detail View & Wiring | Side-by-Side Panels (2×2 Card Grid) | Stable Dashboard ID |
|---|---|---|---|---|
| **Deal Room 360 — Record Dashboard** | `MJ_BizApps_Sales: Deals` | Tab 1 of `Deals — Master-Detail Deal Console` (direct PK `@ID`) | **Stage Value & Velocity** (`Chart` Combo, `5C890DBE-6097-42E2-969A-2A8FBC84F9F4`), **Payment Milestones** (`Chart` Bar, `C37A7A09-2F8D-46EE-A93F-D8041CD36F9A`), **Buying Committee & Stakeholders** (`Grid` with Influence bars, `0B608DCE-9BC7-446E-A58D-49C486D7B31F`), **Stage Progression Timeline** (`Timeline` Feed, `2CA90E0D-5363-4497-9BFA-08A9672DA73D`) | `8EF21485-1BBB-49DD-BF67-21DC00B7C5F5` |

---

## Stable Deep Links

Bookmark or embed any built-in view directly in dashboards, playbooks, or notifications using its deterministic View ID:

- **Visual Pipeline Board:** `/app/data-explorer/Data?entity=MJ_BizApps_Sales%3A%20Deals&viewId=42FFA6CB-BE5C-4770-85DA-E22CD2C84670`
- **Master-Detail Deal Console:** `/app/data-explorer/Data?entity=MJ_BizApps_Sales%3A%20Deals&viewId=99975CBB-F621-4F25-981D-7C7A161FCAB1`
- **Forecast & Stage Pivot Heatmap:** `/app/data-explorer/Data?entity=MJ_BizApps_Sales%3A%20Deals&viewId=FAE33E54-B0A6-4C36-BBEC-B135741AF7B2`
- **Pipeline & Bookings Revenue Trend:** `/app/data-explorer/Data?entity=MJ_BizApps_Sales%3A%20Deals&viewId=7F08A617-FC51-48E9-93D6-DC232A4CF9E8`
- **Sales Accounts Portfolio & Active Deals:** `/app/data-explorer/Data?entity=MJ_BizApps_Sales%3A%20Sales%20Accounts&viewId=6E274063-1E39-435F-BEA5-97DDA9D80186`

---

## Security & Administrator Governance

All built-in views are owned by the platform `System` user (`not.set@nowhere.com`), shipped with `IsShared = true`, `IsDefault = false`, `ApprovalStatus = "Approved"`, and granted read-only `View` permission to the `UI` role. Every view enforces full **Entity Permissions**, **Row-Level Security (RLS)** (including company-scoped deal access), and **Field-Level Security (FLS)** for the active viewer.

Administrators (`User.Type = 'Owner'`) can manage built-in views directly in MJ Explorer:

1. **Turn Off Globally:** Open **Data Explorer → Configure View → Properties** and set **`IsShared = false`** to hide a built-in view for all non-owner users without deleting its record.
2. **Restrict to Specific Roles:** Open **Configure View → Sharing** (`MJ: Resource Permissions`), remove the `UI` role grant, and grant `View` only to designated sales roles.
3. **Customize via `Save As` (Recommended):** Open any built-in view and click **Save As** to create a team-owned copy with custom stages, filters, or columns that stays untouched across future BizApps Sales upgrades, then optionally unshare (`IsShared = false`) the original view.
