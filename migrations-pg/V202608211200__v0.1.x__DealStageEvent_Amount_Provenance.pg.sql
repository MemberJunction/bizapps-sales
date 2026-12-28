-- @mj-pg-provenance: split-bake v1 source=V202608211200__v0.1.x__DealStageEvent_Amount_Provenance.sql source-sha256=5f690717a70755c64bad292fc5ebf4cb674a4e08a40b629fd51f4380ba07216c mode=hand-finished
-- =============================================================================
-- PostgreSQL counterpart of V202608211200__v0.1.x__DealStageEvent_Amount_Provenance.sql
-- Adds DealStageEvent.AmountAtTransitionIsComputed (idempotently; already present
-- in the baked baseline V202608042101), attaches its column comment, ensures
-- the EntityField metadata row exists, and updates spCreateDealStageEvent /
-- spUpdateDealStageEvent to accept p_amountattransitioniscomputed (+ _clear).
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

-- Update spCreateDealStageEvent and spUpdateDealStageEvent to include AmountAtTransitionIsComputed
DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT oid::regprocedure AS sig
             FROM pg_proc
             WHERE proname = 'spCreateDealStageEvent'
               AND pronamespace = '__mj_bizappssales'::regnamespace
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spCreateDealStageEvent"(
    p_id UUID DEFAULT NULL,
    p_dealid UUID DEFAULT NULL,
    p_fromstageid_clear boolean DEFAULT false,
    p_fromstageid UUID DEFAULT NULL,
    p_tostageid_clear boolean DEFAULT false,
    p_tostageid UUID DEFAULT NULL,
    p_fromdealstatustypeid_clear boolean DEFAULT false,
    p_fromdealstatustypeid UUID DEFAULT NULL,
    p_todealstatustypeid_clear boolean DEFAULT false,
    p_todealstatustypeid UUID DEFAULT NULL,
    p_changedbyuserid_clear boolean DEFAULT false,
    p_changedbyuserid UUID DEFAULT NULL,
    p_changedat TIMESTAMPTZ DEFAULT NULL,
    p_daysinpreviousstage_clear boolean DEFAULT false,
    p_daysinpreviousstage int DEFAULT NULL,
    p_amountattransition_clear boolean DEFAULT false,
    p_amountattransition decimal(19, 4) DEFAULT NULL,
    p_amountattransitioniscomputed_clear boolean DEFAULT false,
    p_amountattransitioniscomputed boolean DEFAULT NULL,
    p_probabilityattransition_clear boolean DEFAULT false,
    p_probabilityattransition decimal(5, 2) DEFAULT NULL,
    p_notes_clear boolean DEFAULT false,
    p_notes TEXT DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwDealStageEvents" AS $$
DECLARE
    v_new_id UUID;
BEGIN
    v_new_id := COALESCE(p_id, gen_random_uuid());
    INSERT INTO "__mj_bizappssales"."DealStageEvent"
        (
            "ID",
            "DealID",
            "FromStageID",
            "ToStageID",
            "FromDealStatusTypeID",
            "ToDealStatusTypeID",
            "ChangedByUserID",
            "ChangedAt",
            "DaysInPreviousStage",
            "AmountAtTransition",
            "AmountAtTransitionIsComputed",
            "ProbabilityAtTransition",
            "Notes"
        )
    VALUES
        (
            v_new_id,
            p_dealid,
            CASE WHEN p_fromstageid_clear = true THEN NULL ELSE COALESCE(p_fromstageid, NULL) END,
            CASE WHEN p_tostageid_clear = true THEN NULL ELSE COALESCE(p_tostageid, NULL) END,
            CASE WHEN p_fromdealstatustypeid_clear = true THEN NULL ELSE COALESCE(p_fromdealstatustypeid, NULL) END,
            CASE WHEN p_todealstatustypeid_clear = true THEN NULL ELSE COALESCE(p_todealstatustypeid, NULL) END,
            CASE WHEN p_changedbyuserid_clear = true THEN NULL ELSE COALESCE(p_changedbyuserid, NULL) END,
            COALESCE(p_changedat, NOW() AT TIME ZONE 'UTC'),
            CASE WHEN p_daysinpreviousstage_clear = true THEN NULL ELSE COALESCE(p_daysinpreviousstage, NULL) END,
            CASE WHEN p_amountattransition_clear = true THEN NULL ELSE COALESCE(p_amountattransition, NULL) END,
            CASE WHEN p_amountattransitioniscomputed_clear = true THEN NULL ELSE COALESCE(p_amountattransitioniscomputed, NULL) END,
            CASE WHEN p_probabilityattransition_clear = true THEN NULL ELSE COALESCE(p_probabilityattransition, NULL) END,
            CASE WHEN p_notes_clear = true THEN NULL ELSE COALESCE(p_notes, NULL) END
        );

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwDealStageEvents"
    WHERE "ID" = v_new_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spCreateDealStageEvent" TO "cdp_Developer", "cdp_Integration";

DO $do$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT oid::regprocedure AS sig
             FROM pg_proc
             WHERE proname = 'spUpdateDealStageEvent'
               AND pronamespace = '__mj_bizappssales'::regnamespace
    LOOP
        EXECUTE 'DROP FUNCTION ' || r.sig::text;
    END LOOP;
END
$do$;

CREATE OR REPLACE FUNCTION "__mj_bizappssales"."spUpdateDealStageEvent"(
    p_id UUID,
    p_dealid UUID DEFAULT NULL,
    p_fromstageid_clear boolean DEFAULT false,
    p_fromstageid UUID DEFAULT NULL,
    p_tostageid_clear boolean DEFAULT false,
    p_tostageid UUID DEFAULT NULL,
    p_fromdealstatustypeid_clear boolean DEFAULT false,
    p_fromdealstatustypeid UUID DEFAULT NULL,
    p_todealstatustypeid_clear boolean DEFAULT false,
    p_todealstatustypeid UUID DEFAULT NULL,
    p_changedbyuserid_clear boolean DEFAULT false,
    p_changedbyuserid UUID DEFAULT NULL,
    p_changedat TIMESTAMPTZ DEFAULT NULL,
    p_daysinpreviousstage_clear boolean DEFAULT false,
    p_daysinpreviousstage int DEFAULT NULL,
    p_amountattransition_clear boolean DEFAULT false,
    p_amountattransition decimal(19, 4) DEFAULT NULL,
    p_amountattransitioniscomputed_clear boolean DEFAULT false,
    p_amountattransitioniscomputed boolean DEFAULT NULL,
    p_probabilityattransition_clear boolean DEFAULT false,
    p_probabilityattransition decimal(5, 2) DEFAULT NULL,
    p_notes_clear boolean DEFAULT false,
    p_notes TEXT DEFAULT NULL
) RETURNS SETOF "__mj_bizappssales"."vwDealStageEvents" AS $$
DECLARE
    v_updated_count INTEGER;
BEGIN
    UPDATE "__mj_bizappssales"."DealStageEvent"
    SET
        "DealID" = COALESCE(p_dealid, "DealID"),
        "FromStageID" = CASE WHEN p_fromstageid_clear = true THEN NULL ELSE COALESCE(p_fromstageid, "FromStageID") END,
        "ToStageID" = CASE WHEN p_tostageid_clear = true THEN NULL ELSE COALESCE(p_tostageid, "ToStageID") END,
        "FromDealStatusTypeID" = CASE WHEN p_fromdealstatustypeid_clear = true THEN NULL ELSE COALESCE(p_fromdealstatustypeid, "FromDealStatusTypeID") END,
        "ToDealStatusTypeID" = CASE WHEN p_todealstatustypeid_clear = true THEN NULL ELSE COALESCE(p_todealstatustypeid, "ToDealStatusTypeID") END,
        "ChangedByUserID" = CASE WHEN p_changedbyuserid_clear = true THEN NULL ELSE COALESCE(p_changedbyuserid, "ChangedByUserID") END,
        "ChangedAt" = COALESCE(p_changedat, "ChangedAt"),
        "DaysInPreviousStage" = CASE WHEN p_daysinpreviousstage_clear = true THEN NULL ELSE COALESCE(p_daysinpreviousstage, "DaysInPreviousStage") END,
        "AmountAtTransition" = CASE WHEN p_amountattransition_clear = true THEN NULL ELSE COALESCE(p_amountattransition, "AmountAtTransition") END,
        "AmountAtTransitionIsComputed" = CASE WHEN p_amountattransitioniscomputed_clear = true THEN NULL ELSE COALESCE(p_amountattransitioniscomputed, "AmountAtTransitionIsComputed") END,
        "ProbabilityAtTransition" = CASE WHEN p_probabilityattransition_clear = true THEN NULL ELSE COALESCE(p_probabilityattransition, "ProbabilityAtTransition") END,
        "Notes" = CASE WHEN p_notes_clear = true THEN NULL ELSE COALESCE(p_notes, "Notes") END
    WHERE
        "ID" = p_id;

    GET DIAGNOSTICS v_updated_count = ROW_COUNT;

    IF v_updated_count = 0 THEN
        RETURN;
    END IF;

    RETURN QUERY
    SELECT * FROM "__mj_bizappssales"."vwDealStageEvents"
    WHERE "ID" = p_id;
END;
$$ LANGUAGE plpgsql;
GRANT EXECUTE ON FUNCTION "__mj_bizappssales"."spUpdateDealStageEvent" TO "cdp_Developer", "cdp_Integration";
