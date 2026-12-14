/**
 * Every saved query this app ships passes MemberJunction's relation gate (bizapps-sales#690).
 *
 * MJ 6.3 checks a saved query's rendered SQL before it runs it for a user who is neither Owner nor
 * System (`GenericDatabaseProvider.findUnrecognizedRelationError`, MemberJunction/MJ#7624). Every
 * relation in FROM or JOIN must be a registered entity's view or table. A table function is refused,
 * whatever it reads: `CROSS JOIN [__mj_BizAppsCommon].[fnBusinessToday]() AS bt` made `Sales: Deal
 * Roster`, `Sales: Dashboard Summary` and `Sales: Won Deals With Unconfirmed Orders` answer "does not
 * exist or you do not have permission to run it", so Sales > Dashboard and Sales > Board were empty
 * for every ordinary user.
 *
 * WHY NOTHING CAUGHT IT. The integration runner runs its checks as the Owner user
 * (`test-harnesses/integration.mjs`), and the gate exempts Owner and System. The Playwright harness
 * logs in as whoever ran `test:explorer:auth`, usually a developer with the Owner type. So every
 * check that ran these queries ran them past the gate.
 *
 * WHAT THIS TEST RUNS IS MJ's GATE, not a copy of its rule: `ClientClauseScreen.ResolveStatementEntities`
 * from the installed `@memberjunction/generic-database-provider`, so an MJ upgrade that tightens the
 * gate fails here first. The SQL is rendered the way `QueryParameterProcessor` renders it (Nunjucks
 * with MJ's own SQL filters), once with no parameters and once with every parameter set, so each
 * `{% if %}` branch is screened.
 *
 * WHAT IT CANNOT SEE: whether a named view or table is registered as an entity on a real host. That is
 * a fact of the database, not of this repo, so the test registers every NAMED relation it finds and
 * checks the rest: that the SQL parses as one safe read, and reads no table function and no row
 * source the gate cannot identify. A query that reads an unregistered view passes here and is refused
 * on a host; only a run as a non-Owner user finds that.
 */
import { readdirSync, readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { beforeAll, describe, expect, it } from 'vitest';
import { EntityInfo, RunQuerySQLFilterManager } from '@memberjunction/core';
import { ClientClauseScreen } from '@memberjunction/generic-database-provider';

/** The subset of the parser's dialect object the gate takes; this test only passes it through. */
type Dialect = Parameters<typeof ClientClauseScreen.ResolveStatementEntities>[2];

interface Relation { SchemaName: string; TableName: string; FunctionName: string; IsCTEReference: boolean }
interface StrictValidator {
    ValidateReadOnlyStatement(sql: string, dialect: Dialect, options: { CollectReads: boolean }):
        { IsValid: boolean; Reads?: { Relations: Relation[] } };
}
interface TemplateEnvironment {
    addFilter(name: string, implementation: (value: unknown) => unknown): void;
    renderString(template: string, context: Record<string, unknown>): string;
}
interface Nunjucks {
    Environment: new (loader: null, options: Record<string, boolean>) => TemplateEnvironment;
}

const QUERY_DIR = new URL('../../../../metadata/queries/SQL/', import.meta.url);
const QUERY_FILES = readdirSync(QUERY_DIR).filter((name) => name.endsWith('.sql')).sort();

/** A value per filter, so a parameter renders to SQL of the kind it is used as. */
const SAMPLE_BY_FILTER: Record<string, unknown> = {
    sqlIn: ['00000000-0000-4000-8000-000000000001'],
    sqlNumber: 30,
};
const SAMPLE_DEFAULT = '2026-01-01';

let validator: StrictValidator;
let dialect: Dialect;
let templates: TemplateEnvironment;

beforeAll(async () => {
    // The parser and dialect the gate itself imports, resolved from the gate's own package.
    const gate = createRequire(createRequire(import.meta.url).resolve('@memberjunction/generic-database-provider'));
    const parser = (await import(pathToFileURL(gate.resolve('@memberjunction/sql-parser')).href)) as {
        StrictFragmentValidator: StrictValidator;
    };
    const dialects = (await import(pathToFileURL(gate.resolve('@memberjunction/sql-dialect')).href)) as {
        SQLServerDialect: new () => Dialect;
    };
    validator = parser.StrictFragmentValidator;
    dialect = new dialects.SQLServerDialect();

    // The Nunjucks MJ's core renders with, set up as `QueryParameterProcessor.environmentFor` sets it.
    const core = createRequire(createRequire(import.meta.url).resolve('@memberjunction/core'));
    const nunjucks = (await import(pathToFileURL(core.resolve('nunjucks')).href)) as { default: Nunjucks };
    templates = new nunjucks.default.Environment(null, {
        autoescape: false,
        throwOnUndefined: true,
        trimBlocks: true,
        lstripBlocks: true,
    });
    for (const filter of RunQuerySQLFilterManager.Instance.GetAllFilters()) {
        if (filter.implementation) templates.addFilter(filter.name, filter.implementation);
    }
});

/**
 * The renders that together reach every branch: no parameters, then every parameter set, once for
 * each value a template compares a parameter to (`Granularity == "year"`, `OpenOnly == "true"`).
 */
function contextsFor(template: string): Record<string, unknown>[] {
    const filterOf = new Map<string, string>();
    for (const m of template.matchAll(/\{\{\s*([A-Za-z]\w*)\s*\|\s*(\w+)/g)) filterOf.set(m[1], m[2]);
    const names = new Set(filterOf.keys());
    for (const tag of template.matchAll(/\{%-?\s*(?:if|elif)\s+([^%]*?)-?%\}/g)) {
        const condition = tag[1].replace(/"[^"]*"|'[^']*'/g, '');
        for (const word of condition.matchAll(/\b[A-Z]\w*\b/g)) names.add(word[0]);
    }
    const compared = [...template.matchAll(/([A-Za-z]\w*)\s*==\s*"([^"]*)"/g)];
    const none = Object.fromEntries([...names].map((name) => [name, null]));
    const all = Object.fromEntries([...names].map((name) => [name, SAMPLE_BY_FILTER[filterOf.get(name) ?? ''] ?? SAMPLE_DEFAULT]));
    if (compared.length === 0) return [none, all];
    return [none, ...compared.map(([, name, value]) => ({ ...all, [name]: value }))];
}

/** Runs `sql` through MJ's gate with every named relation registered; returns the refusal, or null. */
function gateRefusal(sql: string, label: string): string | null {
    const reads = validator.ValidateReadOnlyStatement(sql, dialect, { CollectReads: true }).Reads?.Relations ?? [];
    // One entity per distinct relation: a query that reads a view twice would otherwise register two
    // entities with one name, which the gate refuses as ambiguous.
    const named = new Map<string, Relation>();
    for (const r of reads) {
        if (!r.IsCTEReference && r.TableName) named.set(`${r.SchemaName}.${r.TableName}`.toLowerCase(), r);
    }
    const registered = [...named.values()].map(
        (r, i) => new EntityInfo({ ID: `entity-${i}`, Name: `${r.SchemaName}.${r.TableName}`, SchemaName: r.SchemaName, BaseView: r.TableName }),
    );
    try {
        ClientClauseScreen.ResolveStatementEntities(sql, registered, dialect, label);
        return null;
    } catch (e) {
        return e instanceof Error ? e.message : String(e);
    }
}

describe("every saved query passes MJ's relation gate for a non-Owner user", () => {
    it('finds the saved queries', () => {
        expect(QUERY_FILES.length).toBeGreaterThan(0);
    });

    for (const file of QUERY_FILES) {
        it(`${file}: every render reads only relations the gate can resolve`, () => {
            const template = readFileSync(new URL(file, QUERY_DIR), 'utf8');
            const refusals = contextsFor(template)
                .map((context, i) => gateRefusal(templates.renderString(template, context), `${file} render ${i}`))
                .filter((refusal): refusal is string => refusal !== null);
            expect(refusals).toEqual([]);
        });
    }
});
