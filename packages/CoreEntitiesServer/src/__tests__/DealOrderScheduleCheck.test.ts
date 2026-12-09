import { describe, expect, it } from 'vitest';
import type { PaymentScheduleDraft, ScheduleDraftRow } from '@mj-biz-apps/orders-entities';
import { OrderScheduleProblems } from '../deal-order-schedule-check.js';

/**
 * WHAT CLOSE WON REFUSES ABOUT THE ORDER'S PAYMENT SCHEDULE (bc-aidp-next-golive#507).
 *
 * The figures are orders' (`ScheduleGap`, `ScheduleDraftProblems`); these tests pin which of them stop
 * a close and how they are worded.
 */

function row(over: Partial<ScheduleDraftRow>): ScheduleDraftRow {
    return {
        Key: 'k', ID: 'id', InstallmentNumber: 1, DueDate: '2027-01-15', Amount: 100, Description: null, InvoiceText: null,
        Status: 'Scheduled', DocumentNumber: null, AmountPaid: 0, Locked: false, Allocations: [], ...over,
    };
}

function draft(total: number, rows: ScheduleDraftRow[]): PaymentScheduleDraft {
    return {
        OrderHeaderID: 'o1', OrderNumber: 'ORD-1', OrderStatus: 'Draft', OrderTotal: total,
        Lines: [{ ID: 'l1', LineNumber: 1, Label: 'Product', Gross: total, Invoiced: 0 }],
        Rows: rows,
    };
}

describe('OrderScheduleProblems', () => {
    it('passes an order with no installments: it is billed in full', () => {
        expect(OrderScheduleProblems(draft(500, []))).toEqual([]);
    });

    it('passes installments that add up to the order', () => {
        expect(OrderScheduleProblems(draft(500, [row({ Amount: 200 }), row({ Key: 'b', Amount: 300 })]))).toEqual([]);
    });

    it('names a schedule that is short of the order, with both figures', () => {
        expect(OrderScheduleProblems(draft(500, [row({ Amount: 499.99 })]))).toEqual(['Installments are $0.01 short of the $500.00 order total.']);
    });

    it('names a schedule that is over the order', () => {
        expect(OrderScheduleProblems(draft(500, [row({ Amount: 1500 })]))).toEqual(['Installments are $1,000.00 over the $500.00 order total.']);
    });

    it("carries orders' own sentences for an installment with no date and one whose lines do not add up to it", () => {
        const problems = OrderScheduleProblems(
            draft(500, [
                row({ Amount: 200, DueDate: '' }),
                row({ Key: 'b', Amount: 300, Allocations: [{ OrderLineID: 'l1', Amount: 250, Percent: null }] }),
            ]),
        );
        expect(problems.some((p) => p.includes('Installment 1 needs a due date'))).toBe(true);
        expect(problems.some((p) => p.includes('Installment 2 is $300.00, but its lines total $250.00'))).toBe(true);
    });
});
