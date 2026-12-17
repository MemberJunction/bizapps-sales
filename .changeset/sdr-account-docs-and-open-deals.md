---
"@mj-biz-apps/sales-entities": minor
---

Add `AccountDocumentType`, `SalesAccountDocument`, `SalesContact.DossierArtifactID`, `SalesEngineBase` caching for `AccountDocumentType`, and the `FindOpenDealsForParty` helper:
- `AccountDocumentType` taxonomy lookup (using MJ's default `Catalog` record access model) seeded via metadata with `ACCOUNT_PLAN`, `ACCOUNT_DOSSIER`, and `STRAWMAN`, and cached in `SalesEngineBase` (`AccountDocumentTypes`, `ActiveAccountDocumentTypes`, `AccountDocumentTypeById`, `AccountDocumentTypeByCode`).
- `SalesAccountDocument` linking `SalesAccount`, `AccountDocumentType`, and `MJ: Artifacts` with filtered unique index `UX_SalesAccountDocument_AccountType_Active` (`WHERE IsActive = 1`), flipped to `RecordGrant` by entity ID in `V202612171220__v7.2.x__SalesAccountDocument_RecordGrant.sql` with `ParentInherit` access policy inheriting from `SalesAccount`, and `ReadRLSFilterID`, `CreateRLSFilterID`, and `UpdateRLSFilterID` on `Sales User` and `UI` permissions (`Sales Admin` unfiltered).
- `SalesContact.DossierArtifactID` nullable FK to `MJ: Artifacts` (indexed by CodeGen's `IDX_AUTO_MJ_FKEY_SalesContact_DossierArtifactID`).
- `FindOpenDealsForParty(party, provider, contextUser)` returning a discriminated union (`{ Status: 'Ok'; HasOpenDeal; OpenDeals } | { Status: 'ReadFailed'; ErrorMessage }`), reading `DealStatusTypes` from `SalesEngineBase`, filtering wave-1 `Deals` server-side to non-closed status types, passing `IgnoreMaxRows: true` on every query, chunking wave-2 `ID IN` lookups, and failing closed (`ReadFailed`) on invalid UUIDs, empty/blank party input, missing wave-2 deal IDs, or any failed/partial batch.
