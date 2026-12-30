import { describe, expect, it, vi } from 'vitest';
import type { IMetadataProvider, UserInfo } from '@memberjunction/core';
import { getNextDealNumber, SALES_SCHEMA, SALES_SCHEMA_PG } from '../SequenceService.js';
import { DealEntityServer } from '../DealEntityServer.js';

/**
 * #378: `getNextDealNumber` and `refreshAmountFromOrder` emit dialect-appropriate SQL for both
 * SQL Server and PostgreSQL, and fail explicitly on any unknown platform rather than sending T-SQL.
 */

const ORDER_HEADER_ENTITY = 'MJ_BizApps_Orders: Order Headers';
const DEAL_ID = 'aaaaaaaa-0000-4000-8000-000000000001';
const ORDER_ID = 'bbbbbbbb-0000-4000-8000-000000000002';
const USER = { ID: 'u1' } as unknown as UserInfo;

describe('SequenceService.getNextDealNumber (#378)', () => {
    it('executes T-SQL sproc with empty params on SQL Server', async () => {
        const executeSQL = vi.fn().mockResolvedValue([{ DealNumber: 'DEAL-000042' }]);
        const provider = { PlatformKey: 'sqlserver', ExecuteSQL: executeSQL } as unknown as IMetadataProvider;

        const num = await getNextDealNumber(USER, provider);

        expect(num).toBe('DEAL-000042');
        expect(executeSQL).toHaveBeenCalledTimes(1);
        const [sql, params] = executeSQL.mock.calls[0];
        expect(sql).toContain(`EXEC ${SALES_SCHEMA}.spAssignNextDealNumber`);
        expect(params).toEqual([]);
    });

    it('calls the quoted PL/pgSQL function with positional empty params on PostgreSQL', async () => {
        const executeSQL = vi.fn().mockResolvedValue([{ DealNumber: 'DEAL-000099' }]);
        const provider = { PlatformKey: 'postgresql', ExecuteSQL: executeSQL } as unknown as IMetadataProvider;

        const num = await getNextDealNumber(USER, provider);

        expect(num).toBe('DEAL-000099');
        expect(executeSQL).toHaveBeenCalledTimes(1);
        const [sql, params] = executeSQL.mock.calls[0];
        expect(sql).toBe(`SELECT ${SALES_SCHEMA_PG}."spAssignNextDealNumber"() AS "DealNumber"`);
        expect(params).toEqual([]);
    });

    it('rejects an unsupported platform instead of falling back to T-SQL', async () => {
        const executeSQL = vi.fn();
        const provider = { PlatformKey: 'oracle', ExecuteSQL: executeSQL } as unknown as IMetadataProvider;

        await expect(getNextDealNumber(USER, provider)).rejects.toThrow(/does not support.*oracle/i);
        expect(executeSQL).not.toHaveBeenCalled();
    });
});

describe('DealEntityServer.refreshAmountFromOrder (#378)', () => {
    function makeDeal(platformKey: string, orderFields: string[], row: Record<string, unknown>) {
        const values: Record<string, unknown> = {
            ID: DEAL_ID,
            OrderID: ORDER_ID,
            Amount: null,
            AmountIsComputed: false,
            AmountSourceHash: null,
            MRR: null,
            ARR: null,
        };
        const statements: { sql: string; params: unknown }[] = [];
        const instance = Object.create(DealEntityServer.prototype) as {
            refreshAmountFromOrder(): Promise<void>;
        };
        for (const name of ['ID', 'OrderID', 'Amount', 'AmountIsComputed', 'AmountComputedAt', 'AmountSourceHash', 'MRR', 'ARR']) {
            Object.defineProperty(instance, name, {
                get: () => values[name],
                set: (v: unknown) => { values[name] = v; },
                configurable: true,
            });
        }
        Object.defineProperty(instance, 'ContextCurrentUser', { value: USER });
        Object.defineProperty(instance, '_orderStatusWarnings', { value: [] });
        Object.defineProperty(instance, 'Get', { value: (name: string) => values[name] ?? null });
        Object.defineProperty(instance, 'Set', { value: (name: string, v: unknown) => { values[name] = v; } });
        Object.defineProperty(instance, 'GetFieldByName', {
            value: () => ({ Dirty: false, OldValue: null, ResetOldValue: () => undefined }),
        });
        Object.defineProperty(instance, 'ProviderToUse', {
            value: {
                PlatformKey: platformKey,
                Entities: [{ Name: ORDER_HEADER_ENTITY, Fields: orderFields.map((Name) => ({ Name })) }],
                RunView: async () => ({ Success: true, Results: [row] }),
                ExecuteSQL: async (sql: string, params: unknown) => {
                    statements.push({ sql, params });
                    return [];
                },
            },
        });
        return { instance, values, statements };
    }

    it('writes quoted identifiers, TRUE, and positional $1.. params on PostgreSQL', async () => {
        const d = makeDeal(
            'postgresql',
            ['TotalGross', 'RecurringMonthlyTotal', 'RecurringAnnualTotal'],
            { TotalGross: 2500, RecurringMonthlyTotal: 100, RecurringAnnualTotal: 1200 },
        );

        await d.instance.refreshAmountFromOrder();

        expect(d.statements).toHaveLength(1);
        const { sql, params } = d.statements[0];
        expect(sql).toContain(`UPDATE ${SALES_SCHEMA_PG}."Deal"`);
        expect(sql).toContain('"Amount" = $1');
        expect(sql).toContain('"AmountIsComputed" = TRUE');
        expect(sql).toContain('"AmountComputedAt" = $2');
        expect(sql).toContain('"AmountSourceHash" = $3');
        expect(sql).toContain('"MRR" = $4');
        expect(sql).toContain('"ARR" = $5');
        expect(sql).toContain('WHERE "ID" = $6');
        expect(Array.isArray(params)).toBe(true);
        const arr = params as unknown[];
        expect(arr[0]).toBe(2500);
        expect(arr[1]).toBeInstanceOf(Date);
        expect(typeof arr[2]).toBe('string');
        expect(arr[3]).toBe(100);
        expect(arr[4]).toBe(1200);
        expect(arr[5]).toBe(DEAL_ID);
        expect(d.values).toMatchObject({ Amount: 2500, MRR: 100, ARR: 1200, AmountIsComputed: true });
    });

    it('writes positional $4 for ID on PostgreSQL when MRR/ARR are not present', async () => {
        const d = makeDeal('postgresql', ['TotalGross'], { TotalGross: 750 });

        await d.instance.refreshAmountFromOrder();

        expect(d.statements).toHaveLength(1);
        const { sql, params } = d.statements[0];
        expect(sql).toContain('WHERE "ID" = $4');
        expect(sql).not.toContain('"MRR"');
        expect((params as unknown[])[3]).toBe(DEAL_ID);
    });

    it('rejects an unsupported platform rather than sending T-SQL', async () => {
        const d = makeDeal('sqlite', ['TotalGross'], { TotalGross: 500 });

        await expect(d.instance.refreshAmountFromOrder()).rejects.toThrow(/unsupported database platform.*sqlite/i);
        expect(d.statements).toHaveLength(0);
    });
});
