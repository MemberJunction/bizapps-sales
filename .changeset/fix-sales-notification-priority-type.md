---
"@mj-biz-apps/sales-core-entities-server": patch
---

Align `NotificationPriority` with `MJUserNotificationEntity['Priority']` (`'Low' | 'Normal' | 'High'`) so `ExtendedSendNotificationParams` compiles cleanly against MJ `next`.
