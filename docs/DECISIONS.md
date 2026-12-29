# Decisions — bizapps-sales

App-specific rulings, recorded where the code they govern lives. The cross-app strategy and the
`L-1…L-21` decision log stay in Blue Cypress's private `new-products` repository; the app's own design
source of truth is `plans/bizapps-sales-master.md` (currently on the `an-master-plan` branch — see D7).

Each entry records **what was decided, by whom, and why**. The *why* matters more than the *what*: a
decision without its reasoning gets re-litigated by the next person, or silently reversed by someone who
assumes it was an accident.

**IDs.** This file holds `D1`–`D7` (the S1 rulings, no hyphen), `I1`–`I10`, and the prefixed series
`D-OS`, `D-RRC`, `D-CF`, `D-BD`, `D-UX`, `D-DL`, `D-FY`, `D-ST`, `D-SE` and `D-PR`. `D-3`, `D-4` and `D-6` are the master
plan's IDs; their rulings here are D2, D5 and "Master plan D-6". `DN-n` and every other `D-n`
are in [`DECISIONS-NEEDED.md`](../DECISIONS-NEEDED.md), which also lists what is still open. A bare `Dn`
cited as orders' (`D6/D7`, `D8`, `D53`) is orders' own log.

---

## 2026-08-20 — the order's status is a property of the STAGE

### D-OS1 — `PipelineStage.OrderStatusOnEntry`, replacing `CloseWonPolicy.OrderState`

**Decided by Andrew**, choosing against the design this repo proposed. The proposal was a flag on the
close policy; the ruling is a nullable column on `PipelineStage`. When a deal enters a stage carrying a
value, the automation moves the deal's order to that status. Blank means the stage says nothing.

**Why the stage and not the policy.** `PipelineStage.DealStatusTypeID` already answers exactly this
question for the deal's OWN status, two lines above the new column in the same table. A close-time
policy key could only ever speak at one moment, and only about a won close; a stage speaks on every
transition — forward, backward, won, lost. And it is ONE source of truth: a policy key and a stage
table can agree today and drift apart in a deployment nobody is watching.

**Values are limited to `Draft | Quoted | Confirmed | Voided`,** enforced by
`CK_PipelineStage_OrderStatusOnEntry`. `Posted` and `Fulfilled` are deliberately absent: they are
finance and fulfilment OUTCOMES reached by orders' own advance, not something a salesperson moving a
card decides. A stage that could name them would let the board post to the ledger.

*On Rule 2:* a CHECK constraint on a vocabulary looks like the thing Rule 2 forbids, and is not. The
vocabulary is ORDERS' — `OrderHeader.Status` is their CHECK-constrained column — and the same reasoning
already governs `ProductFilterFor`'s `Status = 'Active'` literal. What this constraint enforces is a
structural restriction on a foreign set: the subset a SALES stage may name.

### D-OS2 — a refused order update must never block the stage change

**Andrew, verbatim:** *"The Deal stage is the salesperson's record of the sales process; it should never
be held hostage by order-side rules."*

So the update runs through orders' own transition validation, the stage change succeeds regardless, the
order's status is left exactly as it was, and a warning says what did not happen and why.

**Mechanically:** `CanTransition` — imported from orders rather than restated, so a refusal here and a
refusal in `OrderEntityServer.passesStatusTransition()` cannot disagree — is asked BEFORE anything is
attempted. A legal-but-failing move (confirming books journal entries and needs a payer) runs in its own
`BeginEntityTransaction` scope, which joins the ambient transaction as a savepoint, so rolling it back
leaves the deal's own transaction intact.

**This used to make S-US8's reopen warn every time.** The reasoning was: a lost deal voids its order,
`Voided` is terminal in orders, and reopening asks for `Quoted`, so the deal reopens and the order does
not come back — *"do not special-case it and do not write an un-void workaround."* It closed by naming
its own escape clause: *"Amith is considering making `Voided` non-terminal for never-confirmed orders;
if he allows it, the same code starts succeeding instead of warning, with no change here."*

**That condition has been met.** See **D-OS4**. The prohibition on overriding a refusal still stands
and is not weakened; what changed is that the refusal it was written about no longer happens.

### D-OS3 — the writer lives on the WRITE PATH

In `DealEntityServer.Save()`, keyed on `PipelineStageID` changing, beside `provisionEmbeddedOrder()`
rather than inside it — provisioning happens once at birth, this happens on every stage change for the
rest of the deal's life.

**Not in the UI**, because a stage change arrives from the board's drag, an importer, an agent or a raw
`BaseEntity.Save()`. This is the same argument as the close lock, and the third time this repo has
reached for it.

### D-OS4 — `Voided` is NOT terminal, and a reopen owes the order a way back

**Superseding the closing paragraph of D-OS2**, whose escape clause this satisfies.

**The measured fact.** Orders publishes, in `OrderStatusBehavior.ts`:

```
TRANSITIONS.Voided      = ['Draft', 'Quoted']
IsTerminal('Voided')    === false
IsTerminal('Confirmed') === true
```

Read from the built `@mj-biz-apps/orders-entities` this repo resolves, not from its source. `Confirmed`
is the dead end; `Voided` is reopenable for a never-confirmed order, which is precisely the change
D-OS2 anticipated. The root cause is **KI-27** — orders collapsed its lifecycle on 2026-08-25 — but
KI-27 records the `IsBooked` narrowing and the status CHECK, not this. It is recorded here so there is
one place to cite.

**What D-OS2 still forbids, and what this permits.** D-OS2 forbids *overriding a refusal* — asking
orders for a move, being told no, and writing it anyway. That stands. Nothing here overrides anything:
every write still goes through `CanTransition`, and a refusal is still a warning rather than a failure.

What D-OS2 never contemplated is the case where **orders is never asked at all**. The order's status
follows `PipelineStage.OrderStatusOnEntry`, so a reopen that restores a stage declaring nothing — or
declaring the status the order is already in — asks for nothing, and the deal comes back open pointing
at a voided order with no warning, because there was no refusal to report. That is the silent outcome
D-OS1 forbids, arrived at from the opposite direction.

**The ruling.** After the stage plan has been applied, a reopen whose order is neither editable nor
booked returns it to `Draft`. `Draft` rather than `Quoted` because a reopened deal has no live quote in
front of a customer; both satisfy golive#205's *"return the order to Quoted or Draft"*.

**Mechanically:** `DealEntityServer.recoverOrderOnReopen()`, keyed on the declared transition being a
`Reopen` rather than on the close lock being suspended, and reusing `applyStageOrderStatus` so orders is
still asked and a refusal still warns. It runs AFTER the plan, not inside it: `planStageOrderStatus`
returns at its stage-did-not-move gate, and a reopen landing on the stage the deal is already in — which
`save-deal.SD35` makes ordinary — never reaches the plan at all. Pinned by `close-deal.CD31` and
`close-deal.CD33`.

---

## 2026-08-04 — the seven S1 open questions

Ruled by **Josue** (repo owner, sales) at the close of the S0/S1 bootstrap. These resolve
`plans/bizapps-sales-master.md` §15 plus two questions raised during implementation.

### D1 — `AllowMultipleSubtypes` on common's `Person` / `Organization`: no change here

**Decision:** keep the IsA extensions exactly as built. **Do not edit `bizapps-common` from this repo.**
The fix is a `bizapps-common` change (flip the flag to `true`), which Josue is raising with the team
separately.

**Why:** MJ's IsA defaults to *disjoint* — one child type per parent record. Sales is currently the
**first** app to extend either entity (accounting extends `MJ: Companies`; orders extends its own
`Product` / `OrderLine`), so the disjoint default chains **correctly today**. The moment a second app
(ATS, certification) extends `Person` with the flag still `false`, the second app **silently mis-chains
at runtime** — no error, wrong data.

**Status:** resolved in bizapps-common, whose entity metadata sets `AllowMultipleSubtypes: true` on
`Person` and `Organization`.

---

### D2 — Quota / attainment (master plan D-3): defer to v2

**Decision:** no `Quota` table, no columns, no change.

**Why:** quota is meaningless without a full period model, and forecast roll-up is genuinely useful
without it. "Get off HubSpot" — the v1 definition of done — does not require comp tracking. A half-built
quota feature is worse than none, because people start reconciling against it.

---

### D3 — Territory: a label, not a routing engine

**Decision:** keep `SalesAccount.Territory` as `NVARCHAR(100)`, as built.

**Why:** territory *routing* is a product in its own right and is on the cross-app plan's explicit
not-doing list. A label satisfies the v1 dashboard requirement (slice accounts by territory) and keeps
the door open — a routing engine can later read the same column rather than replacing it.

---

### D4 — Default attribution: the owner role

**Decision:** when no `AttributionPct` is set, by-rep roll-ups attribute to the **owner role** (the
`DealTeamMember` whose `DealRole.IsOwnerRole = 1`). Encoded in the seeds as `Owner` (code `OWNER`) carrying
`DefaultAttributionPct = 100`. No server logic yet — that lands with S3/S4.

**Why:** it is the **only** default where the sum of by-rep attribution equals total bookings. An equal
split across active members silently shifts historical roll-ups the moment a deal's team changes, and
produces a "bookings by rep" total that does not reconcile to the company number.

> See master plan §5.2 and the extended property on `DealTeamMember`: a deal with an AE, an SE and an
> SDR has three rows, so **summing `Deal.Amount` across that table triple-counts the deal.** Every
> by-rep or by-role report must declare whether it filters to the owner role or weights by
> `AttributionPct`.

---

### D5 — Cross-company pipelines (master plan D-4): `Pipeline.CompanyID` stays required

> **Superseded 2026-11-05.** A pipeline links to several companies through `PipelineCompany`
> (PipelineID, CompanyID, IsActive) and `Pipeline.CompanyID` is removed. The rep picks the deal's
> company first and is offered the pipelines actively linked to it; `DealEntityServer` refuses a deal
> whose company is not linked to its pipeline instead of copying the company from the pipeline (which
> also retires the first rule in D-RRC4). The link is strongly typed rather than polymorphic like
> accounting's `GLAccountLink`, because a pipeline only ever links to a company. Lines still take
> their company from the product. The ruling below is kept as history.

**Decision:** keep `CompanyID` **NOT NULL** on `Pipeline`, as built, mirroring `Order.CompanyID` in
orders (its D6/D7).

**Why:** a required owning company is what makes every roll-up in master plan §9 sliceable by company
**for free**, and it matches how BC actually sells — several operating companies, each with its own
motions. A deal may still span companies commercially: it lives in one company's pipeline while its
`DealLine` rows carry their own `CompanyID`, stamped from each product's owning company. That
materializes into orders with correct per-line ownership, so each line books its own single-company
journal entry with no extra work here.

**Ratified 2026-08-26, and the picker now matches it.** Johanna Snider confirmed the commercial
shape in the Sales channel: every deal is a Blue Cypress deal, and company ownership lives at the
PRODUCT. `Pipeline.CompanyID` stays required and no schema changed — but issue #29 found that the
product picker contradicted the second half of this decision. `ProductFilterFor` carried a
`CompanyID = <the deal's company>` clause, so with both pipelines owned by Blue Cypress no Betty or
Sidecar product could be put on a deal at all. The clause is removed. A deal header still carries one
company from its pipeline, exactly as above; each line now genuinely takes its own company from the
product, which is what this decision always said.

---

### D6 — `ForecastSnapshot` column names: keep the `*Amount` suffix

**Decision:** **keep the rename. Do not revert.** The columns ship as
`CommitAmount` · `BestCaseAmount` · `PipelineAmount` · `ClosedAmount`.

**Why:** `COMMIT` is a reserved word in **T-SQL *and* PostgreSQL**, and production is PostgreSQL. A bare
`Commit` column would need quoting in every generated view, stored procedure and converted statement for
the life of the app. `Pipeline` separately collides with the name of the `Pipeline` **table**, which
reads as a bug to every future reader. The suffix also says what the numbers *are*, which the bare names
did not.

> **📌 PLAN RECONCILIATION.** Master plan **§9.5** names these four columns
> `Commit` / `BestCase` / `Pipeline` / `Closed`. The shipped schema uses
> `CommitAmount` / `BestCaseAmount` / `PipelineAmount` / `ClosedAmount`. **The shipped names are
> authoritative**; the plan text is the drift. Anyone amending §9.5 should fold this in rather than
> "correcting" the schema back.

---

### D7 — `an-master-plan`: leave on its own branch

**Decision:** the master plan stays on `origin/an-master-plan`. `plans/` remains absent from the
`s0-s1-bootstrap-and-baseline-schema` feature branch. Read it with:

```bash
git show origin/an-master-plan:plans/bizapps-sales-master.md
```

**Why:** it is Amith's doc-only branch with its own path to `next`. Folding it through the bootstrap PR
muddies that PR's scope and risks a double-land when both branches merge.

---

## Implementation decisions taken during S1

Not open questions — calls made while building, recorded because each one is the kind of thing that
looks arbitrary later.

| # | Decision | Why |
|---|---|---|
| I1 | MJ core pinned **`v5.51.0`** (`.env` `MJ_CORE_VERSION`), not 5.50.0 | `@memberjunction/*` actually resolved to 5.51.0. A database behind the packages driving it is the "column does not exist on core metadata" skew. Still satisfies `mj-app.json`'s `mjVersionRange >=5.50.0 <6.0.0`. |
| I2 | `Deal.CurrencyID` and `Deal.CampaignID` are **soft** references (no FK) | Neither `__mj.Currency` nor `__mj.Campaign` exists at MJ 5.51, and orders defers FX entirely (its D24). A hard FK would fail the migration. Columns kept because the plan names them; dropping them would silently decide a still-open question. |
| I3 | `DealTeamMember` uses the explicit two-arm exactly-one-of `CHECK` | T-SQL has no boolean *value* type, so `CHECK ((A IS NULL) <> (B IS NULL))` is a syntax error. The two-arm form is the idiom `common.ContactMethod` and `Relationship` already use, and it converts to PostgreSQL unchanged. |
| I4 | Two separate `UNIQUE` constraints on `DealTeamMember`, not one over both columns | NULL does not collide with NULL in a SQL Server `UNIQUE` constraint, so the single combined form would not enforce what it appears to. |
| I5 | `DealType.RequiresContract = 0` for **Partner-Sourced** | A seed *default*, not a rule — a referral resolving to one one-time order needs no agreement envelope. Documented on the row; flipping it is a metadata edit. |
| I6 | `ForecastCategoryType` **Closed** has all three `Include*` flags `= 0` | Closed business belongs to attainment, and `ForecastSnapshot.ClosedAmount` is its own bucket. Counting it inside "commit" is the classic way a forecast double-reports the quarter. |
| I7 | `DealStatusType` **On Hold** is neither `IsOpen` nor `IsClosed` | Which is exactly why those two flags are not each other's inverse: a roll-up asking "still live" and one asking "not yet concluded" want different answers for a paused deal. |
| I8 | `Deal.DealNumber` is **nullable** | So CodeGen's CRUD procedures can insert before the `DEAL-{seq}` generator exists (S4). Still `UNIQUE`. |
| I9 | `scripts/seed-dev-data.sh` is **not** in `metadata/` | `metadata/` is vocabulary that ships to every environment. A Company / Employee / User is *deployment* data — shipping ours as app metadata would push a fake company into somebody's production database. |
| I10 | The **vocabulary CI grep** was added at S1, before any server logic exists | A rule introduced alongside the code it constrains gets argued with. A rule that was already green when the code arrived simply holds. See `scripts/assert-no-vocabulary-comparisons.mjs`. |

### Master plan D-6 — non-employee team members, as built

Master plan §15.5 flagged this **schema-blocking** and left it unbuilt. Ruled 2026-08-04: build it.

`DealTeamMember` carries a nullable **`PersonID`** beside **`EmployeeID`** with
`CK_DealTeamMember_EmployeeXorPerson` enforcing exactly-one-of. `Employee` stays primary.

**Why:** `Partner Manager` is a seeded `DealRole`, and an `__mj.Employee` row cannot express a partner
rep or a contractor — so this bites on the first partner-sourced deal. The cost is one column and one
structural constraint; retrofitting it after attribution data exists would cost far more.

---

## Related Record Collections — decisions taken during the RRC conversion (2026-08-14)

Converting `Deal` to MJ v6 Related Record Collections retired `DealDraft` and the `Sales.SaveDeal`
remote operation. These are the calls made while doing it. Read
`metadata/entity-relationships/README.md` for the collection shapes themselves.

---

### D-RRC1 — Removal is EXPLICIT. Delete-by-omission was not reimplemented on top

**Decision:** adopt the collection's native semantics. `Remove()` / `Clear()` delete; a child merely
absent from the array **survives**. No reconciliation layer was added to restore the old behaviour.

**Why:** `Sales.SaveDeal` treated a submitted `Lines` array as the complete desired set — a stored line
absent from it was deleted. That is a coherent contract for one caller that always holds the whole tree,
and a hazard for every other caller: an Action that renames a deal, an agent that nudges `NextStep`, or a
header-only form all had to load and re-send the full tree, and forgetting to was **silent data loss**.
Explicit removal inverts the failure mode — the worst case becomes a row that should have gone and did
not, which is visible on the next read rather than gone forever.

**Verified before adopting:** nothing else depended on the old contract. The only consumers were the
operation's own `applyLines` / `applySchedule` and integration check SD6. The seed scripts do not touch
deal children and there are no import fixtures yet.

**Pinned by two checks, deliberately as a pair:** **SD6** proves `Remove()` deletes; **SD13** proves a
header-only save leaves children alone. SD13 is the one guarding the behaviour that actually changed.

---

### D-RRC2 — `DisplayOrder` is now `1, 2, 3`, not `10, 20, 30`

**Decision:** accept the framework's sequencing and update the assertions.

**Why:** `RelatedRecordCollection` sequences as `from + index`; the step is fixed at 1, with no increment
option. The old 10-step was cosmetic — it *looks* like room to insert a row between two others, but the
hand-rolled code re-sequenced the whole collection on every add and remove, so a gap never survived the
next mutation. Ordering comes from `OrderBy` either way, and rows written before this change keep their
old values until the deal is next saved.

---

### D-RRC3 — The form-shaped rules moved ONTO the entity, on both tiers

**Decision:** `DealEntity`, `DealLineEntity` and `DealPaymentScheduleEntity` in `sales-entities` carry
the validation rules. `DealEntityServer` **extends `DealEntity`** rather than the generated class.

**Why:** the rules lived on `DealDraft`, a UI-side model — so an Action, an agent or a second surface
bypassed them entirely. On the entity they run in the browser *and* on the server, on the one path every
write takes. The inheritance detail is load-bearing: extend the generated entity instead and every rule
in that file silently stops applying on the server.

**What did NOT move:** anything needing a database — deal numbering, the company stamp, the owner stamp.
Those stay server-only. And the *pane* an issue belongs to stays in the Angular package
(`deal-workspace.validation.ts`), because an entity should not know a tab exists.

**One accepted limitation:** `RelatedRecordCollection.Validate()` pushes a child's errors only when the
child's own result FAILED, so a warning on an otherwise-valid line never reaches the parent. Per-line
advisories are therefore presentational rather than entity rules. Header warnings are unaffected.

---

### D-RRC4 — Two rules were being enforced ONLY by the retired operation

Found by the integration suite rather than by reading, which is the argument for having had it.

- **`Deal.CompanyID` must equal `Pipeline.CompanyID`.** *(Superseded 2026-11-05 with D5: the deal's
  company is the rep's choice and must be actively linked to its pipeline through `PipelineCompany`;
  `DealEntityServer.companyLinkedToPipelineRefusal()` refuses rather than overwrites.)* A CHECK constraint cannot reach across the
  foreign key to compare them, so `Sales.SaveDeal` resolved it. Moved to
  `DealEntityServer.stampCompanyFromPipeline()`, which runs on every save for every caller and
  **overwrites** rather than rejects a supplied value — a client stating this is stating something it has
  no standing to know. **SD2** is the check that caught it.
- **The owner stamp.** `SetOwner` moved to the shared `DealEntity` (the workspace's owner picker must
  express the same intent, and two implementations would disagree about the unique index eventually).
  `DealEntityServer` keeps only the derivation, guarded on `Team.IsLoaded || Team.Count > 0` so a
  header-only save cannot silently clear `OwnerEmployeeID`.

---

### D-RRC5 — `Sales.SaveDeal`'s field whitelist is gone, so the rule it enforced moved ONTO the entity

**Decision:** refuse any caller-originated write to the four pricing-provenance columns in
`DealLineEntity.Validate()`. **This reverses an earlier ruling on this same point**, which proposed
accepting the loss and deferring the fix to S2. The reversal is recorded rather than edited away, because
the reasoning that produced the wrong answer is the part worth not repeating.

**What was lost.** `SaveDealOperation` copied a listed set of fields, and `ResolvedUnitPrice`,
`ResolvedExtendedAmount`, `PriceComponentsJSON` and `PricedAt` were deliberately absent from that list —
so the operation could not be the hole through which locally computed money entered the app. A direct
entity save has no whitelist.

**Why deferring was wrong.** The original argument was that this is only a defence-in-depth loss, since
the generated Deal Lines form already exposed those columns to any Explorer user. That is true and it is
not a reason to defer — it is a reason the fix is *more* valuable, because it closes a door that was
already open. The decisive question is the one that should have been asked first: **is anything
recomputing these columns on save?** Nothing is. No pricing bridge exists yet, so the whitelist was the
only guard on that path, and removing it left forged or stale values with nothing to stop them.

**Why not `AllowUpdateAPI = 0`,** which is the obvious-looking answer: `EntityFieldInfo.IsSPParameter`
excludes such fields from the `spCreate` / `spUpdate` parameter list entirely, so the S2 pricing bridge —
the one caller that MUST write these — would be locked out too and would need raw SQL. Refusing at
validation keeps the column writable by design and closed by rule, and it binds the browser, an Action,
an agent and a raw `BaseEntity.Save()` identically.

**A trap found while building it, worth knowing before writing any similar guard.** A dirty-check alone
is not sufficient. `EntityField`'s setter treats the FIRST write to a never-set field as record setup and
copies the incoming value into `_OldValue` as well as `_Value`, so on a NEW record
`line.ResolvedUnitPrice = 4200` leaves `Dirty` reporting **false**. A guard built on `Dirty` alone passes
every forged value on a create — the case that matters most — while looking correct. The test is
therefore "new with a value, **or** dirty". This was caught by the check failing, not by reading the code.

**Pinned by SD16**, which also asserts the refusal names *which* line, and carries a probe proving
`DealLineEntity` is resolved by the class factory at all — no other check exercises a line-level rule, so
a silently-unregistered subclass would otherwise make the whole file dead code.

**The seam for S2** is `DealLineEntityServer`, which will override the guard to permit writes originating
from a verified `Orders.PreviewOrder` response. Until it exists the rule is absolute, which is correct
rather than a gap.

### D-RRC6 — The remote-operations directory is kept, empty

**Decision:** delete the `Sales.SaveDeal` row and its type files; keep `metadata/remote-operations/` and
its `.mj-sync.json`.

**Why:** `Sales.CloseDeal` and `Sales.ReopenDeal` at S4 are genuine multi-table units of work with policy
evaluation and an audited lock bypass — not a save an entity graph can express. They resolve their
`CategoryID` by `@lookup` against `remote-operation-categories`, which is why that directory still carries
its row and still precedes this one in `directoryOrder`.

The lesson worth keeping: **a remote operation is an atomic unit of work, not a way to reach the
server.** `Sales.SaveDeal` was the latter, and stopped being necessary the moment the entity graph could
cross the wire.

---

## The close-flow port onto Related Record Collections (2026-08-15)

---

### D-CF6 — The close lock covers the CHILD COLLECTIONS, not just the header

**Decision:** `checkCloseLock()` refuses a save when **any companion is dirty**, under the same
already-closed guard as the header-field check.

**Why the original lock could not have covered this.** It was written before the collections existed. It
refuses a save when any field outside `{Description, NextStep}` is dirty — and `Lines`,
`PaymentSchedule` and `Team` are **companions, not fields**. They never appear in `this.Fields`, so a
closed deal could have a line edited or removed and the lock would not see it.

**That is the more damaging edit of the two.** A deal's lines are exactly what the contract and the order
were derived from, so changing one after close falsifies the same provenance the header lock exists to
protect. Left as it was, the lock would refuse a *renamed* deal and accept a *deleted line*.

**Enumerated as `this.Companions` rather than by name.** Naming `Lines` / `PaymentSchedule` / `Team`
individually would leave a collection added later silently unprotected, and the rule is really "anything
that contributes work to this save is something the lock must see."

**The closing transition is still allowed to carry final collection state**, and that falls out of the
existing design rather than needing a special case: the check keys on the **persisted** status via
`OldValue`, so a deal moving open → closed is still OPEN in the database and passes. A close that writes
its last line is legal; editing that line tomorrow is not. Reading the in-memory status instead would make
a deal impossible to close at all.

**Pinned by CD13**, which asserts both directions — the pre-close collection edit succeeds, and a
post-close removal *and* edit are both refused with the rows unchanged. Both halves are needed because
they pull in opposite directions and getting either wrong is silent.

---

### D-CF7 — The close checks build their fixture through the entity graph, not a retired operation

**Decision:** `close-deal.checks.ts` builds its "open deal to close" with `GetEntityObject` +
`deal.Lines.Create()` + one `deal.Save()`.

**Why it changed at all:** the checks used `Sales.SaveDeal`, which PR #8 retired. The *reason* for using
it survives the port unchanged and is worth restating — building the fixture through the **real save
path** means these checks exercise the same rows a user would produce, including the server-maintained
stamps, rather than a hand-assembled shape that happens to satisfy them. Only the path changed.

`ClientKey` and `DisplayOrder` disappeared from the seed shape because both were payload concerns of the
operation: the collection sequences from array position, and identity is the entity's own primary key.

---

### D-CF8 — D-BD2 is narrower than KI-9 assumed, and is NOT closed by this port

Investigating the port established that the two `DealStageEvent` append sites in `CloseDealOperation` are
**not** equivalent, which changes what consolidating them means:

- **`stampClose`** is a status transition, and is exactly what a `DealEntityServer.Save()`-level stamp
  would also produce. This is the true double-write, and it is the one that must be deleted when the
  Save()-level stamp lands.
- **The reopen append is not.** It runs inside `BeginReopen()` with the lock suppressed and writes
  `Notes: 'REOPENED: <reason>'`. A generic transition stamp cannot produce that, and CD11 asserts the
  reopen event exists alongside a preserved close event.

**So consolidation is: move ordinary transition stamping into `Save()`'s `IsGraphNodeSave` branch, delete
`stampClose`'s append, KEEP the reopen append — and guard the new stamp so it does not also fire during
`BeginReopen`, or reopening double-stamps in the other direction.**

**Done since (2026-08-21).** `DealEntityServer.appendStageEvent` is the single writer of `DealStageEvent`
(`DECISIONS-NEEDED.md` DN-23). `Sales.CloseDeal` and `Sales.ReopenDeal` declare their transition with
`DeclareTransition(kind, note)` instead of appending, and the reopen's `REOPENED: <reason>` note travels
as that declaration's note.

### IDs cited from files that were never committed

Code cites D-CF1 and D-CF3 to D-CF5 as `CLOSE-FLOW-DECISIONS.md`, and D-BD1 and D-BD2 as
`BOARD-DECISIONS.md`. Neither file reached this repository; D-CF6 to D-CF8 above are the entries that
were copied here. What each ID refers to, from the code that cites it:

| ID | What the citing code says | Status |
|---|---|---|
| D-CF1 | A close commits even when a downstream route is stubbed or refused; the routing intent is recorded and `Executed` comes back false (`downstream-seams.ts`, `close-deal.CD7`) | In force |
| D-CF3 | The deal-to-order route was a stub | Retired: close-won creates no order, because the order is embedded at deal creation |
| D-CF4 | The deal-to-contract route was a stub | Retired: `LiveContractsSeam` creates the contract (`close-won-contract.CT1`) |
| D-CF5 | The close writes no `Activity`, because the Activity spine did not exist | Done (#381): `CloseDealOperation` and `ReopenDealOperation` write a common `Activity` (`"Deal closed"` / `"Deal reopened"`) via `ActivityWriterService` after commit |
| D-BD1 | MJ had no generic kanban, so the board lays out its own columns on `@angular/cdk` drag-drop, to be deleted when a generic kanban lands (`deal-board.component.ts`) | In force |
| D-BD2 | A stage move owes a `DealStageEvent` recording what the deal held on the way out (D-CF8) | Done: `DealEntityServer.appendStageEvent` writes it on every stage move |

---

## Explorer UX rework (golive#89) — Phase 1

---

### D-UX1 — The vendored `workspace-tabs` copy is retired, and its "byte-identical" claim was false

**Decision:** delete `packages/Angular/src/lib/vendored/workspace-tabs/` (7 files, 473 TS lines + 2 CSS)
and import the components from **`@memberjunction/ng-ui-components`**, which now ships them.

**Why it was vendored at all**, from the deleted `VENDORED.md`: `mj-workspace-card` is the frame every
workspace screen in this family shares; it lived in bizapps-accounting's Angular package, which sales does
not depend on and must not depend on; and its upstream home was always MJ core — accounting's own source
directory was called `transfer-pending` for exactly that reason. Copying was the smaller wrong answer, on
record rather than by accident. **That intent is now redeemed.**

**Three things had to be checked first, and two of them contradicted the rework plan.**

1. **Is it in the PUBLISHED package, or only in the linked local MJ?** This matters and is easy to get
   wrong: `mj dev workspace` resolves `@memberjunction/ng-ui-components` through a **symlink into the
   local MJ checkout**, while CI installs from the registry with `--frozen-lockfile`. Anything present
   only in local source would build here and break in CI. **Verified by downloading the actual
   `6.1.0-edge.2` tarball** — all five files ship in `dist/lib/workspace-tabs/` and are exported from
   `dist/public-api.d.ts`.

2. **`VENDORED.md` claimed the files were byte-identical to upstream, "load-bearing" so the swap would be
   a deletion plus an import change. THEY ARE NOT.** Measured drift against MJ core:
   `workspace-tab-strip.component.css` 200 changed lines · `workspace-tab-strip.component.ts` 157 ·
   `workspace-card.component.ts` 55 · `workspace-tab-store.ts` 22 · `workspace-tabs.types.ts` 20 ·
   `workspace-tip.directive.ts` 9. Only `workspace-card.component.css` is unchanged.

   **The swap still holds, for a better reason than byte-identity: the BINDING SURFACE is a superset.**
   MJ core's card exposes all 23 `@Input`/`@Output` members the template binds, plus one new optional
   input (`AllowReorder`), and the store has all ten members the component calls. The drift is internal
   implementation and styling — which is the part worth inheriting.

3. **The symbols were RENAMED**, so this was not the pure path swap the plan predicted:
   `WorkspaceCardComponent` → `MJWorkspaceCardComponent`, and likewise `MJWorkspaceTabStore`,
   `MJWorkspaceTab`, `MJTabReorder`, `MJWorkspaceTabState`, `MJWorkspaceTabStripComponent`,
   `MJWorkspaceTipDirective`. **The selector is unchanged** (`mj-workspace-card`), so the template needed
   no edits at all.

**`VENDORED.md` also cited "a decision (D8)" that was never recorded in this repository** — the decision
list here runs D1–D7, D-6 and D-RRC1–6. The citation appears to have been carried over from the source
repo's numbering. This entry is the decision that should have existed.

**Why the correction is recorded rather than simply deleted with the file:** the claim was load-bearing
for planning. It is what made Phase 1 look like a five-minute change, and anyone re-reading an old copy of
`VENDORED.md` or the first draft of the rework plan would believe it again.

## D-DL1 — What happened to every invariant that lived on `DealLine`

**Recorded because of PR #8.** When `DealDraft` was retired, six invariants lived only in the deleted
code and one — the `DealLineTypeID` advisory — was genuinely lost until somebody went looking for it.
`DealLine.Validate()` and its pricing-provenance guard are the same shape, so every rule is accounted
for here before the table goes, not after.

| Invariant on `DealLine` | Verdict | Where it lives now |
|---|---|---|
| `ProductName` required | **strengthened** | `OrderLine.ProductID` is `NOT NULL` with a real FK to the catalogue. A name was a transcription that could be anything; an ID cannot. |
| `Quantity >= 0` | **relocated, WIDENED** | `CK_OrderLine_Quantity CHECK (Quantity <> 0)`. Orders forbids *zero* and **permits negative** — a return or credit line is negative. Sales forbade negatives. See the note below. |
| `RequestedDiscountPct` within 0–100 | **relocated, UNIT CHANGED** | `CK_OrderLine_DiscountPct CHECK (DiscountPct >= 0 AND DiscountPct <= 1)`. Orders stores a **fraction**, sales stored a **percentage**. See the note below. |
| `DiscountAmount >= 0` | **relocated, identical** | `CK_OrderLine_DiscountAmount CHECK (DiscountAmount >= 0)` |
| `ServicePeriodEnd >= ServicePeriodStart` | **relocated, identical** | `CK_OrderLine_ServicePeriod`, same predicate, null-tolerant the same way |
| `AnnualGrossFees >= 0` | **dropped, correctly** | A sales-side money column that only ever held a transcription. Money is wholly orders' concern now; there is no sales-side figure left to bound. |
| `RefusePricingProvenanceEdits` — the four write-only `Resolved*` columns | **dropped, correctly** | The columns go with the table. The guard existed because sales held pricing provenance it was not allowed to author; it now holds none. `OrderLine.UnitPrice` is orders' to write and `CK_OrderLine_UnitPrice CHECK (UnitPrice >= 0)` bounds it there. |
| "Total vs gross − discount is deliberately NOT checked" | **moot** | It was a note about not computing money on transcribed columns that no longer exist. The rule it protected is now structural: sales has no money columns on a line at all. |
| The null-`ProductID` refusal (KI-14, PR #22) | **dropped, correctly** | Unreachable. `OrderLine.ProductID` is `NOT NULL`, so the name-only shape cannot be constructed. The HubSpot-import half of KI-14 becomes an import-time concern only. |

### Two of those are behaviour changes, not relocations

**Negative quantities become possible.** Sales refused them; orders allows them because a return line is
a negative line. Nothing in the deal workspace should offer a negative quantity, so this is a UI
constraint now rather than a data one — and the data layer will no longer catch it if the UI regresses.

**Discount changes units: 0–100 becomes 0–1.** This is the one that would have become a silent
hundred-fold bug. A rep entering "10" for ten percent must reach `OrderLine.DiscountPct` as `0.1`. The
CHECK constraint catches anything above 1, so a raw percentage fails loudly rather than discounting to
zero — but it fails at the database, naming a constraint, which is a poor error for a typo in a form.
The workspace converts, and that conversion is the kind of thing worth a check of its own.

---

## D-DL2 — A discount is stored as a PERCENT, and the `DiscountAmount` column is never bound

> **Revised twice; read to the end.** The original ruling, below, made no price field enterable and
> took discounts as a percent only. Two later revisions narrow it: a rep holding
> `MJ.BizApps.Orders.Price.OverrideAny` may type a custom amount on a deal line
> ([Choosing a price on a deal line](#choosing-a-price-on-a-deal-line-golive270-revised)), and any rep
> may type a discount in dollars, which is converted to and stored as a percent
> ([Typing a discount in dollars](#typing-a-discount-in-dollars-revision)). What still holds:
> `OrderLine.DiscountAmount` is never bound or written, and a discount is stored as a percent.

**As first ruled: S-US4 is explicit that no price field is enterable by the rep.** The deal-workspace line grid had an
editable `DiscountAmount` currency input beside the percent one — inherited from `DealLine`, where the two
coexisted deliberately: the order form template speaks in amounts, the pricing engine takes a percent, and
`DealLine` transcribed both. That reasoning died with the table. The amount input is removed; the percent
path and its conversion guard (D-DL1) are untouched.

### Why it was removed rather than made read-only

Read-only was the obvious move — `UnitPrice` and `LineTotalNet` became read-only displays for exactly this
reason — and it would have been **wrong**, actively so. Orders documents why, in
`InvoiceBehavior.ts`:

> `OrderLine.DiscountAmount` **IS NOT THE DISCOUNT**. A discount can be recorded as an amount or as a
> percentage, and when it is a percentage the amount column stays zero: in the review seed, 15 orders
> carry a discount and 16 lines have a `LineTotalNet` below list with `DiscountAmount = 0`. Trusting the
> column prints "Subtotal 600.00 / Total 540.00" with no discount row between them — a bill that is off
> by sixty dollars and looks completely ordinary.

So `DiscountAmount` is an **input channel**, not a computed figure. Since the workspace now sends a
percent, that column stays `0` on every line it writes — and a read-only cell showing `0` next to a real
10% discount is the same lie orders' invoice code exists to avoid, moved upstream into the rep's own
screen.

**The discount is derived, not stored:** `list − net`, whichever way it was entered. That is
`LineDiscountOf()` in orders, and it carries the correct sign on a return line without a special case.

### What this costs, stated plainly

**A rep can no longer express a discount as a currency amount** — only as a percent. If a signed order
form says "less $500", somebody converts it. That is a real narrowing of what the screen can capture, and
it is accepted rather than overlooked: sales stating an amount would be sales stating money, and the
alternative (keeping the input) puts a price field back in the rep's hands, which the story forbids.

If an amount-entered discount is genuinely needed, it belongs in orders — the column is theirs, the
pricing walk is theirs, and the derivation already handles both channels.

### For anyone adding a discount display later

Do **not** bind `DiscountAmount` and call it the discount. Derive it (`list − net`) or ask orders for the
figure. The column is not the number you want, and it will be zero exactly when a discount exists.

### Choosing a price on a deal line (golive#270, revised)

The deal line editor hosts orders' shared `mjo-line-price-picker`, so a rep with an override grant can
put a line on one of the product's named prices. Picking among rules orders already holds is not
entering a price; orders resolves the figure.

**Revision: a rep holding `MJ.BizApps.Orders.Price.OverrideAny` may type a custom amount on a deal
line** (`AllowCustomAmount = true`). This narrows the "no enterable price field" rule above to reps
without that grant. The reason: a product priced deal by deal carries a $0 catalog price, and a percent
discount cannot raise $0, so without a typed amount such a line could only book at $0.

What keeps it controlled is what controls the same amount on the order line:

- **The grant.** The picker offers the custom row only to `OverrideAny` holders; `OverrideList`
  holders still pick named prices only, and holders of neither see no picker. Orders ships the grant on
  its Account Director role.
- **The reason.** Any pick off the default, a typed amount included, requires an override reason, and
  the order's save refuses a flagged line without one.
- **One row.** A deal line is an order line on the deal's own order, so the typed price and its reason
  are stored where the order shows them after Closed Won. Nothing is copied.

The discount stays percent-only: the `DiscountAmount` reasoning above is unchanged.

### Typing a discount in dollars (revision)

**Revision: the line editor's discount accepts a dollar amount as well as a percent.** This removes the
cost stated above ("less $500" on a signed form had to be converted by hand). It does not reopen the
`DiscountAmount` column: the dollars are an entry, never stored.

- **Stored as a percent.** `DiscountAmountToPercent` (`discount-conversion.ts`, the one place a discount
  is converted) turns the dollars into a percent of the line's list amount, held to 0.01% and to 0–100%,
  and the editor writes it to `DiscountPct`. From there it is a percent like any other: the same
  concession reason on a raise, the same approval, the same pricing.
- **The list amount is orders' figure.** It is read back from orders' `Orders.PriceOrder` answer as net
  plus discount (`PricedLineListAmount`), the inverse of orders' own list − net derivation. Sales does not
  multiply quantity by price for it, and a tier's stored extended amount is included.
- **Precision is shown, not hidden.** A hundredth of a percent can move the booked discount a few cents off
  the typed amount ($500 off $3,333 records 15.00%, which orders prices as $499.95). The editor shows the
  derived percent and, when they differ, the figure orders will book.
- **No ambiguity refusal on a derived percent.** The `(0, 1)` refusal (D-DL1) guards a typed percent that
  might already be a fraction. A percent computed from dollars has one reading, so $1 off $240 records
  0.42%.
- **The dollars hold through a reprice.** A new quantity or product changes the list amount; the editor
  re-derives the percent from the typed dollars, since the dollars are what the rep stated.

---

## D-FY1 — The fiscal year start is READ from accounting, never stored in sales

**Ruling:** the dashboard's reporting period reckons from
`__mj_BizAppsAccounting.AccountingCompanyProfile.FiscalYearStartMonth` / `FiscalYearStartDay`. Sales
adds no fiscal configuration of its own — no table, no column, no setting, no migration.

### Why this was a live question at all

golive#232 asked for a dashboard period selector defaulting to "the current fiscal quarter". Sales had
nothing to answer that with: `DECISIONS-NEEDED.md` D-28 states it flatly — "no `FiscalPeriod` table,
nothing on `Company` naming a year end, nothing anywhere that says when a quarter begins" — which is
why `CurrentMonthPeriod()` uses the calendar month and says so.

The choice was between falling back to the calendar quarter and making the year start configurable.
Configurable won, and it turned out to cost no schema, because the configuration already exists one
app over.

### Why accounting's copy is the right one to read

`AccountingCompanyProfile` is an IsA-disjoint child of `__mj.Company`, so its `ID` **is** the company's
and the setting is naturally per-company. Three things make reading it a continuation rather than a new
coupling:

- `mj-app.json` already declares `mj-bizapps-accounting` as a dependency.
- `scripts/dev/seed-revenue-stack.sql` already writes those exact two columns from this repo.
- `JournalEntryEntityServer.deriveFiscalYear()` already derives a fiscal year from them, in UTC.

A sales-side copy would give one fact two homes. The failure that follows is not a crash: the ledger
and the dashboard would each be internally consistent and would disagree about which months "FY26"
covers, with both screens looking right.

**The year label follows accounting's convention** — a fiscal year is labelled by the calendar year it
*starts* in. Diverging would be worse than having no label, because both readings are plausible.

**With one bounded exception, named rather than claimed away.** `CK_AccountingCompanyProfile_FiscalDay`
permits day 1-31 against any month, so a profile can store a start that does not exist in its own month
— 29 February, or 31 April. `deriveFiscalYear()` compares the stored day raw, so it rolls over on the
first day of the *following* month; `dashboard-period.ts` compares a CLAMPED anchor, so it rolls over on
the last day of the named one. For those starts, and only those, the two label a handful of days
differently: a 29 February start puts 28 February 2027 in FY2027 on the dashboard and FY2026 in the
ledger.

The clamp wins because it is not local to that one comparison. Every quarter boundary is derived from
the same anchors, so a rollover using the raw day while the boundaries used the clamped one would
produce a window that does not contain the date that selected it — a strictly worse defect than a
one-day label difference on a start date that cannot occur. Matching accounting exactly means rolling
the anchor FORWARD to the first of the next month everywhere instead of clamping back, which changes
every quarter boundary and is its own decision, not a detail of this one. A unit test pins both the
divergence and the containment it buys, so neither can be undone by accident.

### The two degradations, and why each is visible

Sales is built to run standalone, so accounting may simply be absent. `DealWorkspaceService.
LoadFiscalYearStart()` therefore checks metadata before reading, exactly as `LoadProducts()` does for
orders — asking `RunView` for an unregistered entity logs a console error rather than failing, and the
Playwright keystone (correctly) treats that as a broken screen.

That guard establishes only that the entity is REGISTERED, so the read itself degrades twice more. A
`Success: false` result — most ordinarily, a user whose roles carry no accounting permissions — is
logged at STATUS, not error, because logging it at error level would put a `console.error` on every
dashboard load for those users and fail the keystone in exactly the way the guard exists to prevent. A
THROW is caught for a different reason: the fiscal start has to resolve before the window can be
computed, so this read is awaited ahead of the roster, the lookups and the summary, and an escaping
rejection would abort the whole section over a value that has a documented fallback. Both fall back to the
calendar year with the basis `unreadable`, which the selector words as "fiscal year start could not be
read". They used to report `no-profiles`, which told a user without accounting access that no company
profile sets a fiscal year.

Second, the setting is per-company while the dashboard's period is read once for the page, whatever
selling companies the filter bar picks. **When active company profiles disagree about the fiscal start,
the dashboard falls back to the calendar year rather than picking one.** Choosing
silently would produce a window correct for one company's figures and wrong for another's, with
nothing on screen saying which. This is the rule `deal-board` already applies to mixed currency: refuse
to present a total over a set holding more than one distinct value.

All four cases — configured, accounting absent, no profile, companies disagreeing — are named in the
Period dropdown's tooltip, and the window's dates are printed beside it. A period control whose
boundaries are invisible is the same defect golive#232 was filed about.

### What this does NOT do

`ForecastSnapshotJob`'s `CurrentMonthPeriod()` is untouched. A fiscal start being readable makes D-28
answerable, but changing the snapshot's period changes what every stored row means and has its own
integration checks. That is a separate decision; D-28 records the new fact.

---

## D-ST1 — A save that moves a deal's status into or out of a locking status runs the close or the reopen

**Ruling** (bc-aidp-next-golive#205; built in sales PRs #68 and #73): when any save moves
`Deal.DealStatusTypeID` from a non-locking status to one with `DealStatusType.LocksDeal = 1`, the deal
entity server runs `Sales.CloseDeal`; a move the other way runs `Sales.ReopenDeal`. A status write that
cannot run its flow is refused. Code: `DealEntityServer.planStatusTransition` and
`runStatusTransition`; pinned by `close-deal.CD26` and `close-deal.CD27`.

**What it reverses.** The earlier design had the operations drive the entity and nothing else: a close
or reopen happened only through `Sales.CloseDeal` / `Sales.ReopenDeal`, and #68 refused a bare status
write into a locking status. #205 showed the cost. Setting Status to Won on the form locked the deal with
no stage event, contract or finance tasks, and the lock then refused every later status write, so the
deal could not be reopened. Refusing the write closed that hole but left a form user, an importer and an
agent with no way to close a deal by its status. Running the flow serves both: the close is the real one,
and every caller (form, import, agent, raw `BaseEntity.Save()`) takes the same path.

**How it runs.**

- **Before the close lock.** A reopen is a status write on a locked deal. With the lock first, it is
  refused before anything sees it as a reopen (`close-deal.CD27`).
- **The status is put back, then the flow runs after the save.** The operation loads and saves its own
  copy of the deal. If this save wrote the status too, the two would race over one row. So the field is
  reverted, the ordinary save commits the caller's other edits, and the flow runs against the committed
  row. `DealStatusTypeID` stays out of `DEAL_FIELDS_EDITABLE_WHILE_LOCKED`: the field is reached through
  the flow, never by writing it.
- **Declared transitions are skipped.** `Sales.CloseDeal` and `Sales.ReopenDeal` call
  `DeclareTransition` before their own save, so that save does not re-enter the flow.
- **No reopen reason is required.** The reopen records a fixed sentence as its reason, so the audit
  trail still says how the deal was reopened (#205; master plan §7.3).

**Refusals before anything is written.**

- A Lost close with no `LossReasonID`: the operation would refuse it every time, so the save refuses up
  front instead of committing the other edits first.
- A target status that cannot be read: neither guess is safe. Read as locking, it would close a deal
  nobody asked to close; read as open, it would write a locking status with no close behind it.
- A prior status with no row, moving to a locking status: nothing says whether the deal is already
  closed, and a second close would create a second contract.

**Trade-off accepted.** A close or reopen that fails after the save (a downstream route declines, a loss
reason demands notes, a contract or order write fails) leaves the caller's other edits committed and the
status unchanged. The save returns false with a message naming both halves. The close itself stays
transactional; a half-done close is not among the outcomes.

---

## D-SE1 — Stage events are append-only on the server and in the API, not only in the form (#348)

**Decision (the app's owner, 2026-10-16):** `DealStageEvent` refuses an update and a delete in two
places. `DealStageEventEntityServer` refuses them in `Save()` and `Delete()`, so an Action, an agent or a
raw `BaseEntity.Save()` cannot rewrite one. The entity's `AllowUpdateAPI` and `AllowDeleteAPI` are off
(`metadata/entities/.entities.json`), so the GraphQL API has no update or delete mutation for it.
Inserts are unaffected: `DealEntityServer.appendStageEvent` is the only writer and always creates a new
row. The stale `spUpdateDealStageEvent` and `spDeleteDealStageEvent` procedures stay in the database;
dropping them would need a migration and gains nothing once nothing calls them.

**Why the entity-level flag is right here when D-RRC5 rejected the field-level one.** D-RRC5 turned
down `AllowUpdateAPI = 0` on four `DealLine` columns because that flag takes the columns out of the
`spCreate` / `spUpdate` parameters, which would have locked out the one caller that must write them.
A stage event has no such caller. Nothing legitimately updates or deletes one (the one exception, deleting a never-closed deal, is D-DEL1), and the entity-level
flags leave `spCreate` and the insert path alone. With the flags off, CodeGen drops the update and
delete mutations, and MemberJunction's own `Save()` and `Delete()` refuse them as well. The server
subclass is kept beside the flags because it explains the refusal in this app's terms, and because the
rule should not depend on a metadata row a host may not have pushed or may turn back on.

**What the form does.** `DealStageEventFormComponentExtended` already refuses edit mode. The refusal
message is `DEAL_STAGE_EVENT_APPEND_ONLY_MESSAGE` in `sales-entities` so the form can share it.

Pinned by `DealStageEventEntityServer.test.ts` and integration check `board-move.BD7`.

---

## D-DEL1 — A deal is deleted only while open and never closed, by role, with its order (golive#429)

**Decision (the go-live owners, 2026-11-05):** deleting a deal is allowed when all of these hold, and
`DealEntityServer.Delete()` refuses with a reason otherwise:

- **The user holds a grant.** `MJ.BizApps.Sales.Deal.Delete` (the Sales Admin role, and Developer) may
  delete any deal; `MJ.BizApps.Sales.Deal.DeleteOwn` (the Sales User role) only a deal whose
  `OwnerEmployeeID` is the user's own Employee. `Delete` is the parent, so it implies `DeleteOwn`. A
  catalog without these rows grants nothing.
- **The deal is not closed now, and never was.** The stage history is read for any move into a status
  whose type has `LocksDeal = 1`. A reopened deal has already produced its close's contract, order
  status and finance tasks, so deleting it would orphan them.
- **Its order is not Confirmed.** The order is deleted with the deal through orders' own
  `OrderEntityServer.Delete()`, which refuses a booked order as well.

**What goes with it, in one transaction:** the deal's `DealStageEvent`, `DealContactRole`,
`DealPaymentSchedule` and `DealTeamMember` rows (by SQL), the deal, then its order. The child rows go by
SQL because their entities would not let them go cleanly: a stage event refuses delete (D-SE1), and a
team member or payment schedule re-stamps or re-syncs the deal after each row, which would re-save the
deal being removed. This is the one sanctioned delete of stage events; D-SE1 still holds for every other
caller, and only for a deal that never closed, so no close provenance is lost.

**Why authorizations and not a row-level filter on the permission.** The owner rule needs the user's
Employee, and a refusal should name the rule it broke. Entity permissions only grant `CanDelete` (to the
two roles, on Deals); the rule itself lives in code, beside the close lock.

**Why the order goes as the system user.** Orders' delete removes the order's lines, charges,
allocations and schedule through their own entities, as the user the order was loaded with. Run as the
caller, that needs the Sales roles to hold delete on the order header and ten child entities, and
several of those (charges, allocations, price components, dimensions, checkout answers) have no status
guard, so the grant would let a Sales User delete rows of a Confirmed order directly. The caller's
right to delete the deal is decided first, from their own grants; the order is then loaded as the
system user (`VetoReader`, as the order vetoes read Deals), and orders still refuses a booked order.
The facts read (lock statuses, stage history, order status) runs as the system user for the same
reason. Integration check DD8 pins that neither role may delete order rows.

Pinned by `DealDelete.test.ts` and integration checks DD1-DD8.

---

## D-DASH2 — Every dashboard figure is bounded by the period, each on its own date

**Ruling (bc-aidp-next-golive#350):** the Deals dashboard's period bounds every figure that answers
"how are we doing" or "what is coming". Won counts wins whose `ActualCloseDate` is in the period. The
open figures — Commit, Open pipeline, Weighted pipeline, the forecast's open segments, Open deals by
stage, Commit by deal owner and the dated Expected to close buckets — count open deals whose
`ExpectedCloseDate` is in the period. All time is the whole book.

It reverses the earlier rule that open figures describe the current book whatever the period. That
rule was internally consistent, but a forecast labelled "this quarter" that counts deals expected to
close years out reads as wrong to everyone who looks at it, and the tester report said so.

Three consequences, each deliberate:

- **An open deal with no expected close date belongs to no bounded period.** It is not counted in a
  bounded forecast; the forecast card says how many there are, and they are listed under Needs
  attention's "No close date" and the "No date" bucket, which ignore the period.
- **Needs attention is about today, not the period.** Past close date, No owner, No close date and Idle
  past stage limit follow the filter bar but not the period: a deal that needs a person needs one
  whatever quarter is being read.
- **The dated buckets intersect with the period.** Under a past period, Next 7 days and Rest of month
  read empty, because nothing expected to close in a past quarter is still ahead.

The filters (selling company, product company, deal owner, pipeline) and the period are applied by the
queries (`Sales: Dashboard Summary`, `Sales: Win Rate by Count and Value`, `Sales: Deal Roster`), and the
deal list under the tiles is filtered with the same predicate on the server, so a tile and its list
agree. The forecast snapshot and `Sales: Forecast by Category` are unchanged.

---

## D-BOARD2 — The Board reads the section's filter bar, and its period bounds the closed columns

**Ruling (bc-aidp-next-golive#351):** the Dashboard and the Board share one filter bar and one selection,
held by the Sales section and kept in its URL. Changing a filter on either page changes it on the other,
and a link copied on one opens the other with the same filters. On the Board:

- **Period bounds the closed columns only.** A closed deal shows when it closed in the period; every open
  deal shows whatever the period, as before. This reverses bizapps-sales#209's rule that the Board
  always shows the current fiscal quarter's closed deals. The default period is still This quarter, so
  the Board looks the same until someone picks another period; All time loads every closed deal.
- **Selling company and Pipeline decide the tabs.** The Board draws one pipeline's stages at a time. Its
  tabs are the picked pipelines, else the picked companies' pipelines, else every pipeline; with one,
  there are no tabs and that pipeline's name is shown in their place. The Board's own Company picker is
  gone.
- **Pipeline "All" includes pipelines flagged out of the forecast**, as the Board always has. The
  Dashboard leaves them out of its figures; that difference is about forecasting, not about which deals
  exist, so it stays.
- **The Inspect slice stays Dashboard-only**, and All deals keeps its own grid filters.

---

---

## Promoting an existing Organization or Person into sales (2026-11-11)

Sales Accounts and Sales Contacts are IS-A subtypes: `SalesAccount.ID` **is** `Organization.ID`, and
`SalesContact.ID` **is** `Person.ID`. So a company or person bizapps-common already holds does not need
re-entering to become a sales record — it needs **promoting**, which inserts only the subtype row and
leaves the parent untouched. `IS4` and `IS5` prove the mechanism; these rulings decide the product
around it. The sequence is MJ's and is not ours to vary: `NewRecord()`, `AttachToParent`, the child's
own fields, `Save()`.

### D-PR1 — A promotion prefills Account Type and nothing else

**Decision:** promoting an Organization sets `AccountTypeID` to the `AccountType` row carrying
`IsProspect = 1`. `LifecycleStageTypeID`, `OwnerEmployeeID` and `Territory` stay null. When no row
carries the flag, Account Type stays null too — never a fallback to the name `Prospect`. Promoting a
Person sets nothing.

**Why:** every one of those columns is nullable, so a blank promotion is already legal and the rep
finishes the record on the form. Account Type is the one field where a default is safe: "we are now
selling to this company" is the entire content of the act of promoting, and `IsProspect` is that
statement expressed as a behaviour flag. The others are not. An owner assigned by whoever promoted is
an attribution claim, and `DealTeamMember` — not a stamped column — is the source of truth for who owns
what. A lifecycle stage would have to be inferred from `DisplayRank`, because `LifecycleStageType` has
no `IsDefault` column; "lowest rank with no qualification flags" is a guess about the seeds, and it
would assert that a company somebody is already selling to is a fresh subscriber.

> Found by flag, never by name (Rule 2), and **filtered, not counted**: "exactly one row is flagged"
> is a statement about today's seeds. Two flagged rows is a seeding error this cannot fix, so it takes
> the lowest `DisplayRank` and breaks ties on ID — a stable answer rather than whichever row the view
> happened to return first.

### D-PR2 — The deal's pickers stay restricted; promotion sits BESIDE the field

**Decision:** the account and contact pickers on the deal form continue to offer only Organizations and
People that already have their sales row. A promotable record is reached from a link under the field,
which opens a sales-owned dialog reading `Sales: Party Lookup Promotable {Accounts,Contacts}` — the
exact complement of the picker's own queries.

**Why, and this reverses the first instinct:** the obvious design is to show promotable rows *in* the
picker, marked. It cannot be done safely. That picker is common's `bizapps-party-field`, whose row
template is compiled into the component — no row template input, no chips, no per-row action and no
`BeforeSelect` hook. A promotable row placed there would therefore be **selectable**, setting
`Deal.AccountID` to a row the server must refuse, which is precisely what `PL1` and `PL3` exist to
prevent. Relaxing the picker's `EXISTS` is a one-token change that reads like an improvement and
removes a guarantee.

A separate query and a sales-owned dialog keep that guarantee whole and still answer the real
complaint (golive#259): the rep who cannot find a company does not conclude it needs promoting, they
create a second one. `PL7` and `PL8` assert the pair **partitions** the set — disjoint and covering —
so relaxing the picker's filter cannot stay green.

> The in-picker version needs an upstream contract from common-ng (a row-action or `BeforeSelect`
> seam). That is worth asking for; it is not worth forking the control or reverting to the
> `%term%`-unordered-20-row FK picker that golive#372 replaced.

### D-PR3 — All three entry points ship together

**Decision:** promotion is reachable from the Organization or Person record (a form panel), from the
Sales Accounts and Contacts rail pages (an **Add existing** button beside **New**), and from the deal
form under the party field.

**Why:** they are three different moments, not three styles of one button. The record surface is where
someone browsing a company decides to sell to it; the rail pages are where someone deliberately
onboarding accounts works; the deal form is where the need is discovered under time pressure. Omitting
any one sends that user to re-entry, which is the duplicate this feature removes. The record-surface
one needs no change to bizapps-common: `@RegisterClassEx(BaseFormPanel, { entity: … })` already lets
this app contribute onto another's form, which `party-deals.panels.ts` has done since golive#372.

> The panel renders **nothing** once the record is promoted, and nothing while the existence check is
> unanswered. An unanswered check must not offer a promotion: `AttachToParent` returns true for an
> already-promoted record — it only asks whether the PARENT exists — so a second promotion reaches the
> database and dies on a raw primary-key violation. The pre-check is what turns that into a sentence.

### D-PR4 — Promotion carries no new authorization

**Decision:** no `MJ.BizApps.Sales.*.Promote` authorization. Anyone who can create a Sales Account or
Sales Contact can promote one.

**Why:** promotion and creation produce the same row with the same permissions; the only difference is
whether the parent already existed. An authorization separating them would assert that reusing an
existing company is more sensitive than inventing a new one, which is backwards — re-entry is the
outcome being prevented. It would also have to be granted to `Sales User` on day one for D-PR3 to work
at all, so it would gate nothing while adding a surface to maintain.

> Promotion writes only the subtype row. It never updates the parent Organization or Person, so it does
> not need — and must not acquire — write permission on another app's entity.

> **Undo is not symmetric, so do not add one casually.** `IS8` records that deleting a Sales Contact
> which is its Person's only subtype deletes the Person too. An "undo promotion" built from a child
> delete can therefore destroy a record this app does not own.

### D-PR5 — One dialog finds, promotes or creates; the picker's own Create is removed

**Decision:** the promote dialog lists **both** halves — parties that already have their sales row,
badged and selectable outright, and those that do not, which promote on selection. When a search
matches nothing it offers to create a new one. The deal form's pickers pass `[AllowCreate]="false"`,
so creating a party is reachable only through this dialog.

**Why:** D-PR2 kept the picker honest by withholding rows it cannot store, but that left the rep with
a control that says "no matches" and a separate route whose name presumes the answer — they had to
know *why* the company was missing before choosing where to look. Showing both states answers that
instead of asking it: "is this company already an account?" is the thing they came to find out.

Selecting an existing account writes **nothing**. Promotion is for the other half only, which is also
what keeps `PromoteParty`'s second-promotion refusal from ever being needed here.

Creation moved off the picker for the same reason it exists at all. The picker's built-in Create row
is offered *while matches are still on screen*, so it competes with the record the rep is looking
for — which is how golive#259's duplicate was made. In the dialog it appears only **after** a search
has returned nothing, so it is the last resort rather than the first.

> The merged list needs no de-duplication and cannot be missing a row, because the two queries are
> the exact complement of one another — the partition `PL7`/`PL8` assert. The test is what lets the
> union be taken on trust.

> **The search box is the name.** A second field asking for what the rep has already typed is
> friction at the moment they just want to get on with the deal, so Create takes the term.
>
> A Person is the awkward case: `FirstName` and `LastName` are both NOT NULL and `Person.DisplayName`
> is a persisted computed column that must never be written, so one string has to become two. It
> splits on the FIRST run of whitespace — `Grace Hopper` gives Grace / Hopper, and
> `Juan Carlos de la Cruz` gives Juan / `Carlos de la Cruz`, which keeps a compound surname whole.
> A single word cannot produce a last name, so Create stays disabled and says so rather than
> inventing one. Splitting is a guess, and this is the one place the app makes it; a rep who needs a
> different split edits the contact, where the fields are separate.


## D-PS1 — A deal's payment schedule is its order's schedule (golive#507, 2026-12-04)

**Decision:** the deal form shows and edits the installments on the deal's own order, in orders'
payment schedule editor (`mjo-payment-schedule-editor`). Nothing copies rows from
`DealPaymentSchedule` to the order any more: not at Close Won, not on a save of a won deal, not when a
single row is saved. The table, its entity and the `PaymentSchedule` collection stay, unused, and can be
dropped in a later release.

**Why:** the deal's lines were already the order's lines; the schedule was the one thing a deal still
kept a second copy of (golive#290). The copy held only a date, an amount and a description, so every
re-send overwrote what the order's schedule knows beyond that: which lines an installment bills and what
its invoice says (golive#505). And the two could be edited in different places and disagree.

**Close Won checks the order's schedule.** While the order is a draft or a quote, orders accepts a
schedule that does not add up yet, so a rep can enter installments before the lines are final. A won
stage that books the order would be refused by orders for such a schedule, but that refusal is only a
warning on the deal (D-OS1). So `Sales.CloseDeal` asks first and refuses the close, with orders' own
figures and sentences (`ScheduleGap`, `ScheduleDraftProblems`); sales adds up nothing (rule 1). An order
with no installments passes: it is billed in full.

> `PaymentSchedule` is still listed in `LOCK_EDITABLE_COMPANIONS`. It no longer matters to billing; it is
> left so rows written before this change can still be corrected or removed on a closed deal.

> **Not done here:** `vwDeals.HasPaymentSchedule` still reads the deal's own table, so it is false for a
> deal scheduled after this change. Repointing it needs a migration and is a separate change. The demo
> and showcase seeds still write their schedules to the deal's own table.
