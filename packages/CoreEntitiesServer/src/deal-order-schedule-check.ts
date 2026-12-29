/**
 * @fileoverview Does the deal's ORDER carry a payment schedule it can bill? (bc-aidp-next-golive#507)
 *
 * A deal has no payment schedule of its own any more: its installments are its order's, edited on the
 * deal form in orders' own editor. While the order is a draft or a quote, orders lets a schedule be
 * saved that does not yet add up, so a rep can enter installments before the lines are final. Close Won
 * is where that has to be settled: a deal must not win with a schedule its order cannot bill.
 *
 * ── RULE ONE ─────────────────────────────────────────────────────────────────────────────────────
 *
 * Sales computes nothing here. The schedule is read by orders' loader, the gap to the order's total is
 * orders' `ScheduleGap`, and the per-installment and per-line problems are orders' own sentences
 * (`ScheduleDraftProblems`): the same checks its editor shows and its confirm refuses on. This file
 * asks and words the answer.
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import { type IMetadataProvider, type IRunViewProvider, type UserInfo } from '@memberjunction/core';
import { LoadPaymentScheduleDraft, ScheduleDraftProblems, ScheduleGap, type PaymentScheduleDraft } from '@mj-biz-apps/orders-entities';

import { OrdersIsInstalled } from './orders-availability.js';

/** Dollars as the forms print them: `$12,500.00`. */
function usd(amount: number): string {
    return amount.toLocaleString('en-US', { style: 'currency', currency: 'USD' });
}

/**
 * What is wrong with a schedule as orders read it, as sentences; empty when it can be billed.
 *
 * An order with no installments has nothing wrong: it is billed in full on one invoice.
 */
export function OrderScheduleProblems(draft: PaymentScheduleDraft): string[] {
    if (!draft.Rows.length) return [];
    const problems: string[] = [];
    const gap = ScheduleGap(draft);
    if (gap > 0) problems.push(`Installments are ${usd(gap)} over the ${usd(draft.OrderTotal)} order total.`);
    if (gap < 0) problems.push(`Installments are ${usd(Math.abs(gap))} short of the ${usd(draft.OrderTotal)} order total.`);
    return [...problems, ...ScheduleDraftProblems(draft)];
}

/**
 * Read the order's schedule and say what stops it being billed. Empty when there is no order, orders
 * is not installed, the order has no installments, or the schedule is sound.
 *
 * THROWS when the schedule cannot be read. Answering "nothing wrong" would let a deal win on a schedule
 * nobody checked; the caller refuses the close instead.
 */
export async function ReadOrderScheduleProblems(
    orderID: string | null | undefined,
    provider: IMetadataProvider,
    user: UserInfo,
): Promise<string[]> {
    if (!orderID || !OrdersIsInstalled()) return [];
    const draft = await LoadPaymentScheduleDraft(orderID, provider as unknown as IRunViewProvider, user);
    return OrderScheduleProblems(draft);
}
