/**
 * @fileoverview `SequenceService` — calls the DB-level atomic numbering sproc from TypeScript, so
 * `DealEntityServer` can assign `DealNumber` before `super.Save()` commits the row.
 *
 * WHY THE COUNTER IS IN SQL AND THIS IS THE ONLY SQL-SHAPED THING HERE. `spAssignNextDealNumber` needs
 * `HOLDLOCK, UPDLOCK` read-modify-write semantics that have no application-level equivalent — two deals
 * created in the same instant must not take the same number, and no amount of careful TypeScript can
 * promise that. Everything else about numbering (when to assign, what to do when it fails) is here.
 *
 * PROVIDER: INJECTED AND REQUIRED, with no global fallback. The caller is the entity server, which
 * passes its own `ProviderToUse`, so the sproc call rides the SAME connection context — and therefore
 * the same transaction — as the save it is numbering. A global provider would take the number on a
 * different connection, and a rolled-back save would then leave the number consumed. Copied deliberately
 * from accounting's `SequenceService`, including that constraint.
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import { DatabasePlatform, DatabaseProviderBase, IMetadataProvider, UserInfo } from '@memberjunction/core';

/**
 * This app's schema, in ONE place in this package.
 *
 * Exported because `DealEntityServer` needs it too, for the targeted `UPDATE` that maintains the
 * `Deal.Amount` cache. A second copy of the literal is a second thing to change when the schema is
 * renamed for the PostgreSQL conversion, and the one that gets missed is the one nobody tested.
 */
export const SALES_SCHEMA = '__mj_BizAppsSales';

/**
 * The PostgreSQL schema name, quoted. `migrations-pg/` creates the schema unquoted, which PostgreSQL
 * folds to lowercase (`__mj_bizappssales`), while tables, columns and functions are created quoted in
 * mixed case.
 */
export const SALES_SCHEMA_PG = '"__mj_bizappssales"';

/** The SQL that returns the next deal number in a `DealNumber` column, per platform (#378). */
const DEAL_NUMBER_SQL: Record<DatabasePlatform, string> = {
    sqlserver: `
        DECLARE @dealNumber NVARCHAR(50);
        EXEC ${SALES_SCHEMA}.spAssignNextDealNumber
            @DealNumber = @dealNumber OUTPUT;
        SELECT @dealNumber AS DealNumber;
    `,
    postgresql: `SELECT ${SALES_SCHEMA_PG}."spAssignNextDealNumber"() AS "DealNumber"`,
};

/**
 * Atomically increments the singleton deal counter and returns the formatted `DEAL-{seq:000000}`.
 *
 * Singleton rather than per-company, matching contracts' `ContractSequence` and orders'
 * `OrderSequence` — see the migration comment on `DealSequence` for why accounting's per-company,
 * per-fiscal-year scope is the exception and not the pattern.
 *
 * @throws when the sproc returns nothing, rather than letting a null number reach the row. A deal with
 *         no number is recoverable; a deal that silently stored `null` where a number was expected is
 *         the kind of thing found weeks later by a report that skips it.
 */
export async function getNextDealNumber(contextUser: UserInfo, provider: IMetadataProvider): Promise<string> {
    const database = getDatabaseProvider(provider);
    const sql = DEAL_NUMBER_SQL[database.PlatformKey];
    // spAssignNextDealNumber takes no input parameters; `DatabaseProviderBase.ExecuteSQL` accepts
    // positional `[]` on both SQL Server and PostgreSQL (matching accounting's SequenceService).
    const rows = await database.ExecuteSQL<{ DealNumber?: string | null }>(
        sql,
        [],
        { isMutation: true, description: 'spAssignNextDealNumber' },
        contextUser,
    );
    const value = rows?.[0]?.DealNumber;
    if (!value || typeof value !== 'string') {
        throw new Error('SequenceService.getNextDealNumber: spAssignNextDealNumber returned no value');
    }
    return value;
}

function getDatabaseProvider(provider: IMetadataProvider): DatabaseProviderBase {
    if (!provider) {
        throw new Error('SequenceService: an IMetadataProvider must be injected — there is no global fallback');
    }
    const database = provider as unknown as DatabaseProviderBase;
    if (!(database.PlatformKey in DEAL_NUMBER_SQL)) {
        throw new Error(
            `SequenceService: deal numbering does not support the '${String(database.PlatformKey)}' database platform.`,
        );
    }
    return database;
}
