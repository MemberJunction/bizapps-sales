import '@angular/compiler';
import { describe, expect, it, vi } from 'vitest';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import type { PaymentScheduleDraft, ScheduleDraftRow } from '@mj-biz-apps/orders-entities';
import { DealOrderScheduleGapSentence, DealOrderScheduleRows, type DealOrderScheduleFormat } from '../lib/form-panels/deal-order-schedule';
import { MJSDealSchedulePanel } from '../lib/form-panels/deal-form.panels';

/**
 * THE DEAL FORM SHOWS AND EDITS ITS ORDER'S PAYMENT SCHEDULE (bc-aidp-next-golive#507).
 *
 * The deal used to keep its own copy of the schedule and send it to the order when it won. The panel
 * now reads the order's installments and mounts orders' editor on the order, so there is one schedule.
 */

const FORMAT: DealOrderScheduleFormat = { Money: (n) => `$${n.toFixed(2)}`, Day: (d) => `day:${d}` };

function row(over: Partial<ScheduleDraftRow>): ScheduleDraftRow {
    return {
        Key: 'k', ID: 'id', InstallmentNumber: 1, DueDate: '2027-01-15', Amount: 100, Description: null, InvoiceText: null,
        Status: 'Scheduled', DocumentNumber: null, AmountPaid: 0, Locked: false, Allocations: [], ...over,
    };
}

function draft(total: number, rows: ScheduleDraftRow[]): PaymentScheduleDraft {
    return { OrderHeaderID: 'o1', OrderNumber: 'ORD-1', OrderStatus: 'Draft', OrderTotal: total, Lines: [], Rows: rows };
}

describe("the read-only table of the order's installments", () => {
    it("prints each installment through the caller's money and day formats", () => {
        const rows = DealOrderScheduleRows(
            draft(300, [row({ Key: 'a', InstallmentNumber: 2, Amount: 300, DocumentNumber: 'INV-9', Status: 'Invoiced', Description: ' on signing ' })]),
            FORMAT,
        );
        expect(rows).toEqual([{ Key: 'a', Number: '2', Due: 'day:2027-01-15', Amount: '$300.00', Status: 'Invoiced', Invoice: 'INV-9', Note: 'on signing' }]);
    });

    it('numbers an installment that has no stored number by its place, and dashes what is missing', () => {
        const rows = DealOrderScheduleRows(draft(0, [row({ Key: 'a' }), row({ Key: 'b', InstallmentNumber: null, DueDate: '', Amount: null })]), FORMAT);
        const second = rows.find((r) => r.Key === 'b');
        expect(second).toMatchObject({ Number: '2', Due: '—', Amount: '—', Invoice: '—', Note: null });
    });
});

describe('the sentence under the table when the installments do not add up to the order', () => {
    it('says nothing when they match, and nothing when there are no installments', () => {
        expect(DealOrderScheduleGapSentence(draft(300, [row({ Amount: 100 }), row({ Amount: 200 })]), FORMAT)).toBeNull();
        expect(DealOrderScheduleGapSentence(draft(300, []), FORMAT)).toBeNull();
    });

    it('says how far short they are', () => {
        expect(DealOrderScheduleGapSentence(draft(300, [row({ Amount: 250 })]), FORMAT)).toBe('Installments are $50.00 short of the $300.00 order total.');
    });

    it('says how far over they are', () => {
        expect(DealOrderScheduleGapSentence(draft(300, [row({ Amount: 300.01 })]), FORMAT)).toBe('Installments are $0.01 over the $300.00 order total.');
    });
});

describe('the Payment schedule panel', () => {
    const HERE = dirname(fileURLToPath(import.meta.url));
    const source = readFileSync(join(HERE, '..', 'lib', 'form-panels', 'deal-form.panels.ts'), 'utf8');
    const start = source.indexOf('SectionKey="payment-schedule"');
    const template = source.slice(start, source.indexOf('</mj-collapsible-panel>', start));

    it("mounts orders' editor on the deal's order and no grid over the deal's own schedule table", () => {
        expect(template).toContain('<mjo-payment-schedule-editor');
        expect(template).toContain('[OrderHeaderID]="Record.OrderID"');
        expect(template).not.toContain('mj-explorer-entity-data-grid');
    });

    it('tells an unsaved deal and a deal with no order why there is nothing to schedule', () => {
        expect(template).toContain('A payment schedule cannot be created until the deal is saved.');
        expect(template).toContain('This deal has no order, so a payment schedule cannot be created.');
    });

    /** The panel, with only what `ngDoCheck` reads. */
    function panel(over: { orderID?: string | null; expanded: boolean }) {
        const p = Object.create(MJSDealSchedulePanel.prototype) as MJSDealSchedulePanel;
        const record = { IsSaved: true, OrderID: over.orderID === undefined ? 'o1' : over.orderID, __mj_UpdatedAt: new Date(1) };
        Object.defineProperty(p, 'Record', { value: record, configurable: true });
        Object.defineProperty(p, 'FormComponent', { value: { IsSectionExpanded: () => over.expanded, SetSectionRowCount: () => undefined }, configurable: true });
        Object.assign(p, { Opened: false, Editing: false, Schedule: null, LoadError: null, loadedKey: null, savedCount: 0, requestId: 0 });
        const read = vi.fn(async () => undefined);
        Object.defineProperty(p, 'read', { value: read, configurable: true });
        return { p, read, record };
    }

    it('reads nothing until the section is first expanded, then once per change of the deal or the schedule', () => {
        const closed = panel({ expanded: false });
        closed.p.ngDoCheck();
        expect(closed.read).not.toHaveBeenCalled();
        expect(closed.p.Opened).toBe(false);

        const open = panel({ expanded: true });
        open.p.ngDoCheck();
        open.p.ngDoCheck();
        expect(open.read).toHaveBeenCalledTimes(1);
        expect(open.read).toHaveBeenCalledWith('o1');

        open.record.__mj_UpdatedAt = new Date(2);
        open.p.ngDoCheck();
        expect(open.read).toHaveBeenCalledTimes(2);

        open.p.OnScheduleSaved();
        open.p.ngDoCheck();
        expect(open.read).toHaveBeenCalledTimes(3);
    });

    it('does not read under an open editor, or for a deal with no order', () => {
        const editing = panel({ expanded: true });
        editing.p.Editing = true;
        editing.p.ngDoCheck();
        expect(editing.read).not.toHaveBeenCalled();

        const noOrder = panel({ expanded: true, orderID: null });
        noOrder.p.ngDoCheck();
        expect(noOrder.read).not.toHaveBeenCalled();
    });
});
