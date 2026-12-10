---
"@mj-biz-apps/sales-ng": minor
"@mj-biz-apps/sales-core-entities-server": minor
"@mj-biz-apps/sales-entities": minor
---

A deal's payment schedule is its order's schedule (bc-aidp-next-golive#507).

- **Deal form.** The Payment schedule section shows the order's installments (number, due date, amount, status, invoice) and edits them in the orders app's payment schedule editor, where an installment can also be tied to specific lines and given its own invoice text. The grid over the deal's own schedule table is gone. When the installments do not add up to the order, the section says by how much and that the deal cannot be closed as won until they match.
- **No more copy.** The deal's schedule rows are no longer sent to the order at Close Won, on a save of a won deal, or when a single row is saved. `SendDealScheduleToOrder`, `ToOrderRow`, `ReadOutcome`, `KeptOnDealNote`, `WonDealOrderID` and `StatusIsWon` are removed from `@mj-biz-apps/sales-core-entities-server`. The `Deal Payment Schedules` table and entity stay, unused, so existing rows remain readable.
- **Close Won** refuses a deal whose order has installments that do not add up to the order, or an installment that is incomplete or whose lines do not add up to it. An order with no installments closes as before.
- **Dates and money on the deal record** follow the order form: dates read MM/DD/YYYY (header, Overview, next step, line cards, line editor, proposal, activity timeline), and Amount, MRR, ARR and a line's dollar discount are typed into boxes that show and accept `$12,500.00`. Discount refusals print dollar amounts.
- **Line note.** A line's Description is labelled Internal note, as on the order form, and its help says it is not printed on the invoice.
- Requires bizapps-orders 5.56.0 or later (`mj-app.json` and the `@mj-biz-apps/orders-*` peer ranges).
- The Chief of Staff skill template points at the order's schedule rows.
