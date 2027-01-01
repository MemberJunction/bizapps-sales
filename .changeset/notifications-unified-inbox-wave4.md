---
"@mj-biz-apps/sales-core-entities-server": minor
"@mj-biz-apps/sales-server": minor
---

Wave 4A Unified Inbox notifications for BizApps Sales:
- Seed 3 `MJ: User Notification Types` metadata entries (`Sales: Lapsed Close-Date Digest`, `Sales: Deal Assigned / Closed`, `Sales: Won Deal Missing Order`) in `metadata/notification-types/` with Unified Inbox defaults (`DefaultPriority`, `DefaultNeedsAction`, `WrapInBrandKit`, icons, colors, expiry).
- Bridge internal MJ-user `DealDigestRecipient` recipients in `RunLapsedCloseDateDigest` through `NotificationEngine` (`Sales: Lapsed Close-Date Digest`) while keeping external-only email recipients (and `recipientOverride` rehearsals) on `CommunicationEngine`.
- Wire `Sales: Deal Assigned / Closed` through `NotificationEngine` in `DealTeamMemberEntityServer` (excluding self-assignment) and `DealEntityServer` / `CloseDealOperation` (on Closed Won and Closed Lost transitions without duplicating `CloseWonTaskService` tasks).
- Wire `Sales: Won Deal Missing Order` through `NotificationEngine` in `DetectWonDealsWithUnconfirmedOrdersAction` to alert the deal owner and Sales Ops on newly raised missing/unconfirmed order exceptions.
- Pass forward-compatible `ExtendedSendNotificationParams` (`priority`, `needsAction`, `sourceApplicationId`, `resourceEntityName`, `resourceRecordId`, `resourceConfiguration`) compatible with MJ `6.3.0-edge.7` and `6.3.0-edge.10`.
