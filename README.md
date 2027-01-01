# BizApps Sales — Deal Pipeline, Honest Pricing & Quote-to-Cash Engine

[![MemberJunction](https://img.shields.io/badge/Built%20on-MemberJunction%206.3-1f6feb?style=flat-square)](https://memberjunction.org)
[![Quote-to-Cash](https://img.shields.io/badge/Suite-BizApps%20Revenue%20Stack-0f8a5f?style=flat-square)](docs/SHOWCASE_GUIDE.md)
[![AI Ready](https://img.shields.io/badge/AI-Chief%20of%20Staff%20Enabled-6f42c1?style=flat-square)](#ai-native-pipeline-intelligence)

**BizApps Sales** is an enterprise-grade deal pipeline, forecasting, and quote-to-cash application built natively on **MemberJunction**. Unlike standalone CRMs where reps hand-type disconnected numbers that drift from billing and legal reality, BizApps Sales embeds live **BizApps Orders** catalog pricing right inside every B2B deal, enforces policy-driven stage transitions, hands signed agreements seamlessly into **BizApps Contracts** and **BizApps Orders**, and equips executives with a row-level-secure **Chief of Staff AI Sales Copilot**.

> **Explore the complete interactive walkthrough:** Read the public **[More Cheese (ICF) Showcase Guide (`docs/SHOWCASE_GUIDE.md`)](docs/SHOWCASE_GUIDE.md)** for full executive journeys, persona security tests, AI copilot prompts, and verification matrices.

![BizApps Sales Dashboard — International Cheese Federation Pipeline & Forecast](docs/images/readme/01-sales-dashboard.png)

---

## Why BizApps Sales?

| Traditional CRM Problem | How BizApps Sales Solves It |
| --- | --- |
| Reps hand-type deal amounts that diverge from catalog pricing and finance invoices | **Honest Money by Design:** B2B pipelines (`RequiresDealLines = 1`) embed a real `OrderHeader` so `Deal.Amount` is a fingerprinted cache computed strictly by `bizapps-orders`'s pricing engine (`AmountIsComputed = 1`). Simple D2C motions (`RequiresDealLines = 0`) explicitly allow human-stated totals (`AmountIsComputed = 0`). |
| Stage names hard-coded in business logic break when teams customize funnels | **Vocabulary-Driven State Machine:** Code reads `DealStatusType.IsWon` / `IsClosed` / `LocksDeal` and `PipelineStage.OrderStatusOnEntry` — rename `"Signed"` to `"Papered"` and every forecast rollup, close-lock, and order transition keeps working. |
| Deals drop off a cliff after Closed-Won between Sales, Legal, and Finance | **Policy-Driven Quote-to-Cash Handoff:** `Pipeline.CloseWonPolicy` routes subscription lines to `bizapps-contracts`, moves orders to `Quoted` for finance confirmation (never silently booking GL entries), syncs `DealPaymentSchedule` milestones, and raises close-won follow-up tasks. |
| Executive AI assistants hallucinate pipeline numbers or leak cross-company deals | **RLS-Enforced Chief of Staff Skill:** The `Sales Pipeline & Deals` skill binds `RunView`-backed `Get Records` / `Get Record` actions so every AI answer respects caller permissions and cites live records with zero raw SQL. |

---

## Visual Feature Tour (International Cheese Federation Showcase)

All screenshots below are captured at HiDPI (`1440×900 @2x`) against a live seeded **International Cheese Federation (ICF)** sponsorship and dairy pavilion pipeline logged in as *Claire Dubois* (`claire.dubois@morecheese.org`).

### 1. Executive Sales Dashboard & Interactive Forecast Stack
Track period-bounded KPIs (Won, Commit, Best Case, Pipeline, Win Rate) and click any forecast bar segment or tile to inspect the exact underlying deals without leaving the dashboard.

![Sales Dashboard — Forecast Stack & KPI Tiles](docs/images/readme/01-sales-dashboard.png)

### 2. Visual Stage-Weighted Pipeline Board
Manage deals across customizable B2B stages (`Discovery` → `Qualification` → `Proposal` → `Negotiation` → `Signed` → `Lost`) with probability defaults, rotting-day alerts, and instant stage progression.

![Pipeline Board — Stage-Weighted ICF Kanban](docs/images/readme/02-pipeline-board.png)

### 3. Unified Deals Roster (Dual-Motion B2B + D2C)
Filter and sort every open, won, and lost opportunity side-by-side — clearly distinguishing catalog-computed B2B pavilion packages from stated-amount D2C sponsorship grants.

![All Deals Roster — B2B Catalog-Priced & D2C Stated Deals](docs/images/readme/03-deals-roster.png)

### 4. Deep Deal Workspace: Embedded Order Lines, Payment Schedules & Deal Team
Open any deal (such as `DEAL-000002`, *Novacek Cultures FY2027 Platinum Sponsor*) to manage live catalog lines priced by `bizapps-orders`, negotiated contract variances, multi-milestone payment schedules, buying-role contacts, and split-attribution deal teams.

![Deal Detail Workspace — Catalog Lines, Payment Schedule & Team](docs/images/readme/04-deal-workspace-form.png)

### 5. Sales Accounts & Contacts (`IS-A` Shared CRM Foundation)
`SalesAccount` extends `MJ_BizApps_Common: Organizations` and `SalesContact` extends `MJ_BizApps_Common: People` via MemberJunction `IS-A` inheritance — zero duplicate customer tables across Sales, Orders, Contracts, and Accounting.

![Sales Accounts — ICF Member Creameries, Guilds & Suppliers](docs/images/readme/05-sales-accounts.png)

### 6. AI-Native Pipeline Intelligence (Chief of Staff Copilot) {#ai-native-pipeline-intelligence}
Ask **Chief of Staff** in natural language for a real-time executive briefing across Signed wins, Commit negotiations, Best Case/Pipeline coverage, and Q4 forecast snapshots — grounded strictly in live `RunView` reads with clickable record citations and zero unintended mutations.

![Chief of Staff AI Sales Copilot — Grounded Pipeline Briefing](docs/images/readme/06-chief-of-staff-sales-copilot.png)

---

## Architecture

```mermaid
flowchart LR
    UI["MJExplorer Angular UI (@mj-biz-apps/sales-ng)"]
    GQL["MJAPI GraphQL + RLS Enforcement"]
    SV["Sales Core Server (@mj-biz-apps/sales-core-entities-server)"]
    ORD["BizApps Orders Pricing & OrderHeader"]
    CON["BizApps Contracts Execution & Renewals"]
    COM["BizApps Common Organizations, People & Activities"]
    COS["Chief of Staff AI Skill (Sales Pipeline & Deals)"]

    UI --> GQL
    COS --> GQL
    GQL --> SV
    SV -->|"Embedded Order Lines & Pricing"| ORD
    SV -->|"Close-Won Contract Handoff"| CON
    SV -->|"IS-A Accounts & Contacts"| COM
```

### Package Layout

| Package | Role |
| --- | --- |
| `@mj-biz-apps/sales-entities` | Generated entity classes, Zod schemas, discount conversion, and `SalesEngineBase` reference cache |
| `@mj-biz-apps/sales-core-entities-server` | Server-side `DealEntityServer`, `CloseDealOperation`, `CloseWonTaskService`, `DealArtifactPermissionDelegate`, and Chief of Staff skill verification |
| `@mj-biz-apps/sales-actions` | MemberJunction AI/workflow Actions (deal creation, stage progression, activity logging, forecast capture) |
| `@mj-biz-apps/sales-server` | Server bootstrap (`LoadBizAppsSalesServer`) registering all custom entity subclasses and actions |
| `@mj-biz-apps/sales-ng` | Explorer UI (`SalesDealsSectionResource`, Dashboard, Pipeline Board, Roster, Custom Deal Form & Panels) |
| `@mj-biz-apps/sales-integration-tests` | Automated domain invariant and cross-app seam test suites |

---

## Quickstart & Verification

### 1. Build & Unit Tests
```bash
pnpm install
pnpm run build
pnpm run test:unit
```

### 2. Seed the Public More Cheese (ICF) Showcase World
Idempotently seeds `International Cheese Federation HQ`, employees (*Claire Dubois*, *Bianca Fonseca*, *Marco Bellini*), active `B2B` & `D2C` pipeline bindings, 6 ICF Sales Accounts & Contacts, 8 dual-motion deals with live `bizapps-orders` catalog pricing, payment schedules, deal teams, and a Q4 2026 Forecast Snapshot:
```bash
pnpm run seed:showcase
```

### 3. Run the Live GraphQL, Auth & AI Integration Suite
Verifies live dual-motion pricing invariants (`L1`–`L2`), multi-persona JWT GraphQL auth (`R1`), real wire CRUD (`R2`), and live-LLM Chief of Staff grounding with zero mutations (`AI1`):
```bash
pnpm run test:integration:live
```

### 4. Refresh Marketing Screenshots
Re-captures all 6 HiDPI (`1440×900 @2x`) screenshots with automatic 0-console-error assertions and `< 500 KB` PNG optimization:
```bash
pnpm run screenshots:refresh
```
See [`docs/README_SCREENSHOTS_PLAYBOOK.md`](docs/README_SCREENSHOTS_PLAYBOOK.md) and [`.claude/skills/refresh-readme-screenshots/SKILL.md`](.claude/skills/refresh-readme-screenshots/SKILL.md) for the full capture workflow.

---

## Documentation Index

- **[Built-In Views Guide](docs/BUILT_IN_VIEWS.md)** — Flagship Layer 2 pipeline, forecasting, Master-Detail deal console, and account views with stable deep links and governance controls.
- **[Notifications Guide](docs/NOTIFICATIONS.md)** — Unified Inbox notification types (`Sales: Lapsed Close-Date Digest`, `Sales: Deal Assigned / Closed`, `Sales: Won Deal Missing Order`), internal MJ digest bridge vs. external email fallback, deduplication rules, and Explorer verification.
- **[Public More Cheese (ICF) Showcase Guide](docs/SHOWCASE_GUIDE.md)** — End-to-end functional walkthrough, executive journeys, AI prompts, and live test matrix.
- **[README Screenshots Playbook](docs/README_SCREENSHOTS_PLAYBOOK.md)** — Shot manifest, Playwright capture parameters, and visual QA standards.
- **[Agent Development Guide](CLAUDE.md)** — Engineering conventions, honest-money rules, and verification gates.
