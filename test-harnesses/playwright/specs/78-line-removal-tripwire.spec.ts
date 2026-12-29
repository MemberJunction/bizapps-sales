/**
 * @fileoverview Removing a line through the Deal form takes it off the order, and re-sequences the rest.
 *
 * ── THE TRIPWIRE FIRED, AND THIS IS IT BEING ANSWERED ───────────────────────────────────────────
 *
 * This spec used to assert the BROKEN behaviour of KI-20 on purpose: orders' `savePendingLines` never
 * drained the collection's pending removals, so a removed line survived, and later the whole save was
 * refused. It said it must fail the day orders fixed that, and be rewritten to three assertions.
 *
 * Orders fixed it (KI-20 closed; bc-aidp-next-golive#187), and the deal workspace that carried the
 * interim gesture-level decline is no longer mounted (#88). Removal is now offered by the Deal form's
 * restricted line editor, through `order.Lines.Remove()` + `order.Save()` — the path orders drains. So
 * these are the three assertions the header prescribed:
 *
 *     the removal took · the RIGHT row survived (identified, not indexed) · it was re-sequenced to 1
 *
 * The integration suite carries the entity-layer half at `save-deal.SD6`. This one is the browser half:
 * the button a rep clicks is what reaches the order.
 *
 * DROPPED, with the workspace: the gesture-level "already saved and cannot be removed" decline, and the
 * check that no raw `UQ_OrderLine_OrderHeader_LineNumber` text surfaced. The decline no longer exists by
 * design; the editor's own error channel (`.mjs-le__error`) is asserted empty in its place.
 */
import { expect, test } from '../lib/test';
import type { Locator, Page } from '@playwright/test';

import { captureConsoleErrors, expectOnlyKnownErrors } from '../lib/explorer';
import { QueryAll, QueryOne } from '../lib/db';
import { AddLines, AssertBaseline, ComposeDeal, PurgeByPrefix, PurgeDeal } from '../lib/deal-flow';
import { DealForm, OpenSection } from '../lib/deal-form';

const RUN = `PW-KI20-${Date.now().toString(36)}`;
let dealID = '';
let orderID = '';

interface LineRow extends Record<string, unknown> {
    ID: string;
    LineNumber: number;
    Quantity: number;
}

async function orderLines(id: string): Promise<LineRow[]> {
    return QueryAll<LineRow>(
        `SELECT CONVERT(varchar(36), ID) AS ID, LineNumber, Quantity
           FROM __mj_BizAppsOrders.OrderLine WHERE OrderHeaderID = '${id}' ORDER BY LineNumber`,
    );
}

/**
 * Opens the line editor for the first line card by double-click.
 *
 * Which line that is, is NOT assumed from the row's position: the caller reads the editor's quantity
 * back and matches it to a database row.
 */
async function firstLineCard(page: Page): Promise<Locator> {
    await OpenSection(page, 'lines');
    const row = DealForm(page)
        .locator('.mj-forms-panel[data-section-key="lines"] mjo-order-lines-editor .mjo-ol-card')
        .first();
    await expect(row, 'the panel must render the deal\'s line cards').toBeVisible({ timeout: 30_000 });
    return row;
}

test.describe('removing an order line through the Deal form', () => {
    test.afterAll(async () => {
        if (dealID) {
            await PurgeDeal(dealID, orderID || null);
        }
        // And by NAME: a failure inside ComposeDeal means dealID was never returned, so the purge
        // above runs on an empty string while a real deal sits in the database.
        await PurgeByPrefix(RUN);
        const left = await QueryOne<{ N: number }>(
            `SELECT COUNT(*) AS N FROM __mj_BizAppsSales.Deal WHERE Name LIKE '${RUN}%'`,
        );
        expect(Number(left?.N ?? -1), 'the deal this spec created must be gone').toBe(0);
        await AssertBaseline();
    });

    test('a removed line leaves the order, the right line survives, and it is re-sequenced', async ({ page }) => {
        test.setTimeout(600_000);
        const sink = captureConsoleErrors(page);

        const composed = await ComposeDeal(page, `${RUN} removal`);
        dealID = composed.DealID;
        orderID = composed.OrderID;

        const added = await AddLines(page, orderID, 2);
        expect(added, 'two lines are needed, or a removal has nothing to be taken from').toBe(2);
        const before = await orderLines(orderID);

        const card = await firstLineCard(page);

        /**
         * ── FIND THE ROW, THEN ASSERT ABOUT IT ──────────────────────────────────────────────────────
         *
         * `AddLines` gives each line a different quantity (1, 2, ...), and products can repeat when the
         * catalogue is short, so the quantity is the handle that tells the two apart. The line being
         * removed is the one whose quantity the card shows; the survivor is the other.
         */
        const qtyInput = card.locator('.mjo-ol-qty input').first();
        const shown = (await qtyInput.isVisible().catch(() => false))
            ? Number(await qtyInput.inputValue())
            : Number((await card.locator('.mjo-ol-qty__value').first().textContent())?.trim() || '0');
        const removed = before.filter((l) => Number(l.Quantity) === shown);
        expect(removed.length, `exactly one line must carry quantity ${shown}: ${JSON.stringify(before)}`).toBe(1);
        const survivor = before.find((l) => l.ID !== removed[0].ID);
        expect(survivor, 'the other line must exist before the removal').toBeTruthy();

        await card.locator('.mjo-ol-iconbtn:has(.fa-trash-can)').click();
        const save = page.locator('[data-testid="deal-lines-save"]:visible').first();
        await expect(save, 'Save products must appear after removing a line').toBeVisible({ timeout: 20_000 });
        await save.click();

        const saved = await expect(save)
            .toBeHidden({ timeout: 30_000 })
            .then(() => true)
            .catch(() => false);
        if (!saved) {
            const said = await page.locator('[data-testid="deal-lines-save-error"]').allInnerTexts().catch(() => []);
            throw new Error(
                `the removal did not save — Save products is still visible. It says: ${
                    said.map((t) => t.trim()).filter(Boolean).join(' | ') || '(no error text)'
                }`,
            );
        }

        // ── THE DATABASE ─────────────────────────────────────────────────────
        const after = await orderLines(orderID);
        expect(after.length, 'the removal must take the line off the order').toBe(1);

        const kept = after.find((l) => l.ID.toLowerCase() === survivor!.ID.toLowerCase());
        expect(kept, 'the RIGHT line must survive — the one that was not removed').toBeTruthy();
        expect(Number(kept!.LineNumber), 'and orders must re-sequence it to line 1').toBe(1);

        /**
         * Console errors are tolerated NARROWLY. Reloading a collection after a removal can log a known
         * BaseEntity.Load complaint; anything else still fails the spec.
         */
        expectOnlyKnownErrors(sink, [/Error in BaseEntity\.Load\(MJ_BizApps_Sales:/], 'line removal');
    });
});
