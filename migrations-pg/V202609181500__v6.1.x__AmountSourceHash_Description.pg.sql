-- @mj-pg-provenance: split-bake v1 source=V202609181500__v6.1.x__AmountSourceHash_Description.sql source-sha256=476781e7857aad33fe137ecc7670dde55586571f067957449b1ae7bf80a613ad mode=baked
-- =============================================================================
-- PostgreSQL counterpart of V202609181500__v6.1.x__AmountSourceHash_Description.sql
-- Corrects the Deal.AmountSourceHash column description.
-- =============================================================================

SET standard_conforming_strings = on;

COMMENT ON COLUMN __mj_bizappssales."Deal"."AmountSourceHash" IS
    'Fingerprint of the embedded order''s line set Amount was computed from. Compare it against the current lines to detect a STALE amount, so the UI can say the products changed after the amount was calculated, instead of showing a number nobody can trace. Without this column Amount becomes a hand-edited field within a month.';
