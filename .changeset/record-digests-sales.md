---
"@mj-biz-apps/sales-server": minor
---

Add BizApps Sales Record Digest declarative metadata (`sales.deal.briefing` type and `sales.org.deals`, `sales.person.deals`, `sales.deal.briefing.context` sources), teardown roots, and server-side source providers enforcing MJ's shared-digest audience rule (skipping related entities with read RLS filters before querying on shared Organization/Person digests, projecting `BuildUser ∩ ReaderRole` entity and field-level security including encrypted/denied columns across all three providers, and preserving `sales.deal.briefing` under root-Deal live RLS with verified parent-inherited child filters), semantic status filtering via `SalesEngineBase`, cumulative examined-record budgets, centralized deadline checks, and startup-order-independent registry wiring.
