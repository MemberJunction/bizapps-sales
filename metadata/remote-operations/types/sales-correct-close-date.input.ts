/**
 * Input for `Sales.CorrectCloseDate` — post-close correction of `ActualCloseDate` (and optional
 * `ExecutionDate`) on an already-closed deal without reopening it (golive#515, #571).
 */
export interface SalesCorrectCloseDateInput {
    DealID: string;
    /** New actual close date as a calendar day (`YYYY-MM-DD`). Required; must not be in the future. */
    ActualCloseDate: string;
    /** Optional updated execution date (`YYYY-MM-DD`), or null to clear. Omit to leave unchanged. */
    ExecutionDate?: string | null;
    /** Required human reason recorded on the append-only DealStageEvent audit row. */
    Reason: string;
}
