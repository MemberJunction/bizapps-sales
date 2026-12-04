---
name: refresh-readme-screenshots
description: Deterministically re-seed the public More Cheese (International Cheese Federation / ICF) showcase dataset, verify live Sales GraphQL and AI Chief of Staff integration tests, and refresh all 6 HiDPI marketing screenshots for README.md and docs/SHOWCASE_GUIDE.md with 0 console errors.
---

# Refresh BizApps Sales README Screenshots

Use this skill whenever the BizApps Sales UI, Deal Workspace, Pipeline Board, Dashboard, or Chief of Staff `Sales Pipeline & Deals` skill changes and marketing screenshots in `docs/images/readme/` need to be refreshed.

## Prerequisites

- Local SQL Server with `bizapps-common`, `bizapps-accounting`, `bizapps-orders`, and `bizapps-sales` migrations + metadata applied.
- Running `MJAPI` (default `http://localhost:4136`) and `MJExplorer` (default `http://localhost:4208`) configured with public presenter auto-login `MJ_DEV_AUTH_DEFAULT_EMAIL=claire.dubois@morecheese.org` (*Claire Dubois*, Managing Director, International Cheese Federation).
- `playwright-cli` available on `PATH` or under `~/.nvm/versions/node/*/bin/playwright-cli`.

## Step-by-Step Procedure

1. **Seed the idempotent More Cheese (ICF) Sales world** (safe to run repeatedly):
   ```bash
   pnpm run seed:showcase
   ```
   Verifies 6 ICF Sales Accounts, 6 Sales Contacts, active B2B/D2C pipeline bindings for `International Cheese Federation HQ`, 8 deals across both B2B catalog-computed and D2C stated motions, payment schedules, deal teams, and the Q4 2026 Forecast Snapshot.

2. **Run the live GraphQL + AI integration suite** before capturing:
   ```bash
   pnpm run test:integration:live
   ```
   Confirm **5/5 PASS** (`L1`, `L2`, `R1`, `R2`, `AI1`).

3. **Capture all 6 HiDPI (`1440×900 @2x`) screenshots**:
   ```bash
   pnpm run screenshots:refresh
   ```
   Optional flags:
   - `--url http://localhost:4208` — override Explorer base URL
   - `--only 1,2,4` — re-capture specific shot numbers
   - `--skip-chat` — skip the live-LLM Chief of Staff capture (`06`)

4. **Visual Quality Assurance (mandatory)**:
   Open and inspect **every PNG** in `docs/images/readme/` (`01` through `06`) and confirm:
   - Presenter avatar & workspace belong strictly to `@morecheese.org` personas (Claire Dubois / International Cheese Federation).
   - Zero `"undefined"`, raw UUIDs, float precision leaks, clipped headers, empty tables/boards, or console errors.
   - Every optimized PNG is `< 500 KB`.

5. **Public Cleanliness Verification**:
   Verify every persona email in `README.md`, `docs/`, `scripts/`, `.claude/`, `.agents/`, and `test-harnesses/` uses `@morecheese.org` or `.example` domains only with zero private/internal references.

See [`docs/README_SCREENSHOTS_PLAYBOOK.md`](../../../docs/README_SCREENSHOTS_PLAYBOOK.md) for the full 6-shot manifest and troubleshooting notes.
