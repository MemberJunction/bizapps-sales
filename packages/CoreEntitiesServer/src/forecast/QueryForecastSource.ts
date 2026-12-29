/**
 * @fileoverview The real forecast source — an MJ Query, run by name.
 *
 * Written before the forecast queries existed, so that when they landed the only change was which source
 * the factory returns. It is now the default source, reading `Sales: Forecast by Owner`
 * (`DEFAULT_FORECAST_QUERY`). `readRow` below is the mapping; FS11 checks it against a real query.
 *
 * ── IT REFUSES CLEARLY RATHER THAN RETURNING NOTHING ────────────────────────────────────────────
 *
 * A missing query and a query that returned no rows are the same shape at this level and completely
 * different facts: the first is a deployment that is not finished, the second is a quiet quarter. So a
 * failed run says which, by name, and the snapshot job records it rather than writing a row of nulls that
 * would look like a measured zero.
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import { LogError, RunQuery, type UserInfo } from '@memberjunction/core';
import { ToCalendarDay } from '@mj-biz-apps/common-entities';

import { RetryTransientResult, type TransientRetryOptions } from '../transient-retry.js';
import type {
    ForecastMeasureRow,
    ForecastPeriod,
    ForecastSourceBatch,
    IForecastSource,
} from './ForecastSource.js';

/**
 * The column names to read each measure from, in order of preference.
 *
 * -- WHY THIS IS A LIST NOW, AND WHAT IT COST TO FIND OUT --
 *
 * This started as one name per measure, declared as the contract a forecast query must project. Two of
 * the seven assumptions were wrong when checked against the real query (`Sales: Forecast by Category`),
 * and both were exactly the kind of failure `readRow` was isolated to surface:
 *
 *   1. **`ClosedAmount` is projected as `ClosedWonAmount`.** Not sloppiness on the query's part -- it is
 *      MORE precise: it sums deals whose status carries `IsWon`, not everything closed, and a lost deal
 *      is closed too. The storage column is `ClosedAmount` (D6), so the mapping translates a
 *      deliberately-narrower query name onto the wider storage one. Left unmapped it read as null, and a
 *      snapshot would have recorded no closed figure for a period that measured 27,480.
 *
 *   2. **`OwnerEmployeeID` is not projected at all.** `Sales: Forecast by Category` groups by company and
 *      pipeline only. That is not a gap: null means "across all owners" on `ForecastSnapshot`, which is
 *      the honest description of a company-by-pipeline rollup. But it means THIS query cannot produce the
 *      per-owner grain, and anything expecting one needs a different query. See D-32.
 *
 * A list rather than a rename because both names are legitimate and a future query may use either: the
 * query's own name first, the storage column name second. Declared, never inferred from position or
 * type -- guessing "the first decimal column is Commit" would make the snapshot silently wrong the day
 * somebody reorders a SELECT.
 */
export const FORECAST_QUERY_COLUMNS = {
    CompanyID: ['CompanyID'],
    PipelineID: ['PipelineID'],
    OwnerEmployeeID: ['OwnerEmployeeID'],
    CommitAmount: ['CommitAmount'],
    BestCaseAmount: ['BestCaseAmount'],
    PipelineAmount: ['PipelineAmount'],
    /** The query's name first; the `ForecastSnapshot` column name second. See the note above. */
    ClosedAmount: ['ClosedWonAmount', 'ClosedAmount'],
} as const;

/** The first of the candidate names actually present on the row. */
function pick(raw: Record<string, unknown>, candidates: readonly string[]): unknown {
    for (const name of candidates) {
        if (name in raw) {
            return raw[name];
        }
    }
    return undefined;
}
export class QueryForecastSource implements IForecastSource {
    public readonly IsLive = true;

    public constructor(
        /** The `MJ: Queries` row to run. */
        public readonly Name: string,
        private readonly contextUser: UserInfo,
        /** Optional category, for when a query name is ambiguous. `CategoryPath` on `RunQueryParams`. */
        private readonly categoryPath: string | null = null,
        /** Retry policy for transient SQL deadlocks and timeouts (#702). */
        private readonly retryOptions?: TransientRetryOptions,
    ) {}

    public async Measure(period: ForecastPeriod): Promise<ForecastSourceBatch> {
        const issues: string[] = [];
        try {
            const params = {
                QueryName: this.Name,
                ...(this.categoryPath ? { CategoryPath: this.categoryPath } : {}),
                /**
                 * The period is passed as PARAMETERS, so the query owns the measure definitions and
                 * this owns the window. Dates as ISO date-only strings: the bounds are calendar DAYS,
                 * and a full timestamp would invite a query to compare a date column against an instant.
                 */
                Parameters: {
                    PeriodStart: isoDate(period.PeriodStart),
                    PeriodEnd: isoDate(period.PeriodEnd),
                },
            };
            const result = await RetryTransientResult(
                () => new RunQuery().RunQuery(params, this.contextUser),
                (r) => (r?.Success ? null : (r?.ErrorMessage ?? 'unknown error')),
                this.retryOptions,
            );

            if (!result?.Success) {
                const detail = result?.ErrorMessage?.trim();
                const message = detail
                    ? `The forecast query '${this.Name}' failed: ${detail}. Nothing was captured, `
                        + `because empty values would look the same as a measured zero. Ask an administrator to check the query.`
                    : `The forecast query '${this.Name}' did not run: either it is not installed yet, or it `
                        + `failed. Nothing was captured, because empty values would look the same as a `
                        + `measured zero. Ask an administrator to check the query.`;
                LogError(`QueryForecastSource.Measure failed for '${this.Name}': ${detail ?? 'no error message returned'}`);
                return { Rows: [], Issues: [message] };
            }

            const rows: ForecastMeasureRow[] = [];
            for (const raw of result.Results ?? []) {
                const row = this.readRow(raw as Record<string, unknown>, issues);
                if (row) {
                    rows.push(row);
                }
            }
            return { Rows: rows, Issues: issues };
        } catch (err) {
            LogError(`QueryForecastSource.Measure failed for '${this.Name}': ${err}`);
            return { Rows: [], Issues: [`The forecast query '${this.Name}' threw: ${String(err)}`] };
        }
    }

    /**
     * THE ONE UNPROVEN FUNCTION HERE, isolated like the Graph mappers for the same reason.
     *
     * A row with no `CompanyID` is REFUSED rather than defaulted: the column is NOT NULL, so a default
     * would either fail at the database naming a constraint or — worse, if somebody "helpfully" picked the
     * only company on the host — attribute another tenant's forecast to it.
     */
    private readRow(raw: Record<string, unknown>, issues: string[]): ForecastMeasureRow | null {
        const companyID = text(pick(raw, FORECAST_QUERY_COLUMNS.CompanyID));
        if (!companyID) {
            issues.push(
                `A forecast row from '${this.Name}' had no company and was skipped. `
                    + 'The query must return a CompanyID on every row.',
            );
            return null;
        }
        return {
            CompanyID: companyID,
            PipelineID: text(pick(raw, FORECAST_QUERY_COLUMNS.PipelineID)),
            OwnerEmployeeID: text(pick(raw, FORECAST_QUERY_COLUMNS.OwnerEmployeeID)),
            CommitAmount: money(pick(raw, FORECAST_QUERY_COLUMNS.CommitAmount)),
            BestCaseAmount: money(pick(raw, FORECAST_QUERY_COLUMNS.BestCaseAmount)),
            PipelineAmount: money(pick(raw, FORECAST_QUERY_COLUMNS.PipelineAmount)),
            ClosedAmount: money(pick(raw, FORECAST_QUERY_COLUMNS.ClosedAmount)),
        };
    }
}

/** A string, or null for anything empty. */
function text(value: unknown): string | null {
    if (value === null || value === undefined) {
        return null;
    }
    const s = String(value).trim();
    return s ? s : null;
}

/**
 * A number, or null — and null for anything that is not one.
 *
 * NO COERCION OF NONSENSE. `Number('')` is 0 and `Number(null)` is 0, either of which would turn a
 * missing measure into a measured zero — a forecast of nothing, stated confidently. A value that is not
 * a finite number is absent, which is what the nullable column is for.
 */
function money(value: unknown): number | null {
    if (value === null || value === undefined || value === '') {
        return null;
    }
    const n = Number(value);
    return Number.isFinite(n) ? n : null;
}

/**
 * `YYYY-MM-DD` for a stored calendar DAY — read from its UTC parts, never a local-time getter and
 * never a zone conversion.
 *
 * The period bounds are calendar days that arrive as UTC midnight, which is how a `DATE` column
 * round-trips. The business zone decides what day it is TODAY (#168); it has no business re-basing a
 * day that has already been decided, and doing so would hand the query a window starting one day
 * early for anyone west of Greenwich. `ForecastSnapshotJob` chooses WHICH month in the business zone,
 * which is the question that does have a zone answer.
 */
function isoDate(when: Date): string {
    const day = ToCalendarDay(when);
    if (day === null) {
        throw new RangeError(`QueryForecastSource: not a readable date — ${String(when)}`);
    }
    return day;
}
