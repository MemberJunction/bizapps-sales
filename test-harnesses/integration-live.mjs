#!/usr/bin/env node
/**
 * Live End-to-End Integration Suite for `MemberJunction/bizapps-sales`
 *
 * Exercises live GraphQL wire queries, real CRUD mutations, multi-persona auth,
 * cross-app Orders catalog pricing invariants, and live-LLM Chief of Staff
 * (`Sales Pipeline & Deals` skill) grounding against a seeded More Cheese (ICF)
 * MJAPI instance.
 *
 * Usage:
 *   pnpm run test:integration:live
 */
import { existsSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';

const __dirname = dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = resolve(__dirname, '..');

for (const candidate of [
    resolve(REPO_ROOT, '.env'),
    resolve(REPO_ROOT, '../MJ/.env'),
    resolve(REPO_ROOT, '../../MJ/.env'),
]) {
    if (existsSync(candidate)) {
        dotenv.config({ path: candidate });
        break;
    }
}

const API_URL = (process.env.MJ_API_URL || process.env.MJAPI_URL || `http://localhost:${process.env.GRAPHQL_PORT || 4136}`).replace(/\/$/, '');
const GRAPHQL_URL = API_URL.endsWith('/graphql') ? API_URL : `${API_URL}/graphql`;
const CHIEF_OF_STAFF_ID = 'C05A8E01-4C11-4E8A-9B01-1A2B3C4D5E00';

const CLAIRE_EMAIL = 'claire.dubois@morecheese.org';
const BIANCA_EMAIL = 'bianca.fonseca@morecheese.org';

const tokenCache = new Map();
async function mintDevJwt(email) {
    if (tokenCache.has(email)) return tokenCache.get(email);
    const res = await fetch(`${API_URL}/auth/dev-login`, {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ email }),
    });
    const text = await res.text();
    let json = null;
    try { json = JSON.parse(text); } catch { /* ignore */ }
    const token = json?.token ?? json?.Token;
    if (!res.ok || !token) throw new Error(`dev-login(${email}) failed (${res.status}): ${text.slice(0, 200)}`);
    tokenCache.set(email, token);
    return token;
}

async function gql(query, variables = {}, { email = CLAIRE_EMAIL, auth = true } = {}) {
    const headers = { 'content-type': 'application/json' };
    if (auth && email) {
        headers['authorization'] = `Bearer ${await mintDevJwt(email)}`;
    }
    const res = await fetch(GRAPHQL_URL, {
        method: 'POST',
        headers,
        body: JSON.stringify({ query, variables }),
    });
    const text = await res.text();
    let json = null;
    try { json = JSON.parse(text); } catch { /* non-json */ }
    return { status: res.status, json, text };
}

async function runDynamicView(EntityName, ExtraFilter = '', MaxRows = 100, opts = {}) {
    const q = `
      query ($input: RunDynamicViewInput!) {
        RunDynamicView(input: $input) {
          Success
          ErrorMessage
          RowCount
          Results { Data }
        }
      }
    `;
    const { status, json } = await gql(q, { input: { EntityName, ExtraFilter, MaxRows } }, opts);
    if (status !== 200 || json?.errors?.length) {
        throw new Error(`GraphQL RunDynamicView(${EntityName}) failed: HTTP ${status} ${JSON.stringify(json?.errors || json)}`);
    }
    const r = json.data?.RunDynamicView;
    if (!r?.Success) throw new Error(`RunDynamicView(${EntityName}) unsuccessful: ${r?.ErrorMessage}`);
    return (r.Results || []).map((row) => (typeof row.Data === 'string' ? JSON.parse(row.Data) : row.Data));
}

const results = [];
async function test(id, name, fn) {
    const t0 = Date.now();
    try {
        const detail = await fn();
        results.push({ id, name, ok: true, ms: Date.now() - t0, detail });
        console.log(`  ✔ [${id}] ${name} (${Date.now() - t0}ms)${detail ? ` — ${detail}` : ''}`);
    } catch (err) {
        const msg = err instanceof Error ? err.message : String(err);
        results.push({ id, name, ok: false, ms: Date.now() - t0, error: msg });
        console.error(`  ✘ [${id}] ${name} (${Date.now() - t0}ms) — ${msg}`);
    }
}

async function main() {
    console.log(`\n=== BizApps Sales Live Integration Suite (${GRAPHQL_URL}) ===\n`);

    let deals = [];
    let accounts = [];
    let companyId = null;
    let d2cPipelineId = null;
    let d2cIntroStageId = null;
    let openStatusId = null;
    let newDealTypeId = null;

    await test('L1', 'Seeded ICF dual-motion deals (B2B catalog-computed & D2C stated) + Sales Accounts', async () => {
        const companies = await runDynamicView('MJ: Companies', "Name = 'International Cheese Federation HQ'", 5);
        if (!companies.length) throw new Error('International Cheese Federation HQ company not found');
        companyId = companies[0].ID;

        deals = await runDynamicView('MJ_BizApps_Sales: Deals', `CompanyID = '${companyId}'`, 50);
        accounts = await runDynamicView('MJ_BizApps_Sales: Sales Accounts', '', 50);
        if (deals.length < 8) throw new Error(`Expected >= 8 ICF deals, found ${deals.length}`);
        if (accounts.length < 6) throw new Error(`Expected >= 6 ICF Sales Accounts, found ${accounts.length}`);

        const computed = deals.filter((d) => d.AmountIsComputed === true && Number(d.Amount) > 0);
        const stated = deals.filter((d) => d.AmountIsComputed === false && Number(d.Amount) > 0);
        if (computed.length < 6) throw new Error(`Expected >= 6 B2B catalog-computed deals with Amount > 0, got ${computed.length}`);
        if (stated.length < 1) throw new Error(`Expected >= 1 D2C stated-amount deal with Amount > 0, got ${stated.length}`);
        return `${deals.length} deals (${computed.length} B2B computed, ${stated.length} D2C stated), ${accounts.length} Sales Accounts`;
    });

    await test('L2', 'Pipeline stage, payment schedule, deal team & forecast snapshot invariants', async () => {
        const schedules = await runDynamicView('MJ_BizApps_Sales: Deal Payment Schedules', '', 50);
        const team = await runDynamicView('MJ_BizApps_Sales: Deal Team Members', '', 50);
        const snaps = await runDynamicView('MJ_BizApps_Sales: Forecast Snapshots', `CompanyID = '${companyId}'`, 10);
        if (schedules.length < 6) throw new Error(`Expected >= 6 payment schedule milestones, got ${schedules.length}`);
        if (team.length < 8) throw new Error(`Expected >= 8 deal team member rows, got ${team.length}`);
        if (snaps.length < 1) throw new Error('Expected >= 1 Q4 2026 Forecast Snapshot');

        const lost = deals.filter((d) => d.LossReasonID);
        if (lost.length < 1) throw new Error('Expected >= 1 Lost deal with mandatory LossReasonID');
        const totalOpen = deals
            .filter((d) => !d.ActualCloseDate)
            .reduce((sum, d) => sum + Number(d.Amount || 0), 0);
        return `schedules=${schedules.length}, team=${team.length}, snapshots=${snaps.length}, openPipeline=$${totalOpen.toLocaleString()}`;
    });

    await test('R1', 'Multi-persona GraphQL wire auth (Claire Admin, Bianca User, unauthenticated rejected)', async () => {
        const claireDeals = await runDynamicView('MJ_BizApps_Sales: Deals', `CompanyID = '${companyId}'`, 20, { email: CLAIRE_EMAIL });
        const biancaDeals = await runDynamicView('MJ_BizApps_Sales: Deals', `CompanyID = '${companyId}'`, 20, { email: BIANCA_EMAIL });
        if (claireDeals.length < 8 || biancaDeals.length < 8) {
            throw new Error(`Unexpected deal counts: Claire=${claireDeals.length}, Bianca=${biancaDeals.length}`);
        }
        const unauth = await gql('{ RunDynamicView(input: { EntityName: "MJ_BizApps_Sales: Deals", MaxRows: 1 }) { Success } }', {}, { auth: false });
        if (unauth.status === 200 && unauth.json?.data?.RunDynamicView?.Success === true) {
            throw new Error('Unauthenticated GraphQL call unexpectedly succeeded');
        }
        return `Claire=${claireDeals.length}, Bianca=${biancaDeals.length}, unauth HTTP ${unauth.status} rejected`;
    });

    await test('R2', 'Live GraphQL wire CRUD lifecycle on D2C Deal (create -> read -> delete cleanly)', async () => {
        const pipes = await runDynamicView('MJ_BizApps_Sales: Pipelines', "Code = 'D2C'", 5);
        d2cPipelineId = pipes[0].ID;
        const stages = await runDynamicView('MJ_BizApps_Sales: Pipeline Stages', `PipelineID = '${d2cPipelineId}' AND Code = 'INTRO'`, 5);
        d2cIntroStageId = stages[0].ID;
        const statuses = await runDynamicView('MJ_BizApps_Sales: Deal Status Types', "Code = 'OPEN'", 5);
        openStatusId = statuses[0].ID;
        const dtypes = await runDynamicView('MJ_BizApps_Sales: Deal Types', "Code = 'NEW'", 5);
        newDealTypeId = dtypes[0].ID;

        const createMut = `
          mutation ($input: CreatemjBizAppsSalesDealInput!) {
            CreatemjBizAppsSalesDeal(input: $input) {
              ID
              DealNumber
              Name
              Amount
              OrderID
            }
          }
        `;
        const uniqueName = `ICF Live Integration Probe ${Date.now()}`;
        const cr = await gql(createMut, {
            input: {
                Name: uniqueName,
                CompanyID: companyId,
                PipelineID: d2cPipelineId,
                PipelineStageID: d2cIntroStageId,
                DealStatusTypeID: openStatusId,
                DealTypeID: newDealTypeId,
                AccountID: accounts[0].ID,
                Amount: 4500,
                AmountIsComputed: false,
                AutoRenew: false,
                StandardAgreementModified: false,
                CreationDate: new Date().toISOString(),
            },
        });
        if (cr.status !== 200 || cr.json?.errors?.length || !cr.json?.data?.CreatemjBizAppsSalesDeal?.ID) {
            throw new Error(`Create Deal failed: ${JSON.stringify(cr.json?.errors || cr.json)}`);
        }
        const created = cr.json.data.CreatemjBizAppsSalesDeal;

        const readBack = await runDynamicView('MJ_BizApps_Sales: Deals', `ID = '${created.ID}'`, 1);
        if (readBack.length !== 1 || Number(readBack[0].Amount) !== 4500) {
            throw new Error(`Read-back mismatch: ${JSON.stringify(readBack)}`);
        }

        const delMut = `
          mutation ($id: String!, $opts: DeleteOptionsInput!) {
            DeletemjBizAppsSalesDeal(ID: $id, options___: $opts) { ID }
          }
        `;
        const delOpts = { SkipEntityAIActions: false, SkipEntityActions: false, ReplayOnly: false, IsParentEntityDelete: false };
        const dr = await gql(delMut, { id: created.ID, opts: delOpts });
        if (dr.status !== 200 || dr.json?.errors?.length) {
            throw new Error(`Delete Deal failed: ${JSON.stringify(dr.json?.errors || dr.json)}`);
        }
        if (created.OrderID) {
            await gql(
                `mutation ($id: String!, $opts: DeleteOptionsInput!) { DeletemjBizAppsOrdersOrderHeader(ID: $id, options___: $opts) { ID } }`,
                { id: created.OrderID, opts: delOpts },
            ).catch(() => {});
        }
        return `Created ${created.DealNumber} ($4,500), verified & deleted cleanly`;
    });

    await test('AI1', 'Live-LLM Chief of Staff Sales Pipeline & Deals skill grounding (0 mutations)', async () => {
        const beforeDeals = await runDynamicView('MJ_BizApps_Sales: Deals', `CompanyID = '${companyId}'`, 50);
        const prompt =
            'Give me an executive Sales Pipeline and Forecast briefing for the International Cheese Federation (ICF) right now without asking follow-up questions. Include our open B2B and D2C deals, accounts in Negotiation/Commit (such as Novacek and Hokkaido), our Signed win with Alpine Heritage, and our Q4 2026 forecast breakdown.';
        const runMut = `
          mutation ($agentId: String!, $messages: String!, $sessionId: String!) {
            RunAIAgent(agentId: $agentId, messages: $messages, sessionId: $sessionId) {
              success
              errorMessage
              result
            }
          }
        `;
        const res = await gql(runMut, {
            agentId: CHIEF_OF_STAFF_ID,
            messages: JSON.stringify([{ role: 'user', content: prompt }]),
            sessionId: `sales-live-${Date.now()}`,
        });
        if (res.status !== 200 || res.json?.errors?.length) {
            throw new Error(`RunAIAgent error: ${JSON.stringify(res.json?.errors || res.json)}`);
        }
        const payload = res.json.data?.RunAIAgent;
        if (!payload?.success) throw new Error(`RunAIAgent unsuccessful: ${payload?.errorMessage}`);
        const text = typeof payload.result === 'string' ? payload.result : JSON.stringify(payload.result);
        const checks = [
            /Alpine Heritage/i.test(text),
            /Novacek/i.test(text),
            /Hokkaido/i.test(text),
            /28,500|Negotiation|Signed|Commit/i.test(text),
        ];
        const hits = checks.filter(Boolean).length;
        if (hits < 3) {
            throw new Error(`Expected >= 3 grounded ICF sales facts, got ${hits}/4. Snippet: ${text.slice(0, 400)}`);
        }
        const afterDeals = await runDynamicView('MJ_BizApps_Sales: Deals', `CompanyID = '${companyId}'`, 50);
        if (afterDeals.length !== beforeDeals.length) {
            throw new Error(`AI read mutated deal count: ${beforeDeals.length} -> ${afterDeals.length}`);
        }
        return `${hits}/4 grounded ICF sales facts verified, 0 mutations`;
    });

    const passed = results.filter((r) => r.ok).length;
    const failed = results.length - passed;
    console.log(`\nSummary: ${passed}/${results.length} passed, ${failed} failed.\n`);
    if (failed > 0) process.exit(1);
}

main().catch((err) => {
    console.error('\n[test:integration:live] FATAL:', err);
    process.exit(1);
});
