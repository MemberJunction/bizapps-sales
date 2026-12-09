-- @mj-pg-provenance: split-bake v1 source=V202608211200__v0.1.x__DealStageEvent_Amount_Provenance.sql source-sha256=5f690717a70755c64bad292fc5ebf4cb674a4e08a40b629fd51f4380ba07216c mode=baked
-- =============================================================================
-- PostgreSQL counterpart of V202608211200__v0.1.x__DealStageEvent_Amount_Provenance.sql
-- Adds DealStageEvent.AmountAtTransitionIsComputed (idempotently; already present
-- in the baked baseline V202608042101), attaches its column comment, and ensures
-- the EntityField metadata row exists. Native PG CRUD functions and base view
-- already include AmountAtTransitionIsComputed from the baked baseline.
-- =============================================================================

SET standard_conforming_strings = on;

ALTER TABLE __mj_bizappssales."DealStageEvent"
    ADD COLUMN IF NOT EXISTS "AmountAtTransitionIsComputed" BOOLEAN NULL;

COMMENT ON COLUMN __mj_bizappssales."DealStageEvent"."AmountAtTransitionIsComputed" IS
    'Whether AmountAtTransition came from the orders engine (1) or was stated by a person (0). NULL means the transition was recorded before this was tracked — it is not backfillable, because Deal.AmountIsComputed describes the deal as it is now, not as it was at the close.';

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM "__mj"."Entity" WHERE "ID" = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF')
       AND NOT EXISTS (
           SELECT 1 FROM "__mj"."EntityField"
            WHERE "ID" = 'b7f4a1c2-3d5e-4a68-9c07-1e2f3a4b5c6d'
               OR ("EntityID" = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF' AND "Name" = 'AmountAtTransitionIsComputed')
       )
    THEN
        INSERT INTO "__mj"."EntityField"
        (
            "ID", "EntityID", "Sequence", "Name", "DisplayName", "Description", "Type", "Length",
            "Precision", "Scale", "AllowsNull", "DefaultValue", "AutoIncrement", "AllowUpdateAPI",
            "IsVirtual", "IsComputed", "RelatedEntityID", "RelatedEntityFieldName", "IsNameField",
            "IncludeInUserSearchAPI", "IncludeRelatedEntityNameFieldInBaseView", "DefaultInView",
            "IsPrimaryKey", "IsUnique", "RelatedEntityDisplayType", "__mj_CreatedAt", "__mj_UpdatedAt"
        )
        VALUES
        (
            'b7f4a1c2-3d5e-4a68-9c07-1e2f3a4b5c6d',
            '5AC3D14E-A9BA-4667-AF73-5928DAE446BF',
            (SELECT COALESCE(MAX("Sequence"), 0) FROM "__mj"."EntityField"
              WHERE "EntityID" = '5AC3D14E-A9BA-4667-AF73-5928DAE446BF') + 10,
            'AmountAtTransitionIsComputed',
            'Amount At Transition Is Computed',
            'Whether AmountAtTransition came from the orders engine (1) or was stated by a person (0). NULL means the transition predates the column.',
            'bit',
            1,
            1,
            0,
            TRUE,
            NULL,
            FALSE,
            TRUE,
            FALSE,
            FALSE,
            NULL,
            NULL,
            FALSE,
            FALSE,
            FALSE,
            FALSE,
            FALSE,
            FALSE,
            'Search',
            NOW() AT TIME ZONE 'UTC',
            NOW() AT TIME ZONE 'UTC'
        );
    END IF;
END $$;
