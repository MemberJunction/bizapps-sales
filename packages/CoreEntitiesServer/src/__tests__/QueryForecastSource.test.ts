/**
 * Unit tests for QueryForecastSource error surfacing and transient SQL retry (#702).
 */
import { beforeEach, describe, expect, it, vi } from 'vitest';

const runQuery = vi.fn();
vi.mock('@memberjunction/core', async (importOriginal) => {
    const actual = await importOriginal<typeof import('@memberjunction/core')>();
    return {
        ...actual,
        LogError: () => undefined,
        RunQuery: class {
            public RunQuery = runQuery;
        },
    };
});

const { QueryForecastSource } = await import('../forecast/QueryForecastSource.js');

const USER = { ID: 'user-1' } as never;
const PERIOD = {
    PeriodStart: new Date(Date.UTC(2026, 11, 1)),
    PeriodEnd: new Date(Date.UTC(2026, 11, 31)),
};
const NO_SLEEP = { Sleep: async () => undefined };

beforeEach(() => {
    runQuery.mockReset();
});

describe('QueryForecastSource (#702)', () => {
    it('surfaces the underlying RunQuery ErrorMessage instead of hiding it', async () => {
        runQuery.mockResolvedValueOnce({
            Success: false,
            ErrorMessage: 'Permission denied on object vwDeals',
            Results: [],
        });
        const source = new QueryForecastSource('Sales: Forecast by Owner', USER, null, NO_SLEEP);
        const batch = await source.Measure(PERIOD);
        expect(batch.Rows).toEqual([]);
        expect(batch.Issues).toHaveLength(1);
        expect(batch.Issues[0]).toContain('Permission denied on object vwDeals');
        expect(batch.Issues[0]).not.toContain('Either it does not exist');
        expect(runQuery).toHaveBeenCalledTimes(1);
    });

    it('falls back to the missing-or-failed message when RunQuery returns no ErrorMessage', async () => {
        runQuery.mockResolvedValueOnce({ Success: false, Results: [] });
        const source = new QueryForecastSource('Sales: Forecast by Owner', USER, null, NO_SLEEP);
        const batch = await source.Measure(PERIOD);
        expect(batch.Rows).toEqual([]);
        expect(batch.Issues[0]).toContain('Either it does not exist');
        expect(runQuery).toHaveBeenCalledTimes(1);
    });

    it('retries a SQL deadlock (error 1205) and captures rows when the retry succeeds', async () => {
        const delays: number[] = [];
        runQuery
            .mockResolvedValueOnce({
                Success: false,
                ErrorMessage: 'Transaction (Process ID 55) was deadlocked on lock resources (error 1205)',
                Results: [],
            })
            .mockResolvedValueOnce({
                Success: true,
                Results: [
                    {
                        CompanyID: 'C1',
                        PipelineID: 'P1',
                        OwnerEmployeeID: 'E1',
                        CommitAmount: 100,
                        BestCaseAmount: 200,
                        PipelineAmount: 300,
                        ClosedWonAmount: 50,
                    },
                ],
            });
        const source = new QueryForecastSource('Sales: Forecast by Owner', USER, null, {
            BaseDelayMs: 500,
            Sleep: async (ms) => {
                delays.push(ms);
            },
        });
        const batch = await source.Measure(PERIOD);
        expect(batch.Issues).toEqual([]);
        expect(batch.Rows).toHaveLength(1);
        expect(batch.Rows[0]).toMatchObject({ CompanyID: 'C1', ClosedAmount: 50 });
        expect(runQuery).toHaveBeenCalledTimes(2);
        expect(delays).toEqual([500]);
    });

    it('retries thrown transient timeout errors and succeeds on a later attempt', async () => {
        runQuery
            .mockRejectedValueOnce(new Error('ETIMEOUT: Request failed to complete in 30000ms'))
            .mockResolvedValueOnce({ Success: true, Results: [] });
        const source = new QueryForecastSource('Sales: Forecast by Owner', USER, null, NO_SLEEP);
        const batch = await source.Measure(PERIOD);
        expect(batch.Issues).toEqual([]);
        expect(batch.Rows).toEqual([]);
        expect(runQuery).toHaveBeenCalledTimes(2);
    });

    it('surfaces the real error after exhausting retries on a persistent deadlock', async () => {
        runQuery.mockResolvedValue({
            Success: false,
            ErrorMessage: 'Deadlock victim (error 1205)',
            Results: [],
        });
        const source = new QueryForecastSource('Sales: Forecast by Owner', USER, null, NO_SLEEP);
        const batch = await source.Measure(PERIOD);
        expect(batch.Rows).toEqual([]);
        expect(batch.Issues[0]).toContain('Deadlock victim (error 1205)');
        expect(runQuery).toHaveBeenCalledTimes(3);
    });
});
