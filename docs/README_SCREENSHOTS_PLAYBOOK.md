# BizApps Sales — README & Showcase Screenshot Playbook

This playbook documents the repeatable pipeline used to seed the public **More Cheese (International Cheese Federation / ICF)** showcase dataset and capture all **6 HiDPI (`1440×900 @2x`) marketing screenshots** for [`README.md`](../README.md) and [`docs/SHOWCASE_GUIDE.md`](./SHOWCASE_GUIDE.md).

## Shot Manifest

| # | Filename | Route / Surface | What It Demonstrates |
| --- | --- | --- | --- |
| 01 | `docs/images/readme/01-sales-dashboard.png` | `/app/sales` (`Dashboard`) | Executive KPI tiles, interactive Forecast stack bar (Won / Commit / Best Case / Pipeline), period/pipeline filters, and live deal inspection |
| 02 | `docs/images/readme/02-pipeline-board.png` | `/app/sales` → `Board` | Visual B2B stage Kanban (`Discovery` → `Qualification` → `Proposal` → `Negotiation` → `Signed` → `Lost`) with probability-weighted totals |
| 03 | `docs/images/readme/03-deals-roster.png` | `/app/sales` → `All deals` | Full deal register across both B2B catalog-computed deals (`AmountIsComputed = 1`) and D2C stated-amount deals (`AmountIsComputed = 0`) |
| 04 | `docs/images/readme/04-deal-workspace-form.png` | Open `DEAL-000002` (*Novacek Cultures*) | Unified Deal Detail form with embedded catalog-priced Order lines, negotiated variance flags, milestone payment schedule, and Deal Team attribution |
| 05 | `docs/images/readme/05-sales-accounts.png` | `/app/sales` → `Accounts` | ICF Sales Accounts (`IS-A Organizations`) showing territory, tier, ICP fit score, and customer health status |
| 06 | `docs/images/readme/06-chief-of-staff-sales-copilot.png` | `/app/chat` (`Chief of Staff`) | Grounded live-LLM executive Sales Pipeline & Forecast briefing via the `Sales Pipeline & Deals` skill with clickable cited records |

## Quick Commands

```bash
# 1. Seed (or idempotently re-seed) the ICF showcase world
pnpm run seed:showcase

# 2. Verify live GraphQL, multi-persona auth, CRUD, and AI grounding
pnpm run test:integration:live

# 3. Capture all 6 HiDPI PNGs with 0 console errors (< 500 KB each)
pnpm run screenshots:refresh

# Re-capture a single shot after a UI tweak (e.g. shot 2 and 4)
pnpm run screenshots:refresh -- --only 2,4
```

## Quality Gates

- **Viewport & DPR:** `1440×900`, `deviceScaleFactor: 2` (`scale: 'device'`), compressed to `< 500 KB` per PNG.
- **Console Hygiene:** Every shot asserts **0 browser console errors** via `playwright-cli console error`.
- **Public-Safe Data Only:** Logged in as *Claire Dubois* (`claire.dubois@morecheese.org`), Managing Director of the International Cheese Federation. Every organization, contact, and deal uses public `@morecheese.org` showcase personas.
- **Honest Money:** B2B deal totals are computed exclusively by `bizapps-orders`'s catalog pricing engine (`ProductPrice` + `PriceListAssignment`); D2C deal totals remain explicitly human-stated (`AmountIsComputed = 0`).
