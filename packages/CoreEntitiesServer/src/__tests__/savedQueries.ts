/**
 * The saved queries this app ships, the entities a host registers for the relations they read, and
 * MJ's own gate and template renderer, for the tests that check those queries against MJ's rules
 * (`saved-queries-pass-relation-gate.test.ts`, `saved-queries-respect-record-access.test.ts`).
 */
import { readdirSync, readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { EntityInfo, RunQuerySQLFilterManager } from '@memberjunction/core';
import { ClientClauseScreen } from '@memberjunction/generic-database-provider';

/** The subset of the parser's dialect object the gate takes; these tests only pass it through. */
export type Dialect = Parameters<typeof ClientClauseScreen.ResolveStatementEntities>[2];

interface TemplateEnvironment {
    addFilter(name: string, implementation: (value: unknown) => unknown): void;
    renderString(template: string, context: Record<string, unknown>): string;
}
interface Nunjucks {
    Environment: new (loader: null, options: Record<string, boolean>) => TemplateEnvironment;
}

const REPO = new URL('../../../../', import.meta.url);
const QUERIES = new URL('metadata/queries/', REPO);
const MIGRATIONS = new URL('migrations/', REPO);
const SALES_SCHEMA = '__mj_BizAppsSales';
const ROLE_LOOKUP = '@lookup:MJ: Roles.Name=';

/**
 * The roles MJ hosts give an unfiltered read of every BizApps entity. A saved query that reads an
 * entity under a Record Access read filter may be permitted only to these roles: MJ runs a query's
 * SQL as written, with no row filter (MemberJunction/MJ#7528 §8), so any other role would read rows
 * its RunViews hide. The record-access test checks that no sales migration binds a filter to them.
 */
export const UNFILTERED_ROLES: readonly string[] = ['Developer', 'Integration'];

/**
 * Other apps' entities the queries read. A host registers them from those apps' migrations, which
 * this repo does not carry, so they are listed here. `Unfiltered` names the roles whose read is
 * unfiltered, set only where some role's read carries a Record Access filter. Checked on a host built
 * from aidp-next `stage` @ f4bd8bf9 (MJ 6.3.0-edge.4), 2026-12-13. Add an entry only after checking
 * the relation is that entity's base table or base view on a host.
 */
export const FOREIGN_ENTITIES: ReadonlyArray<{
    Name: string; SchemaName: string; BaseTable: string; BaseView: string; Unfiltered?: readonly string[];
}> = [
    { Name: 'MJ: Companies', SchemaName: '__mj', BaseTable: 'Company', BaseView: 'vwCompanies', Unfiltered: ['Developer', 'Integration', 'UI'] },
    { Name: 'MJ: Employees', SchemaName: '__mj', BaseTable: 'Employee', BaseView: 'vwEmployees' },
    { Name: 'MJ: Entities', SchemaName: '__mj', BaseTable: 'Entity', BaseView: 'vwEntities' },
    { Name: 'MJ: Record Changes', SchemaName: '__mj', BaseTable: 'RecordChange', BaseView: 'vwRecordChanges', Unfiltered: ['Finance', 'SLT', 'System Service'] },
    { Name: 'MJ: Users', SchemaName: '__mj', BaseTable: 'User', BaseView: 'vwUsers' },
    { Name: 'MJ_BizApps_Accounting: Currencies', SchemaName: '__mj_BizAppsAccounting', BaseTable: 'Currency', BaseView: 'vwCurrencies' },
    { Name: 'MJ_BizApps_Common: Organizations', SchemaName: '__mj_BizAppsCommon', BaseTable: 'Organization', BaseView: 'vwOrganizations' },
    { Name: 'MJ_BizApps_Common: People', SchemaName: '__mj_BizAppsCommon', BaseTable: 'Person', BaseView: 'vwPeople' },
    { Name: 'MJ_BizApps_Contracts: Contract Types', SchemaName: '__mj_BizAppsContracts', BaseTable: 'ContractType', BaseView: 'vwContractTypes' },
    { Name: 'MJ_BizApps_Contracts: Contracts', SchemaName: '__mj_BizAppsContracts', BaseTable: 'Contract', BaseView: 'vwContracts', Unfiltered: ['Developer', 'Integration'] },
    { Name: 'MJ_BizApps_Orders: Order Headers', SchemaName: '__mj_BizAppsOrders', BaseTable: 'OrderHeader', BaseView: 'vwOrderHeaders', Unfiltered: ['Developer', 'Integration'] },
    { Name: 'MJ_BizApps_Orders: Order Lines', SchemaName: '__mj_BizAppsOrders', BaseTable: 'OrderLine', BaseView: 'vwOrderLines', Unfiltered: ['Developer', 'Integration'] },
    { Name: 'MJ_BizApps_Orders: Products', SchemaName: '__mj_BizAppsOrders', BaseTable: 'Product', BaseView: 'vwProducts', Unfiltered: ['Developer', 'Integration'] },
];

export interface SavedQuery {
    Name: string;
    File: string;
    SQL: string;
    /** Role names of the query's `MJ: Query Permissions` rows; empty when it has none. */
    PermittedRoles: string[];
}

interface QueryRecord {
    fields: Record<string, unknown>;
    relatedEntities?: Record<string, Array<{ fields: Record<string, unknown> }>>;
}

/** The queries metadata/queries/ pushes, with the SQL text each `@file:` points at. */
export function ReadSavedQueries(): SavedQuery[] {
    const files = readdirSync(QUERIES).filter((f) => f.startsWith('.') && f.endsWith('.json') && f !== '.mj-sync.json');
    return files.flatMap((file) => {
        const records = JSON.parse(readFileSync(new URL(file, QUERIES), 'utf8')) as QueryRecord[];
        return records.map(({ fields, relatedEntities }) => {
            const sqlRef = String(fields.SQL);
            if (!sqlRef.startsWith('@file:')) throw new Error(`${file}: expected SQL to be an @file: reference, got '${sqlRef.slice(0, 40)}'`);
            const sqlFile = sqlRef.slice('@file:'.length);
            return {
                Name: String(fields.Name),
                File: sqlFile,
                SQL: readFileSync(new URL(sqlFile, QUERIES), 'utf8'),
                PermittedRoles: (relatedEntities?.['MJ: Query Permissions'] ?? []).map(({ fields: p }) => roleName(file, p.RoleID)),
            };
        });
    });
}

function roleName(file: string, roleRef: unknown): string {
    const ref = String(roleRef);
    if (!ref.startsWith(ROLE_LOOKUP)) throw new Error(`${file}: a Query Permission must name its role as '${ROLE_LOOKUP}<Name>', got '${ref}'`);
    return ref.slice(ROLE_LOOKUP.length);
}

function readMigrations(): string[] {
    return readdirSync(MIGRATIONS)
        .filter((f) => f.endsWith('.sql'))
        .sort()
        .map((f) => readFileSync(new URL(f, MIGRATIONS), 'utf8'));
}

/**
 * The entities a host registers for the relations the queries may read: this app's, from its
 * migrations' `[Entity]` inserts (ID, Name, DisplayName, Description, NameSuffix, BaseTable,
 * BaseView, schema), then FOREIGN_ENTITIES.
 */
export function ReadRegisteredEntities(): EntityInfo[] {
    const quoted = "'(?:[^']|'')*'";
    const registration = new RegExp(
        `'([0-9a-fA-F-]{36})',\\s*'((?:[^']|'')*)',\\s*${quoted},\\s*(?:${quoted}|NULL),\\s*(?:${quoted}|NULL),\\s*'(\\w+)',\\s*'(vw\\w+)',\\s*'\\$\\{flyway:defaultSchema\\}'`,
        'g',
    );
    const sales = new Map<string, EntityInfo>();
    for (const sql of readMigrations()) {
        for (const m of sql.matchAll(registration)) {
            sales.set(m[1].toUpperCase(), new EntityInfo({
                ID: m[1].toUpperCase(), Name: m[2].replace(/''/g, "'"), SchemaName: SALES_SCHEMA, BaseTable: m[3], BaseView: m[4],
            }));
        }
    }
    const foreign = FOREIGN_ENTITIES.map((e) => new EntityInfo({ ID: `${e.SchemaName}.${e.BaseTable}`, ...e }));
    return [...sales.values(), ...foreign];
}

/**
 * Entity ID → the roles whose read of it carries a Record Access filter, for this app's entities.
 * The migrations bind each filter one role at a time (`UPDATE ep SET ep.[ReadRLSFilterID] = …
 * WHERE ep.[EntityID] = … AND r.[Name] = N'…'`).
 */
export function ReadSalesFilteredRoles(): Map<string, Set<string>> {
    const binding = /SET ep\.\[ReadRLSFilterID\] = '[0-9a-fA-F-]{36}'[\s\S]*?WHERE ep\.\[EntityID\] = '([0-9a-fA-F-]{36})'\s*AND r\.\[Name\] = N'([^']+)'/g;
    const filtered = new Map<string, Set<string>>();
    for (const sql of readMigrations()) {
        for (const m of sql.matchAll(binding)) {
            const id = m[1].toUpperCase();
            filtered.set(id, (filtered.get(id) ?? new Set()).add(m[2]));
        }
    }
    return filtered;
}

/** MJ's gate dialect and the Nunjucks environment MJ's core renders queries with. */
export interface QueryTooling { Dialect: Dialect; Templates: TemplateEnvironment }

export async function LoadQueryTooling(): Promise<QueryTooling> {
    // The dialect the gate itself imports, resolved from the gate's own package.
    const gate = createRequire(createRequire(import.meta.url).resolve('@memberjunction/generic-database-provider'));
    const dialects = (await import(pathToFileURL(gate.resolve('@memberjunction/sql-dialect')).href)) as { SQLServerDialect: new () => Dialect };

    // Set up as `QueryParameterProcessor.environmentFor` sets it.
    const core = createRequire(createRequire(import.meta.url).resolve('@memberjunction/core'));
    const nunjucks = (await import(pathToFileURL(core.resolve('nunjucks')).href)) as { default: Nunjucks };
    const templates = new nunjucks.default.Environment(null, { autoescape: false, throwOnUndefined: true, trimBlocks: true, lstripBlocks: true });
    for (const filter of RunQuerySQLFilterManager.Instance.GetAllFilters()) {
        if (filter.implementation) templates.addFilter(filter.name, filter.implementation);
    }
    return { Dialect: new dialects.SQLServerDialect(), Templates: templates };
}

/** A value per filter, so a parameter renders to SQL of the kind it is used as. */
const SAMPLE_BY_FILTER: Record<string, unknown> = {
    sqlIn: ['00000000-0000-4000-8000-000000000001'],
    sqlNumber: 30,
};
const SAMPLE_DEFAULT = '2026-01-01';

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

/** Every SQL text the query renders to, labelled for test output. */
export function Renderings(query: SavedQuery, templates: TemplateEnvironment): Array<{ Label: string; SQL: string }> {
    return contextsFor(query.SQL).map((context, i) => ({ Label: `${query.File} render ${i}`, SQL: templates.renderString(query.SQL, context) }));
}
