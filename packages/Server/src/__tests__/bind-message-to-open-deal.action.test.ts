import { describe, expect, it, vi } from 'vitest';
import type { IMetadataProvider, RunViewParams, UserInfo } from '@memberjunction/core';
import { MJGlobal } from '@memberjunction/global';
import {
    BaseInboxMessageAction,
    BindMessageToOpenDealAction,
    LoadBindMessageToOpenDealAction,
    type InboxCreateConfirmedLinkParams,
    type InboxCreatedLinkRef,
    type InboxMessageActionContext,
} from '../custom/bind-message-to-open-deal.action.js';

const USER_CLAIRE: UserInfo = {
    ID: '11111111-1111-4111-8111-111111111111',
    Name: 'Claire Dubois',
    Email: 'claire.dubois@morecheese.example',
} as UserInfo;

const USER_RESTRICTED: UserInfo = {
    ID: '22222222-2222-4222-8222-222222222222',
    Name: 'Restricted Viewer',
    Email: 'viewer@morecheese.example',
} as UserInfo;

const PERSON_HENRI_ID = '33333333-3333-4333-8333-333333333333';
const ORG_CREAMERY_ID = '44444444-4444-4444-8444-444444444444';
const OPEN_STATUS_ID = '55555555-5555-4555-8555-555555555501';
const DEAL_1_ID = '66666666-6666-4666-8666-666666666601';
const DEAL_2_ID = '66666666-6666-4666-8666-666666666602';
const DEAL_3_ID = '66666666-6666-4666-8666-666666666603';
const DEAL_4_ID = '66666666-6666-4666-8666-666666666604';
const CLOSED_DEAL_ID = '66666666-6666-4666-8666-666666666699';
const ENTITY_ID_PEOPLE = '99999999-9999-4999-8999-999999999901';
const ENTITY_ID_ORGS = '99999999-9999-4999-8999-999999999902';
const ENTITY_ID_DEALS = '99999999-9999-4999-8999-999999999910';
const CURRENCY_GBP_ID = '88888888-8888-4888-8888-888888888801';
const CURRENCY_BAD_ID = '88888888-8888-4888-8888-888888888899';

interface MockProviderHarness {
    Provider: IMetadataProvider;
    Calls: Array<{ Params: RunViewParams; User: UserInfo | undefined }>;
}

function createMockProvider(
    resolver: (params: RunViewParams, user: UserInfo | undefined) => unknown[],
): MockProviderHarness {
    const entities = [
        { ID: ENTITY_ID_PEOPLE, Name: 'MJ_BizApps_Common: People' },
        { ID: ENTITY_ID_ORGS, Name: 'MJ_BizApps_Common: Organizations' },
        { ID: ENTITY_ID_DEALS, Name: 'MJ_BizApps_Sales: Deals' },
        { ID: '99999999-9999-4999-8999-999999999911', Name: 'MJ_BizApps_Sales: Deal Status Types' },
        { ID: '99999999-9999-4999-8999-999999999912', Name: 'MJ_BizApps_Sales: Deal Contact Roles' },
        { ID: '99999999-9999-4999-8999-999999999913', Name: 'MJ_BizApps_Accounting: Currencies' },
    ];
    const calls: Array<{ Params: RunViewParams; User: UserInfo | undefined }> = [];

    const runView = async (params: RunViewParams, user?: UserInfo) => {
        calls.push({ Params: params, User: user });
        return {
            Success: true,
            Results: resolver(params, user),
            ErrorMessage: '',
            TotalRowCount: 0,
            RowCount: 0,
            ExecutionTime: 1,
            UserViewRunID: '',
        };
    };

    const provider = {
        Entities: entities,
        EntityByName: (name: string) =>
            entities.find((e) => e.Name.toLowerCase() === name.trim().toLowerCase()) ?? null,
        RunView: runView,
        RunViews: async (paramsList: RunViewParams[], user?: UserInfo) =>
            Promise.all(paramsList.map((p) => runView(p, user))),
    } as unknown as IMetadataProvider;

    return { Provider: provider, Calls: calls };
}

function createContext(
    provider: IMetadataProvider,
    overrides: Partial<InboxMessageActionContext> = {},
): InboxMessageActionContext {
    return {
        Provider: provider,
        ContextUser: USER_CLAIRE,
        Thread: {
            ID: '77777777-7777-4777-8777-777777777777',
            Subject: 'Artisan Creamery 2027 ICF Renewal',
        },
        Message: { ID: '88888888-8888-4888-8888-888888888888' },
        Sender: { Name: 'Henri Dubois', Address: 'henri.dubois@artisan-creamery.example' },
        Participants: [{ Name: 'Henri Dubois', Address: 'henri.dubois@artisan-creamery.example' }],
        LinkedRecords: [
            {
                LinkID: 'link-person',
                EntityID: ENTITY_ID_PEOPLE,
                EntityName: 'MJ_BizApps_Common: People',
                RecordID: PERSON_HENRI_ID,
                DisplayName: 'Henri Dubois',
                LinkType: 'Private Link',
            },
            {
                LinkID: 'link-org',
                EntityID: ENTITY_ID_ORGS,
                EntityName: 'MJ_BizApps_Common: Organizations',
                RecordID: ORG_CREAMERY_ID,
                DisplayName: 'Artisan Creamery',
                LinkType: 'Private Link',
            },
        ],
        CreateConfirmedLink: vi.fn(
            async (params: InboxCreateConfirmedLinkParams): Promise<InboxCreatedLinkRef> => ({
                LinkID: 'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
                EntityID: ENTITY_ID_DEALS,
                EntityName: params.EntityName,
                RecordID: params.RecordID,
                DisplayName: params.DisplayName ?? null,
            }),
        ),
        ...overrides,
    };
}

describe('BindMessageToOpenDealAction', () => {
    it('registers under BaseInboxMessageAction in MJGlobal ClassFactory with People/Organizations triggers', () => {
        LoadBindMessageToOpenDealAction();
        const regs = MJGlobal.Instance.ClassFactory.GetAllRegistrations(BaseInboxMessageAction);
        expect(regs.some((r) => r.Key === 'Sales.BindMessageToOpenDeal')).toBe(true);

        const action = new BindMessageToOpenDealAction();
        expect(action.TriggerEntityNames).toContain('MJ_BizApps_Common: People');
        expect(action.TriggerEntityNames).toContain('MJ_BizApps_Common: Organizations');
    });

    it('emits direct 1-click offers for 1–3 open deals using DealStatusTypes.IsOpen and binds on click', async () => {
        const harness = createMockProvider((params, user) => {
            if (user?.ID !== USER_CLAIRE.ID) return [];
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Status Types') {
                expect(params.ExtraFilter).toBe('IsOpen = 1 AND IsActive = 1');
                return [{ ID: OPEN_STATUS_ID }];
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Contact Roles') {
                return [{ DealID: DEAL_2_ID }];
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deals') {
                expect(params.ExtraFilter).toContain(`DealStatusTypeID IN ('${OPEN_STATUS_ID}')`);
                return [
                    {
                        ID: DEAL_1_ID,
                        Name: 'Artisan Creamery 2027 Renewal',
                        DealNumber: 'DEAL-2027-042',
                        PipelineStage: 'Proposal',
                        Amount: 120000,
                        Account: 'Artisan Creamery',
                    },
                    {
                        ID: DEAL_2_ID,
                        Name: 'Artisan Creamery Pavilion Sponsorship',
                        DealNumber: 'DEAL-2027-051',
                        PipelineStage: 'Discovery',
                        Amount: 35000,
                        Account: 'Artisan Creamery',
                    },
                ];
            }
            return [];
        });

        const action = new BindMessageToOpenDealAction();
        const ctx = createContext(harness.Provider);
        const offers = await action.Evaluate(ctx);

        expect(offers).toHaveLength(2);
        expect(offers[0]).toMatchObject({
            OfferID: `bind-deal:${DEAL_1_ID}`,
            ActionKey: 'Sales.BindMessageToOpenDeal',
            Label: 'Bind to Deal: Artisan Creamery 2027 Renewal (Proposal · $120K)',
            Subtitle: 'DEAL-2027-042 · Artisan Creamery',
            AppName: 'Sales',
            Group: 'Link',
        });
        expect(offers[0].InputFields).toBeUndefined();
        expect(offers[1].Label).toBe(
            'Bind to Deal: Artisan Creamery Pavilion Sponsorship (Discovery · $35K)',
        );
        expect(harness.Calls.every((c) => c.User?.ID === USER_CLAIRE.ID)).toBe(true);

        const exec = await action.Execute(ctx, `bind-deal:${DEAL_1_ID}`);
        expect(exec.Success).toBe(true);
        expect(exec.RefreshConnectedRecords).toBe(true);
        expect(exec.CreatedLinks).toHaveLength(1);
        expect(exec.CreatedLinks?.[0]).toMatchObject({
            EntityName: 'MJ_BizApps_Sales: Deals',
            RecordID: DEAL_1_ID,
            DisplayName: 'Artisan Creamery 2027 Renewal',
        });
    });

    it('emits a single picker offer with select InputField when >3 open deals match and binds selected deal', async () => {
        const fourDeals = [
            { ID: DEAL_1_ID, Name: 'Deal Alpha', PipelineStage: 'Discovery', Amount: 25000 },
            { ID: DEAL_2_ID, Name: 'Deal Beta', PipelineStage: 'Proposal', Amount: 60000 },
            { ID: DEAL_3_ID, Name: 'Deal Gamma', PipelineStage: 'Negotiation', Amount: 95000 },
            { ID: DEAL_4_ID, Name: 'Deal Delta', PipelineStage: 'Commit', Amount: 140000 },
        ];
        const harness = createMockProvider((params) => {
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Status Types') {
                return [{ ID: OPEN_STATUS_ID }];
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deals') {
                return fourDeals;
            }
            return [];
        });

        const action = new BindMessageToOpenDealAction();
        const ctx = createContext(harness.Provider);
        const offers = await action.Evaluate(ctx);

        expect(offers).toHaveLength(1);
        expect(offers[0].OfferID).toBe('bind-deal:select');
        expect(offers[0].Label).toBe('Bind to Open Deal (4 open)');
        expect(offers[0].InputFields).toHaveLength(1);
        expect(offers[0].InputFields?.[0]).toMatchObject({
            Name: 'DealID',
            Type: 'select',
            Required: true,
        });
        expect(offers[0].InputFields?.[0].Options).toHaveLength(4);

        const exec = await action.Execute(ctx, 'bind-deal:select', { DealID: DEAL_3_ID });
        expect(exec.Success).toBe(true);
        expect(exec.RefreshConnectedRecords).toBe(true);
        expect(exec.CreatedLinks?.[0]).toMatchObject({
            EntityName: 'MJ_BizApps_Sales: Deals',
            RecordID: DEAL_3_ID,
            DisplayName: 'Deal Gamma',
        });
    });

    it('filters already-linked deals, enforces caller RLS, and rejects tampered/closed deal IDs', async () => {
        const harness = createMockProvider((params, user) => {
            if (user?.ID === USER_RESTRICTED.ID) return [];
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Status Types') {
                return [{ ID: OPEN_STATUS_ID }];
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deals') {
                return [
                    {
                        ID: DEAL_1_ID.toUpperCase(),
                        Name: 'Artisan Creamery 2027 Renewal',
                        PipelineStage: 'Proposal',
                        Amount: 120000,
                    },
                ];
            }
            return [];
        });

        const action = new BindMessageToOpenDealAction();

        // Already linked -> omitted
        const linkedCtx = createContext(harness.Provider, {
            LinkedRecords: [
                {
                    LinkID: 'link-org',
                    EntityID: ENTITY_ID_ORGS,
                    EntityName: 'MJ_BizApps_Common: Organizations',
                    RecordID: ORG_CREAMERY_ID,
                    LinkType: 'Private Link',
                },
                {
                    LinkID: 'link-deal',
                    EntityID: ENTITY_ID_DEALS,
                    EntityName: 'MJ_BizApps_Sales: Deals',
                    RecordID: DEAL_1_ID.toLowerCase(),
                    LinkType: 'Private Link',
                },
            ],
        });
        expect(await action.Evaluate(linkedCtx)).toEqual([]);

        // Restricted user sees zero deals under RLS
        const restrictedCtx = createContext(harness.Provider, {
            ContextUser: USER_RESTRICTED,
        });
        expect(await action.Evaluate(restrictedCtx)).toEqual([]);

        // Tampered / closed deal ID rejected on Execute
        const normalCtx = createContext(harness.Provider);
        const tampered = await action.Execute(normalCtx, `bind-deal:${CLOSED_DEAL_ID}`);
        expect(tampered.Success).toBe(false);
        expect(tampered.ErrorMessage).toContain('not an eligible open deal');

        // Repeated click on an already-linked open deal confirms idempotently
        const repeatExec = await action.Execute(linkedCtx, `bind-deal:${DEAL_1_ID}`);
        expect(repeatExec.Success).toBe(true);
        expect(repeatExec.CreatedLinks?.[0]?.RecordID).toBe(DEAL_1_ID.toUpperCase());
    });

    it('formats deal amounts in the deal own CurrencyID (e.g. GBP) and falls back safely on invalid currency codes', async () => {
        const harness = createMockProvider((params) => {
            if (params.EntityName === 'MJ_BizApps_Sales: Deal Status Types') {
                return [{ ID: OPEN_STATUS_ID }];
            }
            if (params.EntityName === 'MJ_BizApps_Accounting: Currencies') {
                return [
                    { ID: CURRENCY_GBP_ID, Code: 'GBP' },
                    { ID: CURRENCY_BAD_ID, Code: 'NOT_A_CURRENCY' },
                ];
            }
            if (params.EntityName === 'MJ_BizApps_Sales: Deals') {
                return [
                    {
                        ID: DEAL_1_ID,
                        Name: 'Cotswold Creamery 2027 Renewal',
                        DealNumber: 'DEAL-UK-01',
                        PipelineStage: 'Proposal',
                        Amount: 120000,
                        CurrencyID: CURRENCY_GBP_ID.toUpperCase(),
                        Account: 'Cotswold Creamery',
                    },
                    {
                        ID: DEAL_2_ID,
                        Name: 'Fallback Currency Deal',
                        DealNumber: 'DEAL-FB-02',
                        PipelineStage: 'Discovery',
                        Amount: 40000,
                        CurrencyID: CURRENCY_BAD_ID,
                        Account: 'Artisan Creamery',
                    },
                ];
            }
            return [];
        });

        const action = new BindMessageToOpenDealAction();
        const offers = await action.Evaluate(createContext(harness.Provider));
        expect(offers).toHaveLength(2);
        expect(offers[0].Label).toBe('Bind to Deal: Cotswold Creamery 2027 Renewal (Proposal · £120K)');
        expect(offers[1].Label).toBe('Bind to Deal: Fallback Currency Deal (Discovery · $40K)');
    });
});
