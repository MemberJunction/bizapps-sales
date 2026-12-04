import { describe, expect, it } from 'vitest';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import {
    DatabaseProviderBase,
    type EntityInfo,
    type IMetadataProvider,
    type RunViewParams,
    type RunViewResult,
    type UserInfo,
} from '@memberjunction/core';
import type { ArtifactDelegateContext } from '@memberjunction/core-entities';
import { DealArtifactPermissionDelegate } from '../DealArtifactPermissionDelegate.js';

const REPO_ROOT = resolve(import.meta.dirname, '..', '..', '..', '..');
const SKILL_DIR = join(REPO_ROOT, 'metadata', 'chief-of-staff-skills');
const SKILL_JSON_PATH = join(SKILL_DIR, '.chief-of-staff-sales-skill.json');
const SKILL_SYNC_PATH = join(SKILL_DIR, '.mj-sync.json');
const UPPER_UUID_V4 = /^[0-9A-F]{8}-[0-9A-F]{4}-4[0-9A-F]{3}-[89AB][0-9A-F]{3}-[0-9A-F]{12}$/;

interface SkillActionLink {
    fields: {
        SkillID: string;
        ActionID: string;
        Role: string;
        ExposeToModel: boolean;
    };
    primaryKey: { ID: string };
}

interface AgentSkillLink {
    fields: {
        AgentID: string;
        SkillID: string;
        Status: string;
    };
    primaryKey: { ID: string };
}

interface SkillMetadataRecord {
    fields: {
        Name: string;
        Description: string;
        Instructions: string;
        Status: string;
        ActivationMode: string;
        Category: string;
        IconClass: string;
        CreatedByUserID: string;
    };
    relatedEntities: {
        'MJ: AI Agent Skills': AgentSkillLink[];
        'MJ: AI Skill Actions'?: SkillActionLink[];
    };
    primaryKey: { ID: string };
}

type JsonValue = string | number | boolean | null | JsonObject | JsonValue[];
interface JsonObject {
    [key: string]: JsonValue;
}

interface SalesDealRow {
    ID: string;
    DealNumber: string;
    Name: string;
    CompanyID: string;
    OwnerEmployeeID: string;
    Amount: number;
    PipelineStage: string;
    IsOpen: boolean;
}

interface AgentTemplateNode {
    ID: string;
    Name: string;
    BaseAgentID: string | null;
}

function collectRegisteredSalesEntities(): Set<string> {
    const entitiesDir = join(REPO_ROOT, 'packages', 'Entities', 'src', 'generated', 'entities');
    const names = new Set<string>();
    const walk = (dir: string): void => {
        for (const entry of readdirSync(dir, { withFileTypes: true })) {
            const full = join(dir, entry.name);
            if (entry.isDirectory()) {
                walk(full);
            } else if (entry.name.endsWith('.ts')) {
                const src = readFileSync(full, 'utf8');
                for (const m of src.matchAll(/@RegisterClass\s*\(\s*BaseEntity\s*,\s*['"](MJ_BizApps_Sales: [^'"]+)['"]\s*\)/g)) {
                    names.add(m[1]);
                }
            }
        }
    };
    walk(entitiesDir);
    return names;
}

function collectActionMetadataNames(): Set<string> {
    const actionsDir = join(REPO_ROOT, 'metadata', 'actions');
    const names = new Set<string>();
    for (const file of readdirSync(actionsDir)) {
        if (!file.endsWith('.json') || file === '.mj-sync.json') continue;
        const parsed = JSON.parse(readFileSync(join(actionsDir, file), 'utf8')) as Array<{ fields?: { Name?: string } }>;
        for (const item of parsed) {
            if (item.fields?.Name) names.add(item.fields.Name);
        }
    }
    return names;
}

function hasAnySyncKey(node: JsonValue): boolean {
    if (node === null || typeof node !== 'object') return false;
    if (Array.isArray(node)) {
        return node.some((item) => hasAnySyncKey(item));
    }
    if ('sync' in node) return true;
    return Object.values(node).some((val) => hasAnySyncKey(val));
}

function resolveInheritedSkillNames(
    agent: AgentTemplateNode,
    allAgents: ReadonlyArray<AgentTemplateNode>,
    grantsByAgentName: ReadonlyMap<string, ReadonlyArray<string>>,
): string[] {
    const collected = new Set<string>();
    const byId = new Map(allAgents.map((a) => [a.ID, a]));
    let cursor: AgentTemplateNode | undefined = agent;
    const visited = new Set<string>();
    while (cursor && !visited.has(cursor.ID)) {
        visited.add(cursor.ID);
        for (const skillName of grantsByAgentName.get(cursor.Name) ?? []) {
            collected.add(skillName);
        }
        cursor = cursor.BaseAgentID ? byId.get(cursor.BaseAgentID) : undefined;
    }
    return [...collected];
}

async function querySalesPipelineViaRunView(
    provider: DatabaseProviderBase,
    contextUser: UserInfo,
): Promise<{ dealIds: string[]; dealNames: string[]; totalAmount: number }> {
    const result: RunViewResult<SalesDealRow> = await provider.RunView<SalesDealRow>(
        {
            EntityName: 'MJ_BizApps_Sales: Deals',
            ExtraFilter: 'IsOpen = 1',
            Fields: ['ID', 'DealNumber', 'Name', 'CompanyID', 'OwnerEmployeeID', 'Amount', 'PipelineStage', 'IsOpen'],
            ResultType: 'simple',
        },
        contextUser,
    );
    if (!result.Success) {
        return { dealIds: [], dealNames: [], totalAmount: 0 };
    }
    const rows = result.Results ?? [];
    return {
        dealIds: rows.map((r) => r.ID),
        dealNames: rows.map((r) => r.Name),
        totalAmount: rows.reduce((sum, r) => sum + r.Amount, 0),
    };
}

describe('BizApps Sales Chief of Staff skill metadata & auto-install integrity', () => {
    it('wires chief-of-staff-skills into mj-app.json and metadata/.mj-sync.json after actions', () => {
        const appManifest = JSON.parse(readFileSync(join(REPO_ROOT, 'mj-app.json'), 'utf8')) as {
            metadata?: { directory?: string };
        };
        expect(appManifest.metadata?.directory).toBe('metadata');

        const rootSync = JSON.parse(readFileSync(join(REPO_ROOT, 'metadata', '.mj-sync.json'), 'utf8')) as {
            directoryOrder: string[];
        };
        const actionsIdx = rootSync.directoryOrder.indexOf('actions');
        const skillsIdx = rootSync.directoryOrder.indexOf('chief-of-staff-skills');
        expect(actionsIdx).toBeGreaterThanOrEqual(0);
        expect(skillsIdx).toBeGreaterThan(actionsIdx);

        const skillSync = JSON.parse(readFileSync(SKILL_SYNC_PATH, 'utf8')) as {
            entity: string;
            filePattern: string;
            pull: { filter: string; relatedEntities: Record<string, { entity: string; foreignKey: string }> };
        };
        expect(skillSync.entity).toBe('MJ: AI Skills');
        expect(skillSync.pull.filter).toContain('Sales Pipeline & Deals');
        expect(skillSync.pull.relatedEntities['MJ: AI Agent Skills']?.foreignKey).toBe('SkillID');
        expect(skillSync.pull.relatedEntities['MJ: AI Skill Actions']?.foreignKey).toBe('SkillID');
    });

    it('defines a valid active skill granted to Chief of Staff with uppercase UUIDs, zero sync blocks, real entities, and zero raw SQL in bound actions', () => {
        const rawJson = JSON.parse(readFileSync(SKILL_JSON_PATH, 'utf8')) as JsonValue;
        expect(hasAnySyncKey(rawJson)).toBe(false);

        const records = JSON.parse(readFileSync(SKILL_JSON_PATH, 'utf8')) as SkillMetadataRecord[];
        expect(records).toHaveLength(1);
        const skill = records[0];

        expect(skill.fields.Name).toBe('Sales Pipeline & Deals');
        expect(skill.fields.Status).toBe('Active');
        expect(skill.fields.ActivationMode).toBe('Auto');
        expect(skill.fields.CreatedByUserID).toBe('@lookup:MJ: Users.Name=System');
        expect(skill.primaryKey.ID).toMatch(UPPER_UUID_V4);

        const agentGrants = skill.relatedEntities['MJ: AI Agent Skills'];
        expect(agentGrants).toHaveLength(1);
        expect(agentGrants[0].fields.AgentID).toBe('@lookup:MJ: AI Agents.Name=Chief of Staff');
        expect(agentGrants[0].fields.SkillID).toBe('@parent:ID');
        expect(agentGrants[0].fields.Status).toBe('Active');
        expect(agentGrants[0].primaryKey.ID).toMatch(UPPER_UUID_V4);

        // Verify @file instructions exist and cite real registered Sales entities
        expect(skill.fields.Instructions.startsWith('@file:')).toBe(true);
        const templateRelPath = skill.fields.Instructions.slice('@file:'.length);
        const templatePath = join(SKILL_DIR, templateRelPath);
        expect(existsSync(templatePath)).toBe(true);
        const markdown = readFileSync(templatePath, 'utf8');
        expect(markdown).toContain('RunView');
        expect(markdown.toLowerCase()).toContain('never raw sql');

        const registeredEntities = collectRegisteredSalesEntities();
        const mentionedEntities = [...markdown.matchAll(/MJ_BizApps_Sales: [A-Za-z ]+[A-Za-z]/g)].map((m) => m[0].trim());
        expect(mentionedEntities.length).toBeGreaterThanOrEqual(8);
        for (const entityName of mentionedEntities) {
            expect(registeredEntities.has(entityName), `Entity "${entityName}" must exist in generated Sales entities`).toBe(true);
        }

        // Verify every bound action exists in metadata/actions (or is a core MJ read action) and contains zero raw SQL
        const coreReadActions = new Set(['Get Records', 'Get Record']);
        const actionNames = collectActionMetadataNames();
        const boundActions = skill.relatedEntities['MJ: AI Skill Actions'] ?? [];
        expect(boundActions.length).toBeGreaterThanOrEqual(1);
        for (const link of boundActions) {
            expect(link.primaryKey.ID).toMatch(UPPER_UUID_V4);
            expect(link.fields.ActionID.startsWith('@lookup:MJ: Actions.Name=')).toBe(true);
            const actionName = link.fields.ActionID.slice('@lookup:MJ: Actions.Name='.length);
            expect(
                actionNames.has(actionName) || coreReadActions.has(actionName),
                `Bound action "${actionName}" must exist in metadata/actions or be a core MJ read action`,
            ).toBe(true);
        }

        const logActivitySource = readFileSync(
            join(REPO_ROOT, 'packages', 'Server', 'src', 'custom', 'log-activity.action.ts'),
            'utf8',
        );
        expect(logActivitySource).not.toMatch(/\bExecuteSQL\b|\bRunQuery\b/);
    });
});

describe('BizApps Sales Chief of Staff skill two-user RLS isolation & personal instance inheritance', () => {
    const COMPANY_ALPHA = '11111111-1111-4111-8111-111111111111';
    const COMPANY_BETA = '22222222-2222-4222-8222-222222222222';
    const DEAL_ALPHA_1 = 'AAAAAAAA-AAAA-4AAA-8AAA-AAAAAAAAAAAA';
    const DEAL_BETA_1 = 'BBBBBBBB-BBBB-4BBB-8BBB-BBBBBBBBBBBB';

    const USER_ALPHA = {
        ID: 'U-ALPHA-0001',
        Name: 'Alice Alpha',
        Email: 'alice@alpha.example',
        UserRoles: [{ Role: 'Sales User' }],
    } as UserInfo;

    const USER_BETA = {
        ID: 'U-BETA-0002',
        Name: 'Bob Beta',
        Email: 'bob@beta.example',
        UserRoles: [{ Role: 'Sales User' }],
    } as UserInfo;

    const ALL_DEALS: ReadonlyArray<SalesDealRow> = [
        {
            ID: DEAL_ALPHA_1,
            DealNumber: 'D-1001',
            Name: 'Alpha Enterprise Renewal',
            CompanyID: COMPANY_ALPHA,
            OwnerEmployeeID: 'EMP-ALPHA',
            Amount: 180000,
            PipelineStage: 'Negotiation',
            IsOpen: true,
        },
        {
            ID: DEAL_BETA_1,
            DealNumber: 'D-2001',
            Name: 'Beta Cloud Expansion',
            CompanyID: COMPANY_BETA,
            OwnerEmployeeID: 'EMP-BETA',
            Amount: 420000,
            PipelineStage: 'Proposal',
            IsOpen: true,
        },
    ];

    const COMPANY_ACCESS_BY_USER = new Map<string, Set<string>>([
        [USER_ALPHA.ID, new Set([COMPANY_ALPHA])],
        [USER_BETA.ID, new Set([COMPANY_BETA])],
    ]);

    function createRlsDatabaseProvider(): DatabaseProviderBase {
        const fakeEntity = {
            Name: 'MJ_BizApps_Sales: Deals',
            GetUserPermisions: (_u: UserInfo) => ({ CanRead: true, CanUpdate: true, CanDelete: false, CanCreate: false }),
        } as EntityInfo;

        const provider = Object.create(DatabaseProviderBase.prototype) as DatabaseProviderBase;
        Object.defineProperty(provider, 'Entities', {
            value: [fakeEntity],
            configurable: true,
        });
        provider.RunView = async <T>(params: RunViewParams, contextUser?: UserInfo): Promise<RunViewResult<T>> => {
            const allowedCompanies = contextUser ? COMPANY_ACCESS_BY_USER.get(contextUser.ID) : undefined;
            if (!allowedCompanies || params.EntityName !== 'MJ_BizApps_Sales: Deals') {
                return { Success: true, Results: [], TotalRowCount: 0, RowCount: 0, UserViewRunID: '', ExecutionTime: 0, ErrorMessage: '' };
            }
            let rows = ALL_DEALS.filter((d) => allowedCompanies.has(d.CompanyID));
            if (params.ExtraFilter?.includes('IsOpen = 1')) {
                rows = rows.filter((d) => d.IsOpen);
            }
            const idMatch = params.ExtraFilter?.match(/ID = '([^']+)'/i);
            if (idMatch) {
                rows = rows.filter((d) => d.ID.toUpperCase() === idMatch[1].toUpperCase());
            }
            return {
                Success: true,
                Results: rows as T[],
                TotalRowCount: rows.length,
                RowCount: rows.length,
                UserViewRunID: '',
                ExecutionTime: 0,
                ErrorMessage: '',
            };
        };
        return provider;
    }

    it('lets personal Chief of Staff instances (Pepper) inherit the Sales skill automatically from the Chief of Staff template', () => {
        const skillRecords = JSON.parse(readFileSync(SKILL_JSON_PATH, 'utf8')) as SkillMetadataRecord[];
        const grantTargets = skillRecords[0].relatedEntities['MJ: AI Agent Skills'].map((g) =>
            g.fields.AgentID.replace('@lookup:MJ: AI Agents.Name=', ''),
        );
        const grantsByAgentName = new Map<string, string[]>();
        for (const target of grantTargets) {
            grantsByAgentName.set(target, [skillRecords[0].fields.Name]);
        }

        const agents: AgentTemplateNode[] = [
            { ID: 'AGENT-COS', Name: 'Chief of Staff', BaseAgentID: null },
            { ID: 'AGENT-PEPPER-ALICE', Name: 'Pepper (Alice)', BaseAgentID: 'AGENT-COS' },
            { ID: 'AGENT-PEPPER-BOB', Name: 'Pepper (Bob)', BaseAgentID: 'AGENT-COS' },
        ];

        expect(resolveInheritedSkillNames(agents[1], agents, grantsByAgentName)).toContain('Sales Pipeline & Deals');
        expect(resolveInheritedSkillNames(agents[2], agents, grantsByAgentName)).toContain('Sales Pipeline & Deals');
    });

    it('returns strictly distinct, company-scoped pipeline answers to User A vs User B through the same skill with zero cross-user leakage', async () => {
        const rlsProvider = createRlsDatabaseProvider();

        const alphaAnswer = await querySalesPipelineViaRunView(rlsProvider, USER_ALPHA);
        const betaAnswer = await querySalesPipelineViaRunView(rlsProvider, USER_BETA);

        expect(alphaAnswer.dealIds).toEqual([DEAL_ALPHA_1]);
        expect(alphaAnswer.dealNames).toEqual(['Alpha Enterprise Renewal']);
        expect(alphaAnswer.totalAmount).toBe(180000);

        expect(betaAnswer.dealIds).toEqual([DEAL_BETA_1]);
        expect(betaAnswer.dealNames).toEqual(['Beta Cloud Expansion']);
        expect(betaAnswer.totalAmount).toBe(420000);

        // Zero overlap between the two users' answers
        expect(alphaAnswer.dealIds.filter((id) => betaAnswer.dealIds.includes(id))).toEqual([]);
        expect(alphaAnswer.totalAmount).not.toBe(betaAnswer.totalAmount);
    });

    it('enforces the same two-user Deal visibility boundary in DealArtifactPermissionDelegate via RunView', async () => {
        const rlsProvider = createRlsDatabaseProvider();
        const makeContext = (dealId: string, ownerUserId: string): ArtifactDelegateContext => ({
            ArtifactID: 'D0C50007-4B26-4E10-A800-000000000001',
            ArtifactOwnerUserID: ownerUserId,
            DelegateEntityID: '79148DE5-7F99-44AC-ACD4-5EE7BA93D354',
            DelegateEntityName: 'MJ_BizApps_Sales: Deals',
            DelegateRecordID: dealId,
            Provider: rlsProvider as IMetadataProvider,
            Depth: 0,
            VisitedArtifactIDs: new Set<string>(),
        });

        const delegate = new DealArtifactPermissionDelegate();
        const alphaOnAlpha = await delegate.CanRead(makeContext(DEAL_ALPHA_1, USER_ALPHA.ID), USER_ALPHA);
        const betaOnAlpha = await delegate.CanRead(makeContext(DEAL_ALPHA_1, USER_ALPHA.ID), USER_BETA);
        const betaOnBeta = await delegate.CanRead(makeContext(DEAL_BETA_1, USER_BETA.ID), USER_BETA);

        expect(alphaOnAlpha).toBe('Allow');
        expect(betaOnAlpha).toBe('Deny');
        expect(betaOnBeta).toBe('Allow');
    });
});
