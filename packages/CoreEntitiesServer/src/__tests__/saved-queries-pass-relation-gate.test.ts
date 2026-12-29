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
 * WHICH RELATIONS COUNT AS REGISTERED: this app's entities as its migrations register them, plus the
 * other apps' entities listed in `savedQueries.ts` (FOREIGN_ENTITIES). So a query that reads an
 * unregistered view or table (`vwDealsGenerated`, say) fails here, as it would on a host.
 */
import { beforeAll, describe, expect, it } from 'vitest';
import { ClientClauseScreen } from '@memberjunction/generic-database-provider';
import { LoadQueryTooling, ReadRegisteredEntities, ReadSavedQueries, Renderings, type QueryTooling } from './savedQueries';

const QUERIES = ReadSavedQueries();
const ENTITIES = ReadRegisteredEntities();
let tooling: QueryTooling;

beforeAll(async () => {
    tooling = await LoadQueryTooling();
});

describe("every saved query passes MJ's relation gate for a non-Owner user", () => {
    it('finds the saved queries and the entities a host registers', () => {
        // Anti-vacuity: no queries, or no registrations, and every check below proves nothing.
        expect(QUERIES.map((q) => q.Name)).toEqual(expect.arrayContaining(['Sales: Deal Roster', 'Sales: Dashboard Summary']));
        expect(ENTITIES.map((e) => e.BaseView)).toEqual(expect.arrayContaining(['vwDeals', 'vwDealStageEvents', 'vwOrderLines']));
    });

    it.each(QUERIES.map((q) => [q.File, q] as const))('%s: every render reads only registered entities', (_file, query) => {
        const refusals: string[] = [];
        for (const { Label, SQL } of Renderings(query, tooling.Templates)) {
            try {
                ClientClauseScreen.ResolveStatementEntities(SQL, ENTITIES, tooling.Dialect, Label);
            } catch (e) {
                refusals.push(e instanceof Error ? e.message : String(e));
            }
        }
        expect(refusals).toEqual([]);
    });
});
