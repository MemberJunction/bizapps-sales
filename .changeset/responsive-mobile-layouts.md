---
"@mj-biz-apps/sales-ng": patch
---

Improve mobile responsive layouts across BizApps Sales Angular components (`390×844` and narrow viewports) while preserving desktop layouts and pure `--mj-*` semantic tokens:
- Wrap deal line cards cleanly into two rows on narrow viewports so product titles/descriptions no longer overlap quantity or overflow past the card edge.
- Wrap the Deal Payment Schedule table in a horizontal scroll container (`.mjs-deal-schedule-wrap`), add `minmax(0, 1fr)` / mobile typography sizing to the Deal Overview KPI strip and facts grid, and wrap Close Deal radio/action rows.
- Reset `.mjs-le__row > .mjs-le__field` flex-basis under `480px` in the Deal Line Editor modal so stacked fields no longer stretch to 180px each, and allow footer confirmation controls and label rows to wrap cleanly.
- Wrap Promote Party Dialog footer actions and status note so narrow viewports do not crush footer copy, and allow long party names/details to break cleanly.
- Add narrow-viewport wrapping, `min-width: 0` guards, and mobile spacing adjustments to Deal Hero, Deal Proposal Preview, Deal Activity Timeline, Account Contacts link form, Sales Dashboard/Filter Bar, Deal Board, and Sales Settings.
