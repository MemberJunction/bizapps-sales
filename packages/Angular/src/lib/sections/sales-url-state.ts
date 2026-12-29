/**
 * @fileoverview What the Sales section keeps in the tab's query params (bizapps-sales#371).
 *
 * Page, reporting period (and a custom range's dates), the filter bar (bc-aidp-next-golive#350), the
 * deal list's slice, and the Board's pipeline tab. A reload or a shared link opens the section where it
 * was left rather than on Dashboard with every default.
 *
 * A null field (or an empty list) is the DEFAULT, and a default is left out of the URL, so a section on
 * its defaults has a clean address. Every param is checked against the values the section offers: a
 * hand-edited or stale link falls back to the default for that field rather than selecting something
 * that does not exist. Record IDs are checked by the page that uses them against what it loaded.
 *
 * The filter lists are comma-separated IDs, stored once for the whole section: the Dashboard and the
 * Board read the same ones, so a link copied on either page opens the other with the same filters
 * (bc-aidp-next-golive#351). `pipeline` is only the Board's tab, which of the pipelines the filters allow
 * it is showing: the Board draws one pipeline's stages at a time. The Board kept a `company` of its own
 * before the shared filters; that param is no longer read, and is always written empty so an old link
 * loses it.
 *
 * `inspect=closing` names the deal list's default. It meant "closing in the next 30 days" before the
 * default followed the period (bc-aidp-next-golive#489); an old link with it opens the new default.
 *
 * @module @mj-biz-apps/sales-ng
 */
import { INSPECT_KEYS, type InspectKey } from '../pages/dashboard-inspect';
import { IsoDay, PERIOD_OPTIONS, type PeriodKey } from '../pages/dashboard-period';
import { CleanIDs } from '../pages/dashboard-filters';

export interface SalesUrlState {
    Page: string | null;
    Period: PeriodKey | null;
    /** A custom range's first and last day, `YYYY-MM-DD`. Read only with Period `custom`. */
    PeriodStart: string | null;
    PeriodEnd: string | null;
    /** The filter bar, shared by the Dashboard and the Board. Empty is "All". */
    Companies: string[];
    ProductCompanies: string[];
    Owners: string[];
    Pipelines: string[];
    /** Stage IDs, and `unstaged:<pipeline ID>` entries (bc-aidp-next-golive#488). */
    Stages: string[];
    Inspect: InspectKey | null;
    /** The deal list's argument: a stage ID for `stage`, an owner for `owner`. */
    InspectArg: string | null;
    /** The Board's pipeline tab. */
    Pipeline: string | null;
}

/** The query param each field is written to. */
const PARAM = {
    Page: 'page',
    Period: 'period',
    PeriodStart: 'from',
    PeriodEnd: 'to',
    Companies: 'companies',
    ProductCompanies: 'productCompanies',
    Owners: 'owners',
    Pipelines: 'pipelines',
    Stages: 'stages',
    Inspect: 'inspect',
    InspectArg: 'inspectArg',
    Pipeline: 'pipeline',
} as const;

/** The Board's own company before the shared filters (bc-aidp-next-golive#351). Written empty, never read. */
const RETIRED_COMPANY_PARAM = 'company';

type ListField = 'Companies' | 'ProductCompanies' | 'Owners' | 'Pipelines' | 'Stages';
const LIST_FIELDS: readonly ListField[] = ['Companies', 'ProductCompanies', 'Owners', 'Pipelines', 'Stages'];

/** A section on its defaults. */
export const DEFAULT_SALES_URL_STATE: SalesUrlState = {
    Page: null,
    Period: null,
    PeriodStart: null,
    PeriodEnd: null,
    Companies: [],
    ProductCompanies: [],
    Owners: [],
    Pipelines: [],
    Stages: [],
    Inspect: null,
    InspectArg: null,
    Pipeline: null,
};

/** Reads the state from query params. `pages` is the section's page IDs, so an unknown page is ignored. */
export function ParseSalesUrlState(params: Record<string, string>, pages: readonly string[]): SalesUrlState {
    const pick = <T extends string>(value: string | undefined, allowed: readonly T[]): T | null =>
        value !== undefined && (allowed as readonly string[]).includes(value) ? (value as T) : null;
    const id = (value: string | undefined): string | null => (value && value.trim() ? value.trim() : null);
    const list = (value: string | undefined): string[] => CleanIDs((value ?? '').split(','));
    const period = pick(params[PARAM.Period], PERIOD_OPTIONS.map((o) => o.Key));
    const inspect = pick(params[PARAM.Inspect], INSPECT_KEYS);
    return {
        Page: pick(params[PARAM.Page], pages),
        Period: period,
        // Dates mean something only on a custom range; elsewhere they are stale and dropped.
        PeriodStart: period === 'custom' ? IsoDay(params[PARAM.PeriodStart]) : null,
        PeriodEnd: period === 'custom' ? IsoDay(params[PARAM.PeriodEnd]) : null,
        Companies: list(params[PARAM.Companies]),
        ProductCompanies: list(params[PARAM.ProductCompanies]),
        Owners: list(params[PARAM.Owners]),
        Pipelines: list(params[PARAM.Pipelines]),
        Stages: list(params[PARAM.Stages]),
        Inspect: inspect,
        // An argument means something only on a slice that takes one.
        InspectArg: inspect === 'stage' || inspect === 'owner' ? id(params[PARAM.InspectArg]) : null,
        Pipeline: id(params[PARAM.Pipeline]),
    };
}

/** The params to write. Every key is present; null removes it from the URL. */
export function SalesUrlParams(state: SalesUrlState): Record<string, string | null> {
    const list = (ids: readonly string[]): string | null => (ids.length ? CleanIDs(ids).join(',') : null);
    return {
        [PARAM.Page]: state.Page,
        [PARAM.Period]: state.Period,
        [PARAM.PeriodStart]: state.PeriodStart,
        [PARAM.PeriodEnd]: state.PeriodEnd,
        [PARAM.Companies]: list(state.Companies),
        [PARAM.ProductCompanies]: list(state.ProductCompanies),
        [PARAM.Owners]: list(state.Owners),
        [PARAM.Pipelines]: list(state.Pipelines),
        [PARAM.Stages]: list(state.Stages),
        [PARAM.Inspect]: state.Inspect,
        [PARAM.InspectArg]: state.InspectArg,
        [RETIRED_COMPANY_PARAM]: null,
        [PARAM.Pipeline]: state.Pipeline,
    };
}

/** True when two states would write the same URL. */
export function SameSalesUrlState(a: SalesUrlState, b: SalesUrlState): boolean {
    const pa = SalesUrlParams(a);
    const pb = SalesUrlParams(b);
    return Object.keys(pa).every((k) => pa[k] === pb[k]) && LIST_FIELDS.every((f) => a[f].length === b[f].length);
}
