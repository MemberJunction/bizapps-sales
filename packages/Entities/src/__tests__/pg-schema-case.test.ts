import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { describe, expect, it } from 'vitest';
import { scanPgSql, scanRepo, stripPgComments } from '../../../../scripts/assert-pg-schema-case.mjs';

const REPO_ROOT = fileURLToPath(new URL('../../../../', import.meta.url));

describe('PostgreSQL schema-case scanner (bizapps-sales#647)', () => {
    it('flags double-quoted mixed-case schema qualifiers in top-level statements', () => {
        const sql = [
            'UPDATE "__mj_BizAppsSales"."Pipeline"',
            '   SET "CloseWonPolicy" = NULL;',
            'INSERT INTO "__mj_BizAppsSales"."PipelineCompany" ("ID")',
            'SELECT p."ID" FROM "__mj_BizAppsSales"."Pipeline" p;',
        ].join('\n');

        const hits = scanPgSql(sql);
        expect(hits.map((h) => ({ line: h.line, rule: h.rule }))).toEqual([
            { line: 1, rule: 'quoted-schema-identifier' },
            { line: 3, rule: 'quoted-schema-identifier' },
            { line: 4, rule: 'quoted-schema-identifier' },
        ]);
    });

    it('flags double-quoted mixed-case schema qualifiers inside dynamic EXECUTE strings', () => {
        const sql = [
            'DO $mj$',
            'BEGIN',
            "  EXECUTE 'UPDATE \"__mj_BizAppsTasks\".\"TaskType\" SET \"IsApproval\" = TRUE';",
            'END $mj$;',
        ].join('\n');

        const hits = scanPgSql(sql);
        expect(hits).toHaveLength(1);
        expect(hits[0].line).toBe(3);
        expect(hits[0].rule).toBe('quoted-schema-identifier');
    });

    it('flags mixed-case information_schema table_schema and v_target_schema comparisons', () => {
        const sql = [
            'DO $mj$',
            'DECLARE',
            "  v_target_schema CONSTANT TEXT := '__mj_BizAppsSales';",
            'BEGIN',
            '  IF EXISTS (',
            '    SELECT 1 FROM information_schema.columns',
            "     WHERE table_schema = '__mj_BizAppsTasks'",
            "       AND table_name = 'TaskType'",
            '  ) THEN',
            '    PERFORM 1;',
            '  END IF;',
            'END $mj$;',
        ].join('\n');

        const hits = scanPgSql(sql);
        expect(hits.map((h) => ({ line: h.line, rule: h.rule }))).toEqual([
            { line: 3, rule: 'mixed-case-catalog-schema' },
            { line: 7, rule: 'mixed-case-catalog-schema' },
        ]);
    });

    it('flags mixed-case pg_namespace.nspname, to_regclass, and quoted schema DDL', () => {
        const sql = [
            'CREATE SCHEMA IF NOT EXISTS "__mj_BizAppsSales";',
            'SET search_path TO public, "__mj_BizAppsSales";',
            "SELECT 1 FROM pg_namespace n WHERE n.nspname = '__mj_BizAppsSales';",
            'IF to_regclass(\'"__mj_BizAppsSales"."vwSalesContacts"\') IS NOT NULL THEN PERFORM 1; END IF;',
        ].join('\n');

        const hits = scanPgSql(sql);
        expect(hits.map((h) => ({ line: h.line, rule: h.rule }))).toEqual([
            { line: 1, rule: 'quoted-schema-ddl' },
            { line: 2, rule: 'quoted-schema-ddl' },
            { line: 3, rule: 'mixed-case-nspname' },
            { line: 4, rule: 'quoted-schema-identifier' },
        ]);
    });

    it('scanRepo rejects new mixed-case nspname or quoted schema violations in temp repos', () => {
        const root = mkdtempSync(join(tmpdir(), 'pg-schema-case-'));
        try {
            mkdirSync(join(root, 'migrations-pg'), { recursive: true });
            mkdirSync(join(root, 'scripts'), { recursive: true });
            writeFileSync(
                join(root, 'migrations-pg', 'V202612291200__v7.3.x__Test.pg.sql'),
                "SELECT 1 FROM pg_namespace n WHERE n.nspname = '__mj_BizAppsSales';\n",
            );
            writeFileSync(
                join(root, 'scripts', 'seed-example.pg.sql'),
                'INSERT INTO "__mj_BizAppsSales"."Deal" ("ID") VALUES (gen_random_uuid());\n',
            );

            const result = scanRepo(root);
            expect(result.emptyRoots).toEqual([]);
            expect(result.scanned).toBe(2);
            expect(result.violations.map((v) => ({ file: v.file, rule: v.rule }))).toEqual([
                { file: 'migrations-pg/V202612291200__v7.3.x__Test.pg.sql', rule: 'mixed-case-nspname' },
                { file: 'scripts/seed-example.pg.sql', rule: 'quoted-schema-identifier' },
            ]);
        } finally {
            rmSync(root, { recursive: true, force: true });
        }
    });

    it('accepts unquoted or lowercase schemas, MJ audit columns, placeholders, CanonicalSchemaName, and comments', () => {
        const sql = [
            '-- Historical note: UPDATE "__mj_BizAppsSales"."Pipeline" failed before #647',
            '/* table_schema = \'__mj_BizAppsTasks\' inside a block comment */',
            'CREATE SCHEMA IF NOT EXISTS __mj_BizAppsSales;',
            'SET search_path TO __mj_BizAppsSales, public;',
            'UPDATE __mj_BizAppsSales."Pipeline" SET "__mj_UpdatedAt" = NOW();',
            'UPDATE "__mj_bizappssales"."PipelineCompany" SET "__mj_CreatedAt" = NOW();',
            "INSERT INTO \"__mj\".\"SchemaInfo\" (\"SchemaName\", \"CanonicalSchemaName\") VALUES ('__mj_bizappssales', '__mj_BizAppsSales');",
            "SELECT 1 FROM information_schema.columns WHERE table_schema = '__mj_bizappstasks';",
            "SELECT 1 FROM pg_namespace n WHERE n.nspname = '${mjSchema}';",
            "SELECT 1 FROM pg_namespace n WHERE n.nspname = '__mj_bizappssales';",
            'CREATE OR REPLACE FUNCTION __mj_bizappssales."trgTest"() RETURNS TRIGGER LANGUAGE plpgsql SET search_path = pg_catalog, __mj, pg_temp AS $fn$ BEGIN PERFORM 1 WHERE o."ID" = n."ID"; END; $fn$;',
        ].join('\n');

        expect(scanPgSql(sql)).toEqual([]);
    });

    it('preserves line count when stripping single-line and nested block comments', () => {
        const sql = "line1 -- comment\n/* outer /* inner\nstill comment */ end */\n'not -- a comment'\nline5";
        const stripped = stripPgComments(sql);
        expect(stripped.split('\n')).toHaveLength(sql.split('\n').length);
        expect(stripped).toContain("'not -- a comment'");
    });
});

describe('Repository PostgreSQL SQL files follow lowercase/unquoted schema casing', () => {
    it('V202610131845 and V202611062300 (#647) have zero schema-case violations', () => {
        const files = [
            'migrations-pg/V202610131845__v6.14.x__CloseWonTask_Assignee_Routing.pg.sql',
            'migrations-pg/V202611062300__v6.25.x__Pipeline_Company_Link.pg.sql',
        ];
        for (const relPath of files) {
            const fullPath = `${REPO_ROOT}${relPath}`;
            expect(existsSync(fullPath), `${relPath} must exist`).toBe(true);
            expect(scanPgSql(readFileSync(fullPath, 'utf8')), relPath).toEqual([]);
        }
    });

    it('scripts/seed-sales-deals.pg.sql has zero quoted mixed-case schema references', () => {
        const seedPath = `${REPO_ROOT}scripts/seed-sales-deals.pg.sql`;
        expect(existsSync(seedPath)).toBe(true);
        expect(scanPgSql(readFileSync(seedPath, 'utf8'))).toEqual([]);
    });

    it('all PostgreSQL SQL files across migrations-pg/ and scripts/ pass the gate', () => {
        const result = scanRepo(REPO_ROOT);
        expect(result.emptyRoots).toEqual([]);
        expect(result.scanned).toBeGreaterThanOrEqual(50);
        expect(result.violations).toEqual([]);
    });
});
