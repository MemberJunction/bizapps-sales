import '@angular/compiler';
import { describe, it, expect } from 'vitest';
import { Metadata } from '@memberjunction/core';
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

    it('surfaces TeamError when flushing a staged member is refused by the server', async () => {
        const panel = new MJSDealTeamGridPanel();
        Object.defineProperty(panel, 'Record', {
            value: { IsSaved: true, ID: 'deal-1' } as unknown as DealEntity,
            configurable: true,
        });
        Object.defineProperty(panel, 'FormComponent', { value: { SetSectionRowCount: () => undefined }, configurable: true });
        panel.StagedMembers.set([
            {
                Key: 'emp-1::role-owner',
                EmployeeID: 'emp-1',
                EmployeeName: 'Alex Rivera',
                DealRoleID: 'role-owner',
                RoleName: 'Deal Owner',
                IsOwnerRole: true,
                AttributionPct: 100,
            },
        ]);

        const origProvider = Metadata.Provider;
        try {
            Object.defineProperty(Metadata, 'Provider', {
                value: {
                    GetEntityObject: async () => ({
                        NewRecord: () => undefined,
                        LatestResult: { CompleteMessage: 'Only one active owner role is allowed' },
                        Save: async () => false,
                    }),
                },
                configurable: true,
            });
            // Avoid hitting RunView during loadMembers
            Object.defineProperty(panel, 'loadMembers', { value: async () => undefined, configurable: true });
            await (panel as unknown as { flushStagedAndReload(): Promise<void> }).flushStagedAndReload();
            expect(panel.TeamError()).toMatch(/Alex Rivera.*Only one active owner role is allowed/);
        } finally {
            Object.defineProperty(Metadata, 'Provider', { value: origProvider, configurable: true });
        }
    });
});

describe('MJSDealClosePanel ConfirmChangeCloseDate routes reason through Sales.CorrectCloseDate', () => {
    it('sends DealID, ActualCloseDate, and Reason to Sales.CorrectCloseDate', async () => {
        const panel = new MJSDealClosePanel();
        Object.defineProperty(panel, 'Record', {
            value: { ID: 'deal-1', CompanyID: null, ActualCloseDate: '2026-12-01', ExecutionDate: null },
            configurable: true,
        });
        Object.defineProperty(panel, 'FormComponent', {
            value: { EndEditMode: () => undefined, RefreshRecord: async () => undefined },
            configurable: true,
        });
        panel.OpenChangeDatePanel();
        panel.CorrectionDate = '2026-11-30';
        panel.CorrectionReason = 'Customer countersigned on Nov 30';

        const routed: { key: string; input: Record<string, unknown> }[] = [];
        const origProvider = Metadata.Provider;
        try {
            Object.defineProperty(Metadata, 'Provider', {
                value: {
                    RouteOperation: async (key: string, input: Record<string, unknown>) => {
                        routed.push({ key, input });
                        return { Success: true, Result: { Success: true, Issues: [], DealStageEventID: 'ev-1' } };
                    },
                },
                configurable: true,
            });
            Object.defineProperty(panel, 'refreshQuietly', { value: async () => undefined, configurable: true });
            await panel.ConfirmChangeCloseDate();
        } finally {
            Object.defineProperty(Metadata, 'Provider', { value: origProvider, configurable: true });
        }

        expect(routed).toHaveLength(1);
        expect(routed[0].key).toBe('Sales.CorrectCloseDate');
        expect(routed[0].input).toEqual({
            DealID: 'deal-1',
            ActualCloseDate: '2026-11-30',
            Reason: 'Customer countersigned on Nov 30',
        });
        expect(panel.ChangeDatePanelOpen).toBe(false);
        expect(panel.Message).toMatch(/2026-11-30/);
    });
});
