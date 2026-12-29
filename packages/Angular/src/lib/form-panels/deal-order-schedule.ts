/**
 * @fileoverview What the deal form's Payment schedule panel shows of the ORDER's schedule
 * (bc-aidp-next-golive#507).
 *
 * A deal has no payment schedule of its own any more. Its installments are its order's, read by
 * orders' own loader and edited in orders' own editor, the way its lines are the order's lines. This
 * file turns what orders read into the rows of the panel's read-only table and the one sentence it
 * shows when the installments do not add up to the order.
 *
 * ── RULE ONE ─────────────────────────────────────────────────────────────────────────────────────
 *
 * Sales computes no money here. The gap between the installments and the order's total is orders'
 * `ScheduleGap`, the same figure its editor shows and its confirm refuses on; this file only words it.
 *
 * @module @mj-biz-apps/sales-ng
 */
import { ScheduleGap, type PaymentScheduleDraft } from '@mj-biz-apps/orders-entities';

/** One installment as the read-only table prints it. Every value is already text. */
export interface DealOrderScheduleRow {
    Key: string;
    Number: string;
    Due: string;
    Amount: string;
    Status: string;
    /** The invoice's document number, or a dash before the installment is invoiced. */
    Invoice: string;
    /** The internal note on the installment, or null. Not printed on the invoice. */
    Note: string | null;
}

/** How the panel prints an amount and a calendar day, supplied by the caller so this file stays free of Angular. */
export interface DealOrderScheduleFormat {
    Money: (amount: number) => string;
    Day: (day: string) => string;
}

/** The order's installments, in installment order, as the table prints them. */
export function DealOrderScheduleRows(draft: PaymentScheduleDraft, format: DealOrderScheduleFormat): DealOrderScheduleRow[] {
    return draft.Rows.map((row, index) => ({
        Key: row.Key,
        Number: String(row.InstallmentNumber ?? index + 1),
        Due: row.DueDate ? format.Day(row.DueDate) : '—',
        Amount: row.Amount === null ? '—' : format.Money(row.Amount),
        Status: row.Status,
        Invoice: row.DocumentNumber || '—',
        Note: row.Description?.trim() || null,
    }));
}

/**
 * Why the schedule does not add up to the order, or null when it does or the order has no installments.
 *
 * Shown while the order can still change (the deal is open). A won deal's order is confirmed, and
 * orders refuses a schedule that does not add up there, so the sentence has nothing to say.
 */
export function DealOrderScheduleGapSentence(draft: PaymentScheduleDraft, format: DealOrderScheduleFormat): string | null {
    if (!draft.Rows.length) return null;
    const gap = ScheduleGap(draft);
    if (gap === 0) return null;
    const total = format.Money(draft.OrderTotal);
    return gap > 0
        ? `Installments are ${format.Money(gap)} over the ${total} order total.`
        : `Installments are ${format.Money(Math.abs(gap))} short of the ${total} order total.`;
}
