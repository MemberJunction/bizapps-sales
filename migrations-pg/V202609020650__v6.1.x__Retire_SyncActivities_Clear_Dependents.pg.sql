-- @mj-pg-provenance: split-bake v1 source=V202609020650__v6.1.x__Retire_SyncActivities_Clear_Dependents.sql source-sha256=d5ee79cdbaa3cbaff7f6fe774358cc1aa1efb10ac8fb9806d255c984ebf10015 mode=baked
-- =============================================================================
-- PostgreSQL counterpart of V202609020650__v6.1.x__Retire_SyncActivities_Clear_Dependents.sql
-- Clears FK dependents (ScheduledJobRun, ActionExecutionLog) blocking the
-- Sales.SyncActivities tombstones in V202609020700__v6.1.x__Metadata_Sync.pg.sql.
-- =============================================================================

SET standard_conforming_strings = on;

DO $mj$
DECLARE
    v_job_id    UUID := '5A1E5000-0000-4000-8000-000000000201';
    v_action_id UUID := '5A1E5000-0000-4000-8000-000000000101';
    v_blocked   TEXT;
BEGIN
    SELECT string_agg(t, ', ')
      INTO v_blocked
      FROM (
          SELECT '__mj.AIAgentRun' AS t
           WHERE EXISTS (
               SELECT 1
                 FROM ${mjSchema}."AIAgentRun" r
                 JOIN ${mjSchema}."ScheduledJobRun" j ON j."ID" = r."ScheduledJobRunID"
                WHERE j."ScheduledJobID" = v_job_id
           )
          UNION ALL
          SELECT '__mj.CompanyIntegrationRun'
           WHERE EXISTS (
               SELECT 1
                 FROM ${mjSchema}."CompanyIntegrationRun" r
                 JOIN ${mjSchema}."ScheduledJobRun" j ON j."ID" = r."ScheduledJobRunID"
                WHERE j."ScheduledJobID" = v_job_id
           )
          UNION ALL
          SELECT '__mj.ProcessRun'
           WHERE EXISTS (
               SELECT 1
                 FROM ${mjSchema}."ProcessRun" r
                 JOIN ${mjSchema}."ScheduledJobRun" j ON j."ID" = r."ScheduledJobRunID"
                WHERE j."ScheduledJobID" = v_job_id
           )
          UNION ALL
          SELECT '__mj.UserRoutineRun'
           WHERE EXISTS (
               SELECT 1
                 FROM ${mjSchema}."UserRoutineRun" r
                 JOIN ${mjSchema}."ActionExecutionLog" l ON l."ID" = r."ActionExecutionLogID"
                WHERE l."ActionID" = v_action_id
           )
          UNION ALL
          SELECT '__mj.ProcessRunDetail'
           WHERE EXISTS (
               SELECT 1
                 FROM ${mjSchema}."ProcessRunDetail" r
                 JOIN ${mjSchema}."ActionExecutionLog" l ON l."ID" = r."ActionExecutionLogID"
                WHERE l."ActionID" = v_action_id
           )
      ) x;

    IF v_blocked IS NOT NULL THEN
        RAISE EXCEPTION 'Cannot retire Sales.SyncActivities: its run history is still referenced by other run records (%). Decide what should happen to those records, then re-run the upgrade.', v_blocked
            USING ERRCODE = 'P0001';
    END IF;

    DELETE FROM ${mjSchema}."ScheduledJobRun"
     WHERE "ScheduledJobID" = v_job_id;

    DELETE FROM ${mjSchema}."ActionExecutionLog"
     WHERE "ActionID" = v_action_id;
END $mj$;
