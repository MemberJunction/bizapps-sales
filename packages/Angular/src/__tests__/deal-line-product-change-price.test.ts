import '@angular/compiler';
import { describe, expect, it, vi } from 'vitest';
import { StatedLineUnitPrice } from '@mj-biz-apps/orders-entities';
import { MJSDealLineEditorComponent } from '../lib/form-panels/deal-line-editor.component';

/**
 * #407: changing the product on a saved deal line must not carry over the old product's UnitPrice.
 *
 * Orders' `OrderPricingService` uses `IsProductReplacedWithoutPriceEdit` (via `StatedLineUnitPrice`):
 * when a saved line has `ProductID` dirty and `UnitPrice` clean, Orders clears the old price and
 * re-prices the new product. `OnProductChange` therefore leaves `UnitPrice` clean and hides the old
 * product's stored figures until Orders returns the new product's price.
 */

const PROD_A = 'aaaaaaaa-0000-4000-8000-000000000001';
const PROD_B = 'bbbbbbbb-0000-4000-8000-000000000002';
const COMP_1 = 'cccccccc-0000-4000-8000-000000000001';

function makeEditorWithSavedLine() {
    const dirty = new Set<string>();
    const values: Record<string, unknown> = {
        ProductID: PROD_A,
        CompanyID: COMP_1,
        Quantity: 1,
        UnitPrice: 500,
        LineTotalNet: 500,
        SubscriptionAction: null,
        ServicePeriodStart: null,
        ServicePeriodEnd: null,
        PriceOverridden: false,
    };

    const working = {
        IsSaved: true,
        get ProductID() { return values.ProductID as string; },
        set ProductID(v: string) {
            if (v !== values.ProductID) dirty.add('ProductID');
            values.ProductID = v;
        },
        get CompanyID() { return values.CompanyID as string; },
        set CompanyID(v: string) { values.CompanyID = v; },
        get Quantity() { return values.Quantity as number; },
        set Quantity(v: number) { values.Quantity = v; },
        get UnitPrice() { return values.UnitPrice as number; },
        set UnitPrice(v: number) {
            if (v !== values.UnitPrice) dirty.add('UnitPrice');
            values.UnitPrice = v;
        },
        get LineTotalNet() { return values.LineTotalNet as number; },
        get SubscriptionAction() { return values.SubscriptionAction as string | null; },
        set SubscriptionAction(v: string | null) { values.SubscriptionAction = v; },
        get ServicePeriodStart() { return values.ServicePeriodStart; },
        set ServicePeriodStart(v: unknown) { values.ServicePeriodStart = v; },
        get ServicePeriodEnd() { return values.ServicePeriodEnd; },
        set ServicePeriodEnd(v: unknown) { values.ServicePeriodEnd = v; },
        get PriceOverridden() { return values.PriceOverridden as boolean; },
        GetFieldByName: (name: string) => ({
            Name: name,
            Value: values[name],
            Dirty: dirty.has(name),
        }),
    };

    const editor = Object.create(MJSDealLineEditorComponent.prototype) as MJSDealLineEditorComponent;
    Object.assign(editor, {
        Working: working,
        Products: [
            { ID: PROD_A, Name: 'Product A', CompanyID: COMP_1, SubscriptionTypeID: null },
            { ID: PROD_B, Name: 'Product B', CompanyID: COMP_1, SubscriptionTypeID: null },
        ],
        pricedUnit: 500,
        pricedTotal: 500,
        pricedDiscount: 0,
        productChanged: false,
        SchedulePrice: vi.fn(),
        refreshApplicable: vi.fn().mockResolvedValue(undefined),
        refreshHolding: vi.fn().mockResolvedValue(undefined),
        clearServicePeriodForProductChange: vi.fn(),
        cdr: { detectChanges: vi.fn() },
    });

    return { editor, working, dirty };
}

describe('changing product on a saved deal line (#407)', () => {
    it('leaves UnitPrice clean so Orders treats the new product as unstated and re-prices it', () => {
        const { editor, working, dirty } = makeEditorWithSavedLine();

        expect(StatedLineUnitPrice(working as never)).toBe(500);

        editor.OnProductChange(PROD_B);

        expect(dirty.has('ProductID')).toBe(true);
        expect(dirty.has('UnitPrice')).toBe(false);
        expect(StatedLineUnitPrice(working as never)).toBeNull();
    });

    it('clears the old product display price and line total until Orders prices the new product', () => {
        const { editor } = makeEditorWithSavedLine();

        expect(editor.DisplayUnitPrice).toBe(500);
        expect(editor.DisplayLineTotal).toBe(500);

        editor.OnProductChange(PROD_B);

        expect(editor.DisplayUnitPrice).toBeNull();
        expect(editor.DisplayLineTotal).toBeNull();
    });
});
