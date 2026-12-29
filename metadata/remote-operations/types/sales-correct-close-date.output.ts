/** Output of `Sales.CorrectCloseDate` (golive#515, #571). */
export interface SalesCorrectCloseDateOutput {
    Success: boolean;
    /** Issues explaining why the correction was refused, or non-blocking warnings (e.g., confirmed order). */
    Issues: SalesCloseIssue[];
    /** The append-only DealStageEvent row that recorded the correction and reason. */
    DealStageEventID: string | null;
}
