/**
 * The queries this app's business-day work touched still PARSE with MemberJunction's SQL parser
 * (bc-aidp-next-golive#168, adversarial review of bizapps-sales#154).
 *
 * `MJQueryEntityServer` runs `SQLParser` over a query's SQL on every save, to validate the dialect and
 * to extract the tables and select columns it records as Query Entities and Query Fields. node-sql-parser
 * cannot read T-SQL's `AT TIME ZONE`, and an inline `... AT TIME ZONE bt.SqlZone AS DATE` in
 * `deal-cycle-time.sql` made the full parse fail: the regex fallback reported tables named `creation`
 * and `the` and ZERO select columns. Nothing failed loudly; the query's extracted metadata was simply
 * wrong. The business-day conversion is now `[__mj_BizAppsCommon].[fnBusinessDayOf]()`, which parses.
 *
 * THE PARSER IS THE ONE MJ USES, resolved through `@memberjunction/core-entities-server`'s own
 * dependencies rather than a copy this repo declares, so the version measured is the version that runs.
 *
 * SCOPED TO THE BUSINESS-DAY QUERIES (bc-aidp-next-golive#168), plus the three the dashboard's filter bar changed
 * (bc-aidp-next-golive#350): a Nunjucks `{% else %}` in a select list, or STRING_AGG's WITHIN GROUP,
 * each made the full parse of those fall back to the regex reader with zero columns, and these pins are
 * what found it. The three period filters #289 moved onto fnBusinessDayOf() are listed too, with the
 * same counts they parsed to before. `bookings-by-period.sql` failed the same way (zero select columns,
 * tables named after words in its comments) because its granularity branch was repeated in the GROUP
 * BY, which reads as three expressions with no commas once the parser keeps every branch (#417). The
 * branch now sits once, in a CTE.
 */
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { beforeAll, describe, expect, it } from 'vitest';

interface TableRef { TableName: string }
interface Parser {
    ExtractTableRefs(sql: string, dialect: unknown): TableRef[];
    ExtractSelectColumns(sql: string, dialect: unknown): unknown[];
}

const sqlOf = (name: string): string =>
    readFileSync(new URL(`../../../../metadata/queries/SQL/${name}`, import.meta.url), 'utf8');

let parser: Parser;
let dialect: unknown;

beforeAll(async () => {
    const host = createRequire(import.meta.url).resolve('@memberjunction/core-entities-server');
    const fromHost = createRequire(host);
    const parserModule = (await import(pathToFileURL(fromHost.resolve('@memberjunction/sql-parser')).href)) as {
        SQLParser: Parser;
    };
    const dialectModule = (await import(pathToFileURL(fromHost.resolve('@memberjunction/sql-dialect')).href)) as {
        SQLServerDialect: new () => unknown;
    };
    parser = parserModule.SQLParser;
    dialect = new dialectModule.SQLServerDialect();
});

const EXPECTED: Record<string, { tables: string[]; columns: number }> = {
    'deal-cycle-time.sql': { tables: ['vwDeals', 'DealStatusType', 'DealStageEvent'], columns: 10 },
    'won-deals-order-not-confirmed.sql': { tables: ['vwDeals', 'DealStatusType', 'vwOrderHeaders'], columns: 18 },
    // MJ 6.2's parser leaves CTE names (closed, ranked, won, scoped, slips, moves) out of the table refs,
    // and reads the order-line EXISTS inside the summary CTE's CASE, so OrderLine is listed here.
    'dashboard-summary.sql': { tables: ['vwDeals', 'DealStatusType', 'Pipeline', 'ForecastCategoryType', 'Currency', 'OrderLine', 'DealCompany'], columns: 20 },
    'deal-roster.sql': {
        tables: ['vwDeals', 'DealStatusType', 'Pipeline', 'PipelineStage', 'ForecastCategoryType', 'OrderLine', 'Company', 'DealCompany'],
        columns: 42,
    },
    'slippage.sql': { tables: ['RecordChange', 'Entity', 'vwDeals', 'DealStatusType'], columns: 17 },
    'stage-conversion-and-dwell.sql': { tables: ['DealStageEvent', 'vwDeals', 'Pipeline', 'PipelineStage'], columns: 16 },
    'forecast-history.sql': { tables: ['ForecastSnapshot', 'Company', 'Pipeline', 'Employee'], columns: 15 },
    'win-rate.sql': { tables: ['vwDeals', 'DealStatusType', 'Currency', 'OrderLine', 'DealCompany'], columns: 14 },
    // #438: the list of owner rows held by a Person, new and not a business-day query, held to the same bar.
    'owner-rows-held-by-a-person.sql': {
        tables: ['vwDealTeamMembers', 'DealRole', 'vwDeals', 'DealStatusType', 'vwPeople', 'Employee'],
        columns: 16,
    },
    'bookings-by-period.sql': { tables: ['vwDeals', 'DealStatusType'], columns: 11 },
    // The Deal form's party pickers (bc-aidp-next-golive#372): base tables only, never a view.
    'party-lookup-contacts.sql': { tables: ['Person', 'SalesContact'], columns: 3 },
    'party-lookup-accounts.sql': { tables: ['Organization', 'SalesAccount'], columns: 3 },
    // golive #388: a `SELECT *` here registered 156 query fields, every column of every joined view.
    // The `checked` CTE is left out, as MJ 6.2's parser does for every CTE name (see above).
    'confirmed-orders-missing-agreement.sql': {
        tables: ['vwOrderHeaders', 'vwDeals', 'DealStatusType', 'vwContracts', 'ContractType', 'OrderLine'],
        columns: 24,
    },
};

describe("MJ's SQL parser reads the business-day queries in full", () => {
    for (const [file, want] of Object.entries(EXPECTED)) {
        it(`${file}: every select column and only real tables`, () => {
            const sql = sqlOf(file);
            expect(parser.ExtractSelectColumns(sql, dialect)).toHaveLength(want.columns);
            expect(parser.ExtractTableRefs(sql, dialect).map((t) => t.TableName).sort()).toEqual([...want.tables].sort());
        });
    }
});
