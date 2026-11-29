# BizApps Sales — More Cheese (ICF) Public Showcase Guide

This guide walks executives, solution architects, and developers through **BizApps Sales** using the public **International Cheese Federation (ICF)** showcase scenario — demonstrating how MemberJunction unifies multi-motion deal pipelines, live catalog pricing from **BizApps Orders**, contract handoffs to **BizApps Contracts**, and row-level-secure AI briefings via **Chief of Staff**.

---

## 1. Showcase Cast & Organizations

All showcase data uses 100% public `@morecheese.org` personas and organizations seeded idempotently via `pnpm run seed:showcase`.

### ICF Revenue Team (Selling Company: `International Cheese Federation HQ`)

| Persona | Email | Role | Access Profile |
| --- | --- | --- | --- |
| **Claire Dubois** | `claire.dubois@morecheese.org` | Managing Director | `Sales Admin` — full portfolio visibility, executive presenter |
| **Bianca Fonseca** | `bianca.fonseca@morecheese.org` | Director of Sponsorships & Revenue Ops | `Sales User` — pipeline & deal owner |
| **Marco Bellini** | `marco.bellini@morecheese.org` | Head of Standards & Technical Partnerships | `Sales User` — Solutions Engineer co-attribution (`20%`) |

### ICF Member & Sponsor Accounts (`SalesAccount` IS-A `Organization`)

| Account | Primary Contact | Territory | Tier | ICP Fit | Health |
| --- | --- | --- | --- | --- | --- |
| **Alpine Heritage Cheese Co-op** | Elena Rossi (Economic Buyer) | North America | Enterprise | 96 | Healthy |
| **Novacek Starter Cultures GmbH** | Lukas Novacek (Economic Buyer) | EMEA | Enterprise | 94 | Healthy |
| **Hokkaido Artisan Dairy Guild** | Kenji Sato (Champion) | APAC | Enterprise | 91 | Healthy |
| **Verhoeven & Daughters Creamery** | Pieter Verhoeven (Economic Buyer) | EMEA | Mid-Market | 88 | Healthy |
| **Vermont Cave Affineurs Collective** | Sophie Laurent (Champion) | North America | Mid-Market | 85 | Watch |
| **Womack Farmstead Dairy** | Caleb Womack (Economic Buyer) | North America | SMB | 82 | Healthy |

---

## 2. Dual-Motion Deal Portfolio (Honest Money in Action)

BizApps Sales ships with two distinct pipelines linked to `International Cheese Federation HQ`:

1. **`B2B` Pipeline (`RequiresDealLines = 1`)** — Every deal carries an embedded `MJ_BizApps_Orders: OrderHeader` whose lines resolve prices live from the `ICF-2026-STD` price list (`ProductPrice` + `PriceListAssignment`). `Deal.Amount` is automatically stamped and fingerprinted (`AmountIsComputed = 1`) by `DealEntityServer` — reps never hand-compute totals.
2. **`D2C` Pipeline (`RequiresDealLines = 0`)** — Direct bespoke sponsorships with no catalog SKUs carry an explicitly stated amount (`AmountIsComputed = 0`), illustrating how both motions coexist cleanly in one forecast.

| Deal # | Account | Pipeline / Stage | Forecast Category | Pricing Mode | Amount | Highlights |
| --- | --- | --- | --- | --- | ---: | --- |
| `DEAL-000001` | Alpine Heritage Cheese Co-op | `B2B` / **Signed** (100%) | Closed | Catalog-Computed | `$20,950` | Platinum Pavilion + Producer Membership + 6 Passes; 2-milestone payment schedule |
| `DEAL-000002` | Novacek Starter Cultures GmbH | `B2B` / **Negotiation** (75%) | Commit | Catalog-Computed | `$21,800` | Platinum Pavilion + Associate Membership + 8 Passes + 4 Lab Kits; `StandardAgreementModified = true` (Net 45 & lab signage redlines) |
| `DEAL-000003` | Hokkaido Artisan Dairy Guild | `B2B` / **Negotiation** (75%) | Commit | Catalog-Computed | `$20,600` | Asia-Pacific Pavilion Expansion + 10 Passes + 2 Lab Kits; 2-milestone payment schedule |
| `DEAL-000004` | Verhoeven & Daughters Creamery | `B2B` / **Proposal** (50%) | Best Case | Catalog-Computed | `$6,300` | Dual 10×10 Artisan Booths + 3 Sensory Lab Kits + 4 Passes |
| `DEAL-000005` | Vermont Cave Affineurs Collective | `B2B` / **Qualification** (25%) | Pipeline | Catalog-Computed | `$5,130` | Artisan Booth + 25 Raw-Milk Standards Compendiums + 6 Passes |
| `DEAL-000006` | Womack Farmstead Dairy | `B2B` / **Discovery** (10%) | Pipeline | Catalog-Computed | `$7,450` | Multi-site Heritage Creamery Sponsorship package |
| `DEAL-000007` | Alpine Heritage Cheese Co-op | `D2C` / **Evaluating** (60%) | Commit | Human-Stated | `$28,500` | Opening Night Keynote Tasting Salon Co-Host Grant |
| `DEAL-000008` | Hokkaido Artisan Dairy Guild | `B2B` / **Lost** (0%) | Closed | Catalog-Computed | `$2,100` | Mandatory `LossReason = Timing`; embedded order automatically moved to `Voided` |

**Q4 2026 Forecast Snapshot (`International Cheese Federation HQ`):**
- **Closed Won:** `$20,950`
- **Commit:** `$70,900` (`Novacek $21,800` + `Hokkaido $20,600` + `Alpine D2C $28,500`)
- **Best Case:** `$6,300` (`Verhoeven`)
- **Pipeline:** `$12,580` (`Vermont $5,130` + `Womack $7,450`)

---

## 3. Guided Functional Walkthrough

### Journey A — Executive Forecast & Pipeline Review
Open **`/app/sales`** (*Dashboard*) to review period-bounded KPIs and click any segment of the interactive Forecast stack bar (`Won`, `Commit`, `Best Case`, `Pipeline`) to drill directly into the matching deals.

![Sales Dashboard — Forecast Stack & KPI Tiles](./images/readme/01-sales-dashboard.png)

Switch to **`Board`** in the left rail for a stage-by-stage visual Kanban view with probability defaults, rotting-day thresholds, and stage totals.

![Pipeline Board — Stage-Weighted Kanban](./images/readme/02-pipeline-board.png)

### Journey B — Dual-Motion Roster & Deep Deal Composition
Click **`All deals`** to inspect every open, won, and lost opportunity in a single filterable grid.

![All Deals Roster](./images/readme/03-deals-roster.png)

Open **`DEAL-000002`** (*Novacek Cultures — FY2027 Platinum Sponsor & Associate Package*) to see how BizApps Sales unifies commercial composition:
- Embedded **Order Lines** priced dynamically from `ICF-2026-STD` (zero manual subtotal overrides).
- **Contract Variance** flag (`StandardAgreementModified = true`) alerting Legal and Finance before close-won.
- **Payment Schedule** (`$15,000` Q1 Mobilization + `$12,100` Pre-Congress Balance) synchronized automatically to Orders on close-won.
- **Deal Team** (`Claire Dubois 80% Owner`, `Marco Bellini 20% Sales Engineer`) and **Contact Roles** (`Lukas Novacek — Economic Buyer`).

![Deal Detail Workspace — Novacek Cultures](./images/readme/04-deal-workspace-form.png)

### Journey C — Shared Customer Graph (`IS-A` Accounts & Contacts)
Navigate to **`Accounts`** to view the 6 ICF Sales Accounts. Because `SalesAccount` inherits directly from `MJ_BizApps_Common: Organizations`, billing addresses, orders, contracts, and GL receivables all share the exact same organization UUID.

![Sales Accounts](./images/readme/05-sales-accounts.png)

### Journey D — Executive AI Briefings via Chief of Staff
Open **`/app/chat`** and ask Chief of Staff:

> *"Give me an executive Sales Pipeline and Forecast briefing for the International Cheese Federation (ICF) right now without asking follow-up questions. Summarize our Signed wins, Commit deals in Negotiation or Evaluating, Best Case and Pipeline deals, and our Q4 2026 forecast snapshot."*

Chief of Staff activates the **`Sales Pipeline & Deals`** skill, calls `Get Records` / `Get Record` through `RunView` as the signed-in user (*Claire Dubois*), and returns a grounded briefing with clickable record citations and zero database mutations.

![Chief of Staff AI Sales Copilot](./images/readme/06-chief-of-staff-sales-copilot.png)

#### Additional Executive Prompts to Try
- *"Which open ICF deals have negotiated standard-agreement modifications or contract variances that Legal needs to review before year-end?"*
- *"Compare our catalog-computed B2B pipeline versus stated-amount D2C sponsorships and list the payment schedule milestones for our Commit deals."*
- *"Which deals did we lose recently, what were the mandatory loss reasons, and confirm their embedded orders are voided?"*

---

## 4. Security, Row-Level Isolation & Integrity Model

- **Role-Based Access Control:** `Sales Admin` (*Claire Dubois*) holds administrative configuration rights (pipelines, settings, forecast snapshots), while `Sales User` (*Bianca Fonseca*, *Marco Bellini*) operates within scoped deal and account permissions.
- **Delegated Proposal Permissions:** `DealArtifactPermissionDelegate` enforces that any MJ Doc (`MJ: Artifacts`) linked via `Deal.ProposalArtifactID` inherits the exact `RunView` visibility boundary of its host `Deal` — zero cross-company or cross-user leakage.
- **Zero Raw SQL in AI Skills:** Both the `Sales Pipeline & Deals` skill metadata and `chief-of-staff-sales-skill.test.ts` assert that all read and write paths execute through `RunView` / bound MJ Actions, never raw SQL.
- **Close-Lock Enforcement:** Once a deal enters a stage whose `DealStatusType.LocksDeal = 1` (`Signed` or `Lost`), `DealEntityServer.Save()` refuses silent mutations; reopening requires `Sales.ReopenDeal` with an append-only audit reason.

---

## 5. Live Integration Verification Matrix

Run `pnpm run test:integration:live` against a live seeded `MJAPI` instance to reproduce the full verification matrix:

| Test ID | Scope | What It Proves |
| --- | --- | --- |
| `L1` | Domain Seed & Pricing | 8 ICF deals (`7 B2B` catalog-computed with `AmountIsComputed = 1`, `1 D2C` stated with `AmountIsComputed = 0`) and 6 Sales Accounts exist under `International Cheese Federation HQ` |
| `L2` | Relational Invariants | Payment schedule milestones (`8`), Deal Team attributions (`14`), mandatory Loss Reason on Lost deal, and Q4 2026 `ForecastSnapshot` integrity |
| `R1` | Multi-Persona GraphQL Auth | JWT auth verified for `Claire Dubois` (`Sales Admin`) and `Bianca Fonseca` (`Sales User`); unauthenticated requests rejected (`HTTP 401`) |
| `R2` | Live GraphQL Wire CRUD | Creates a live D2C Deal via `CreatemjBizAppsSalesDeal`, reads it back via `RunDynamicView`, and deletes it cleanly via `DeletemjBizAppsSalesDeal` (zero residue) |
| `AI1` | Live-LLM Chief of Staff | Executes `RunAIAgent` against Chief of Staff (`Sales Pipeline & Deals` skill), verifies grounded ICF pipeline facts (`Alpine Heritage`, `Novacek`, `Hokkaido`, Commit/Signed totals), and asserts **0 mutations** |

---

## 6. Reproducing Locally

```bash
# 1. Seed the ICF showcase world (100% idempotent)
pnpm run seed:showcase

# 2. Execute live GraphQL + AI integration tests
pnpm run test:integration:live

# 3. Refresh all 6 HiDPI screenshots (1440x900 @2x, 0 console errors)
pnpm run screenshots:refresh
```
