import { readdirSync, readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { beforeAll, describe, expect, it } from 'vitest';
import { EntityInfo } from '@memberjunction/core';
import { ClientClauseScreen } from '@memberjunction/generic-database-provider';
import { LoadQueryTooling, ReadRegisteredEntities, Renderings, type Dialect, type QueryTooling } from './savedQueries';

/**
 * #352: Every Sales saved query ships a PostgreSQL variant in `MJ: Query SQLs`, free of T-SQL
 * constructs, that passes MJ's PostgreSQL parser and relation gate.
 */

const REPO = new URL('../../../../', import.meta.url);
const QUERIES = new URL('metadata/queries/', REPO);
const PG_DIALECT_LOOKUP = '@lookup:MJ: SQL Dialects.PlatformKey=postgresql';

interface QueryRecord {
    fields: Record<string, unknown>;
    relatedEntities?: Record<string, Array<{ fields: Record<string, unknown>; primaryKey?: Record<string, unknown> }>>;
}

interface PgQueryVariant {
    MetadataFile: string;
    Name: string;
    File: string;
    SQL: string;
    DialectRef: string;
}

function readPgVariants(): PgQueryVariant[] {
    const files = readdirSync(QUERIES).filter((f) => f.startsWith('.') && f.endsWith('.json') && f !== '.mj-sync.json').sort();
    return files.flatMap((file) => {
        const records = JSON.parse(readFileSync(new URL(file, QUERIES), 'utf8')) as QueryRecord[];
        return records.map(({ fields, relatedEntities }) => {
            const sqlEntries = relatedEntities?.['MJ: Query SQLs'] ?? [];
            const pgEntry = sqlEntries.find((e) => String(e.fields?.SQLDialectID) === PG_DIALECT_LOOKUP);
            const sqlRef = String(pgEntry?.fields?.SQL ?? '');
            const sqlFile = sqlRef.startsWith('@file:') ? sqlRef.slice('@file:'.length) : '';
            return {
                MetadataFile: file,
                Name: String(fields.Name),
                File: sqlFile,
                SQL: sqlFile ? readFileSync(new URL(sqlFile, QUERIES), 'utf8') : '',
                DialectRef: String(pgEntry?.fields?.SQLDialectID ?? ''),
            };
        });
    });
}

const PG_QUERIES = readPgVariants();
// PostgreSQL folds unquoted BizApps schema names to lowercase.
const PG_ENTITIES: EntityInfo[] = ReadRegisteredEntities().map(
    (e) =>
        new EntityInfo({
            ID: e.ID,
            Name: e.Name,
            SchemaName: e.SchemaName.toLowerCase(),
            BaseTable: e.BaseTable,
            BaseView: e.BaseView,
        }),
);

let tooling: QueryTooling;
let pgDialect: Dialect;

beforeAll(async () => {
    tooling = await LoadQueryTooling();
    const gate = createRequire(createRequire(import.meta.url).resolve('@memberjunction/generic-database-provider'));
    const dialects = (await import(pathToFileURL(gate.resolve('@memberjunction/sql-dialect')).href)) as {
        PostgreSQLDialect: new () => Dialect;
    };
    pgDialect = new dialects.PostgreSQLDialect();
});

const TSQL_PATTERNS: ReadonlyArray<{ name: string; regex: RegExp }> = [
    { name: 'ISNULL(', regex: /\bISNULL\s*\(/i },
    { name: 'DATEFROMPARTS(', regex: /\bDATEFROMPARTS\s*\(/i },
    { name: 'TRY_CONVERT(', regex: /\bTRY_CONVERT\s*\(/i },
    { name: 'DATEDIFF(', regex: /\bDATEDIFF\s*\(/i },
    { name: 'DATEADD(', regex: /\bDATEADD\s*\(/i },
    { name: 'OUTER APPLY', regex: /\bOUTER\s+APPLY\b/i },
    { name: 'CROSS APPLY', regex: /\bCROSS\s+APPLY\b/i },
    { name: 'SELECT TOP', regex: /\bSELECT\s+TOP\s+\d+/i },
    { name: 'SYSDATETIMEOFFSET(', regex: /\bSYSDATETIMEOFFSET\s*\(/i },
    { name: 'bracketed schema', regex: /\[__mj/i },
];

describe('PostgreSQL variants for all Sales saved queries (#352)', () => {
    it('covers every saved query in metadata/queries/', () => {
        expect(PG_QUERIES.length).toBeGreaterThanOrEqual(23);
        for (const q of PG_QUERIES) {
            expect(q.DialectRef, `${q.MetadataFile} must declare a postgresql Query SQLs entry`).toBe(PG_DIALECT_LOOKUP);
            expect(q.File, `${q.MetadataFile} must point to SQL/pg/...`).toMatch(/^SQL\/pg\/.+\.sql$/);
            expect(q.SQL.trim().length, `${q.File} must not be empty`).toBeGreaterThan(0);
        }
    });

    it.each(PG_QUERIES.map((q) => [q.File || q.MetadataFile, q] as const))(
        '%s: contains no T-SQL-only constructs',
        (_label, query) => {
            const hits = TSQL_PATTERNS.filter((p) => p.regex.test(query.SQL)).map((p) => p.name);
            expect(hits).toEqual([]);
        },
    );

    it.each(PG_QUERIES.map((q) => [q.File || q.MetadataFile, q] as const))(
        '%s: every render parses under PostgreSQLDialect and passes the relation gate',
        (_label, query) => {
            const refusals: string[] = [];
            for (const { Label, SQL } of Renderings({ Name: query.Name, File: query.File, SQL: query.SQL, PermittedRoles: [] }, tooling.Templates)) {
                try {
                    ClientClauseScreen.ResolveStatementEntities(SQL, PG_ENTITIES, pgDialect, Label);
                } catch (e) {
                    refusals.push(`${Label}: ${e instanceof Error ? e.message : String(e)}`);
                }
            }
            expect(refusals).toEqual([]);
        },
    );
});
