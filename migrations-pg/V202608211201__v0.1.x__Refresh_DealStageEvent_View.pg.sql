-- @mj-pg-provenance: split-bake v1 source=V202608211201__v0.1.x__Refresh_DealStageEvent_View.sql source-sha256=0144b12d0411ed49b149ad82c6ef549c930f9475ea9d951cd36f70418f31d1ef mode=baked
-- =============================================================================
-- PostgreSQL counterpart of V202608211201__v0.1.x__Refresh_DealStageEvent_View.sql
--
-- SQL Server required EXEC sp_refreshview to rebind SELECT d.* on vwDealStageEvents
-- after adding AmountAtTransitionIsComputed. In PostgreSQL, V202608042101 already
-- created the column and baked vwDealStageEvents with AmountAtTransitionIsComputed
-- included, so no view refresh is needed.
-- =============================================================================

SELECT 1;
