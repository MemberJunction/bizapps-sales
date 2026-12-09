/**
 * @fileoverview How a calendar day is written on the deal record: `MM/DD/YYYY`, the way the order form
 * writes it (bc-aidp-next-golive#507).
 *
 * The deal form had four styles ("2 Dec 2026", the browser's own, "Dec 2, 2026" and a date with a
 * time). A rep reading a deal and its order side by side now sees one.
 *
 * A date-only value is printed as the day it names, never moved by the viewer's time zone: the
 * formatting is orders' `FormatDate`, which reads a `Date` by its UTC parts and a string by its leading
 * `YYYY-MM-DD`.
 *
 * @module @mj-biz-apps/sales-ng
 */
import { Pipe, type PipeTransform } from '@angular/core';
import { FormatDate } from '@mj-biz-apps/orders-ng';

/** `08/01/2026` for a date-only value, or '' when there is none or it is not a date. */
export function DealDay(value: string | Date | null | undefined): string {
    // Orders prints a dash for no date; here the caller chooses what an empty day reads as.
    const text = FormatDate(value, { Numeric: true });
    return text === '—' ? '' : text;
}

/** `{{ day | mjsDay }}`: a date-only value as `MM/DD/YYYY`. */
@Pipe({ name: 'mjsDay', standalone: true })
export class MJSDayPipe implements PipeTransform {
    public transform(value: string | Date | null | undefined): string {
        return DealDay(value);
    }
}
