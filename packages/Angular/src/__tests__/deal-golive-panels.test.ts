import '@angular/compiler';
import { describe, it, expect } from 'vitest';
import { BusinessTimeZoneEngine } from '@mj-biz-apps/common-entities';
import {
    MJSDealClosePanel,
    MJSDealPartyPanel,
    MJSDealTeamGridPanel,
} from '../lib/form-panels/deal-form.panels';
import type { DealEntity } from '@mj-biz-apps/sales-entities';

describe('MJSDealClosePanel close date selection and validation (golive#571, #515)', () => {
    it('defaults CloseDate to the business day when opened', () => {
        const panel = new MJSDealClosePanel();
        Object.defineProperty(panel, 'Record', { value: { CompanyID: null }, configurable: true });
        panel.OpenPanel();
        expect(panel.CloseDate).toBe(BusinessTimeZoneEngine.Instance.Today(undefined));
    });

    it('blocks confirmation when CloseDate is in the future', () => {
        const panel = new MJSDealClosePanel();
        Object.defineProperty(panel, 'Record', { value: { CompanyID: null }, configurable: true });
        panel.OpenPanel();
        panel.CloseDate = '2099-01-01';
        expect(panel.CanConfirm).toBe(false);
        expect(panel.CloseBlockedReason).toMatch(/future/i);
    });

    it('emits a non-blocking warning when CloseDate is in a prior month', () => {
        const panel = new MJSDealClosePanel();
        Object.defineProperty(panel, 'Record', { value: { CompanyID: null }, configurable: true });
        panel.OpenPanel();
        panel.CloseDate = '2020-01-15';
        expect(panel.CloseDatePriorMonthWarning).toMatch(/prior month/i);
    });
});

describe('MJSDealPartyPanel owner picker on new deals (golive#416)', () => {
    it('shows the owner picker in EditMode even before the deal is saved', () => {
        const panel = new MJSDealPartyPanel();
        Object.defineProperty(panel, 'EditMode', { value: true, configurable: true });
        Object.defineProperty(panel, 'Record', { value: { IsSaved: false } as unknown as DealEntity, configurable: true });
        expect(panel.ShowsOwnerPicker({ name: 'OwnerEmployeeID', type: 'textbox' })).toBe(true);
    });
});

describe('MJSDealTeamGridPanel inline staging on new deals (golive#426, #416)', () => {
    it('stages colleagues before first save and rejects duplicates', async () => {
        const panel = new MJSDealTeamGridPanel();
        Object.defineProperty(panel, 'Record', { value: { IsSaved: false } as unknown as DealEntity, configurable: true });
        Object.defineProperty(panel, 'FormComponent', { value: { SetSectionRowCount: () => undefined }, configurable: true });
        panel.Employees.set([{ ID: 'emp-1', Name: 'Alex Rivera' }]);
        panel.Roles.set([{ ID: 'role-se', Name: 'Solutions Engineer', IsOwnerRole: false, AllowsMultiplePerDeal: true }]);

        panel.NewEmployeeID = 'emp-1';
        panel.NewRoleID = 'role-se';
        panel.NewAttributionPct = 25;
        await panel.AddMember();

        expect(panel.StagedMembers()).toHaveLength(1);
        expect(panel.StagedMembers()[0].EmployeeName).toBe('Alex Rivera');

        panel.NewEmployeeID = 'emp-1';
        panel.NewRoleID = 'role-se';
        await panel.AddMember();
        expect(panel.TeamError()).toMatch(/already staged/i);

        panel.RemoveStagedMember(panel.StagedMembers()[0].Key);
        expect(panel.StagedMembers()).toHaveLength(0);
    });
});
