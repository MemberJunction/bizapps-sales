---
'@mj-biz-apps/sales-entities': minor
'@mj-biz-apps/sales-ng': minor
---

Sales > Dashboard and Sales > Board load again for users who are not Owner or System on MJ 6.3 (#690). `Sales: Deal Roster`, `Sales: Dashboard Summary` and `Sales: Won Deals With Unconfirmed Orders` read today's business day from the scalar `fnBusinessDayOf(SYSDATETIMEOFFSET())` instead of the table function `fnBusinessToday()`, which MJ 6.3's saved-query relation gate refuses (MemberJunction/MJ#7624). The day is the same: `fnBusinessDayOf` reads its time zone from `fnBusinessToday`. A new unit test runs every saved query through MJ's own gate.

`Sales: Dashboard Summary` and `Sales: Stage Conversion and Dwell` read deals from the `vwDeals` view instead of the `Deal` table, so they keep working on a host that puts Deals under native row-level security (MJ refuses a saved query that reads a protected base table).

Two reads the Sales section made were refused by MJ 6.3's ExtraFilter screen for any user whose deals or order lines are row-filtered, which is every Sales User:

- "Stalled in stage" always showed 0, because the stage history read failed (the error was only logged). The history is now read in two steps: the open deals, then their stage events by ID.
- With a Product company picked, the list filter for All deals and the dashboard's deal lists was a subquery over Order Lines, which MJ refuses for these users. The matching deals now come from `Sales: Deal Roster` (the rule the figures use), and the lists filter Deals by their IDs, so each user still sees only the deals they may read.
