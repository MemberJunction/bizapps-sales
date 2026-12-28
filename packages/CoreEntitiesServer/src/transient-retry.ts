/**
 * @fileoverview Bounded retry for transient SQL and transport failures in scheduled Sales jobs.
 *
 * Scheduled jobs (`Sales — Forecast Snapshot`, `Sales — Relink Won Deal Orders To Contracts`) run
 * once a day. A single SQL Server deadlock (error 1205) or 30 s lock/migration timeout used to fail
 * the entire run and leave a 24-hour gap (or a permanent missing day of forecast history). Retrying
 * transient failures with bounded exponential backoff recovers from deployment locks and deadlocks
 * without retrying deterministic errors like missing metadata or permission refusals.
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */

export interface TransientRetryOptions {
    /** Total attempts including the first call. Defaults to 3. */
    MaxAttempts?: number;
    /** Delay before the second attempt in milliseconds; doubles each retry. Defaults to 1000. */
    BaseDelayMs?: number;
    /** Injectable sleep for deterministic unit tests. Defaults to `setTimeout`. */
    Sleep?: (ms: number) => Promise<void>;
}

const DEFAULT_MAX_ATTEMPTS = 3;
const DEFAULT_BASE_DELAY_MS = 1000;

const TRANSIENT_SQL_PATTERNS: readonly RegExp[] = [
    /\bdeadlock\b/i,
    /\berror\s+1205\b/i,
    /\b40P01\b/i,
    /\b40001\b/i,
    /\bserialization failure\b/i,
    /\btime(?:d\s+)?out\b/i,
    /\bETIMEOUT\b/i,
    /\bESOCKET\b/i,
    /\bECONNRESET\b/i,
    /\bECONNREFUSED\b/i,
    /\bEPIPE\b/i,
    /\block request time out\b/i,
    /\berror\s+1222\b/i,
    /\btransport-level error\b/i,
    /\bconnection\s+(?:is\s+closed|lost|reset|terminated)\b/i,
];

/** True when an error message matches a transient SQL lock, deadlock, timeout, or transport fault. */
export function IsTransientSqlError(message: string | null | undefined): boolean {
    if (!message) {
        return false;
    }
    return TRANSIENT_SQL_PATTERNS.some((pattern) => pattern.test(message));
}

function defaultSleep(ms: number): Promise<void> {
    return new Promise((resolve) => setTimeout(resolve, ms));
}

/**
 * Runs `operation`, retrying when it throws a transient error or returns a result whose
 * `failureMessage` indicates a transient SQL/transport error. Non-transient failures return or
 * rethrow on the first attempt without sleeping.
 */
export async function RetryTransientResult<T>(
    operation: () => Promise<T>,
    failureMessage: (value: T) => string | null,
    options?: TransientRetryOptions,
): Promise<T> {
    const maxAttempts = Math.max(1, options?.MaxAttempts ?? DEFAULT_MAX_ATTEMPTS);
    const baseDelayMs = Math.max(0, options?.BaseDelayMs ?? DEFAULT_BASE_DELAY_MS);
    const sleep = options?.Sleep ?? defaultSleep;

    for (let attempt = 1; ; attempt++) {
        try {
            const value = await operation();
            const message = failureMessage(value);
            if (!message || attempt >= maxAttempts || !IsTransientSqlError(message)) {
                return value;
            }
        } catch (err) {
            const message = err instanceof Error ? err.message : String(err);
            if (attempt >= maxAttempts || !IsTransientSqlError(message)) {
                throw err;
            }
        }
        await sleep(baseDelayMs * 2 ** (attempt - 1));
    }
}
