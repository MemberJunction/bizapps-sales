/**
 * @fileoverview The order a deal delete is removing, visible to that delete's own call chain only.
 *
 * ── WHY THIS EXISTS ─────────────────────────────────────────────────────────────────────────────
 *
 * `DealEntityServer.Delete` deletes the deal row inside a transaction, then deletes the deal's draft
 * order through Orders, which asks `DealLockOrderLineVeto` before removing each line. The veto reads
 * the deal behind the order. Until Orders passes the caller's provider through the seam, that read
 * runs on the global provider's pool -- another connection -- and with READ_COMMITTED_SNAPSHOT off it
 * waits on the deleted deal row's lock until the request times out (30 s). In production that was a
 * CloudFront 504 and a deal that could not be deleted.
 *
 * The veto has nothing to guard here. The delete refused a deal that is closed, was ever closed, or
 * whose order has booked, before it deleted anything (`DealDeleteRefusal`). So while the delete removes
 * its own order, the veto is told so and answers without a read.
 *
 * ── WHY ASYNC CONTEXT, NOT A MODULE-LEVEL SET ───────────────────────────────────────────────────
 *
 * A set of "orders being deleted" would be visible to every request in the process, so another
 * user's edit to the same order's lines during the delete would skip the check. `AsyncLocalStorage`
 * follows the delete's own async chain -- the same mechanism MemberJunction uses to tie a transaction
 * to the code that began it -- so only the delete's own line deletes see the mark.
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import { AsyncLocalStorage } from 'node:async_hooks';
import { NormalizeUUID, UUIDsEqual } from '@memberjunction/global';

const deletingOrder = new AsyncLocalStorage<string>();

/**
 * Run `work` -- a deal delete removing its own order -- with that order marked as being deleted by its
 * deal. The mark is visible only to `work` and what it awaits.
 */
export function RunWhileDeletingDealOrder<T>(orderID: string, work: () => Promise<T>): Promise<T> {
    return deletingOrder.run(NormalizeUUID(orderID), work);
}

/** True inside {@link RunWhileDeletingDealOrder} for this order. */
export function IsDealDeletingOrder(orderID: string | null | undefined): boolean {
    const marked = deletingOrder.getStore();
    return marked !== undefined && UUIDsEqual(marked, orderID);
}
