-- =============================================================================
-- Migration: V202612171220__v7.2.x__SalesAccountDocument_RecordGrant.sql
-- Description: Flip MJ_BizApps_Sales: Sales Account Documents to RecordGrant
--              by entity ID (inherits from SalesAccount via ParentInherit).
-- =============================================================================

UPDATE [${mjSchema}].[Entity]
   SET [RecordAccessModel] = N'RecordGrant'
 WHERE [ID] = '214A2FF7-F3B3-4AE7-B24A-98A7B09A85B9';
GO
