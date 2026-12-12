#!/usr/bin/env node
/**
 * Self-Contained More Cheese (International Cheese Federation / ICF) Showcase Seed
 * for `MemberJunction/bizapps-sales`.
 *
 * Idempotently seeds:
 *  - ICF selling company (`International Cheese Federation HQ`), employees
 *    (Claire Dubois, Bianca Fonseca, Marco Bellini), Sales app grants & roles
 *  - Active B2B & D2C PipelineCompany links for ICF HQ
 *  - 6 ICF Sales Accounts & 6 Sales Contacts (IS-A Organizations & People)
 *  - 8 ICF Deals across B2B (catalog-priced embedded OrderHeader lines,
 *    AmountIsComputed = 1) and D2C (stated direct amount, AmountIsComputed = 0)
 *    spanning Discovery, Qualification, Proposal, Negotiation, Signed, Evaluating & Lost
 *  - Deal Team Members, Deal Contact Roles, Deal Payment Schedules & Forecast Snapshot
 *
 * Usage:
 *   pnpm run seed:showcase
 */
import { existsSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';
import { ShareTestedCheckoutPackages } from '../test-harnesses/one-mj-core.mjs';
import { importSibling } from '../test-harnesses/sibling-resolve.mjs';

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

ShareTestedCheckoutPackages();

// Resolve mssql from @memberjunction/sqlserver-dataprovider so tedious versions match
const sdpReq = createRequire(import.meta.resolve('@memberjunction/sqlserver-dataprovider'));
const sql = sdpReq('mssql');

const { DB_HOST, DB_PORT, DB_DATABASE, DB_USERNAME, DB_PASSWORD } = process.env;
if (!DB_HOST || !DB_DATABASE || !DB_USERNAME || !DB_PASSWORD) {
    console.error('Missing DB_HOST / DB_DATABASE / DB_USERNAME / DB_PASSWORD in .env');
    process.exit(1);
}

const pool = await new sql.ConnectionPool({
    server: DB_HOST,
    port: Number(DB_PORT ?? 1433),
    database: DB_DATABASE,
    user: DB_USERNAME,
    password: DB_PASSWORD,
    options: { encrypt: false, trustServerCertificate: true },
    requestTimeout: 120_000,
}).connect();

const { setupSQLServerClient, SQLServerProviderConfigData } = await import('@memberjunction/sqlserver-dataprovider');
const { UserCache } = await import('@memberjunction/generic-database-provider');
const { Metadata } = await import('@memberjunction/core');

const provider = await setupSQLServerClient(
    new SQLServerProviderConfigData(pool, process.env.MJ_CORE_SCHEMA || '__mj'),
);
await UserCache.Instance.Refresh(provider);
const ownerUser = UserCache.Users.find((u) => u?.Type?.trim().toLowerCase() === 'owner') ?? UserCache.Users[0];

const salesServer = await import('@mj-biz-apps/sales-server');
salesServer.LoadBizAppsSalesServer?.();
const commonEntities = await importSibling('@mj-biz-apps/common-entities');
commonEntities.LoadGeneratedEntities?.();
const accEntities = await importSibling('@mj-biz-apps/accounting-entities');
accEntities.LoadGeneratedEntities?.();
await importSibling('@mj-biz-apps/accounting-engine-base');
await importSibling('@mj-biz-apps/accounting-core-entities-server');
const ordEntities = await importSibling('@mj-biz-apps/orders-entities');
ordEntities.LoadGeneratedEntities?.();
await importSibling('@mj-biz-apps/orders-core-entities-server');

const md = new Metadata();
const q = async (text, params = {}) => {
    const req = pool.request();
    for (const [k, v] of Object.entries(params)) req.input(k, v);
    return (await req.query(text)).recordset;
};

async function ensureCompany(name, description) {
    const rows = await q('SELECT ID FROM __mj.Company WHERE Name = @n', { n: name });
    if (rows[0]) return rows[0].ID;
    const rec = await md.GetEntityObject('MJ: Companies', ownerUser);
    rec.NewRecord();
    rec.Name = name;
    rec.Description = description;
    if (!(await rec.Save())) throw new Error(`Company ${name} failed: ${rec.LatestResult?.CompleteMessage}`);
    return rec.ID;
}

async function ensureEmployee({ firstName, lastName, email, title, companyID }) {
    const existing = await q('SELECT ID FROM __mj.Employee WHERE Email = @e', { e: email });
    if (existing[0]) {
        await q('UPDATE __mj.[User] SET EmployeeID = @emp WHERE Email = @e AND (EmployeeID IS NULL OR EmployeeID <> @emp)', {
            emp: existing[0].ID,
            e: email,
        });
        return existing[0].ID;
    }
    const rec = await md.GetEntityObject('MJ: Employees', ownerUser);
    rec.NewRecord();
    rec.FirstName = firstName;
    rec.LastName = lastName;
    rec.Email = email;
    rec.Title = title;
    rec.CompanyID = companyID;
    rec.Active = true;
    if (!(await rec.Save())) throw new Error(`Employee ${email} failed: ${rec.LatestResult?.CompleteMessage}`);
    await q('UPDATE __mj.[User] SET EmployeeID = @emp WHERE Email = @e', { emp: rec.ID, e: email });
    return rec.ID;
}

async function ensureSalesAccess(email, roleName) {
    const u = (await q('SELECT ID FROM __mj.[User] WHERE Email = @e', { e: email }))[0];
    if (!u) return;
    const app = (await q("SELECT ID FROM __mj.Application WHERE Name = 'Sales'"))[0];
    if (app) {
        const hasApp = await q('SELECT ID FROM __mj.UserApplication WHERE UserID = @u AND ApplicationID = @a', {
            u: u.ID,
            a: app.ID,
        });
        if (!hasApp[0]) {
            const ua = await md.GetEntityObject('MJ: User Applications', ownerUser);
            ua.NewRecord();
            ua.UserID = u.ID;
            ua.ApplicationID = app.ID;
            ua.Sequence = 2020;
            ua.IsActive = true;
            await ua.Save();
        }
    }
    const role = (await q('SELECT ID FROM __mj.Role WHERE Name = @r', { r: roleName }))[0];
    if (role) {
        const hasRole = await q('SELECT ID FROM __mj.UserRole WHERE UserID = @u AND RoleID = @r', {
            u: u.ID,
            r: role.ID,
        });
        if (!hasRole[0]) {
            const ur = await md.GetEntityObject('MJ: User Roles', ownerUser);
            ur.NewRecord();
            ur.UserID = u.ID;
            ur.RoleID = role.ID;
            await ur.Save();
        }
    }
}

async function ensurePipelineCompany(pipelineID, companyID) {
    const existing = await q(
        'SELECT ID, IsActive FROM __mj_BizAppsSales.PipelineCompany WHERE PipelineID = @p AND CompanyID = @c',
        { p: pipelineID, c: companyID },
    );
    if (existing[0]) {
        if (!existing[0].IsActive) {
            await q('UPDATE __mj_BizAppsSales.PipelineCompany SET IsActive = 1 WHERE ID = @id', { id: existing[0].ID });
        }
        return existing[0].ID;
    }
    const rec = await md.GetEntityObject('MJ_BizApps_Sales: Pipeline Companies', ownerUser);
    rec.NewRecord();
    rec.PipelineID = pipelineID;
    rec.CompanyID = companyID;
    rec.IsActive = true;
    if (!(await rec.Save())) throw new Error(`PipelineCompany failed: ${rec.LatestResult?.CompleteMessage}`);
    return rec.ID;
}

async function ensureOrganization(name, website) {
    const rows = await q('SELECT ID FROM __mj_BizAppsCommon.Organization WHERE Name = @n', { n: name });
    if (rows[0]) return rows[0].ID;
    const rec = await md.GetEntityObject('MJ_BizApps_Common: Organizations', ownerUser);
    rec.NewRecord();
    rec.Name = name;
    rec.Website = website;
    if (!(await rec.Save())) throw new Error(`Organization ${name} failed: ${rec.LatestResult?.CompleteMessage}`);
    return rec.ID;
}

async function ensurePerson(firstName, lastName, email) {
    const rows = await q('SELECT ID FROM __mj_BizAppsCommon.Person WHERE Email = @e', { e: email });
    if (rows[0]) return rows[0].ID;
    const rec = await md.GetEntityObject('MJ_BizApps_Common: People', ownerUser);
    rec.NewRecord();
    rec.FirstName = firstName;
    rec.LastName = lastName;
    rec.Email = email;
    if (!(await rec.Save())) throw new Error(`Person ${email} failed: ${rec.LatestResult?.CompleteMessage}`);
    return rec.ID;
}

async function ensureSalesAccount(orgID, fields) {
    const existing = await q('SELECT ID FROM __mj_BizAppsSales.SalesAccount WHERE ID = @id', { id: orgID });
    if (existing[0]) return orgID;
    await q(
        `INSERT INTO __mj_BizAppsSales.SalesAccount
         (ID, OwnerEmployeeID, AccountTypeID, LifecycleStageTypeID, LeadSourceTypeID, Territory, Tier, ICPFitScore, IndustryCode, EmployeeCountBand, AnnualRevenueBand, HealthStatus, IsActive, DefaultPrimaryContactID, DefaultBillingContactID)
         VALUES (@id, @owner, @acctType, @life, @src, @terr, @tier, @icp, @ind, @empBand, @revBand, @health, 1, @prim, @bill)`,
        {
            id: orgID,
            owner: fields.OwnerEmployeeID,
            acctType: fields.AccountTypeID,
            life: fields.LifecycleStageTypeID,
            src: fields.LeadSourceTypeID,
            terr: fields.Territory,
            tier: fields.Tier,
            icp: fields.ICPFitScore,
            ind: fields.IndustryCode,
            empBand: fields.EmployeeCountBand,
            revBand: fields.AnnualRevenueBand,
            health: fields.HealthStatus,
            prim: fields.DefaultPrimaryContactID ?? null,
            bill: fields.DefaultBillingContactID ?? null,
        },
    );
    return orgID;
}

async function ensureSalesContact(personID, fields) {
    const existing = await q('SELECT ID FROM __mj_BizAppsSales.SalesContact WHERE ID = @id', { id: personID });
    if (existing[0]) return personID;
    await q(
        `INSERT INTO __mj_BizAppsSales.SalesContact
         (ID, OwnerEmployeeID, LifecycleStageTypeID, BuyingRoleTypeID, LeadSourceTypeID, Seniority, OptedOutOfOutreach, LastEngagedAt)
         VALUES (@id, @owner, @life, @buy, @src, @sen, 0, SYSDATETIMEOFFSET())`,
        {
            id: personID,
            owner: fields.OwnerEmployeeID,
            life: fields.LifecycleStageTypeID,
            buy: fields.BuyingRoleTypeID,
            src: fields.LeadSourceTypeID,
            sen: fields.Seniority,
        },
    );
    return personID;
}

async function clearOrderLines(orderID) {
    for (const tbl of ['OrderLinePriceComponent', 'OrderLineDimension', 'OrderAdjustmentAllocation', 'OrderChargeAllocation']) {
        await q(`
            DELETE c FROM __mj_BizAppsOrders.${tbl} c
              JOIN __mj_BizAppsOrders.OrderLine l ON l.ID = c.OrderLineID
             WHERE l.OrderHeaderID = @oid
        `, { oid: orderID });
    }
    await q('DELETE FROM __mj_BizAppsOrders.OrderLine WHERE OrderHeaderID = @oid', { oid: orderID });
}

async function main() {
    console.log(`\n=== Seeding More Cheese (ICF) Showcase World for BizApps Sales (${DB_DATABASE}) ===\n`);

    const icfHqID = await ensureCompany(
        'International Cheese Federation HQ',
        'Global headquarters for International Cheese Federation memberships, Congress sponsorships, and accreditation.',
    );

    const claireEmpID = await ensureEmployee({
        firstName: 'Claire',
        lastName: 'Dubois',
        email: 'claire.dubois@morecheese.org',
        title: 'Managing Director',
        companyID: icfHqID,
    });
    const biancaEmpID = await ensureEmployee({
        firstName: 'Bianca',
        lastName: 'Fonseca',
        email: 'bianca.fonseca@morecheese.org',
        title: 'Director of Sponsorships & Revenue Operations',
        companyID: icfHqID,
    });
    const marcoEmpID = await ensureEmployee({
        firstName: 'Marco',
        lastName: 'Bellini',
        email: 'marco.bellini@morecheese.org',
        title: 'Head of Standards & Technical Partnerships',
        companyID: icfHqID,
    });

    await ensureSalesAccess('claire.dubois@morecheese.org', 'Sales Admin');
    await ensureSalesAccess('bianca.fonseca@morecheese.org', 'Sales User');
    await ensureSalesAccess('marco.bellini@morecheese.org', 'Sales User');

    // Reference lookup maps
    const byCode = async (table) => {
        const rows = await q(`SELECT ID, Code, Name FROM __mj_BizAppsSales.${table}`);
        return Object.fromEntries(rows.map((r) => [r.Code, r]));
    };
    const pipelines = await byCode('Pipeline');
    const acctTypes = await byCode('AccountType');
    const lifeStages = await byCode('LifecycleStageType');
    const leadSources = await byCode('LeadSourceType');
    const dealTypes = await byCode('DealType');
    const dealRoles = await byCode('DealRole');
    const buyingRoles = await byCode('BuyingRoleType');
    const lossReasons = await byCode('LossReason');
    const forecastCats = await byCode('ForecastCategoryType');
    const dealStatuses = await byCode('DealStatusType');
    const stageRows = await q('SELECT ID, PipelineID, Code, Name, Probability, ForecastCategoryTypeID, DealStatusTypeID FROM __mj_BizAppsSales.PipelineStage');
    const stageOf = (pipeCode, stageCode) =>
        stageRows.find((s) => s.PipelineID.toUpperCase() === pipelines[pipeCode].ID.toUpperCase() && s.Code === stageCode);

    const usdRow = (await q("SELECT TOP 1 ID FROM __mj_BizAppsAccounting.Currency WHERE Code = 'USD'").catch(() => []))[0];
    const usdID = usdRow?.ID ?? null;

    // Bind B2B & D2C pipelines to ICF HQ
    await ensurePipelineCompany(pipelines.B2B.ID, icfHqID);
    await ensurePipelineCompany(pipelines.D2C.ID, icfHqID);
    console.log('  ✔ ICF HQ company, 3 employees, Sales roles/app & B2B/D2C pipeline bindings ready');

    // Promote 6 ICF Organizations + Contacts into Sales Accounts & Sales Contacts
    const accountSpecs = [
        {
            orgName: 'Alpine Heritage Cheese Co-op', website: 'https://alpineheritage.morecheese.org',
            first: 'Elena', last: 'Rossi', email: 'elena.rossi@morecheese.org', seniority: 'VP',
            buyRole: 'ECONBUYER', acctType: 'CUSTOMER', life: 'CUSTOMER', src: 'EXISTINGCUST',
            territory: 'North America', tier: 'Enterprise', icp: 96, health: 'Healthy', owner: claireEmpID,
        },
        {
            orgName: 'Novacek Starter Cultures GmbH', website: 'https://novacekcultures.morecheese.org',
            first: 'Lukas', last: 'Novacek', email: 'lukas.novacek@morecheese.org', seniority: 'C-Level',
            buyRole: 'ECONBUYER', acctType: 'PARTNER', life: 'OPPORTUNITY', src: 'EVENT',
            territory: 'EMEA', tier: 'Enterprise', icp: 94, health: 'Healthy', owner: claireEmpID,
        },
        {
            orgName: 'Hokkaido Artisan Dairy Guild', website: 'https://hokkaidodairy.morecheese.org',
            first: 'Kenji', last: 'Sato', email: 'kenji.sato@morecheese.org', seniority: 'VP',
            buyRole: 'CHAMPION', acctType: 'CUSTOMER', life: 'CUSTOMER', src: 'PARTNER',
            territory: 'APAC', tier: 'Enterprise', icp: 91, health: 'Healthy', owner: biancaEmpID,
        },
        {
            orgName: 'Verhoeven & Daughters Creamery', website: 'https://verhoevencreamery.morecheese.org',
            first: 'Pieter', last: 'Verhoeven', email: 'pieter.verhoeven@morecheese.org', seniority: 'C-Level',
            buyRole: 'ECONBUYER', acctType: 'CUSTOMER', life: 'CUSTOMER', src: 'REFERRAL',
            territory: 'EMEA', tier: 'Mid-Market', icp: 88, health: 'Healthy', owner: biancaEmpID,
        },
        {
            orgName: 'Vermont Cave Affineurs Collective', website: 'https://vermontaffineurs.morecheese.org',
            first: 'Sophie', last: 'Laurent', email: 'sophie.laurent@morecheese.org', seniority: 'Director',
            buyRole: 'CHAMPION', acctType: 'PROSPECT', life: 'OPPORTUNITY', src: 'EVENT',
            territory: 'North America', tier: 'Mid-Market', icp: 85, health: 'Watch', owner: biancaEmpID,
        },
        {
            orgName: 'Womack Farmstead Dairy', website: 'https://womackfarmstead.morecheese.org',
            first: 'Caleb', last: 'Womack', email: 'caleb.womack@morecheese.org', seniority: 'C-Level',
            buyRole: 'ECONBUYER', acctType: 'CUSTOMER', life: 'CUSTOMER', src: 'WEBSITE',
            territory: 'North America', tier: 'SMB', icp: 82, health: 'Healthy', owner: claireEmpID,
        },
    ];

    const accounts = {};
    for (const a of accountSpecs) {
        const orgID = await ensureOrganization(a.orgName, a.website);
        const personID = await ensurePerson(a.first, a.last, a.email);
        await ensureSalesContact(personID, {
            OwnerEmployeeID: a.owner,
            LifecycleStageTypeID: lifeStages[a.life].ID,
            BuyingRoleTypeID: buyingRoles[a.buyRole].ID,
            LeadSourceTypeID: leadSources[a.src].ID,
            Seniority: a.seniority,
        });
        await ensureSalesAccount(orgID, {
            OwnerEmployeeID: a.owner,
            AccountTypeID: acctTypes[a.acctType].ID,
            LifecycleStageTypeID: lifeStages[a.life].ID,
            LeadSourceTypeID: leadSources[a.src].ID,
            Territory: a.territory,
            Tier: a.tier,
            ICPFitScore: a.icp,
            IndustryCode: 'DAIRY-ARTISAN',
            EmployeeCountBand: a.tier === 'Enterprise' ? '250-999' : '50-249',
            AnnualRevenueBand: a.tier === 'Enterprise' ? '$25M-$100M' : '$5M-$25M',
            HealthStatus: a.health,
            DefaultPrimaryContactID: personID,
            DefaultBillingContactID: personID,
        });
        accounts[a.orgName] = { orgID, personID, owner: a.owner, buyRole: a.buyRole };
    }
    console.log(`  ✔ Promoted ${Object.keys(accounts).length} ICF Sales Accounts & 6 Sales Contacts`);

    // Ensure products & price list exist for B2B catalog-priced lines
    const prodRows = await q(
        "SELECT ID, SKU, Name FROM __mj_BizAppsOrders.Product WHERE CompanyID = @c AND Status = 'Active'",
        { c: icfHqID },
    );
    const prodBySku = Object.fromEntries(prodRows.map((p) => [p.SKU, p.ID]));
    const plRow = (await q("SELECT TOP 1 ID FROM __mj_BizAppsOrders.PriceList WHERE Code = 'ICF-2026-STD'"))[0]
        ?? (await q('SELECT TOP 1 ID FROM __mj_BizAppsOrders.PriceList'))[0];
    const icfPriceListID = plRow?.ID ?? null;
    if (icfPriceListID) {
        // Ensure active PriceListAssignment exists for each ICF Sales Account so Orders prices lines automatically
        for (const a of Object.values(accounts)) {
            const exPla = await q(
                "SELECT ID FROM __mj_BizAppsOrders.PriceListAssignment WHERE PriceListID = @pl AND OrganizationID = @o AND Status = 'Active'",
                { pl: icfPriceListID, o: a.orgID },
            );
            if (!exPla[0]) {
                const pla = await md.GetEntityObject('MJ_BizApps_Orders: Price List Assignments', ownerUser);
                pla.NewRecord();
                pla.PriceListID = icfPriceListID;
                pla.OrganizationID = a.orgID;
                pla.Priority = 10;
                pla.Status = 'Active';
                pla.Comments = 'Standard ICF 2026 Member & World Cheese Congress Price Schedule';
                await pla.Save();
            }
        }
        // Ensure every active ICF product has a Standard ProductPrice on ICF-2026-STD for live catalog pricing
        for (const [sku, fallbackAmt] of [
            ['ICF-MEM-CREAMERY', 1800],
            ['ICF-MEM-ASSOC', 1200],
        ]) {
            const pid = prodBySku[sku];
            if (!pid) continue;
            const exStd = await q(
                "SELECT ID FROM __mj_BizAppsOrders.ProductPrice WHERE ProductID = @p AND PriceListID = @pl AND FeeType = 'Standard' AND Status = 'Active'",
                { p: pid, pl: icfPriceListID },
            );
            if (!exStd[0]) {
                const pp = await md.GetEntityObject('MJ_BizApps_Orders: Product Prices', ownerUser);
                pp.NewRecord();
                pp.Name = `${sku} — Standard Catalog Price`;
                pp.ProductID = pid;
                pp.PriceListID = icfPriceListID;
                pp.PricingModel = 'Flat';
                pp.FeeType = 'Standard';
                pp.Amount = fallbackAmt;
                pp.EffectiveFrom = new Date('2026-01-01T00:00:00Z');
                pp.Priority = 10;
                pp.Status = 'Active';
                await pp.Save();
            }
        }
    }

    // 8 ICF Deals across B2B (lined, catalog-priced) and D2C (stated direct amount)
    const dealSpecs = [
        {
            name: 'Alpine Heritage — FY2027 World Cheese Congress Platinum Pavilion',
            account: 'Alpine Heritage Cheese Co-op',
            pipeline: 'B2B',
            stage: 'SIGNED',
            dealType: 'RENEWAL',
            leadSource: 'EXISTINGCUST',
            owner: claireEmpID,
            se: marcoEmpID,
            expectedClose: '2026-10-15',
            actualClose: '2026-10-12',
            startDate: '2026-11-01',
            termMonths: 12,
            autoRenew: true,
            nextStep: 'Handoff signed pavilion addendum to Contracts & Orders for invoice confirmation.',
            description: 'Flagship Platinum 20x20 pavilion, Producer Creamery annual membership, and 6 executive delegate passes for Zurich 2027.',
            lines: [
                ['ICF-WCC-PLAT-BOOTH', 1],
                ['ICF-MEM-CREAMERY', 1],
                ['ICF-WCC-PASS', 6],
            ],
            schedules: [
                { date: '2026-10-20', amount: 15000, desc: '50% Pavilion Reservation Deposit' },
                { date: '2026-12-15', amount: 7900, desc: 'Final Pre-Congress Balance' },
            ],
        },
        {
            name: 'Novacek Cultures — FY2027 Platinum Sponsor & Associate Package',
            account: 'Novacek Starter Cultures GmbH',
            pipeline: 'B2B',
            stage: 'NEG',
            dealType: 'UPSELL',
            leadSource: 'EVENT',
            owner: claireEmpID,
            se: marcoEmpID,
            expectedClose: '2026-12-18',
            startDate: '2027-01-01',
            termMonths: 12,
            autoRenew: true,
            standardModified: true,
            variances: 'Requested 45-day payment terms and exclusive starter-culture tasting lab signage.',
            nextStep: 'Finalize redlined indemnity clause with Lukas Novacek and legal counsel on Dec 8.',
            description: 'Upgraded Platinum Pavilion with Associate Supplier membership, 8 delegate passes, and 4 Sensory Lab calibration kits.',
            lines: [
                ['ICF-WCC-PLAT-BOOTH', 1],
                ['ICF-MEM-ASSOC', 1],
                ['ICF-WCC-PASS', 8],
                ['ICF-LAB-KIT', 4],
            ],
            schedules: [
                { date: '2027-01-15', amount: 15000, desc: 'Q1 Sponsorship Mobilization' },
                { date: '2027-03-15', amount: 12100, desc: 'Pre-Congress Exhibition Milestone' },
            ],
        },
        {
            name: 'Hokkaido Dairy Guild — Asia-Pacific Pavilion Expansion',
            account: 'Hokkaido Artisan Dairy Guild',
            pipeline: 'B2B',
            stage: 'NEG',
            dealType: 'UPSELL',
            leadSource: 'PARTNER',
            owner: biancaEmpID,
            se: marcoEmpID,
            expectedClose: '2026-12-22',
            startDate: '2027-01-15',
            termMonths: 12,
            autoRenew: true,
            nextStep: 'Confirm Sapporo delegation headcount and countersign Pavilion Order Form.',
            description: 'Expanded 20x20 regional guild showcase pavilion with 10 delegate passes and 2 microbiome calibration kits.',
            lines: [
                ['ICF-WCC-PLAT-BOOTH', 1],
                ['ICF-WCC-PASS', 10],
                ['ICF-LAB-KIT', 2],
            ],
            schedules: [
                { date: '2027-01-10', amount: 14000, desc: 'Initial Pavilion Allocation' },
                { date: '2027-04-01', amount: 11200, desc: 'Congress Floor Readiness Balance' },
            ],
        },
        {
            name: 'Verhoeven & Daughters — Dual Artisan Booth & Lab Accreditation',
            account: 'Verhoeven & Daughters Creamery',
            pipeline: 'B2B',
            stage: 'PROP',
            dealType: 'UPSELL',
            leadSource: 'REFERRAL',
            owner: biancaEmpID,
            se: marcoEmpID,
            expectedClose: '2027-01-20',
            startDate: '2027-02-01',
            termMonths: 12,
            autoRenew: false,
            nextStep: 'Review dual-booth floor plan placement with Pieter Verhoeven after holiday harvest.',
            description: 'Two adjacent 10x10 artisan booths plus three sensory judging lab kits and four delegate passes.',
            lines: [
                ['ICF-WCC-STD-BOOTH', 2],
                ['ICF-LAB-KIT', 3],
                ['ICF-WCC-PASS', 4],
            ],
            schedules: [
                { date: '2027-02-05', amount: 10000, desc: 'Booth Allocation Deposit' },
                { date: '2027-04-15', amount: 9060, desc: 'Final Lab & Pass Balance' },
            ],
        },
        {
            name: 'Vermont Cave Affineurs — Regional Guild Showcase & Standards Bundle',
            account: 'Vermont Cave Affineurs Collective',
            pipeline: 'B2B',
            stage: 'QUAL',
            dealType: 'NEW',
            leadSource: 'EVENT',
            owner: biancaEmpID,
            se: claireEmpID,
            expectedClose: '2027-02-14',
            startDate: '2027-03-01',
            termMonths: 12,
            autoRenew: false,
            nextStep: 'Confirm board budget approval for 25 raw-milk standards compendiums and 10x10 booth.',
            description: 'First-time regional collective Congress showcase booth, 25 Raw-Milk Appellation Standards compendiums, and 6 passes.',
            lines: [
                ['ICF-WCC-STD-BOOTH', 1],
                ['ICF-PUB-GUIDE', 25],
                ['ICF-WCC-PASS', 6],
            ],
        },
        {
            name: 'Womack Farmstead — Heritage Creamery Multi-Site Sponsorship',
            account: 'Womack Farmstead Dairy',
            pipeline: 'B2B',
            stage: 'DISC',
            dealType: 'NEW',
            leadSource: 'WEBSITE',
            owner: claireEmpID,
            se: biancaEmpID,
            expectedClose: '2027-03-15',
            startDate: '2027-04-01',
            termMonths: 12,
            autoRenew: false,
            nextStep: 'Discovery call with Caleb Womack on multi-creamery booth sharing and accreditation labs.',
            description: 'Early-stage sponsorship package combining an artisan booth, Producer Creamery membership, and two sensory kits.',
            lines: [
                ['ICF-WCC-STD-BOOTH', 1],
                ['ICF-MEM-CREAMERY', 1],
                ['ICF-LAB-KIT', 2],
            ],
        },
        {
            name: 'Alpine Heritage — Keynote Tasting Salon Co-Host Grant',
            account: 'Alpine Heritage Cheese Co-op',
            pipeline: 'D2C',
            stage: 'EVAL',
            dealType: 'UPSELL',
            leadSource: 'EXISTINGCUST',
            owner: claireEmpID,
            expectedClose: '2026-12-28',
            startDate: '2027-01-15',
            termMonths: 6,
            autoRenew: false,
            statedAmount: 28500,
            nextStep: 'Confirm pairing menu and keynote co-host branding deliverables with Elena Rossi.',
            description: 'Direct bespoke sponsorship underwriting the Opening Night Raw-Milk Keynote Tasting Salon (D2C stated amount).',
        },
        {
            name: 'Hokkaido Dairy Guild — Q3 Pop-Up Sensory Roadshow',
            account: 'Hokkaido Artisan Dairy Guild',
            pipeline: 'B2B',
            stage: 'LOST',
            dealType: 'NEW',
            leadSource: 'PARTNER',
            owner: biancaEmpID,
            expectedClose: '2026-10-30',
            actualClose: '2026-10-25',
            termMonths: 6,
            autoRenew: false,
            lossReason: 'TIMING',
            lossNotes: 'Deferred to FY2027 Asia-Pacific Pavilion expansion due to Osaka cold-chain logistics timing.',
            nextStep: 'Re-engage in Q2 2027 after Zurich World Cheese Congress debrief.',
            description: 'Regional pop-up sensory roadshow deferred in favor of the flagship Zurich pavilion.',
            lines: [
                ['ICF-LAB-KIT', 3],
                ['ICF-WCC-PASS', 4],
            ],
        },
    ];

    const seededDeals = [];
    for (const spec of dealSpecs) {
        const acct = accounts[spec.account];
        const pipe = pipelines[spec.pipeline];
        const targetStage = stageOf(spec.pipeline, spec.stage);
        const isClosedTarget = spec.stage === 'SIGNED' || spec.stage === 'LOST';
        const openStage = stageOf(spec.pipeline, spec.pipeline === 'B2B' ? 'NEG' : 'EVAL');

        const existing = (await q(
            'SELECT ID, DealNumber, OrderID, DealStatusTypeID FROM __mj_BizAppsSales.Deal WHERE Name = @n AND CompanyID = @c',
            { n: spec.name, c: icfHqID },
        ))[0];

        let dealID = existing?.ID ?? null;
        if (existing && isClosedTarget) {
            // Lift closed lock cleanly for idempotent refresh of past fixtures
            await q(
                'UPDATE __mj_BizAppsSales.Deal SET DealStatusTypeID = @openSt, PipelineStageID = @openStage WHERE ID = @id',
                { openSt: dealStatuses.OPEN.ID, openStage: openStage.ID, id: existing.ID },
            );
        }

        const deal = await md.GetEntityObject('MJ_BizApps_Sales: Deals', ownerUser);
        if (dealID) {
            await deal.Load(dealID);
        } else {
            deal.NewRecord();
        }

        deal.Name = spec.name;
        deal.CompanyID = icfHqID;
        deal.PipelineID = pipe.ID;
        deal.PipelineStageID = isClosedTarget ? openStage.ID : targetStage.ID;
        deal.DealStatusTypeID = dealStatuses.OPEN.ID;
        deal.DealTypeID = dealTypes[spec.dealType].ID;
        deal.ForecastCategoryTypeID = targetStage.ForecastCategoryTypeID;
        deal.AccountID = acct.orgID;
        deal.PrimaryContactID = acct.personID;
        deal.BillingContactID = acct.personID;
        deal.OwnerEmployeeID = spec.owner;
        deal.CurrencyID = null;
        deal.Probability = Number(targetStage.Probability);
        deal.LeadSourceTypeID = leadSources[spec.leadSource].ID;
        deal.ExpectedCloseDate = new Date(`${spec.expectedClose}T00:00:00Z`);
        if (spec.startDate) deal.StartDate = new Date(`${spec.startDate}T00:00:00Z`);
        deal.TermMonths = spec.termMonths ?? 12;
        deal.AutoRenew = Boolean(spec.autoRenew);
        deal.StandardAgreementModified = Boolean(spec.standardModified);
        if (spec.variances) deal.ContractVariances = spec.variances;
        deal.Description = spec.description;
        deal.NextStep = spec.nextStep;
        deal.NextStepDate = new Date('2026-12-10T00:00:00Z');
        if (spec.statedAmount != null) {
            deal.Amount = spec.statedAmount;
            deal.AmountIsComputed = false;
        }

        if (!(await deal.Save())) {
            throw new Error(`Deal "${spec.name}" failed: ${deal.LatestResult?.CompleteMessage}`);
        }
        dealID = deal.ID;

        // Seed B2B catalog lines via embedded OrderHeader so Deal.Amount is computed honestly by Orders
        if (spec.lines && spec.lines.length > 0) {
            if (deal.OrderID) {
                await clearOrderLines(deal.OrderID);
            }
            await q(
                'UPDATE __mj_BizAppsSales.Deal SET Amount = NULL, AmountIsComputed = 0, AmountComputedAt = NULL, AmountSourceHash = NULL WHERE ID = @id',
                { id: dealID },
            );
            const linedDeal = await md.GetEntityObject('MJ_BizApps_Sales: Deals', ownerUser);
            await linedDeal.Load(dealID);
            const order = linedDeal.OrderID_EnsureObject();
            if (linedDeal.OrderID) {
                await order.LoadRelatedRecords('Lines');
            }
            for (const [sku, qty] of spec.lines) {
                const productID = prodBySku[sku];
                if (!productID) throw new Error(`Missing active ICF product ${sku} — run bizapps-orders seed first`);
                const line = await order.Lines.Create();
                line.ProductID = productID;
                line.Quantity = qty;
            }
            if (!(await linedDeal.Save())) {
                throw new Error(`Deal lines save failed for "${spec.name}": ${linedDeal.LatestResult?.CompleteMessage}`);
            }
            // Reload to pick up computed amount & DealNumber
            await deal.Load(dealID);
        }

        // Seed Deal Team Members (Owner + optional Sales Engineer)
        const ensureTeam = async (empID, roleCode, pct) => {
            const roleID = dealRoles[roleCode].ID;
            const ex = await q(
                'SELECT ID FROM __mj_BizAppsSales.DealTeamMember WHERE DealID = @d AND EmployeeID = @e AND DealRoleID = @r',
                { d: dealID, e: empID, r: roleID },
            );
            if (ex[0]) return;
            const tm = await md.GetEntityObject('MJ_BizApps_Sales: Deal Team Members', ownerUser);
            tm.NewRecord();
            tm.DealID = dealID;
            tm.EmployeeID = empID;
            tm.DealRoleID = roleID;
            tm.AttributionPct = pct;
            tm.IsActive = true;
            await tm.Save();
        };
        await ensureTeam(spec.owner, 'OWNER', spec.se ? 80 : 100);
        if (spec.se) await ensureTeam(spec.se, 'SE', 20);

        // Seed Deal Contact Role
        const exCr = await q(
            'SELECT ID FROM __mj_BizAppsSales.DealContactRole WHERE DealID = @d AND SalesContactID = @c',
            { d: dealID, c: acct.personID },
        );
        if (!exCr[0]) {
            const cr = await md.GetEntityObject('MJ_BizApps_Sales: Deal Contact Roles', ownerUser);
            cr.NewRecord();
            cr.DealID = dealID;
            cr.SalesContactID = acct.personID;
            cr.BuyingRoleTypeID = buyingRoles[acct.buyRole].ID;
            cr.Influence = 90;
            cr.Notes = 'Primary sponsorship and commercial signatory.';
            await cr.Save();
        }

        // Seed Payment Schedules idempotently
        if (spec.schedules && spec.schedules.length > 0) {
            await q('DELETE FROM __mj_BizAppsSales.DealPaymentSchedule WHERE DealID = @d', { d: dealID });
            let idx = 1;
            for (const sch of spec.schedules) {
                const ps = await md.GetEntityObject('MJ_BizApps_Sales: Deal Payment Schedules', ownerUser);
                ps.NewRecord();
                ps.DealID = dealID;
                ps.PaymentDate = new Date(`${sch.date}T00:00:00Z`);
                ps.Amount = sch.amount;
                ps.Description = sch.desc;
                ps.DisplayOrder = idx++;
                await ps.Save();
            }
        }

        // Apply final Signed / Lost historical state cleanly
        if (isClosedTarget) {
            await q(
                `UPDATE __mj_BizAppsSales.Deal
                 SET PipelineStageID = @st,
                     DealStatusTypeID = @dst,
                     ForecastCategoryTypeID = @fc,
                     Probability = @prob,
                     ActualCloseDate = @ac,
                     ClosedAt = SYSDATETIMEOFFSET(),
                     LossReasonID = @lr,
                     LossNotes = @ln
                 WHERE ID = @id`,
                {
                    st: targetStage.ID,
                    dst: targetStage.DealStatusTypeID,
                    fc: targetStage.ForecastCategoryTypeID,
                    prob: Number(targetStage.Probability),
                    ac: spec.actualClose ?? spec.expectedClose,
                    lr: spec.lossReason ? lossReasons[spec.lossReason].ID : null,
                    ln: spec.lossNotes ?? null,
                    id: dealID,
                },
            );
            if (spec.stage === 'LOST' && deal.OrderID) {
                await q("UPDATE __mj_BizAppsOrders.OrderHeader SET Status = 'Voided' WHERE ID = @oid", { oid: deal.OrderID });
            }
        }

        const finalRow = (await q(
            'SELECT DealNumber, Amount, AmountIsComputed, OrderID FROM __mj_BizAppsSales.Deal WHERE ID = @id',
            { id: dealID },
        ))[0];
        seededDeals.push({ ...spec, id: dealID, ...finalRow });
        console.log(
            `  ✔ ${finalRow.DealNumber} | ${spec.pipeline}/${spec.stage.padEnd(6)} | $${Number(finalRow.Amount ?? 0).toLocaleString().padStart(7)} (${finalRow.AmountIsComputed ? 'computed' : 'stated'}) | ${spec.name}`,
        );
    }

    // Seed Q4 2026 Forecast Snapshot for ICF HQ (idempotent upsert by period)
    const totals = await q(`
        SELECT fc.Code, SUM(ISNULL(d.Amount, 0)) AS Amt
        FROM __mj_BizAppsSales.Deal d
        JOIN __mj_BizAppsSales.ForecastCategoryType fc ON fc.ID = d.ForecastCategoryTypeID
        JOIN __mj_BizAppsSales.DealStatusType ds ON ds.ID = d.DealStatusTypeID
        WHERE d.CompanyID = @c AND ds.Code <> 'LOST'
        GROUP BY fc.Code
    `, { c: icfHqID });
    const amtOf = (code) => Number(totals.find((t) => t.Code === code)?.Amt ?? 0);

    await q(
        "DELETE FROM __mj_BizAppsSales.ForecastSnapshot WHERE CompanyID = @c AND PeriodStart = '2026-10-01' AND PeriodEnd = '2026-12-31'",
        { c: icfHqID },
    );
    const snap = await md.GetEntityObject('MJ_BizApps_Sales: Forecast Snapshots', ownerUser);
    snap.NewRecord();
    snap.CompanyID = icfHqID;
    snap.PipelineID = pipelines.B2B.ID;
    snap.PeriodStart = new Date('2026-10-01T00:00:00Z');
    snap.PeriodEnd = new Date('2026-12-31T00:00:00Z');
    snap.CapturedAt = new Date();
    snap.CommitAmount = amtOf('COMMIT');
    snap.BestCaseAmount = amtOf('BESTCASE');
    snap.PipelineAmount = amtOf('PIPELINE');
    snap.ClosedAmount = amtOf('CLOSED');
    snap.SnapshotJSON = JSON.stringify({
        company: 'International Cheese Federation HQ',
        period: 'FY2026 Q4',
        dealsCount: seededDeals.length,
        commit: amtOf('COMMIT'),
        bestCase: amtOf('BESTCASE'),
        pipeline: amtOf('PIPELINE'),
        closedWon: amtOf('CLOSED'),
    });
    if (!(await snap.Save())) {
        throw new Error(`ForecastSnapshot failed: ${snap.LatestResult?.CompleteMessage}`);
    }

    console.log(
        `\n  ✔ Q4 2026 Forecast Snapshot captured — Closed: $${amtOf('CLOSED').toLocaleString()}, Commit: $${amtOf('COMMIT').toLocaleString()}, Best Case: $${amtOf('BESTCASE').toLocaleString()}, Pipeline: $${amtOf('PIPELINE').toLocaleString()}`,
    );
    console.log('\nPASS — More Cheese (ICF) BizApps Sales showcase world is ready.\n');
    await pool.close();
}

main().catch(async (err) => {
    console.error('\n[seed:showcase] FAILED:', err);
    await pool.close().catch(() => {});
    process.exit(1);
});
