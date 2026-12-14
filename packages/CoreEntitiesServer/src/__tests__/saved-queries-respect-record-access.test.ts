/**
 * A saved query must not show a user rows that Record Access hides from them (PR 691 review).
 *
 * Sales 7 filters Deals, Sales Accounts, Sales Contacts, Deal Team Members and more for the UI and
 * Sales User roles (`[EntityPermission].[ReadRLSFilterID]`), and orders filters Order Headers and Order
 * Lines for every role but Developer and Integration. RunView applies those filters. A saved query
 * does not (MemberJunction/MJ#7528 §8): MJ authorizes a query with no `MJ: Query Permissions` rows on
 * entity `CanRead` alone and runs its SQL as written. MJ 6.3's relation gate refused Deal Roster,
 * Dashboard Summary and Won Deals With Unconfirmed Orders until #690 made them pass it, and without
 * permission rows a rep would then have read every deal's name, account, owner and amount.
 *
 * So a query that reads a Record-Access-filtered entity must carry `MJ: Query Permissions` rows, and
 * every role on them must read each such entity unfiltered. MJ then refuses it for everyone else.
 */
import { beforeAll, describe, expect, it } from 'vitest';
import type { EntityInfo } from '@memberjunction/core';
import { ClientClauseScreen } from '@memberjunction/generic-database-provider';
import {
    FOREIGN_ENTITIES, LoadQueryTooling, ReadRegisteredEntities, ReadSalesFilteredRoles, ReadSavedQueries, Renderings,
    UNFILTERED_ROLES, type QueryTooling, type SavedQuery,
} from './savedQueries';

/**
 * Queries that read a filtered entity without a role list, each shipped that way before this check
 * existed (KI-31). Restricting one changes who can use the screen behind it, so each is scoped in
 * its own change: bizapps-sales#692. Remove a name when its query is scoped; the last test fails
 * when a name here no longer reads a filtered entity.
 */
const KNOWN_UNSCOPED: ReadonlySet<string> = new Set<string>([
    'Sales: Bookings by Owner',
    'Sales: Bookings by Period',
    'Sales: Confirmed Orders Missing Agreement',
    'Sales: Deal Cycle Time',
    'Sales: Deal Involvement by Rep (Attribution-Weighted)',
    'Sales: Deal Owners Without a Linked Login',
    'Sales: Deal Type Mix',
    'Sales: Forecast by Category',
    'Sales: Forecast by Owner',
    'Sales: Forecast History',
    'Sales: Owner Rows Held by a Person',
    'Sales: Party Lookup Accounts',
    'Sales: Party Lookup Contacts',
    'Sales: Party Lookup Promotable Accounts',
    'Sales: Party Lookup Promotable Contacts',
    'Sales: Pipeline Summary',
    'Sales: Product Mix and Discount Depth',
    'Sales: Slipped Deals',
    'Sales: Stage Conversion and Dwell',
    'Sales: Win Rate by Count and Value',
]);

const QUERIES = ReadSavedQueries();
const ENTITIES = ReadRegisteredEntities();
const SALES_FILTERED = ReadSalesFilteredRoles();
let tooling: QueryTooling;

beforeAll(async () => {
    tooling = await LoadQueryTooling();
});

/** The roles that read `entity` unfiltered, or null when no role's read of it is filtered. */
function unfilteredRoles(entity: EntityInfo): readonly string[] | null {
    if (SALES_FILTERED.has(String(entity.ID).toUpperCase())) return UNFILTERED_ROLES;
    return FOREIGN_ENTITIES.find((f) => f.SchemaName === entity.SchemaName && f.BaseTable === entity.BaseTable)?.Unfiltered ?? null;
}

/** The Record-Access-filtered entities any render of the query reads, with their unfiltered roles. */
function filteredReads(query: SavedQuery): Map<string, readonly string[]> {
    const reads = new Map<string, readonly string[]>();
    for (const { Label, SQL } of Renderings(query, tooling.Templates)) {
        for (const entity of ClientClauseScreen.ResolveStatementEntities(SQL, ENTITIES, tooling.Dialect, Label)) {
            const unfiltered = unfilteredRoles(entity);
            if (unfiltered) reads.set(entity.Name, unfiltered);
        }
    }
    return reads;
}

describe('saved queries respect Record Access read filters', () => {
    it('finds the filters, and binds none to the roles queries may be given', () => {
        // Anti-vacuity: with no filters found, or Deals missing, every query below passes.
        const deals = ENTITIES.find((e) => e.Name === 'MJ_BizApps_Sales: Deals');
        expect(deals, 'Deals is registered with its ID').toBeDefined();
        expect([...(SALES_FILTERED.get(String(deals?.ID)) ?? [])]).toEqual(expect.arrayContaining(['UI', 'Sales User']));
        for (const [id, roles] of SALES_FILTERED) {
            expect(UNFILTERED_ROLES.filter((r) => roles.has(r)), `a filter on entity ${id} binds`).toEqual([]);
        }
    });

    it.each(QUERIES.filter((q) => !KNOWN_UNSCOPED.has(q.Name)).map((q) => [q.Name, q] as const))(
        '%s runs only for roles that read its entities unfiltered',
        (_name, query) => {
            const filtered = filteredReads(query);
            if (filtered.size === 0) return;
            expect(query.PermittedRoles, `reads ${[...filtered.keys()].join(', ')} but has no Query Permissions`).not.toHaveLength(0);
            for (const [name, unfiltered] of filtered) {
                expect(query.PermittedRoles.filter((r) => !unfiltered.includes(r)), `role(s) whose read of ${name} is filtered`).toEqual([]);
            }
        },
    );

    it('lists as known only queries that still read a filtered entity', () => {
        for (const name of KNOWN_UNSCOPED) {
            const query = QUERIES.find((q) => q.Name === name);
            expect(query, `${name} is still shipped`).toBeDefined();
            expect(filteredReads(query as SavedQuery).size, `${name} still reads a filtered entity`).toBeGreaterThan(0);
        }
    });
});
