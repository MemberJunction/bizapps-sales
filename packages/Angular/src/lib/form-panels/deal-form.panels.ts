/**
 * @fileoverview Deal form body — Overview plus organized rail sections.
 *
 * Replaces the generated `details` dump (one accordion of every column) with:
 *   Overview (exec briefing) · Pipeline · What's being sold · Payment schedule · Account · Commercial
 *   Close · Customer contacts · Internal team · Motion · Activity · Stage history
 *
 * The hero's `replacesSectionKey: 'details'` hides the generated field list. `contributionKey` equals
 * each panel's `SectionKey` so left-nav rail items attach. Every panel declares `inclusion: 'Primary'`:
 * MJ 6.2 files a panel at a field slot inside the Details rail item unless it declares an
 * inclusion, and Primary panels lead the rail in `sortKey` order (descending), so the rail reads
 * Overview, Pipeline, What's being sold, ... in the order it had before 6.2.
 *
 * @module @mj-biz-apps/sales-ng
 */
import { ChangeDetectorRef, Component, ViewChild, ViewEncapsulation, inject, signal, type DoCheck } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { CompositeKey, Metadata, RunView, type EntityInfo, EntitySaveOptions, type RunViewParams } from '@memberjunction/core';
import { RegisterClassEx } from '@memberjunction/global';
import { BusinessTimeZoneEngine, FromCalendarDay, ToCalendarDay } from '@mj-biz-apps/common-entities';
import { PartyFieldComponent, type PartyKind } from '@mj-biz-apps/common-ng';
import { IsBooked, LoadPaymentScheduleDraft, OrderHeaderEntity, type PaymentScheduleDraft } from '@mj-biz-apps/orders-entities';
import {
    FormatDate,
    FormatMoney,
    FormatMoneyInput,
    MJOMoneyInputDirective,
    MJOOrderLinesEditorComponent,
    MJOPaymentScheduleEditorComponent,
    ParseMoneyInput,
} from '@mj-biz-apps/orders-ng';
import { MJSPromotePartyDialog, type PromoteKind } from './promote-party-dialog.component';
import { MJSFieldHelpDirective } from './field-help.component';
import { DealFieldHelp } from './deal-field-help';
import { CanCreateEntity } from '../data/promote-party';
import { BaseFormPanel, BaseFormsModule, type FormContext } from '@memberjunction/ng-base-forms';
import {
    EntityViewerModule,
    type AfterDataLoadEventArgs,
    type RecordOpenedEvent,
    type RecordSelectedEvent,
    type ViewRelatedRecordNavigation,
} from '@memberjunction/ng-entity-viewer';
import {
    CanCorrectDealCloseDate,
    DealEntity,
    DealMoneyComesFromOrder,
    DealTeamMemberEntity,
    IsDealCloseStamp,
    IsDealFieldEditableWhileLocked,
    IsDealOrderPricedField,
    LoadDealStatusOptions,
    SalesEngineBase,
    ValidateCloseDate,
    type DealStatusOption,
    type SalesCloseDealInput,
    type SalesCloseDealInputWithDate,
    type SalesCloseDealOutput,
    type SalesCloseIssue,
    type SalesCorrectCloseDateInput,
    type SalesCorrectCloseDateOutput,
    type SalesReopenDealInput,
    type SalesReopenDealOutput,
} from '@mj-biz-apps/sales-entities';
import { DealActivityTimelineComponent } from '../activities/deal-activity-timeline.component';
import { LinkedParties, type ActivityLinkFields, type LinkedParty } from '../activities/deal-activity-parties';
import { RelatedRecordTarget, SyntheticActivityView } from '../pages/deal-views';
import { MJS_ENTITIES, MJS_FOREIGN_ENTITIES } from '../data/entity-names';
import {
    CHOOSE_PIPELINE_MESSAGE,
    CompanyDefaultPipeline,
    CompanyHasPipeline,
    CompanyLabel,
    InitialCompanyID,
    NoPipelineMessage,
    OrderPipelinesByCompany,
    PipelineCompanies,
    PipelineLabel,
    PipelineServesCompany,
    PipelinesForCompany,
    PIPELINE_LINK_ORDER,
    type CompanyPipeline,
    type PipelineCompany,
} from '../data/company-pipelines';
import { MJSDealLineEditorComponent } from './deal-line-editor.component';
import { MJSDealLineCardsComponent } from './deal-line-cards.component';
import { BusinessDayOf, DealCloseDay } from './deal-close-day';
import { WeightedAmount } from './deal-weighted-amount';
import { FormatDealMoney } from './deal-money';
import { DealDay, MJSDayPipe } from './deal-day';
import {
    DealOrderScheduleGapSentence,
    DealOrderScheduleRows,
    type DealOrderScheduleFormat,
    type DealOrderScheduleRow,
} from './deal-order-schedule';
import { StageMoveHintsFor, type StageDefaults, type StageMoveHints } from './deal-stage-preview';
import { IsFieldReadable } from './field-readable';
import { DealContactsSummary, type DealContactSummaryPart } from './deal-contacts-summary';
import { SelectableStages } from '../data/selectable-stages';
import { BillComCustomerWarning, CheckBillComCustomer } from '../data/billcom-customer';
import type { DealFormLockState } from '../custom/deal-form.component';
import { SalesSettings } from '../data/sales-settings';

const E = MJS_ENTITIES.Deal;

/** Sales' loss-reason table. Named here so the close action has one spelling of it. */
const E_LOSS_REASON = 'MJ_BizApps_Sales: Loss Reasons';
const E_PIPELINE_STAGE = 'MJ_BizApps_Sales: Pipeline Stages';

/** One pickable loss reason, with the flag that decides whether notes are mandatory. */
export interface LossReasonOption {
    ID: string;
    Name: string;
    RequiresNotes: boolean;
}

/**
 * The loss reasons a close may cite.
 *
 * Loaded even on a deal nobody will lose, because the alternative is fetching inside the click
 * handler: an empty dropdown then fails as a TIMEOUT rather than as a missing list, which is a slow
 * way to find out the table was never seeded.
 */
async function LoadLossReasons(): Promise<LossReasonOption[]> {
    const engine = SalesEngineBase.Instance;
    if (await engine.EnsurePropertyLoaded('_LossReasons')) {
        return engine.ActiveLossReasons.map((r) => ({
            ID: String(r.ID),
            Name: String(r.Name),
            RequiresNotes: r.RequiresNotes === true,
        }));
    }
    const result = await new RunView().RunView<{ ID: string; Name: string; RequiresNotes: boolean }>({
        EntityName: E_LOSS_REASON,
        ExtraFilter: 'IsActive = 1',
        // DisplayRank first, matching `deal-workspace.service.ts` — the column exists precisely so an
        // admin can order this list, and sorting by Name alone silently ignored what they set.
        OrderBy: 'DisplayRank ASC, Name ASC',
        ResultType: 'simple',
        Fields: ['ID', 'Name', 'RequiresNotes'],
    });
    if (!result?.Success) return [];
    return (result.Results ?? []).map((r) => ({
        ID: String(r.ID),
        Name: String(r.Name),
        RequiresNotes: r.RequiresNotes === true,
    }));
}

/** One employee the owner picker offers. */
export interface EmployeeOption {
    ID: string;
    Name: string;
}

/**
 * Active employees for the Party panel's owner picker, ordered and labelled the way the deal workspace
 * lists them. Null when the read fails, so the panel can say so rather than offer an empty list.
 */
async function LoadEmployees(): Promise<EmployeeOption[] | null> {
    const result = await new RunView().RunView<{ ID: string; FirstLast: string | null }>({
        EntityName: MJS_FOREIGN_ENTITIES.Employee,
        ExtraFilter: 'Active = 1',
        OrderBy: 'LastName ASC',
        ResultType: 'simple',
        Fields: ['ID', 'FirstLast'],
    });
    if (!result?.Success) return null;
    return (result.Results ?? []).map((e) => ({ ID: String(e.ID), Name: e.FirstLast ?? '(unnamed employee)' }));
}

/**
 * One pipeline the deal may sit in, as served by one of its linked companies (#327), with whether the
 * pipeline and that link are active: an inactive one is offered only to the deal already in it
 * (bc-aidp-next-golive#423).
 */
export type PipelineOption = CompanyPipeline & { IsActive: boolean; LinkIsActive: boolean };

/**
 * One stage, carrying the pipeline that owns it — the whole point of the list — and the defaults a
 * save applies when a deal arrives in it, so the form can say so before the save (sales#247).
 */
export interface PipelineStageOption extends StageDefaults {
    PipelineID: string;
    /** The status the stage points at, so the Stage list can leave out the stages a close puts a deal in. */
    DealStatusTypeID?: string | null;
}

/**
 * Every pipeline, active or not, for the picker that also decides which stages are offered.
 *
 * INACTIVE ONES ARE LOADED TOO (bc-aidp-next-golive#423). Deactivating a pipeline takes it off the
 * picker for new choices, but a deal already in it still has to name it: with active-only rows a won
 * deal in a retired pipeline showed "—" for its pipeline, and its select fell back to "— choose —".
 * `PipelineOptions` offers an inactive pipeline only to the deal that sits in it.
 *
 * ORDERED THE WAY THE WORKSPACE ORDERS THEM, which is `DisplayRank` first.
 *
 * This listed them alphabetically, so the same two lists could disagree on a host where rank and
 * alphabet do not coincide — the form offering D2C above B2B while the workspace offered the reverse,
 * for a rep who uses both. `DisplayRank` exists to let the seed say which pipeline a team reaches for
 * first, and an alphabetical list silently discards that.
 *
 * Every other vocabulary list in this file and in `deal-workspace.service.ts` already reads
 * `DisplayRank ASC, Name ASC` — loss reasons, deal types, status types, forecast categories. This was
 * the one that did not.
 *
 * Grouped by company on top of that (#327): `OrderPipelinesByCompany` is the order the workspace and
 * the board use too, so the three lists still agree.
 */
async function LoadPipelines(): Promise<PipelineOption[]> {
    const engine = SalesEngineBase.Instance;
    const [pipelinesReady, linksReady] = await Promise.all([
        engine.EnsurePropertyLoaded('_Pipelines'),
        engine.EnsurePropertyLoaded('_PipelineCompanies'),
    ]);
    if (pipelinesReady && linksReady) {
        const pipelineRows: PipelineRow[] = engine.Pipelines.map((p) => ({
            ID: String(p.ID),
            Name: String(p.Name),
            Code: String(p.Code ?? ''),
            IsDefault: p.IsDefault === true,
            DisplayRank: Number(p.DisplayRank ?? 0),
            IsActive: p.IsActive === true,
        }));
        const linkRows: PipelineLinkRow[] = engine.PipelineCompanies.map((l) => ({
            PipelineID: String(l.PipelineID),
            CompanyID: String(l.CompanyID),
            Company: l.Company ?? null,
            IsActive: l.IsActive === true,
        }));
        return OrderPipelinesByCompany(ToPipelineOptions(pipelineRows, linkRows));
    }

    const [pipelines, links] = await new RunView().RunViews([
        {
            EntityName: MJS_ENTITIES.Pipeline,
            OrderBy: 'DisplayRank ASC, Name ASC',
            ResultType: 'simple',
            Fields: ['ID', 'Name', 'Code', 'IsDefault', 'DisplayRank', 'IsActive'],
        },
        {
            // Inactive links too, for the same reason as inactive pipelines: a deal on a retired link
            // still has to show its company.
            EntityName: MJS_ENTITIES.PipelineCompany,
            // Oldest link first, so the default company stays the one the default pipeline was first
            // linked to when it is later linked to every company (see `DefaultCompanyID`).
            OrderBy: PIPELINE_LINK_ORDER,
            ResultType: 'simple',
            Fields: ['PipelineID', 'CompanyID', 'Company', 'IsActive'],
        },
    ]);
    if (!pipelines?.Success || !links?.Success) return [];
    return OrderPipelinesByCompany(ToPipelineOptions(pipelines.Results as PipelineRow[], links.Results as PipelineLinkRow[]));
}

/** A pipeline row as `ResultType: 'simple'` returns it. */
interface PipelineRow {
    ID: string;
    Name: string;
    Code: string;
    IsDefault: boolean;
    DisplayRank: number;
    IsActive: boolean;
}

/** A `PipelineCompany` row as `ResultType: 'simple'` returns it. */
interface PipelineLinkRow {
    PipelineID: string;
    CompanyID: string;
    Company: string | null;
    IsActive: boolean;
}

/** One option per (pipeline, linked company). A pipeline with no link offers no company, so no option. */
function ToPipelineOptions(pipelines: readonly PipelineRow[], links: readonly PipelineLinkRow[]): PipelineOption[] {
    const options: PipelineOption[] = [];
    for (const r of pipelines) {
        const id = String(r.ID).toLowerCase();
        for (const link of links.filter((l) => String(l.PipelineID).toLowerCase() === id)) {
            options.push({
                ID: String(r.ID),
                Name: String(r.Name),
                Code: String(r.Code ?? ''),
                CompanyID: String(link.CompanyID),
                CompanyName: link.Company ?? null,
                IsDefault: !!r.IsDefault,
                DisplayRank: Number(r.DisplayRank ?? 0),
                IsActive: !!r.IsActive,
                LinkIsActive: !!link.IsActive,
            });
        }
    }
    return options;
}

/**
 * Every active stage ACROSS every pipeline, filtered for display by `StagesForCurrentPipeline`.
 *
 * Loaded whole rather than re-queried per pipeline: the list is small, the pipeline can change while
 * the form is open, and a fetch inside the change handler would make an empty dropdown read as a
 * timeout rather than as a pipeline with no stages configured. `deal-workspace.service.ts` loads it
 * the same way for the same reason.
 *
 * `DisplayOrder` first, because a sales process has an order and sorting by name would present it
 * alphabetically -- Discovery, Lost, Negotiation, Proposal, Qualification, Signed.
 */
async function LoadPipelineStages(): Promise<PipelineStageOption[]> {
    const engine = SalesEngineBase.Instance;
    if (await engine.EnsurePropertyLoaded('_PipelineStages')) {
        return engine.ActivePipelineStages.map((r) => ({
            ID: String(r.ID),
            Name: String(r.Name),
            PipelineID: String(r.PipelineID),
            Probability: r.Probability == null ? null : Number(r.Probability),
            ForecastCategoryTypeID: r.ForecastCategoryTypeID ?? null,
            ForecastCategoryType: r.ForecastCategoryType ?? null,
            DealStatusTypeID: r.DealStatusTypeID ?? null,
        }));
    }
    const result = await new RunView().RunView<{
        ID: string; Name: string; PipelineID: string;
        Probability: number | null; ForecastCategoryTypeID: string | null; ForecastCategoryType: string | null;
        DealStatusTypeID: string | null;
    }>({
        EntityName: E_PIPELINE_STAGE,
        ExtraFilter: 'IsActive = 1',
        OrderBy: 'DisplayOrder ASC, Name ASC',
        ResultType: 'simple',
        Fields: [
            'ID', 'Name', 'PipelineID', 'Probability', 'ForecastCategoryTypeID', 'ForecastCategoryType',
            'DealStatusTypeID',
        ],
    });
    if (!result?.Success) return [];
    return (result.Results ?? []).map((r) => ({
        ID: String(r.ID),
        Name: String(r.Name),
        PipelineID: String(r.PipelineID),
        Probability: r.Probability == null ? null : Number(r.Probability),
        ForecastCategoryTypeID: r.ForecastCategoryTypeID ?? null,
        ForecastCategoryType: r.ForecastCategoryType ?? null,
        DealStatusTypeID: r.DealStatusTypeID ?? null,
    }));
}

/**
 * `RouteOperation` is on the SQL Server / GraphQL provider, not on the `IMetadataProvider` interface
 * `Metadata.Provider` is declared as, so it has to be narrowed. Declared as a precise shape rather
 * than reached for with a loose cast, so the operation's input and output stay type-checked — which
 * is the whole value of calling a typed operation.
 */
interface DealCloseOperationRouter {
    RouteOperation<TInput, TOutput>(
        operationKey: string,
        input: TInput,
    ): Promise<{ Success: boolean; Output?: TOutput; ErrorMessage?: string }>;
}

/** What a surface needs back from a close or a reopen, without either of them re-deriving it. */
interface ReopenOutcome {
    ok: boolean;
    message: string;
    issues: string[];
    /** `info` issues: something pending that needs no action. Shown apart so they don't read as problems. */
    notes: string[];
}

/** The operation's issues as display strings, with `info` notes kept apart from the problems. */
function splitIssues(issues: SalesCloseIssue[] | null | undefined): { issues: string[]; notes: string[] } {
    const all = issues ?? [];
    return {
        issues: all.filter((i) => i.Severity !== 'info').map((i) => i.Message),
        notes: all.filter((i) => i.Severity === 'info').map((i) => i.Message),
    };
}

/**
 * A REFUSED close or reopen, split for display: the first problem is the headline and the list holds
 * the rest, so the headline is not repeated as the list's first line. Info notes never become the
 * headline; when there is no problem to name, `fallback` is.
 */
function splitRefusal(
    issues: SalesCloseIssue[] | null | undefined,
    fallback: string,
): { message: string; issues: string[]; notes: string[] } {
    const split = splitIssues(issues);
    const [first, ...rest] = split.issues;
    return { message: first ?? fallback, issues: rest, notes: split.notes };
}

/**
 * `Sales.ReopenDeal`, called in ONE place.
 *
 * Two surfaces reach the reopen now -- the Status control (golive#205 D9: "Changing Deal Status from
 * Won or Lost back to Open should reopen the deal") and the Close panel's button. A second copy of the
 * envelope-versus-Output handling is exactly the drift the review found between this form and the deal
 * workspace, so there is one.
 *
 * TWO LAYERS OF SUCCESS. `Success` on the envelope means the operation RAN; whether the deal reopened
 * is `Output.Success`. And a SUCCESSFUL reopen still carries issues worth showing: S-US8 reopens behind
 * an order the deal cannot be worked from, and that list is the only thing between the rep and a live deal
 * pointing at a dead order.
 */
/** Counts field panel instances, for {@link MJSDealFieldPanel.FieldIdPrefix}. */
let dealFieldPanelInstances = 0;

/**
 * Whether a close has everything `Sales.CloseDeal` will demand of it.
 *
 * ONE RULE, because two surfaces ask it now -- the Status field and the Close panel's button. A second
 * copy would drift on exactly the condition that is easy to forget: `RequiresNotes` is a per-reason
 * flag, so "a loss reason was chosen" is not the same question as "this close is complete".
 *
 * Not a second enforcement. The operation validates the same things and is the one that matters, since
 * an import or an agent never comes through either surface. This only spares the round trip.
 */
function CloseDetailComplete(
    target: DealStatusOption | null,
    lossReasonID: string | null,
    lossNotes: string,
    reasons: LossReasonOption[],
): boolean {
    return CloseDetailMissing(target, lossReasonID, lossNotes, reasons) === null;
}

/**
 * What a close still needs, as the sentence shown under the disabled confirm button, or null when it
 * is complete (#371 item 6). The same checks as {@link CloseDetailComplete}, which is defined by it,
 * so the button and its explanation cannot disagree.
 */
function CloseDetailMissing(
    target: DealStatusOption | null,
    lossReasonID: string | null,
    lossNotes: string,
    reasons: LossReasonOption[],
): string | null {
    if (!target) return 'Choose an outcome to close the deal.';
    if (!target.IsLost) return null;
    if (!lossReasonID) return `Choose a loss reason to close as ${target.Name}.`;
    const needsNotes = reasons.find((r) => r.ID === lossReasonID)?.RequiresNotes === true;
    if (needsNotes && lossNotes.trim().length === 0) return 'Add loss notes; the chosen reason requires them.';
    return null;
}

/** What a close needs from whichever surface collected it. */
interface CloseRequest {
    dealID: string;
    target: DealStatusOption;
    lossReasonID: string | null;
    lossNotes: string;
    notes: string;
    actualCloseDate?: string | null;
}

/**
 * `Sales.CloseDeal`, called in ONE place, for the same reason `RunReopen` is.
 *
 * Two surfaces reach the close: picking a closing status on the Status field (golive#205: "Changing
 * Deal Status to Won or Lost should close the deal properly") and the Close panel's button. The
 * envelope-versus-Output split is the mistake this repo has made before, and it should exist once.
 */
async function RunClose(req: CloseRequest): Promise<ReopenOutcome> {
    try {
        const router = Metadata.Provider as unknown as DealCloseOperationRouter;
        const envelope = await router.RouteOperation<SalesCloseDealInputWithDate, SalesCloseDealOutput>(
            'Sales.CloseDeal',
            {
                DealID: req.dealID,
                DealStatusTypeID: req.target.ID,
                LossReasonID: req.target.IsLost ? req.lossReasonID : null,
                LossNotes: req.target.IsLost ? (req.lossNotes.trim() || null) : null,
                Notes: req.notes.trim() || null,
                ActualCloseDate: req.actualCloseDate?.trim() || null,
            },
        );
        if (!envelope.Success) {
            return { ok: false, message: envelope.ErrorMessage ?? 'Sales.CloseDeal could not be reached.', issues: [], notes: [] };
        }
        const out = envelope.Output;
        if (!out?.Success) {
            return { ok: false, ...splitRefusal(out?.Issues, 'The deal could not be closed.') };
        }
        // WARNINGS ON A SUCCESSFUL CLOSE are the interesting ones -- a stubbed downstream, a finance
        // task that could not be routed, an order status orders refused. Reporting only failures would
        // call a half-done close clean.
        return {
            ok: true,
            message: `Deal closed as ${req.target.Name}.`,
            ...splitIssues(out.Issues),
        };
    } catch (err) {
        return {
            ok: false,
            message: `The close did not complete: ${err instanceof Error ? err.message : String(err)}`,
            issues: [],
            notes: [],
        };
    }
}

/**
 * The reason a reopen is recorded under: what the user wrote, or a statement of what they did.
 *
 * ── WHY IT IS NOT REQUIRED, AND STILL ALWAYS PRESENT ────────────────────────────────────────────
 *
 * golive#205 asks for it in so many words: "No reopen reason should be required in this path." Master
 * plan 7.3 says the opposite for the OPERATION -- undoing a lock has to be explainable -- and
 * `Sales.ReopenDeal` refuses a blank one, which `close-deal.CD10` pins.
 *
 * Both hold, because they are not actually about the same thing. 7.3 is about the audit trail; #205 is
 * about whether a person is made to type before the button works. So nobody is prompted, and nothing
 * lands unexplained: this supplies a sentence stating how the deal was reopened and into what, which
 * is what someone reading that trail in six months wants to know and the one thing this code can say
 * truthfully without asking.
 *
 * ── WHY IT IS MODULE-LEVEL ─────────────────────────────────────────────────────────────────────
 *
 * TWO panels offer a reopen -- the Close section's explicit button and the Pipeline section's status
 * picker -- and they had different rules for the same operation on the same form: one demanded a
 * reason, the other did not. Two copies of a rule drift, and the drift here was already visible to a
 * user as "the button works over there and not over here."
 */
export function ReopenReasonOrDefault(typed: string, targetStatusName: string | null): string {
    const written = typed.trim();
    if (written) return written;
    const target = targetStatusName?.trim();
    return target
        ? `Reopened from the deal form by setting the status to ${target}. No reason was given.`
        : 'Reopened from the deal form. No reason was given.';
}

async function RunReopen(dealID: string, reason: string, targetStatusID: string | null): Promise<ReopenOutcome> {
    try {
        const router = Metadata.Provider as unknown as DealCloseOperationRouter;
        const envelope = await router.RouteOperation<SalesReopenDealInput, SalesReopenDealOutput>(
            'Sales.ReopenDeal',
            { DealID: dealID, Reason: reason.trim(), DealStatusTypeID: targetStatusID },
        );
        if (!envelope.Success) {
            return { ok: false, message: envelope.ErrorMessage ?? 'Sales.ReopenDeal could not be reached.', issues: [], notes: [] };
        }
        const out = envelope.Output;
        if (!out?.Success) {
            return { ok: false, ...splitRefusal(out?.Issues, 'The deal could not be reopened.') };
        }
        return {
            ok: true,
            message: 'Deal reopened. The close event remains in its history.',
            ...splitIssues(out.Issues),
        };
    } catch (err) {
        return {
            ok: false,
            message: `The reopen did not complete: ${err instanceof Error ? err.message : String(err)}`,
            issues: [],
            notes: [],
        };
    }
}

const CLOSE_ACTION_STYLES = `
    .mjs-close-action {
        padding: var(--mj-space-4) var(--mj-space-5);
        border-bottom: 1px solid var(--mj-border-default);
        display: flex; flex-direction: column; gap: var(--mj-space-3);
    }
    .mjs-close-action__start {
        align-self: flex-start; cursor: pointer;
        padding: 6px 14px; border-radius: var(--mj-radius-sm);
        border: 1px solid var(--mj-border-default); background: var(--mj-bg-surface-card);
        font-weight: 600;
    }
    .mjs-close-action__start:hover { background: var(--mj-bg-surface-hover); }
    .mjs-close-action__hint { color: var(--mj-text-muted); font-size: 0.78rem; }
    .mjs-close-action__form { display: flex; flex-direction: column; gap: var(--mj-space-3); max-width: 520px; width: 100%; }
    .mjs-close-action__row { display: flex; flex-wrap: wrap; gap: var(--mj-space-2) var(--mj-space-4); align-items: center; }
    .mjs-close-action__row > label { display: inline-flex; align-items: center; gap: var(--mj-space-1); white-space: nowrap; }
    .mjs-close-action__outcome { border: 0; margin: 0; padding: 0; min-width: 0; }
    .mjs-close-action__legend { padding: 0; margin-bottom: 4px; font-size: 0.78rem; color: var(--mj-text-muted); }
    .mjs-close-action__field { display: flex; flex-direction: column; gap: 4px; }
    .mjs-close-action__field > span { font-size: 0.78rem; color: var(--mj-text-muted); }
    .mjs-close-action__confirm {
        cursor: pointer; padding: 6px 14px; border-radius: var(--mj-radius-sm);
        border: 1px solid var(--mj-brand-primary); background: var(--mj-brand-primary); color: var(--mj-brand-on-primary);
        font-weight: 600;
    }
    .mjs-close-action__confirm:disabled { opacity: 0.5; cursor: not-allowed; }
    .mjs-close-action__cancel {
        cursor: pointer; padding: 6px 14px; border-radius: var(--mj-radius-sm);
        border: 1px solid var(--mj-border-default); background: transparent;
    }
    .mjs-close-action__msg { font-size: 0.82rem; color: var(--mj-status-success); }
    .mjs-close-action__msg.is-error { color: var(--mj-status-warning); font-weight: 500; }
    .mjs-close-action__issue { font-size: 0.78rem; color: var(--mj-status-warning); }
    .mjs-close-action__note { font-size: 0.78rem; color: var(--mj-text-muted); }
    @media (max-width: 600px) {
        .mjs-close-action { padding: var(--mj-space-3) var(--mj-space-4); }
    }
`;

/**
 * A deal's money on this form: cents, in the deal's own currency, '—' when there is none.
 *
 * ONE PRECISION BELOW THE HEADER (#371 item 5). The Overview used to round to whole units while the
 * Commercial section, the line cards and the line editor showed cents, so the same amount read two
 * ways a click apart. Only the hero, which is a glance-at briefing, shows whole units now; every
 * figure here keeps its cents.
 *
 * THE DEAL'S CURRENCY, NOT USD (#371 item 4). `CurrencyID` resolves to a code through accounting's
 * currencies, read once per session; with accounting absent, or no currency on the deal, the code is
 * the display default. See deal-money.ts.
 */
function money(n: number | null | undefined, currencyID: string | null | undefined): string {
    return FormatDealMoney(n, currencyID, 'cents') || '—';
}

/** As {@link money}, but '' when there is nothing to show, so a self-drawn field row can hide. */
function moneyExact(n: number | null | undefined, currencyID: string | null | undefined): string {
    return FormatDealMoney(n, currencyID, 'cents');
}

/**
 * Whole days from TODAY to a stored day. Negative is in the past.
 *
 * ── TWO READS, AND ONLY ONE OF THEM HAS A ZONE (bc-aidp-next-golive#168) ────────────────────────
 *
 * The STORED side is a `DATE` column — a calendar day with no time and no zone, handed back as UTC
 * midnight — so `ToCalendarDay` reads it from UTC parts and takes a string as written. That half was
 * always right and has not moved.
 *
 * TODAY is the half that was wrong. It read `now.getUTC*()`, so the countdown rolled over at UTC
 * midnight: from 19:00 Central every close clock, every "overdue" verdict and the next-step warning
 * jumped a day early. A deal closing tomorrow read "today" all evening, and after #168 fixed the
 * product picker the same screen carried two different ideas of what day it was.
 *
 * SYNCHRONOUS, like the getters that call it — so IT DOES NOT CONFIGURE THE ENGINE, and must never be
 * reached before something else has. `MJSDealOverviewPanel.ngOnInit` is that something else, and
 * {@link MJSDealOverviewPanel.daysFromToday} is the only way in; call this directly from a new panel
 * and you get UTC.
 *
 * The reasoning this replaces said `@RegisterForStartup()` made the boot sequence enough, and that the
 * UTC fallback made the worst case harmless. Both halves were wrong together: `sales-ng` is a lazily
 * loaded chunk, and the UTC fallback IS the defect #168 fixes — falling open to it here restores the
 * old close clock silently, with one logged warning nobody reads. Failing open is still the right
 * contract (a date default that throws out of a template binding is worse), which is exactly why the
 * `Config()` has to be arranged for rather than assumed.
 *
 * Both sides are converted through `FromCalendarDay`, i.e. UTC midnight, so the subtraction is whole
 * days with no DST remainder to round away. `Math.round` is kept as a belt on that brace.
 */
function daysFrom(d: Date | string | null | undefined): number | null {
    const day = ToCalendarDay(d);
    if (day === null) return null;
    const today = BusinessTimeZoneEngine.Instance.Today();
    return Math.round((FromCalendarDay(day).getTime() - FromCalendarDay(today).getTime()) / 86_400_000);
}

/**
 * Whole days from one date to another, both read as UTC days.
 *
 * SEPARATE FROM {@link daysFrom}, which measures against TODAY. A sales cycle and a close variance are
 * both statements about two dates in the record, and expressing either through a today-relative helper
 * would make the number change every day after the deal closed — a figure about the past that keeps
 * moving. Both sides are read by their UTC parts, which is how a `DATE` column and a `YYYY-MM-DD` day
 * both carry their day; using local getters here shifts the answer by a day either side of midnight.
 * An INSTANT must not be passed straight in — its UTC day is not its business day. Convert it with
 * {@link BusinessDayOf} first (golive#168).
 */
function daysBetween(
    from: Date | string | null | undefined,
    to: Date | string | null | undefined,
): number | null {
    const utcDay = (d: Date | string): number | null => {
        const iso = d instanceof Date
            ? `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, '0')}-${String(d.getUTCDate()).padStart(2, '0')}`
            : String(d).slice(0, 10);
        const t = Date.parse(`${iso}T00:00:00Z`);
        return Number.isFinite(t) ? t : null;
    };
    if (!from || !to) return null;
    const a = utcDay(from);
    const b = utcDay(to);
    if (a === null || b === null) return null;
    return Math.round((b - a) / 86_400_000);
}

/** "1 day" / "N days" — so a one-day cycle does not read "1 days". */
function dayCount(n: number): string {
    return `${n} ${n === 1 ? 'day' : 'days'}`;
}

type DealFieldType =
    | 'textbox' | 'textarea' | 'number' | 'datepicker' | 'checkbox'
    | 'select' | 'autocomplete' | 'code' | 'dropdownlist' | 'numerictextbox';

/**
 * The deal panels that render a list of fields, and therefore have to honour the close lock.
 *
 * ── WHAT THIS FIXES (bc-aidp-next-golive#206 item 3) ────────────────────────────────────────────
 *
 * "Every other field ... should render read-only, instead of accepting typing and refusing on save."
 * A tester clicked Edit on a closed deal, every field opened for typing, and they only found out a
 * field was frozen when the save came back refused. That is a correct refusal delivered at the worst
 * possible moment, after the work.
 *
 * ── WHY A BASE CLASS AND NOT FIVE COPIES ────────────────────────────────────────────────────────
 *
 * Five panels render fields this way. Five copies of the rule is five chances for one of them to
 * disagree with the server, and a panel that offers a field the server refuses is the exact failure
 * `close-lock.ts` exists to prevent -- it says so in its own header.
 *
 * ── WHY IT READS THE FORM AND NOT THE STATUS ────────────────────────────────────────────────────
 *
 * `DealFormComponentExtended` already resolves the lock once per load, through the same shared
 * `ResolveDealLockState` the server uses. Resolving it again here would be a second answer to a
 * question that already has one, and five more database reads per form.
 *
 * ── WHY `FormComponent` IS THE EXTENDED CLASS, WHICH IS WORTH PROVING ───────────────────────────
 *
 * This is the first panel code to read an EXTENDED member off `FormComponent` -- everything else here
 * uses `BaseFormComponent`'s own API -- and it fails OPEN if the member is missing, which is the
 * dangerous direction: a locked deal would render fully editable and nobody would see an error.
 *
 * The chain: `MJGlobal.ClassFactory` resolves 'MJ_BizApps_Sales: Deals' to
 * `DealFormComponentExtended` (registered at priority 2, above the generated form), that class
 * renders the GENERATED template, and the template passes `[FormComponent]="this"` into the panel
 * slot -- so `this` is the extended instance.
 *
 * The evidence it holds at runtime is in golive#206 itself. The tester reported "I only find out a
 * field is frozen when the save is refused", and that refusal is produced by
 * `DealFormComponentExtended.ValidateAsync` reading `this.IsLocked`. Nothing else produces it. A
 * tester seeing it is a tester whose Explorer resolved the extended class.
 */
abstract class MJSDealFieldPanel extends BaseFormPanel<DealEntity> {
    /** The fields this panel renders, in order. */
    public abstract readonly Fields: DealFieldSpec[];

    /**
     * A prefix unique to this panel instance, for the ids that tie a label to its control and a
     * button to the text explaining it (#371 items 6 and 8). Two deal forms can be open at once, and a
     * fixed id would point both labels at whichever control came first.
     */
    public readonly FieldIdPrefix = `mjs-deal-panel-${++dealFieldPanelInstances}`;

    /** What the help icon beside this field's label says, or null for a field with no icon. */
    public Help(fieldName: string): string | null {
        return DealFieldHelp(fieldName);
    }

    /**
     * Whether a `currency` field should be drawn by the panel rather than by `mj-form-field`.
     *
     * Only ever true while READING. The moment the field is editable the shared control takes it back,
     * so there is exactly one editable implementation of every field on this form.
     */
    /**
     * The `FormContext` a field renders with: the form's own, or a copy with record links off for a
     * `noLink` field.
     *
     * The copy is cached against the context it was made from. The template reads this on every
     * change-detection pass, and a fresh object each pass would hand `mj-form-field` a new input
     * every time.
     */
    public FieldFormContext(f: DealFieldSpec): FormContext | undefined {
        if (!f.noLink || !this.FormContext) return this.FormContext;
        if (this.noLinkContextSource !== this.FormContext) {
            this.noLinkContextSource = this.FormContext;
            this.noLinkContext = { ...this.FormContext, enableRecordLinks: false };
        }
        return this.noLinkContext;
    }
    private noLinkContextSource?: FormContext;
    private noLinkContext?: FormContext;

    /**
     * ── CHOOSING AN ACCOUNT FILLS THE DEAL'S EMPTY CONTACTS FROM IT (#254) ────────────────────────
     *
     * `mj-form-field` writes the account through `Record.Set` and then emits `ValueChange`, so the
     * deal already holds the new account when this runs. The rule and the read live on the entity
     * (`DealEntity.FillContactsFromAccount`), which the deal workspace calls too.
     *
     * A failed read leaves the contacts as they were and says so under the fields; the account the rep
     * chose stays chosen.
     */
    public async OnFieldValueChange(change: { FieldName: string }): Promise<void> {
        if (change.FieldName !== 'AccountID' || !this.Record) {
            return;
        }
        this.AccountDefaultsError.set(null);
        const billCom = this.CheckBillComCustomer();
        try {
            const filled = await this.Record.FillContactsFromAccount();
            if (filled.length > 0) {
                this.contactRenderKey.update((k) => k + 1);
            }
        } catch (err) {
            const reason = err instanceof Error ? err.message : String(err);
            this.AccountDefaultsError.set(`The account's default contacts were not filled in: ${reason}`);
        }
        await billCom;
    }

    /**
     * Warns when the account has no Bill.com customer under the deal's selling company, which means
     * its first Bill.com invoice creates a new customer there. See `billcom-customer.ts`.
     *
     * A warning, not a refusal: most accounts get their Bill.com customer from that first invoice.
     * Re-run when the pipeline changes, since that changes the company. Only the latest check's
     * answer is shown, so a slow read for an account the rep has since replaced cannot overwrite it.
     */
    public async CheckBillComCustomer(): Promise<void> {
        const run = ++this.billComCheckRun;
        const rec = this.Record;
        let warning: string | null = null;
        try {
            const check = await CheckBillComCustomer(rec?.AccountID ?? null, rec?.CompanyID ?? null, rec?.PipelineID ?? null);
            warning = BillComCustomerWarning(check);
        } catch (err) {
            const reason = err instanceof Error ? err.message : String(err);
            warning = `Could not check whether this account has a Bill.com customer ID: ${reason}`;
        }
        if (run === this.billComCheckRun) this.BillComCustomerWarning.set(warning);
    }
    private billComCheckRun = 0;

    /**
     * The `@for` track key. Contact fields carry a counter that a fill bumps.
     *
     * WHY THE FIELDS ARE REBUILT. `mj-form-field` is OnPush and does not watch its record, so a value
     * written in code after an async read leaves the control showing the old one: its inputs did not
     * change and nothing marked it. A new track key gives the contact fields new instances, which read
     * the record afresh. Only the contact fields, so the account control the rep just used is left as
     * it is.
     */
    public FieldTrackKey(f: DealFieldSpec): string {
        if (CREATION_PARTY_CONTACT_FIELDS.includes(f.name)) {
            return `${f.name}:${this.contactRenderKey()}`;
        }
        // Keyed on its OWN signal, which only a promotion bumps. Choosing an account must NOT rebuild
        // this field -- that would tear the picker down under the rep mid-pick, which is what
        // `deal-account-default-contacts` pins. A promotion is the one case where it has to re-read,
        // because the row it would have shown did not exist when it last rendered.
        if (f.name === 'AccountID') {
            return `AccountID:${this.accountRenderKey()}`;
        }
        return f.name;
    }

    /**
     * Signals for the reason the Pipeline panel's lists are signals: the host is OnPush, and a signal
     * read in the template marks this panel without `inject()`, which would stop tests constructing it.
     */
    public readonly AccountDefaultsError = signal<string | null>(null);
    public readonly BillComCustomerWarning = signal<string | null>(null);
    private readonly contactRenderKey = signal(0);
    /** `protected`: the party panel bumps it when a promotion adds the row the picker could not offer. */
    protected readonly accountRenderKey = signal(0);

    // ── Reaching a record the picker cannot offer (D-PR2 / D-PR3) ──────────────

    /** Which promotion the dialog is doing; meaningless while `PromoteOpen` is false. */
    public PromoteKind: PromoteKind = 'Account';
    public PromoteOpen = false;
    /** The field the dialog was opened from, so the promoted record lands in the right one. */
    private promoteField: string | null = null;

    /**
     * `'account'` for the account field, `'contact'` for either contact field, null for anything
     * else. Derived from the field's party Kind rather than its name, so a fourth party field added
     * to the spec list gets the affordance without this method being touched.
     */
    public PromotableFieldKind(f: DealFieldSpec): 'account' | 'contact' | null {
        if (!f.party) return null;
        const kind = f.party.Kind === 'Organization' ? 'account' : 'contact';
        // The dialog can promote or CREATE, so offering the route to someone who may do neither sends
        // them to a server refusal. Same rule as the promote card (D-PR4): promotion rides on the
        // create permission rather than carrying one of its own.
        const child = kind === 'account' ? MJS_ENTITIES.SalesAccount : MJS_ENTITIES.SalesContact;
        return this.CanCreateChild(child) ? kind : null;
    }

    /** Whether this user may create the child entity. Replaced in tests. */
    public CanCreateChild: (entityName: string) => boolean = (entityName) => CanCreateEntity(entityName);

    public PromoteLinkFor(f: DealFieldSpec): string {
        // Names the FIELD the rep is looking at, then where to look and what they can add. The
        // field's own label is Account, not Sales Account, so the link matching it reads as part of
        // the field rather than as a sentence about the data model.
        return this.PromotableFieldKind(f) === 'account'
            ? "Can't find the Account? Search Organizations / Add Account."
            : "Can't find the Contact? Search People / Add Contact.";
    }

    public OpenPromote(f: DealFieldSpec): void {
        const kind = this.PromotableFieldKind(f);
        if (!kind) return;
        this.PromoteKind = kind === 'account' ? 'Account' : 'Contact';
        this.promoteField = f.name;
        this.PromoteOpen = true;
    }

    public ClosePromote(): void {
        this.PromoteOpen = false;
        this.promoteField = null;
    }

    /**
     * The promoted record's ID IS its Organization's or Person's ID (IsA), so it can be stored
     * straight into the field the rep opened the dialog from.
     *
     * It then runs the SAME field-change path a normal pick runs, rather than re-deriving what
     * choosing an account means: filling the deal's empty contacts and the Bill.com check both live
     * there (#254). The account field is re-keyed because the row it would now show did not exist
     * when it last rendered.
     */
    public async OnPromoted(id: string): Promise<void> {
        const field = this.promoteField;
        this.PromoteOpen = false;
        this.promoteField = null;
        if (!field || !this.Record) return;
        this.Record.Set(field, id);
        // RE-KEY WHICHEVER FIELD IT WAS. The reason given for the account field applies just as much
        // to a contact: the row the picker would now show did not exist when it last rendered, so
        // without this a contact promoted or created from the dialog can sit blank in its own picker
        // until the form reloads. `OnFieldValueChange` deliberately does NOT bump these — tearing a
        // picker down mid-pick is what `deal-account-default-contacts` pins — so a promotion is the
        // one caller that must.
        if (field === 'AccountID') {
            this.accountRenderKey.update((k) => k + 1);
        } else if (CREATION_PARTY_CONTACT_FIELDS.includes(field)) {
            this.contactRenderKey.update((k) => k + 1);
        }
        await this.OnFieldValueChange({ FieldName: field });
    }


    public DrawsOwnMoney(f: DealFieldSpec): boolean {
        return f.currency === true && !this.EditsOwnMoney(f);
    }

    /**
     * Whether a `currency` field is typed into a money box the panel draws (bc-aidp-next-golive#507).
     *
     * The shared control edits it as a bare number (`12500`). The money box shows and accepts
     * `$12,500.00`; it writes through `Record.Set` and the same field-change path the shared control
     * uses, so dirty tracking and the lock are the record's and the server's, as before.
     *
     * A viewer field-level security will not let read the field gets no box: `FieldEditable` does not
     * ask whether the field is readable, and a blank box would let them type over an amount they
     * cannot see. The field stays with the read side, where `ShowsMoney` hides it.
     */
    public EditsOwnMoney(f: DealFieldSpec): boolean {
        return f.currency === true && this.EditMode && this.FieldEditable(f.name) && this.FieldReadable(f.name);
    }

    /** The stored amount for the money box, or null when empty or not readable. */
    public MoneyAmount(f: DealFieldSpec): number | null {
        if (!this.FieldReadable(f.name)) return null;
        const value = this.Record?.Get(f.name) as number | null | undefined;
        return value === null || value === undefined || !Number.isFinite(Number(value)) ? null : Number(value);
    }

    /**
     * Store what was typed in a money box. An emptied box clears the field; text that is not an amount
     * is put back to what the field holds, so the box never shows something the record does not.
     */
    public async OnMoneyChange(f: DealFieldSpec, event: Event): Promise<void> {
        if (!this.EditsOwnMoney(f)) return;
        const input = event.target as HTMLInputElement;
        const typed = ParseMoneyInput(input.value);
        if (typed === null && input.value.trim() !== '') {
            input.value = FormatMoneyInput(this.MoneyAmount(f));
            return;
        }
        if (typed === this.MoneyAmount(f)) return;
        this.Record.Set(f.name, typed);
        await this.OnFieldValueChange({ FieldName: f.name });
    }

    /**
     * Whether a self-drawn money row appears at all: it hides while empty, exactly as every other
     * empty field hides in read mode (`HideWhenEmptyInReadOnlyMode`, which defaults to true), and it
     * hides for a viewer field-level security will not let read it, exactly as `mj-form-field` does.
     *
     * `MoneyValue` answers '' for a field the viewer may not read, before it reads anything, because
     * `BaseEntity.Get()` throws for a denied field (#403). The check was left out when the pinned MJ
     * had no per-field read security; that version is long gone.
     */
    public ShowsMoney(f: DealFieldSpec): boolean {
        return this.MoneyValue(f) !== '';
    }

    /** Field-level read security for the rows this panel draws itself. See `field-readable.ts`. */
    public FieldReadable(fieldName: string): boolean {
        const provider = this.FormComponent?.ProviderToUse ?? Metadata.Provider;
        return IsFieldReadable(this.Record?.EntityInfo, fieldName, provider?.CurrentUser);
    }

    /** The formatted value, or '' when there is nothing to show. */
    public MoneyValue(f: DealFieldSpec): string {
        if (!this.FieldReadable(f.name)) return '';
        return moneyExact(this.Record?.Get(f.name) as number | null | undefined, this.Record?.CurrencyID);
    }

    /** The field's label, read from metadata so it tracks the same rows every other label does. */
    public MoneyLabel(f: DealFieldSpec): string {
        const info = this.Record?.EntityInfo?.Fields?.find((x) => x.Name === f.name);
        return info?.DisplayNameOrName ?? f.name;
    }

    /**
     * May this field be typed into right now?
     *
     * The membership test is `IsDealFieldEditableWhileLocked` -- the SAME rule the entity server
     * enforces, not a copy -- so the form cannot offer a field the save would refuse, or grey out one
     * it would have accepted.
     *
     * DEAL STATUS IS NOT IN THAT SET and is deliberately not special-cased here. The status moves
     * through the Pipeline panel's own control, which routes to `Sales.CloseDeal` / `Sales.ReopenDeal`
     * (golive#205); the generic field for it stays read-only on a locked deal, because writing it
     * directly is exactly what the server refuses.
     */
    public FieldEditable(fieldName: string): boolean {
        /**
         * SERVER-MAINTAINED STAMPS ARE NEVER EDITABLE, on an open deal or a closed one.
         *
         * Checked BEFORE the lock, because the lock is not the reason: `ownerStampEditRefusal()`
         * REFUSES a supplied OwnerEmployeeID outright -- the owner comes from the deal team via
         * `stampOwnerFromTeam()`. CompanyID is chosen with Company on the Pipeline panel, which offers
         * only companies linked to a pipeline; a free lookup here would offer any company and the save
         * would refuse one the pipeline does not serve. Offering either as an editable control invites
         * the "accepts typing, refuses on save" behaviour golive#206 item 3 exists to delete.
         *
         * They stay RENDERED and keep `link: 'Record'`, so the company and the owner are still
         * visible and still navigable. What goes away is the invitation to type into them.
         */
        if (this.Fields?.find((f) => f.name === fieldName)?.serverMaintained === true) return false;
        // The close stamps likewise, from the set the entity server refuses writes against (#252).
        if (IsDealCloseStamp(fieldName)) return false;
        // Amount, MRR and ARR come from the order once the deal has products (golive #485); the save
        // refuses a typed one by the same rule.
        if (IsDealOrderPricedField(fieldName) && DealMoneyComesFromOrder(this.persistedAmountIsComputed())) return false;

        const form = this.FormComponent as unknown as Partial<DealFormLockState> | undefined;
        const locked = form?.IsLocked === true;
        const recordAccountOld = this.Record?.GetFieldByName?.('AccountID')?.OldValue as string | null | undefined;
        const accountBlank =
            form?.IsPersistedAccountBlank !== undefined
                ? form.IsPersistedAccountBlank
                : this.Record !== undefined && (!recordAccountOld || String(recordAccountOld).trim() === '');
        // The outcome rides along with the lock, from the same resolver, because golive#206 keeps Loss
        // Notes editable on a LOST deal and frozen on a won one; golive#306 keeps Account editable when
        // the closed deal was saved without one.
        return !locked || IsDealFieldEditableWhileLocked(fieldName, form?.IsLost === true, accountBlank);
    }

    /** `AmountIsComputed` as the saved row holds it, which is what the order-priced rule reads. */
    private persistedAmountIsComputed(): boolean | null {
        const field = this.Record?.GetFieldByName?.('AmountIsComputed');
        return (field ? field.OldValue : this.Record?.AmountIsComputed) as boolean | null;
    }

    /**
     * Persist whatever the user has typed, so the reload that follows an operation cannot discard it.
     *
     * ── WHAT THIS FIXES (#73 review) ────────────────────────────────────────────────────────────
     *
     * `RefreshRecord()` re-reads the row and overwrites the in-memory one. Every caller below runs it
     * after an operation, so anything the user had typed and not saved went with it -- silently, with
     * no prompt and no message. A locked deal is not a read-only deal: six fields stay editable, seven
     * on a lost one, and the panels render them. A rep who wrote a Description and then reopened the
     * deal from the status control lost the Description.
     *
     * ── WHY SAVING IS LEGAL HERE, WHICH AN EARLIER COMMENT DENIED ───────────────────────────────
     *
     * That comment said a reopen "must not save first: the close lock would refuse the save and turn a
     * legal reopen into a refusal". It refuses less than that. `DealEntityServer.checkCloseLock`
     * filters `f.Dirty && !editable.has(f.Name)` -- only a DIRTY FROZEN field is refused -- so a save
     * carrying nothing but editable ones passes straight through it, and that is the only kind of edit
     * these panels can produce: `FieldEditable` above renders the rest read-only.
     *
     * A frozen field that IS dirty makes this return false, which is the outcome worth having rather
     * than the one to avoid. `DealFormComponentExtended.Validate()` refuses it before the round trip
     * and names the field; the caller then abandons the operation instead of running it over the top,
     * so the deal is left as it was and the typing is still on screen to correct. Discarding it to get
     * the operation through would be the defect this method exists to close, wearing the other costume.
     *
     * ── WHY `Record.Dirty` AND NOT `EditMode || Record.Dirty` LIKE `ConfirmClose` ───────────────
     *
     * The reopen control renders only inside `@if (EditMode)`, so that condition is always true there
     * and would save on every reopen, including one with nothing to save -- a write to a locked row
     * for no reason. `Dirty` is the question actually being asked: is there anything a reload would
     * destroy? It covers companions and the IsA parent as well as fields (`BaseEntity.Dirty`), so a
     * team or payment-schedule edit counts. The form's PENDING records are not in it and do not need
     * to be: they live on the form component, not on the record, so `RefreshRecord()` cannot reach
     * them, and `SaveRecord` folds them in on any save that does run.
     *
     * @returns true when it is safe to proceed -- either nothing needed saving, or the save succeeded.
     */
    protected async SaveBeforeReload(): Promise<boolean> {
        if (!this.Record?.Dirty) {
            return true;
        }
        // `true` also ends edit mode, which every caller needs anyway: `canRefreshRecord()` is
        // `record && record.IsSaved && !this.EditMode`, so a refresh in edit mode reloads nothing.
        return await this.FormComponent.SaveRecord(true);
    }
}

/**
 * The party fields a PERSON sets, which move to the Overview while a deal is being created.
 *
 * ONE LIST, READ BY BOTH PANELS. The Overview renders these while the deal is unsaved and the party
 * panel drops exactly these for as long as it does — so the same column is never bound twice at once.
 * Two separate lists would agree today and drift the first time somebody added a fourth contact
 * field, which is the shape golive#189/#190 already cost a round of UAT.
 *
 * `CompanyID` and `OwnerEmployeeID` are NOT here. Both are server-maintained stamps, so a rep cannot
 * set either while creating, and rendering two permanently-blank read-only boxes under "Who is this
 * deal with?" would answer the question with nothing.
 */
const CREATION_PARTY_FIELDS: readonly string[] = ['AccountID', 'PrimaryContactID', 'BillingContactID'];

/** The contact fields an account's defaults fill (#254), which the panels rebuild after a fill. */
const CREATION_PARTY_CONTACT_FIELDS: readonly string[] = ['PrimaryContactID', 'BillingContactID'];

/**
 * The PIPELINE fields a rep chooses while creating, borrowed by the Overview the same way.
 *
 * `PipelineID` is required and decides the selling company, so a deal cannot be saved without it —
 * having it on another rail item was half of why creating one meant hopping sections. `DealTypeID` is
 * the other choice made at the same moment.
 *
 * `PipelineStageID` IS here, and leaving it out was a real defect. The reasoning that removed it —
 * "the server derives it" — was half right and therefore wrong: `applyStageDefaults` fills
 * PROBABILITY and FORECAST CATEGORY *from* a stage, and `planStageDefaults` returns null the moment
 * `PipelineStageID` is null. Nothing anywhere picks the stage. Suppressing the control left every new
 * deal with no stage, hence no probability, hence a blank weighted amount — three empty fields from
 * one missing choice.
 *
 * Forecast category and probability stay out, which is what that reasoning was actually about: those
 * the stage really does decide, so offering them invites a rep to set values about to be overwritten.
 * The status control stays out too — it routes to close/reopen, meaningless on a deal that does not
 * exist yet.
 */
/**
 * Pipeline and stage are no longer in `PIPELINE_FIELDS`, so naming them here would filter for fields
 * that are not in the list. The dedicated controls render on a new deal unconditionally, which is
 * what this subset existed to arrange for them. *
 * `ExpectedCloseDate` is here because it moved into `PIPELINE_FIELDS` (#252) and was already offered
 * on a new deal from the Commercial panel; leaving it out would have dropped it from creation.
 *
 * `LeadSourceTypeID` and `LeadSourceDetail` are here because where a deal came from is known when it
 * is created. Without them a rep had to save the deal and edit it again just to record its source.
 */
const CREATION_PIPELINE_FIELDS: readonly string[] = ['DealTypeID', 'ExpectedCloseDate', 'LeadSourceTypeID', 'LeadSourceDetail'];

/**
 * Every field the party panel owns, at module scope rather than as an instance initializer.
 *
 * `Object.create(prototype)` — how these panels are built in tests, because they inject nothing —
 * does NOT run property initializers, so an instance-level array reads as undefined there. This
 * file's own header already records that trap for the Pipeline panel's `Fields`; a getter over a
 * module constant has neither problem.
 */
const PARTY_FIELDS: readonly DealFieldSpec[] = [
    { name: 'AccountID', type: 'textbox', link: 'Record', party: { Kind: 'Organization', QueryName: 'Sales: Party Lookup Accounts' } },
    // CompanyID is set by the Pipeline panel's Company picker; OwnerEmployeeID by stampOwnerFromTeam(). See serverMaintained.
    { name: 'CompanyID', type: 'textbox', link: 'Record', serverMaintained: true },
    { name: 'OwnerEmployeeID', type: 'textbox', link: 'Record', serverMaintained: true },
    { name: 'PrimaryContactID', type: 'textbox', link: 'Record', party: { Kind: 'Person', QueryName: 'Sales: Party Lookup Contacts' } },
    { name: 'BillingContactID', type: 'textbox', link: 'Record', party: { Kind: 'Person', QueryName: 'Sales: Party Lookup Contacts' } },
];

interface DealFieldSpec {
    name: string;
    type: DealFieldType;
    link?: 'Record';
    /**
     * Draw this foreign key with common's `bizapps-party-field` instead of `mj-form-field`
     * (bc-aidp-next-golive#372): nothing listed until two characters, then one prefix search on indexed
     * base columns. `QueryName` is sales' own query, restricted to rows with the SalesAccount /
     * SalesContact subtype the Deal's FK points at.
     */
    party?: { Kind: PartyKind; QueryName: string };
    span?: boolean;
    /**
     * A SERVER-MAINTAINED STAMP: rendered, navigable, never editable.
     *
     * Not the same thing as the close lock. The lock freezes a field because the deal is closed;
     * this freezes it because no caller may set it AT ALL -- `DealEntityServer` derives the value
     * and either overwrites what you supplied or refuses the save outright. CLAUDE.md states it
     * directly: "Deal.OwnerEmployeeID and DealLine.CompanyID are written by entity-server code.
     * Never hand-set them."
     */
    serverMaintained?: boolean;
    /**
     * RENDERED AS PLAIN TEXT, NEVER AS A LINK — even though the field is a foreign key.
     *
     * `link` cannot express this. `mj-form-field` draws any foreign key with a mapped name field as a
     * link in read mode, and the only thing that turns that off is `FormContext.enableRecordLinks`;
     * `LinkType` is not consulted on that branch. So a spec that merely omits `link` still links.
     * This flag hands the field a context with record links off (see `FieldFormContext`).
     */
    noLink?: boolean;
    /**
     * A MONEY COLUMN: shown formatted as currency when reading, and typed into a money box when editing.
     *
     * ── WHY THE PANEL DRAWS THIS ITSELF (bc-aidp-next-golive#259 item 5) ───────────────────────
     *
     * "MRR and ARR fields should be currency format." They are `DECIMAL(19,4)`, and there is no way
     * to ask `mj-form-field` for a currency: its `FormatValue()` is `String(value)` for anything that
     * is not a Date, `EntityField.ExtendedType` has no currency member, and core's own `FormatValue`
     * only formats the `money` / `smallmoney` SQL types, which these are not. So `12500.0000` renders
     * as `12500` and nothing about the field says it is money.
     *
     * The platform is the right home for this and a gap has been filed. Until it lands, the panel
     * renders the read side the way the Status control already renders itself a few hundred lines up
     * — this file's established answer to "the shared control cannot express what this field needs".
     *
     * EDITING IS A MONEY BOX the panel draws too (bc-aidp-next-golive#507): orders' `mjoMoneyInput`,
     * which shows and accepts `$12,500.00`. It writes through `Record.Set`, so validation, the lock
     * and dirty tracking stay the record's and the server's. Edit mode used to stay on `mj-form-field`,
     * which shows a bare number.
     */
    currency?: boolean;
}

const EMPTY_STATE_STYLES =
    '.mjs-deal-empty { margin: 0; padding: var(--mj-space-4) var(--mj-space-5); color: var(--mj-text-muted); }';

/** The lines above the Customer contacts grid: who is already on the deal, and who belongs in the grid. */
const CONTACTS_HINT_STYLES =
    '.mjs-deal-hint { margin: 0; padding: var(--mj-space-3) var(--mj-space-5) 0; color: var(--mj-text-muted); font-size: var(--mj-text-sm); }';

/**
 * The link under a party field that opens the promote dialog. A button, not an anchor: it performs an
 * action rather than going somewhere, which is also what keeps it reachable by keyboard for free.
 */
const PROMOTE_LINK_STYLES = `
.mjs-promote-link {
    display: block;
    margin-top: var(--mj-space-1);
    padding: 0;
    background: none;
    border: 0;
    font-size: var(--mj-text-sm);
    color: var(--mj-brand-primary);
    cursor: pointer;
    text-align: left;
}
.mjs-promote-link:hover { text-decoration: underline; }
`;

const FIELD_STYLES = `
    .mjs-fields {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: var(--mj-space-4) var(--mj-space-5);
        padding: var(--mj-space-4) var(--mj-space-5);
    }
    /* Slot-mounted panels sit inside two display:contents hosts, so MJ's direct-child flex-shrink: 0
       selector (.mj-forms-all-panels > *) does not reach their mj-collapsible-panel (#397). */
    .mj-forms-layout--left-nav .mj-forms-all-panels mj-collapsible-panel:not(.mj-panel--related-entity) {
        flex-shrink: 0;
    }
    @media (max-width: 1024px) { .mjs-fields { grid-template-columns: minmax(0, 1fr); } }
    @media (max-width: 720px) {
        .mj-forms-layout--left-nav > .mj-forms-chrome-rail { flex: 0 0 auto; }
    }
    @media (max-width: 600px) {
        .mjs-fields { padding: var(--mj-space-3) var(--mj-space-4); }
    }
    .mjs-field { min-width: 0; }
    .mjs-field--span { grid-column: 1 / -1; }
    /* The Status control's hints. Previously dw-field__hint, which is defined only in the deal
       WORKSPACE's stylesheet under emulated encapsulation, so the rule could never match markup in
       this component and both hints rendered as unstyled body text. FIELD_STYLES is a template
       literal, so no backticks in here. */
    .mjs-field__hint { display: block; margin-top: var(--mj-space-1); color: var(--mj-text-muted); font-size: 0.78rem; }
    /* Spans both columns of the field grid, so it does not push the next field down a row. */
    .mjs-hint--warning {
        grid-column: 1 / -1; padding: var(--mj-space-2) var(--mj-space-3);
        border: 1px solid var(--mj-status-warning-border); border-radius: var(--mj-radius-sm);
        background: var(--mj-status-warning-bg); color: var(--mj-status-warning-text); font-size: 0.82rem;
    }
    .mjs-reopen { display: flex; flex-direction: column; gap: var(--mj-space-2); margin-top: var(--mj-space-2); }
    .mjs-reopen__field { display: flex; flex-direction: column; gap: var(--mj-space-1); font-size: 0.82rem; }
    .mjs-reopen__field textarea { width: 100%; font: inherit; }
    .mjs-reopen__row { display: flex; flex-wrap: wrap; gap: var(--mj-space-2); }
    .mjs-reopen__confirm {
        border: 1px solid var(--mj-brand-primary); background: var(--mj-brand-primary);
        color: var(--mj-brand-on-primary); border-radius: var(--mj-radius-sm);
        padding: var(--mj-space-1) var(--mj-space-3); cursor: pointer; font: inherit;
    }
    .mjs-reopen__confirm:disabled { opacity: 0.55; cursor: not-allowed; }
    .mjs-reopen__cancel {
        border: 1px solid var(--mj-border-default); background: transparent; color: var(--mj-text-primary);
        border-radius: var(--mj-radius-sm); padding: var(--mj-space-1) var(--mj-space-3); cursor: pointer; font: inherit;
    }
    .mjs-reopen__msg { font-size: 0.82rem; color: var(--mj-status-success); }
    .mjs-reopen__msg.is-error { color: var(--mj-status-warning); font-weight: 500; }
    .mjs-reopen__issue { font-size: 0.78rem; color: var(--mj-status-warning); }
    .mjs-reopen__note { font-size: 0.78rem; color: var(--mj-text-muted); }
    /* Label above control, as a two-column grid so a help icon can share the label's line: the label
       takes the first column, the icon after it the second, and everything else spans both. It was a
       flex column, in which an icon beside the label would have taken a row of its own. The party
       field is common's and stacks the same way, so it gets the same grid. The extra class outranks
       the emulated rule each control ships with, whatever order the stylesheets load in. */
    .mjs-fields .mjs-field .mj-forms-field, .mjs-fields .mjs-field .bizapps-party-field {
        display: grid; grid-template-columns: auto minmax(0, 1fr); align-items: center; gap: 4px 0; padding: 0;
    }
    .mjs-fields .mjs-field .mj-forms-field > :not(.mj-forms-field-label, .mj-forms-field-label-row, mjs-field-help),
    .mjs-fields .mjs-field .bizapps-party-field > :not(.bizapps-party-field-label, mjs-field-help) {
        grid-column: 1 / -1;
    }
    .mjs-field mjs-field-help, .mjs-fields .mjs-field .bizapps-party-field-create { justify-self: start; }
    .mjs-field .mj-forms-field-label {
        font-size: var(--mj-text-xs); font-weight: 700; letter-spacing: .06em;
        text-transform: uppercase; color: var(--mj-text-muted);
    }
    .mjs-field .mj-forms-field--editing:hover { margin: 0; padding: 0; }
    /* The NATIVE selects this file draws itself, brought into line with the shared control
       (bc-aidp-next-golive#259 item 2: "Status drop-down list does not seem to be styled consistently
       with rest of the app (shorter font)").

       IT IS A NATIVE SELECT ON PURPOSE. mj-form-field renders a foreign key as an unfiltered dropdown
       off the related entity, which offered Won and Lost and bypassed the audited close -- golive#205,
       and the comment at the Status control says so. Opting out of the component meant opting out of
       its CSS too, and nothing put that back: a bare select inherits the browser's own font, about a
       point smaller than everything around it, which is exactly what was reported.

       So this restates .mj-forms-field-input's typography and underline rather than swapping the
       control back. The values are copied from that rule deliberately -- there is no shared token for
       "a form control" to reference, and inventing one here would be this app's guess at a platform
       decision.

       NO appearance: none. The shared control is a div that draws its own chevron; a native select
       stripped of its appearance would lose the arrow and have nothing to replace it, which is a worse
       inconsistency than the one being fixed.

       Scoped to this file's own classes because encapsulation is None on every panel that uses these
       styles, so an unscoped bare-element rule would reach the whole application. All three selects the
       deal form owns -- Status, and the loss reason on the pipeline and close panels -- sit inside one
       of these two. */
    .mjs-field select, .mjs-reopen__field select {
        font-size: 14px; font-family: inherit; color: var(--mj-text-primary);
        background: transparent; border: none;
        border-bottom: 1.5px solid var(--mj-border-default);
        padding: 4px 0; width: 100%; cursor: pointer; outline: none;
        transition: border-color var(--mj-transition-base) ease,
                    background var(--mj-transition-base) ease;
    }
    .mjs-field select:focus, .mjs-reopen__field select:focus {
        border-bottom-color: var(--mj-brand-primary);
        background: color-mix(in srgb, var(--mj-brand-primary) 8%, transparent);
        border-radius: 4px 4px 0 0; padding: 4px 6px;
    }
    /* Matches .mj-forms-field--readonly, which is how the shared control shows a field it will not
       let you change -- the Status select is disabled whenever the deal is locked. */
    .mjs-field select:disabled, .mjs-reopen__field select:disabled {
        opacity: 0.7; cursor: not-allowed;
    }
    /* A required field left empty (#416). The Pipeline control carries MJ's required-empty modifier,
       but MJ styles that modifier only on its own input classes, so on this native select it drew
       nothing and the rep learned the field was required when the save failed. Same colour and focus
       tint as the shared control's rule. */
    .mjs-field .mj-forms-field--required-empty select {
        border-bottom-color: var(--mj-status-error);
    }
    .mjs-field .mj-forms-field--required-empty select:focus {
        border-bottom-color: var(--mj-status-error);
        background: color-mix(in srgb, var(--mj-status-error) 5%, var(--mj-bg-surface));
    }
    /* A money field the panel drew itself. It carries .mj-forms-field-value too, so the size, colour
       and row height are the shared control's rather than a second opinion about them; this adds only
       what money specifically wants -- figures of equal width, so a column of amounts lines up. */
    .mjs-field__money { font-variant-numeric: tabular-nums; }
`;

/* ── Overview ─────────────────────────────────────────────────────────────── */

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-overview',
    skipNullKeyWarning: true,
    metadata: {
        entity: E,
        slot: 'after-fields',
        sortKey: 200,
        contributionKey: 'overview',
        inclusion: 'Primary',
    },
})
@Component({
    selector: 'mjs-deal-overview-panel',
    standalone: true,
    encapsulation: ViewEncapsulation.None,
    imports: [CommonModule, BaseFormsModule, MJSDayPipe],
    template: `
        <mj-collapsible-panel
            SectionKey="overview"
            SectionName="Overview"
            Icon="fa-solid fa-chart-pie"
            [Form]="FormComponent"
            [FormContext]="FormContext"
            [DefaultExpanded]="true">
            <div class="mjs-ov">
                @if (Health.length) {
                    <div class="mjs-ov-health">
                        @for (h of Health; track h) {
                            <div class="mjs-ov-alert">
                                <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i>
                                {{ h }}
                            </div>
                        }
                    </div>
                } @else if (Record.IsSaved) {
                    <div class="mjs-ov-ok">
                        <i class="fa-solid fa-circle-check" aria-hidden="true"></i>
                        Nothing needs attention on this deal.
                    </div>
                }

                <!--
                     THE FIGURES ARE FOR A DEAL THAT EXISTS. Amount, Weighted, the outcome tiles and
                     the Situation card all describe a record with history; on one nobody has saved
                     they render zeroes and dashes under the fields still being filled in. Same
                     reasoning as the hero briefing, one surface down.
                -->
                @if (Record.IsSaved) {
                <div class="mjs-ov-strip">
                    <div class="mjs-ov-kpi">
                        <div class="l">Amount</div>
                        <div class="v">{{ Money }}</div>
                        <div class="s">{{ Provenance }}</div>
                    </div>
                    <div class="mjs-ov-kpi">
                        <div class="l">Weighted</div>
                        <div class="v">{{ Weighted }}</div>
                        <div class="s">{{ Prob }} probability</div>
                    </div>
                    <!-- THE LABELS MOVE WITH THE OUTCOME, not just the values (golive#231).
                         #206 item 4 made these tiles show the right DATA on a closed deal and left the
                         static labels alone, so a won deal read "Forecast: Won" and "Close: 14 Mar" —
                         correct figures sitting under headings that promise something else. -->
                    <div class="mjs-ov-kpi">
                        <div class="l">{{ OutcomeTileLabel }}</div>
                        <div class="v">{{ ForecastHeadline }}</div>
                        <div class="s">{{ OutcomeTileSub }}</div>
                    </div>
                    <div class="mjs-ov-kpi" [attr.data-tone]="CloseClock.tone">
                        <div class="l">{{ CloseTileLabel }}</div>
                        <div class="v">{{ CloseClock.label }}</div>
                        <div class="s">{{ CloseTileSub }}</div>
                    </div>
                </div>

                <div class="mjs-ov-grid">
                    <article class="mjs-ov-card">
                        <header><i class="fa-solid fa-bullseye"></i> Situation</header>
                        <div class="mjs-ov-facts">
                            <div>
                                <div class="l">Account</div>
                                <div class="v">
                                    @if (Record.AccountID && G('Account')) {
                                        <button type="button" class="mjs-ov-link"
                                            [mjRecordLink]="Record"
                                            FieldName="AccountID"
                                            [HandleClick]="false"
                                            (click)="OpenAccount($event)">{{ G('Account') }}</button>
                                    } @else { {{ G('Account') || '—' }} }
                                </div>
                            </div>
                            <div>
                                <div class="l">Owner</div>
                                <div class="v">
                                    @if (Record.OwnerEmployeeID && G('OwnerEmployee')) {
                                        <button type="button" class="mjs-ov-link"
                                            [mjRecordLink]="Record"
                                            FieldName="OwnerEmployeeID"
                                            [HandleClick]="false"
                                            (click)="OpenOwner($event)">{{ G('OwnerEmployee') }}</button>
                                    } @else { {{ G('OwnerEmployee') || 'No owner' }} }
                                </div>
                            </div>
                            <div><div class="l">Stage</div><div class="v">{{ G('PipelineStage') || '—' }}</div></div>
                            @if (ShowPipelineRow) {
                                <div><div class="l">Pipeline</div><div class="v">{{ G('Pipeline') || '—' }}</div></div>
                            }
                            <div><div class="l">Type</div><div class="v">{{ G('DealType') || '—' }}</div></div>
                            <div><div class="l">Selling as</div><div class="v">{{ G('Company') || '—' }}</div></div>
                            <!-- WHY A DEAL WAS LOST is the single most useful thing on a lost deal, and
                                 nothing anywhere reported it (golive#231). Shown only when lost: on a won
                                 or open deal it is an empty row asking a question with no answer. -->
                            @if (ShowLossReason) {
                                <div class="mjs-ov-fact--span">
                                    <div class="l">Loss reason</div>
                                    <div class="v">{{ G('LossReason') || '—' }}</div>
                                    @if (Record.LossNotes) {
                                        <div class="s">{{ Record.LossNotes }}</div>
                                    }
                                </div>
                            }
                        </div>
                    </article>
                    <article class="mjs-ov-card">
                        <header><i class="fa-solid fa-calendar-day"></i> Timing</header>
                        <div class="mjs-ov-facts">
                            <!-- CLOSED FIRST, because on a finished deal what happened outranks what was
                                 expected. "Expected close" is KEPT either way so the variance stays
                                 legible — that is the whole point of the sub-line on the Close tile. -->
                            @if (IsClosed) {
                                <div><div class="l">{{ ClosedRowLabel }}</div><div class="v">{{ ClosedDateLabel }}</div></div>
                            }
                            <div><div class="l">Expected close</div><div class="v">{{ CloseLabel }}</div></div>
                            <!-- "Days to close" counted DOWN to a date that has already arrived, and
                                 #206 item 4 made it render the close DATE instead — a date under a label
                                 promising a count (golive#231). Closed deals get the sales cycle, which
                                 is the question actually worth asking afterwards; open ones keep the
                                 countdown under a label that means it. -->
                            @if (IsClosed) {
                                <div><div class="l">Sales cycle</div><div class="v">{{ SalesCycleLabel }}</div></div>
                            } @else {
                                <div><div class="l">Days to close</div><div class="v">{{ DaysToCloseLabel }}</div></div>
                            }
                            <!-- Term, Start and Executed describe a deal that is being DELIVERED. On a
                                 lost deal they are three empty rows reporting the absence of things that
                                 were never going to exist, so they appear only if actually set. -->
                            @if (ShowDeliveryRows) {
                                <div><div class="l">Start</div><div class="v">{{ DateLabel(Record.StartDate) }}</div></div>
                                <div><div class="l">Term</div><div class="v">{{ TermLabel }}</div></div>
                                <div><div class="l">Executed</div><div class="v">{{ DateLabel(Record.ExecutionDate) }}</div></div>
                            }
                        </div>
                    </article>
                    <!-- Only when there is a next step (#371). A missing one is already reported in
                         the attention list above, under the same conditions, so an empty card here
                         said "No next step recorded." a second time. -->
                    @if (Record.NextStep) {
                    <article class="mjs-ov-card mjs-ov-card--wide">
                        <header><i class="fa-solid fa-person-walking"></i> Next move</header>
                        <p class="mjs-ov-next">{{ Record.NextStep }}</p>
                        @if (Record.NextStepDate) {
                            <div class="muted">Due {{ Record.NextStepDate | mjsDay }}
                                @if (NextStepOverdue) { · overdue }
                            </div>
                        }
                    </article>
                    }
                </div>
                }
            </div>
        </mj-collapsible-panel>
    `,
    styles: [`
        .mjs-ov { display: flex; flex-direction: column; gap: var(--mj-space-4); padding: var(--mj-space-3) var(--mj-space-4) var(--mj-space-5); }
        .mjs-ov-health { display: flex; flex-direction: column; gap: var(--mj-space-2); }
        .mjs-ov-alert {
            display: flex; align-items: center; gap: var(--mj-space-2);
            padding: var(--mj-space-2) var(--mj-space-3);
            background: var(--mj-status-warning-bg); color: var(--mj-status-warning-text);
            border-radius: var(--mj-radius-md); font-size: var(--mj-text-sm); font-weight: 600;
        }
        .mjs-ov-ok {
            display: flex; align-items: center; gap: var(--mj-space-2);
            padding: var(--mj-space-2) var(--mj-space-3);
            background: var(--mj-status-success-bg); color: var(--mj-status-success-text);
            border-radius: var(--mj-radius-md); font-size: var(--mj-text-sm); font-weight: 600;
        }
        .mjs-ov-strip {
            display: grid; grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: var(--mj-space-3);
        }
        @media (max-width: 900px) { .mjs-ov-strip { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
        .mjs-ov-kpi {
            background: var(--mj-bg-page); border: 1px solid var(--mj-border-default);
            border-radius: var(--mj-radius-md); padding: var(--mj-space-3) var(--mj-space-4);
            min-width: 0;
        }
        .mjs-ov-kpi .l {
            font-size: var(--mj-text-xs); text-transform: uppercase; letter-spacing: .04em;
            color: var(--mj-text-muted); font-weight: 700;
        }
        .mjs-ov-kpi .v { font-size: 1.35rem; font-weight: 800; letter-spacing: -.02em; margin-top: 4px; line-height: 1.2; overflow-wrap: anywhere; }
        .mjs-ov-kpi .s { color: var(--mj-text-muted); font-size: var(--mj-text-sm); margin-top: 2px; }
        .mjs-ov-kpi[data-tone='warning'] .v { color: var(--mj-status-warning-text); }
        .mjs-ov-kpi[data-tone='success'] .v { color: var(--mj-status-success-text); }
        .mjs-ov-grid { display: grid; grid-template-columns: 1fr 1fr; gap: var(--mj-space-3); }
        @media (max-width: 800px) { .mjs-ov-grid { grid-template-columns: minmax(0, 1fr); } }
        .mjs-ov-card {
            background: var(--mj-bg-page); border: 1px solid var(--mj-border-default);
            border-radius: var(--mj-radius-md); padding: var(--mj-space-3) var(--mj-space-4);
            min-width: 0;
        }
        .mjs-ov-card--wide { grid-column: 1 / -1; }
        .mjs-ov-card header {
            display: flex; align-items: center; gap: 8px;
            font-weight: 700; margin-bottom: var(--mj-space-3); color: var(--mj-text-primary);
        }
        .mjs-ov-card header i { color: var(--mj-brand-primary); width: 1.1rem; text-align: center; }
        .mjs-ov-facts { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: var(--mj-space-3); }
        .mjs-ov-facts > div { min-width: 0; }
        .mjs-ov-facts .l {
            font-size: var(--mj-text-xs); text-transform: uppercase; letter-spacing: .04em;
            color: var(--mj-text-muted); font-weight: 700;
        }
        .mjs-ov-facts .v { font-weight: 650; margin-top: 2px; overflow-wrap: anywhere; }
        /* The loss reason carries free-text notes under it, so it takes the full row rather than
           squeezing a sentence into a half-width cell. */
        .mjs-ov-fact--span { grid-column: 1 / -1; }
        .mjs-ov-fact--span .s {
            margin-top: 2px; font-weight: 450; color: var(--mj-text-muted);
            white-space: pre-wrap; overflow-wrap: anywhere;
        }
        .mjs-ov-link {
            border: 0; padding: 0; background: transparent; color: var(--mj-text-link);
            cursor: pointer; font: inherit; font-weight: 650; text-align: left;
        }
        .mjs-ov-link:hover { text-decoration: underline; }
        .mjs-ov-next { margin: 0; font-size: 1.05rem; font-weight: 650; }
        .mjs-ov-empty, .muted { color: var(--mj-text-muted); margin: 0; }
        @media (max-width: 600px) {
            .mjs-ov { padding: var(--mj-space-3); }
            .mjs-ov-kpi { padding: var(--mj-space-2) var(--mj-space-3); }
            .mjs-ov-kpi .v { font-size: 1.05rem; }
            .mjs-ov-facts { grid-template-columns: minmax(0, 1fr); }
        }
    `],
})
export class MJSDealOverviewPanel extends BaseFormPanel<DealEntity> {
    /**
     * HAS THE BUSINESS ZONE BEEN LOADED? (bc-aidp-next-golive#168)
     *
     * A SIGNAL, for the reason the Pipeline panel's `statuses` is one: the host is OnPush and nothing
     * marks this panel dirty when `Config()` resolves, so the four getters below would paint their
     * first values from the unconfigured engine and keep them. Read inside {@link daysFromToday},
     * which every one of them goes through, so the template's read of any countdown registers the
     * dependency and re-runs once the zone lands. `inject(ChangeDetectorRef)` would also do it and
     * would cost `new MJSDealOverviewPanel()` in a unit test.
     *
     * `?.()` because the suites construct panels with `Object.create(prototype)`, which runs no field
     * initialisers — an absent signal means "not marked", never a throw out of a template binding.
     */
    private readonly businessZoneLoaded = signal(false);

    /** The `HidePipelines` setting. */
    public readonly HidePipelines = signal(SalesSettings.HidePipelinesIfLoaded);

    /** Whether the overview names the pipeline. `?.()` for the `Object.create` reason given above. */
    public get ShowPipelineRow(): boolean {
        return !this.HidePipelines?.();
    }

    /**
     * THE ZONE IS LOADED BEFORE THIS PANEL IS ASKED WHAT DAY IT IS (bc-aidp-next-golive#168).
     *
     * `BusinessTimeZoneEngine` FAILS OPEN TO UTC when it has not been configured — that is its
     * documented contract, and it is silently the exact defect #168 exists to fix, so an unconfigured
     * read is not a neutral default but the old close clock wearing the new code. `@RegisterForStartup()`
     * means MJ's boot sequence configures it, but `sales-ng` is a lazily-loaded chunk that a deal form
     * can mount before or without that sequence having run here, and the two other `Today()` call sites
     * in this app (`deal-workspace.service.ts`, `sales-section.component.ts`) already refuse to rely on
     * it. This one was left relying on it.
     *
     * `Config(false)` is idempotent and a no-op once loaded, so mounting the panel costs nothing after
     * the first time, and the engine resolves to UTC rather than throwing when no configuration row
     * exists — a host that has not set a zone behaves exactly as it did before.
     *
     * BaseFormPanel declares no lifecycle hook, so there is nothing to chain to.
     */
    public async ngOnInit(): Promise<void> {
        const [, hidePipelines] = await Promise.all([
            BusinessTimeZoneEngine.Instance.Config(false),
            SalesSettings.LoadHidePipelines(),
        ]);
        this.businessZoneLoaded.set(true);
        this.HidePipelines.set(hidePipelines);
    }

    /**
     * {@link daysFrom}, read through the load signal above.
     *
     * Every today-relative getter on this panel goes through here rather than calling `daysFrom`
     * directly, so there is ONE place that both marks the zone dependency and can be pointed at when
     * asking "what configured the engine for this figure?" — a second call site that skipped it would
     * paint a UTC countdown next to a business-day one on the same tile, which is the disagreement
     * #168 was filed about in the first place.
     */
    private daysFromToday(d: Date | string | null | undefined): number | null {
        this.businessZoneLoaded?.();
        return daysFrom(d);
    }

    public G(field: string): string {
        const v = this.Record?.Get?.(field);
        return v == null || v === '' ? '' : String(v);
    }
    public get Money(): string { return money(this.Record?.Amount, this.Record?.CurrencyID); }
    public get Weighted(): string {
        return money(WeightedAmount(this.Record?.Amount, this.Record?.Probability), this.Record?.CurrencyID);
    }
    public get Prob(): string {
        const p = this.Record?.Probability;
        return p == null ? '—' : `${p}%`;
    }
    public get Provenance(): string {
        if (this.Record?.Amount == null) return 'Amount not set';
        return this.Record.AmountIsComputed ? 'Calculated automatically' : 'Entered manually';
    }
    public DateLabel(d: Date | string | null | undefined): string {
        if (!d) return '—';
        return DealDay(d) || '—';
    }
    public get CloseLabel(): string { return this.DateLabel(this.Record?.ExpectedCloseDate); }
    /**
     * The countdown, for an OPEN deal only — the template swaps the whole row for "Sales cycle" once the
     * deal has closed (golive#231).
     *
     * #206 item 4 had made this return the close DATE when closed, which is how a date came to sit under
     * a label reading "Days to close". That branch is gone rather than left unreachable: a dead branch is
     * a claim about a caller that no longer exists, and the next reader has no way to tell.
     */
    public get DaysToCloseLabel(): string {
        const n = this.daysFromToday(this.Record?.ExpectedCloseDate);
        if (n === null) return '—';
        if (n < 0) return `${dayCount(Math.abs(n))} overdue`;
        if (n === 0) return 'today';
        return dayCount(n);
    }
    /**
     * Has this deal been closed? (bc-aidp-next-golive#206 item 4)
     *
     * Read off the CLOSE STAMPS rather than the status flags, because the stamps are what the server
     * writes when the close actually runs, and a panel that keyed on the status would call a deal
     * closed before any of the close had happened. Either stamp counts: `ClosedAt` is the instant,
     * `ActualCloseDate` the day, and a legacy row may carry only one.
     */
    public get IsClosed(): boolean {
        return !!(this.Record?.ClosedAt ?? this.Record?.ActualCloseDate);
    }

    /**
     * The Forecast tile's headline: the OUTCOME once a deal is closed, the forecast category while it
     * is open. A forecast is a statement about a deal that might still move; Won is not a forecast.
     */
    public get ForecastHeadline(): string {
        if (this.IsClosed) return String(this.Record?.Get?.('DealStatusType') ?? '') || '—';
        return String(this.Record?.Get?.('ForecastCategoryType') ?? '') || '—';
    }

    public get CloseClock(): { label: string; tone: 'success' | 'warning' | 'muted' } {
        const n = this.daysFromToday(this.Record?.ExpectedCloseDate);
        // A closed deal shows WHEN it closed. Counting days against an expected date it already met
        // (or missed) is advice on a decision nobody can take any more.
        if (this.IsClosed) {
            return {
                // The business close day, the same one the variance and the cycle count from (golive#168).
                label: this.DateLabel(this.closeDay),
                tone: this.IsLost ? 'muted' : 'success',
            };
        }
        if (n === null) return { label: 'No close date', tone: 'muted' };
        // SPELLED OUT, not "12d" / "3d past" (golive#231). The tile is read at a glance by someone who
        // is not holding the convention in their head, and "3d past" has to be decoded.
        if (n < 0) return { label: `${dayCount(Math.abs(n))} overdue`, tone: 'warning' };
        if (n === 0) return { label: 'today', tone: 'warning' };
        if (n <= 14) return { label: `in ${dayCount(n)}`, tone: 'warning' };
        return { label: `in ${dayCount(n)}`, tone: 'muted' };
    }

    /* ── The outcome labels (bc-aidp-next-golive#231) ───────────────────────────────────────────
     *
     * WON AND LOST ARE READ AS FLAGS, never as status names and never as each other's negation. The
     * flags come from `DealStatusType` through `ResolveDealLockState`, which is what makes "Closed Won"
     * a label a pipeline can rename (CLAUDE.md rule 2), and reading `!IsLost` as "won" would print
     * "Won" over any other locking status — a lie that reads perfectly.
     */

    /** Whether the PERSISTED status carries `IsLost`, as the form component resolved it once. */
    public get IsLost(): boolean {
        return (this.FormComponent as unknown as Partial<DealFormLockState> | undefined)?.IsLost === true;
    }

    /** Whether the PERSISTED status carries `IsWon`. */
    public get IsWon(): boolean {
        return (this.FormComponent as unknown as Partial<DealFormLockState> | undefined)?.IsWon === true;
    }

    /** "Outcome" once there is one; "Forecast" while the deal can still move. */
    public get OutcomeTileLabel(): string { return this.IsClosed ? 'Outcome' : 'Forecast'; }

    /** The stage it closed FROM once closed, the status while open. */
    public get OutcomeTileSub(): string {
        if (this.IsClosed) {
            const stage = this.G('PipelineStage');
            return stage ? `from ${stage}` : 'Closed';
        }
        return this.G('DealStatusType') || 'No status set';
    }

    /**
     * "Won" / "Lost" once decided, "Expected close" while it is still ahead.
     *
     * Says EXPECTED (#252): the date under an open deal's label is a forecast, and "Closes" read as
     * a statement of fact to a rep deciding which close date to fill in.
     */
    public get CloseTileLabel(): string {
        if (!this.IsClosed) return 'Expected close';
        if (this.IsWon) return 'Won';
        if (this.IsLost) return 'Lost';
        return 'Closed';
    }

    /**
     * Under the close date: how it landed against the expectation, or why it was lost.
     *
     * On an open deal this stays the expected date, which is what the value is counting down to.
     */
    public get CloseTileSub(): string {
        if (!this.IsClosed) return this.CloseLabel;
        if (this.IsLost) return this.G('LossReason') || 'No reason recorded';
        return this.CloseVariance;
    }

    /**
     * "on time" / "N days early" / "N days late" — the close against the date it was expected on.
     *
     * Empty when either date is missing: a variance needs both, and inventing "on time" from an absent
     * expectation would be a claim nobody made.
     */
    public get CloseVariance(): string {
        const n = daysBetween(this.Record?.ExpectedCloseDate, this.closeDay);
        if (n === null) return '';
        if (n === 0) return 'on time';
        return n < 0 ? `${dayCount(Math.abs(n))} early` : `${dayCount(n)} late`;
    }

    /** "Closed won" / "Closed lost" — the Timing row that reports what happened. */
    public get ClosedRowLabel(): string {
        if (this.IsWon) return 'Closed won';
        if (this.IsLost) return 'Closed lost';
        return 'Closed';
    }

    /** The day it closed — the business day, as {@link closeDay} defines it. */
    public get ClosedDateLabel(): string {
        return this.DateLabel(this.closeDay);
    }

    /**
     * The business day the deal closed on. See {@link DealCloseDay}: every close figure on this panel and
     * on the hero reads it, so a legacy `ClosedAt`-only row cannot show one day in its label and count
     * from another in its variance (golive#168).
     */
    private get closeDay(): Date | string | null {
        return DealCloseDay(this.Record);
    }

    /**
     * Creation to close, in days — the question worth asking about a finished deal, and one nothing
     * reported anywhere. Measured from `__mj_CreatedAt`, which is the only creation stamp there is.
     */
    public get SalesCycleLabel(): string {
        // Both ends are business days: the creation instant's day in the business zone, and
        // ActualCloseDate, which is stamped in it (golive#168). See BusinessDayOf.
        const n = daysBetween(
            BusinessDayOf(this.Record?.Get?.('__mj_CreatedAt') as Date | string | null | undefined, this.Record?.CompanyID),
            this.closeDay,
        );
        // A close back-dated before the deal was created is data, not an error to hide -- but it is not
        // a sales cycle either, and "-4 days" reads as a bug. Say nothing rather than something wrong.
        if (n === null || n < 0) return '—';
        return dayCount(n);
    }

    /**
     * Term / Start / Executed describe a deal being DELIVERED, so a lost deal hides them — unless one is
     * actually set, in which case hiding it would conceal real data.
     */
    public get ShowDeliveryRows(): boolean {
        if (!this.IsClosed || !this.IsLost) return true;
        return !!(this.Record?.TermMonths || this.Record?.StartDate || this.Record?.ExecutionDate);
    }

    /** The loss reason row appears only on a deal that was actually lost. */
    public get ShowLossReason(): boolean {
        return this.IsClosed && this.IsLost;
    }
    public get TermLabel(): string {
        const m = this.Record?.TermMonths;
        return m ? `${m} mo` : '—';
    }
    public get NextStepOverdue(): boolean {
        // Nothing is overdue on a deal that is finished.
        if (this.IsClosed) return false;
        const n = this.daysFromToday(this.Record?.NextStepDate);
        return n !== null && n < 0;
    }
    public get Health(): string[] {
        const out: string[] = [];
        if (!this.Record) return out;
        // A deal nobody has saved yet has not FAILED to have an owner, a next step or an account --
        // nobody has had the chance to give it one. Auditing a record the user is still filling in
        // reports the absence of work that has not started, which is why a brand-new deal opened on a
        // wall of warnings. The briefing stays quiet until there is something to brief on.
        if (!this.Record.IsSaved) return out;
        // A closed deal is not coached. Every line below asks someone to do something about a deal
        // that is finished -- re-date it, assign it, give it a next step -- and none of it applies.
        if (this.IsClosed) return out;
        const days = this.daysFromToday(this.Record.ExpectedCloseDate);
        if (days !== null && days < 0 && !this.Record.ActualCloseDate) {
            out.push('The expected close date has passed. Update the date or close the deal.');
        }
        if (!this.Record.OwnerEmployeeID) out.push('No owner assigned.');
        if (!this.Record.NextStep) out.push('No next step recorded.');
        if (this.NextStepOverdue) out.push('The next step is overdue.');
        if (!this.Record.AccountID) out.push('No account selected.');
        if (this.Record.Amount != null && this.Record.Probability == null) {
            out.push('The deal has an amount but no probability, so it cannot be weighted.');
        }
        return out;
    }
    public OpenAccount(event: MouseEvent): void {
        this.open(event, MJS_ENTITIES.SalesAccount, this.Record?.AccountID);
    }
    public OpenOwner(event: MouseEvent): void {
        this.open(event, MJS_FOREIGN_ENTITIES.Employee, this.Record?.OwnerEmployeeID);
    }
    private open(event: MouseEvent, entity: string, id: string | null | undefined): void {
        if (!id) return;
        event.preventDefault();
        this.FormComponent.OnFormNavigate({
            Kind: 'record',
            EntityName: entity,
            PrimaryKey: CompositeKey.FromID(id),
            OpenInNewTab: event.ctrlKey || event.metaKey,
        });
    }
}

/* ── Field sections ───────────────────────────────────────────────────────── */

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-pipeline',
    skipNullKeyWarning: true,
    // `leadsWhenUnsaved` opens a NEW deal here rather than on Overview (bc-aidp-next-golive#188).
    //
    // INERT UNTIL MJ#4217 SHIPS, AND NOTHING WILL SAY SO. `FormPanelRegistrationMetadata` extends
    // `Record<string, unknown>`, so this key type-checks against the PUBLISHED base-forms package
    // exactly as it does against the branch that adds the reader. It compiles, it looks configured,
    // and a new deal keeps opening on Overview until a release carries MJ#4217. Declared here now so
    // the opt-in lands with the rest of the #188 work rather than being forgotten a release later.
    // Overview is an exec briefing and stays the lead for a SAVED deal, which is what it is for;
    // on a record with no data it is a page of blanks the user has to look past to find where
    // typing starts. This is the first panel that asks for anything.
    metadata: { entity: E, slot: 'after-fields', sortKey: 90, contributionKey: 'pipeline', leadsWhenUnsaved: true, inclusion: 'Primary' },
})
@Component({
    selector: 'mjs-deal-pipeline-panel',
    standalone: true,
    encapsulation: ViewEncapsulation.None,
    imports: [CommonModule, FormsModule, BaseFormsModule, MJSFieldHelpDirective, PartyFieldComponent, MJSPromotePartyDialog],
    styles: [FIELD_STYLES, PROMOTE_LINK_STYLES],
    template: `
        <mj-collapsible-panel SectionKey="pipeline" [SectionName]="HidePipelines() ? 'Stage' : 'Pipeline'" Icon="fa-solid fa-diagram-project"
            [Form]="FormComponent" [FormContext]="FormContext">
            <div class="mjs-fields">
                @for (f of Fields; track FieldTrackKey(f)) {
                    <div class="mjs-field" [class.mjs-field--span]="f.span" [attr.data-field]="f.name" [mjsFieldHelp]="Help(f.name)">
                        @if (f.party) {
                            <bizapps-party-field [Record]="Record" [FieldName]="f.name" [Kind]="f.party.Kind" [QueryName]="f.party.QueryName"
                                [EditMode]="EditMode && FieldEditable(f.name)" [FormContext]="FormContext"
                                [AllowCreate]="false"
                                (ValueChange)="OnFieldValueChange($event)" (Navigate)="FormComponent.OnFormNavigate($event)"></bizapps-party-field>
                            @if (EditMode && FieldEditable(f.name) && PromotableFieldKind(f)) {
                                <!-- The picker only offers organizations and people that ALREADY have a
                                     sales row, because it cannot mark a row unselectable (PL1/PL3). This
                                     is the way to the ones it leaves out, so the rep reaches the existing
                                     record instead of creating a second one (golive#259). -->
                                <!-- A STATIC testid, scoped by the enclosing data-field. Built as
                                     'deal-promote-' + kind it was greppable by nobody and invisible to
                                     assert-harness-selectors, which collects literal data-testid only. -->
                                <button type="button" class="mjs-promote-link"
                                        data-testid="deal-promote-party"
                                        (click)="OpenPromote(f)">{{ PromoteLinkFor(f) }}</button>
                            }
                        } @else {
                            <mj-form-field [Record]="Record" [ShowLabel]="true" [FieldName]="f.name" [Type]="f.type"
                                [EditMode]="EditMode && FieldEditable(f.name)" [FormContext]="FormContext" [LinkType]="f.link ?? 'None'"
                                (ValueChange)="OnFieldValueChange($event)" (Navigate)="FormComponent.OnFormNavigate($event)"></mj-form-field>
                        }
                        <!-- What a save will write here from the stage just picked (sales#247). Text
                             only: the server stays the one writer of these two fields. -->
                        @if (EditMode && StageMoveHint(f.name); as hint) {
                            <small class="mjs-field__hint" [attr.data-testid]="'stage-move-hint-' + f.name">{{ hint }}</small>
                        }
                    </div>
                }
                @if (AccountDefaultsError()) {
                    <div class="mjs-hint" data-testid="account-defaults-error">{{ AccountDefaultsError() }}</div>
                }
                @if (BillComCustomerWarning()) {
                    <div class="mjs-hint mjs-hint--warning" role="status" data-testid="account-billcom-warning">
                        <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> {{ BillComCustomerWarning() }}
                    </div>
                }

                <!-- PIPELINE AND STAGE ARE NOT GENERIC FIELDS HERE, for the reason Status is not:
                     <mj-form-field> renders a foreign key as an unfiltered dropdown off the related
                     entity. Stage therefore listed EVERY stage in the system — D2C's three and sixteen
                     legacy pipelines' alongside B2B's six — so a B2B deal could be positioned in D2C's
                     process, and the server then took that stage's probability, forecast category and
                     status from it (bc-aidp-next-golive#291).

                     Pipeline is here too because choosing one chooses which stages exist; a plain
                     binding gives nowhere to clear a stage that has just become meaningless. The deal
                     workspace has always done both, which is why testers were told to use it. -->
                <!-- COMPANY FIRST, then its pipelines (#327). Writes Deal.CompanyID and narrows the
                     Pipeline list to the pipelines linked to that company; a current pipeline the
                     company does not use moves to its first one. Hidden when one company has every
                     pipeline, where it would offer no choice and SetPipeline fills the company.
                     With pipelines hidden (the HidePipelines setting) this is the only choice: the
                     company's default pipeline follows it, and the Pipeline control below is gone. -->
                @if (EditMode && FieldEditable('PipelineID') && ShowCompanyPicker) {
                    <div class="mjs-field" data-field="PipelineCompany" [mjsFieldHelp]="Help('PipelineCompany')">
                        <div class="mj-forms-field mj-forms-field--editing">
                            <label class="mj-forms-field-label" [attr.for]="FieldIdPrefix + '-company'">Company</label>
                            <select [id]="FieldIdPrefix + '-company'" [ngModel]="SelectedCompanyID" data-testid="deal-pipeline-company"
                                    (ngModelChange)="SetCompany($event)"
                                    [compareWith]="CompareID">
                                @if (!CompanyIsListed) {
                                    <option [ngValue]="Record.CompanyID" disabled>{{ DealCompanyName ?? 'Current company' }} (no pipeline)</option>
                                }
                                @for (c of CompanyOptions; track c.CompanyID) {
                                    <option [ngValue]="c.CompanyID">{{ CompanyText(c) }}</option>
                                }
                            </select>
                        </div>
                    </div>
                }
                <!-- Says why the deal has no pipeline and what to do, before a save refuses it. The
                     save's own refusal says the same, through DealFormComponentExtended. -->
                @if (NoPipelineHint; as hint) {
                    <div class="mjs-hint mjs-hint--warning" role="status" data-testid="deal-no-pipeline-hint">
                        <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> {{ hint }}
                    </div>
                }

                @if (!HidePipelines()) {
                <div class="mjs-field" data-field="PipelineID" [mjsFieldHelp]="Help('PipelineID')">
                    <!-- The editing modifier class is MJ's own marker for a field it is currently
                         letting you edit, and FieldIsEditable in the Explorer harness reads exactly
                         that. A dedicated control that omits it reports frozen while perfectly
                         editable, which turns a lock assertion into one that cannot fail. -->
                    <!-- The required-empty modifier, for the same reason as the editing one:
                         Deal.PipelineID is NOT NULL, and base-forms STYLES that modifier on the
                         input, so a dedicated control that omits it shows a required field as
                         though it were optional and the rep finds out at save time. The condition
                         mirrors MJ's own IsRequiredEmpty getter: required, editing, and no value.
                         No backticks in here -- this whole template is a backtick string. -->
                    <div class="mj-forms-field"
                         [class.mj-forms-field--editing]="EditMode && FieldEditable('PipelineID')"
                         [class.mj-forms-field--required-empty]="EditMode && FieldEditable('PipelineID') && !Record.PipelineID">
                        <label class="mj-forms-field-label" [attr.for]="EditMode && FieldEditable('PipelineID') ? FieldIdPrefix + '-pipeline' : null">Pipeline</label>
                        @if (EditMode && FieldEditable('PipelineID')) {
                            <select [id]="FieldIdPrefix + '-pipeline'" [ngModel]="Record.PipelineID" data-testid="deal-pipeline"
                                    (ngModelChange)="SetPipeline($event)"
                                    [compareWith]="CompareID">
                                <option [ngValue]="null" [disabled]="Record.IsSaved">— choose —</option>
                                @for (p of PipelineOptions; track p.ID) {
                                    <option [ngValue]="p.ID">{{ PipelineText(p) }}</option>
                                }
                            </select>
                        } @else {
                            <div class="mj-forms-field-value">{{ CurrentPipelineName ?? '—' }}</div>
                        }
                    </div>
                </div>
                }

                <div class="mjs-field" data-field="PipelineStageID" [mjsFieldHelp]="Help('PipelineStageID')">
                    <!-- The editing modifier class is MJ's own marker for a field it is currently
                         letting you edit, and FieldIsEditable in the Explorer harness reads exactly
                         that. A dedicated control that omits it reports frozen while perfectly
                         editable, which turns a lock assertion into one that cannot fail. -->
                    <div class="mj-forms-field"
                         [class.mj-forms-field--editing]="EditMode && FieldEditable('PipelineStageID')">
                        <label class="mj-forms-field-label" [attr.for]="EditMode && FieldEditable('PipelineStageID') ? FieldIdPrefix + '-stage' : null">Pipeline Stage</label>
                        @if (EditMode && FieldEditable('PipelineStageID')) {
                            <select [id]="FieldIdPrefix + '-stage'" [ngModel]="Record.PipelineStageID" data-testid="deal-stage"
                                    (ngModelChange)="SetStage($event)"
                                    [compareWith]="CompareID"
                                    [disabled]="!StageIsEditable">
                                <option [ngValue]="null">— choose —</option>
                                @for (st of StagesForCurrentPipeline; track st.ID) {
                                    <option [ngValue]="st.ID">{{ st.Name }}</option>
                                }
                            </select>
                            @if (!StageIsEditable && !NoPipelineHint) {
                                <!-- Says which of the two it is. An empty disabled control otherwise
                                     reads as "broken" whether the pipeline is unset or has no stages. -->
                                <div class="mjs-hint" data-testid="stage-hint">
                                    {{ Record.PipelineID ? (HidePipelines() ? 'This company has no active stages.' : 'This pipeline has no active stages.') : (HidePipelines() ? 'Choose a company first.' : 'Choose a pipeline first.') }}
                                </div>
                            }
                        } @else {
                            <div class="mj-forms-field-value">{{ CurrentStageName ?? '—' }}</div>
                        }
                    </div>
                </div>

                <!-- STATUS IS NOT A GENERIC FIELD HERE, and the reason is the whole of golive#205.
                     MJ's <mj-form-field> renders a foreign key as an unfiltered dropdown off the related
                     entity, so it offered Won and Lost — and picking one wrote the status without any of
                     the close running. The deal workspace has never offered them; this brings the form
                     into line with it rather than the other way round. One door, and it is the audited
                     one. -->
                <div class="mjs-field" data-field="DealStatusTypeID" [mjsFieldHelp]="Help('DealStatusTypeID')">
                    <div class="mj-forms-field">
                        <label class="mj-forms-field-label" [attr.for]="EditMode ? FieldIdPrefix + '-status' : null">Status</label>
                        @if (EditMode) {
                            <select [ngModel]="Record.DealStatusTypeID" [id]="FieldIdPrefix + '-status'" data-testid="deal-status"
                                    (ngModelChange)="SetStatus($event)"
                                    [compareWith]="CompareStatus"
                                    [disabled]="!StatusIsEditable">
                                <!-- Pickable only on a deal nobody has saved. On a saved one it writes
                                     NULL, and a deal with no status is invisible to every rollup. -->
                                <option [ngValue]="null" [disabled]="Record.IsSaved">— choose —</option>
                                @for (s of SelectableStatuses; track s.ID) {
                                    <option [ngValue]="s.ID">{{ s.Name }}</option>
                                }
                                <!-- The deal's OWN status when it is a closing one, so a closed deal reads
                                     "Won" rather than "— choose —". Never selectable: the list excludes it. -->
                                @if (CurrentStatusIsClosing) {
                                    <option [ngValue]="Record.DealStatusTypeID" disabled>{{ CurrentStatusName }}</option>
                                }
                            </select>
                            @if (PendingCloseStatusID) {
                                <!-- golive#205: "Changing Deal Status to Won or Lost should close the
                                     deal properly." Picking it does not WRITE it -- the close has to
                                     run, and a Lost close needs a reason the dropdown cannot carry. -->
                                <div class="mjs-reopen" data-testid="status-close-panel">
                                    <label class="mjs-reopen__field">
                                        <span>{{ CloseDateLabel }}</span>
                                        <input type="date" data-testid="status-close-date"
                                               [(ngModel)]="CloseDate" [max]="TodayBusinessDay" [disabled]="Busy" />
                                    </label>
                                    @if (CloseDatePriorMonthWarning; as warn) {
                                        <div class="mjs-reopen__note" data-testid="status-close-date-warning">
                                            <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> {{ warn }}
                                        </div>
                                    }
                                    @if (PendingCloseStatus?.IsLost) {
                                        <label class="mjs-reopen__field">
                                            <span>Loss reason <em>(required)</em></span>
                                            <select data-testid="status-close-loss-reason" [(ngModel)]="LossReasonID" (ngModelChange)="OnLossReasonChange()"
                                                    required aria-required="true" [disabled]="Busy">
                                                <option [ngValue]="null">— choose —</option>
                                                @for (r of LossReasons(); track r.ID) {
                                                    <option [ngValue]="r.ID">{{ r.Name }}</option>
                                                }
                                            </select>
                                        </label>
                                        @if (LossReasonRequiresNotes) {
                                            <label class="mjs-reopen__field">
                                                <span>Loss notes <em>(required for this reason)</em></span>
                                                <textarea data-testid="status-close-loss-notes" rows="2" [(ngModel)]="LossNotes" [disabled]="Busy"></textarea>
                                            </label>
                                        }
                                    }
                                    <label class="mjs-reopen__field">
                                        <span>Notes <em>(optional)</em></span>
                                        <textarea data-testid="status-close-notes" rows="2" [(ngModel)]="CloseNotes" [disabled]="Busy"></textarea>
                                    </label>
                                    <div class="mjs-reopen__row">
                                        <button type="button" class="mjs-reopen__confirm" data-testid="status-close-confirm"
                                                [disabled]="!CanConfirmClose" (click)="ConfirmClose()"
                                                [attr.aria-describedby]="CloseBlockedReason ? FieldIdPrefix + '-close-blocked' : null">
                                            {{ Busy ? 'Closing\u2026' : 'Close as ' + PendingCloseStatusName }}
                                        </button>
                                        <button type="button" class="mjs-reopen__cancel"
                                                [disabled]="Busy" (click)="CancelClose()">Cancel</button>
                                    </div>
                                    @if (CloseBlockedReason; as why) {
                                        <div class="mjs-reopen__note" data-testid="status-close-blocked" [id]="FieldIdPrefix + '-close-blocked'">{{ why }}</div>
                                    }
                                </div>
                            }
                            @if (PendingReopenStatusID) {
                                <!-- golive#205 D9: the status field IS the way back. Picking an open
                                     status on a closed deal does not write it -- Sales.ReopenDeal has
                                     to run -- so this confirms here and the operation moves the status
                                     itself.

                                     THE REASON IS OPTIONAL, which golive#205 asks for in so many words:
                                     "No reopen reason should be required in this path." It is still
                                     RECORDED either way -- see ReopenReasonOrDefault -- because master
                                     plan 7.3 requires undoing a lock to be explainable, and an
                                     unexplained reopen in the audit trail is what that rule is against.
                                     Not prompting is not the same as not recording. -->
                                <div class="mjs-reopen" data-testid="status-reopen-panel">
                                    <label class="mjs-reopen__field">
                                        <span>Reopen as {{ PendingReopenStatusName }} — reason <em>(optional)</em></span>
                                        <textarea data-testid="status-reopen-reason" rows="2" [(ngModel)]="ReopenReason" [disabled]="Busy"></textarea>
                                    </label>
                                    <div class="mjs-reopen__row">
                                        <button type="button" class="mjs-reopen__confirm" data-testid="status-reopen-confirm"
                                                [disabled]="!CanConfirmReopen" (click)="ConfirmReopen()">
                                            {{ Busy ? 'Reopening…' : 'Reopen deal' }}
                                        </button>
                                        <button type="button" class="mjs-reopen__cancel"
                                                [disabled]="Busy" (click)="CancelReopen()">Cancel</button>
                                    </div>
                                </div>
                            }
                            <!-- BOTH HINTS NAME THIS CONTROL FIRST, and the Close panel second.
                                 The open-deal one used to read "Use the Close action on the Close
                                 panel to win or lose a deal" -- which sent the user away from the
                                 control that does the job. Picking a closing status here IS the close
                                 (golive#205), and it collects the same target, loss reason, loss notes
                                 and notes the Close panel does, through the same operation. There is no
                                 second route to describe, only a second door.

                                 A CLOSING STATUS, never a list of names: a deployment can rename Won,
                                 and this one already has TWO losing statuses.

                                 AN UNSAVED DEAL GETS NO HINT: it has no status yet, and the open-deal
                                 hint would call it open and point at a Close it cannot have before its
                                 first save. So every hint sits inside the saved-deal block. -->
                            @if (Record.IsSaved) {
                                @if (StatusIsMissing) {
                                    <small class="mjs-field__hint">Missing. This deal's status no longer exists. Pick an open status and save to repair it.</small>
                                } @else if (CurrentStatusIsClosing && !PendingReopenStatusID) {
                                    <small class="mjs-field__hint">Closed. Pick an open status to reopen it, or use Reopen on the Close panel.</small>
                                } @else if (!CurrentStatusIsClosing) {
                                    <small class="mjs-field__hint">Open. Pick a closing status to close the deal, or use Close on the Close panel.</small>
                                }
                            }
                        } @else {
                            <div class="mj-forms-field-value">{{ CurrentStatusName || '—' }}</div>
                        }

                        <!-- OUTSIDE the EditMode gate, deliberately. The outcome of an operation has to
                             outlive the mode it was started in. ConfirmClose ends edit mode BEFORE the
                             close runs, via SaveRecord(true), so by the time these are assigned the gate
                             above is already false: a close that half-succeeded said "Deal closed as Won"
                             and hid "the contract was planned but not created" in the same breath, and
                             the rep only ever saw it by clicking Edit again. The reopen reaches here the
                             same way now that it ends edit mode too.

                             NO BACKTICKS IN HERE: this comment sits inside the component's template
                             literal, and one would end it. -->
                        @if (ActionMessage) {
                            <div class="mjs-reopen__msg" [class.is-error]="ActionFailed">{{ ActionMessage }}</div>
                        }
                        @for (i of ActionIssues; track $index) {
                            <div class="mjs-reopen__issue">{{ i }}</div>
                        }
                        @for (n of ActionInfoNotes; track $index) {
                            <div class="mjs-reopen__note" data-testid="action-note">
                                <i class="fa-solid fa-circle-info" aria-hidden="true"></i> {{ n }}
                            </div>
                        }
                    </div>
                </div>
            </div>
        </mj-collapsible-panel>
        @if (PromoteOpen) {
            <mjs-promote-party-dialog
                [PromoteKind]="PromoteKind"
                (PartyChosen)="OnPromoted($event)"
                (Closed)="ClosePromote()"></mjs-promote-party-dialog>
        }
    `,
})
export class MJSDealPipelinePanel extends MJSDealFieldPanel {
    /** Every active status, loaded once. Filtered for display; see SelectableStatuses. */
    /**
     * A SIGNAL rather than a plain array, and not for style.
     *
     * The host container is OnPush, and nothing marked it dirty when this promise resolved -- the
     * control painted with an empty list and stayed that way until an unrelated click ticked the tree.
     * A ChangeDetectorRef would also fix that, but `inject()` needs an injection context, which means
     * the panel can no longer be constructed in a unit test. A signal read through the template marks
     * the component itself, needs no DI, and leaves `new MJSDealPipelinePanel()` working.
     */
    private readonly statuses = signal<DealStatusOption[]>([]);

    /** Signals for the same reason `statuses` is one — see the note above it. */
    private readonly pipelines = signal<PipelineOption[]>([]);
    private readonly stages = signal<PipelineStageOption[]>([]);

    /** Whether the pipelines have loaded, so an empty list is not read as "no company has a pipeline". `?.` for the `Object.create` suites. */
    private readonly pipelinesLoaded = signal(false);

    /**
     * The `HidePipelines` setting. A signal for the reason `statuses` is one. Starts from the engine when
     * it is already loaded: the form's rail takes this panel's name when it is first built, so a name
     * that changed only after `ngOnInit` read the setting stayed "Pipeline" there.
     */
    public readonly HidePipelines = signal(SalesSettings.HidePipelinesIfLoaded);

    public async ngOnInit(): Promise<void> {
        // BaseFormPanel declares no lifecycle hook, so there is nothing to chain to. Angular calls this
        // on the component regardless of whether the base class has one.
        const settled = await Promise.allSettled([
            LoadDealStatusOptions(undefined, this.Record?.DealStatusTypeID),
            LoadLossReasons(),
            LoadPipelines(),
            LoadPipelineStages(),
            SalesSettings.LoadHidePipelines(),
        ]);
        const valueOf = <T>(r: PromiseSettledResult<T>): T | null =>
            r.status === 'fulfilled' ? r.value : null; // vocabulary-grep-allow: PromiseSettledResult discriminant, not a domain status
        const loadedStatuses = valueOf(settled[0] as PromiseSettledResult<DealStatusOption[]>);
        const loadedReasons = valueOf(settled[1] as PromiseSettledResult<LossReasonOption[]>);
        if (loadedStatuses) {
            this.statuses.set(loadedStatuses);
        }
        if (loadedReasons) {
            this.LossReasons.set(loadedReasons);
        }

        const loadedPipelines = valueOf(settled[2] as PromiseSettledResult<PipelineOption[]>);
        const loadedStages = valueOf(settled[3] as PromiseSettledResult<PipelineStageOption[]>);
        if (loadedPipelines) {
            this.pipelines.set(loadedPipelines);
            this.pipelinesLoaded?.set(true);
        }
        if (loadedStages) {
            this.stages.set(loadedStages);
        }
        this.HidePipelines.set(valueOf(settled[4] as PromiseSettledResult<boolean>) ?? false);
        this.FillDefaultPipeline();

        if (!loadedStatuses || !loadedReasons || !loadedPipelines || !loadedStages) {
            this.ActionFailed = true;
            this.ActionMessage = 'Some of this panel could not load. Reload the page before closing this deal.';
        }
    }

    /* ── Pipeline and stage (bc-aidp-next-golive#291) ───────────────────────── */

    /** The selected company's pipelines, in picker order (#327). */
    public get PipelineOptions(): PipelineOption[] {
        return PipelinesForCompany(this.offeredPipelines, this.SelectedCompanyID);
    }

    /** Every company with a pipeline linked to it, default company first. */
    public get CompanyOptions(): PipelineCompany[] {
        return PipelineCompanies(this.offeredPipelines);
    }

    /** Whether the deal's company is in the Company list, which holds only companies with a pipeline. */
    public get CompanyIsListed(): boolean {
        const id = this.Record?.CompanyID;
        return !id || CompanyHasPipeline(this.offeredPipelines, id);
    }

    /**
     * The Company picker shows when there is a choice to make: several companies, or a deal whose company
     * has no pipeline while another company has one. Without the second, a deal on a company with no
     * pipeline could not be moved off it when only one other company has a pipeline.
     */
    public get ShowCompanyPicker(): boolean {
        return this.CompanyOptions.length > 1 || (!this.CompanyIsListed && this.CompanyOptions.length > 0);
    }

    /** The deal's company name, from the deal or the pipeline links; null when neither has it. */
    public get DealCompanyName(): string | null {
        const id = this.Record?.CompanyID ?? null;
        const listed = this.CompanyOptions.find((c) => c.CompanyID.toLowerCase() === String(id ?? '').toLowerCase());
        return this.Record?.Company || listed?.CompanyName || null;
    }

    /**
     * Why the deal has no pipeline, when that is something other than an unmade choice in a visible
     * Pipeline field: its company has none, no company has one, or pipelines are hidden. Null while the
     * deal has a pipeline, outside edit mode, and until the pipelines load.
     */
    public get NoPipelineHint(): string | null {
        if (!this.Record || this.Record.PipelineID || !this.EditMode || !this.pipelinesLoaded?.()) return null;
        const companyID = this.Record.CompanyID || null;
        const message = NoPipelineMessage({
            HidePipelines: this.HidePipelines(),
            CompanyID: companyID,
            CompanyName: companyID ? this.DealCompanyName : null,
            CompanyHasPipeline: CompanyHasPipeline(this.offeredPipelines, companyID),
            OtherCompanyHasPipeline: this.CompanyOptions.some((c) => c.CompanyID.toLowerCase() !== String(companyID ?? '').toLowerCase()),
        });
        return message === CHOOSE_PIPELINE_MESSAGE ? null : message;
    }

    /**
     * The active pipelines on active links, plus the deal's own pipeline and company when either is
     * retired (bc-aidp-next-golive#423).
     */
    private get offeredPipelines(): PipelineOption[] {
        const id = String(this.Record?.PipelineID ?? '').toLowerCase();
        const company = String(this.Record?.CompanyID ?? '').toLowerCase();
        const isDealsOwn = (p: PipelineOption): boolean =>
            !!id && p.ID.toLowerCase() === id && p.CompanyID.toLowerCase() === company;
        return this.pipelines().filter((p) => (p.IsActive && p.LinkIsActive) || isDealsOwn(p));
    }

    /**
     * The deal's company, else the default company. The company is the rep's choice and is chosen
     * first; a pipeline serves several companies, so it cannot say which one is selected.
     */
    public get SelectedCompanyID(): string | null {
        return InitialCompanyID(this.offeredPipelines, this.Record?.CompanyID ?? null);
    }

    /**
     * Puts a deal with no pipeline on the selected company's default pipeline, writing that company too.
     *
     * A new deal opened with the default company showing in the Company picker and an empty Pipeline, so
     * the rep had to choose a pipeline the company already implied. Keyed on the absent pipeline rather
     * than on newness, as `company-from-pipeline.ts` explains for the company.
     */
    public FillDefaultPipeline(): void {
        if (!this.Record || this.Record.PipelineID || !this.EditMode || !this.FieldEditable('PipelineID')) return;
        const company = this.SelectedCompanyID;
        if (company) this.SetCompany(company);
    }

    /**
     * Sets the deal's company, and moves the deal to the company's default pipeline when its current one
     * does not serve that company (which clears a stage the old pipeline owned). With pipelines hidden the
     * deal always moves to the default, since the rep has no other way to choose a pipeline.
     */
    public SetCompany(companyID: string | null): void {
        if (!this.Record || !companyID) return;
        this.Record.CompanyID = companyID;
        const fallback = CompanyDefaultPipeline(this.offeredPipelines, companyID);
        const keep = !this.HidePipelines() && PipelineServesCompany(this.offeredPipelines, this.Record.PipelineID ?? null, companyID);
        if (fallback && !keep && fallback.ID.toLowerCase() !== String(this.Record.PipelineID ?? '').toLowerCase()) {
            this.SetPipeline(fallback.ID);
        }
        // The Bill.com customer is per company.
        if (this.Record.AccountID) void this.CheckBillComCustomer();
    }

    public PipelineText(pipeline: PipelineOption): string {
        return PipelineLabel(pipeline);
    }

    public CompanyText(company: PipelineCompany): string {
        return CompanyLabel(company);
    }

    /**
     * The stages of the deal's CURRENT pipeline, and nothing else.
     *
     * MJ's `<mj-form-field>` renders a foreign key as an unfiltered dropdown off the related entity,
     * so Stage listed every stage in the system — D2C's three and sixteen legacy pipelines' alongside
     * B2B's six. A deal could be positioned in another pipeline's process, and the server then took
     * that stage's probability, forecast category and status. Same defect as golive#205's status
     * dropdown, same answer: a control that offers only what is valid.
     *
     * Empty until a pipeline is chosen, which is what keeps the control disabled on a new deal — the
     * workspace behaves the same way and it is the reason testers were told to use it instead.
     *
     * Stages whose status locks the deal are left out, as on the board: picking one left the deal open
     * at a closing stage. Closing goes through the Close action. See `SelectableStages`.
     */
    public get StagesForCurrentPipeline(): PipelineStageOption[] {
        const pipelineID = this.Record?.PipelineID;
        if (!pipelineID) return [];
        const key = String(pipelineID).toLowerCase();
        const inPipeline = this.stages().filter((s) => s.PipelineID.toLowerCase() === key);
        return SelectableStages(inPipeline, this.statuses(), this.Record?.PipelineStageID);
    }

    /** No pipeline, or a pipeline whose stages have not loaded, leaves nothing to pick from. */
    public get StageIsEditable(): boolean {
        return this.StagesForCurrentPipeline.length > 0;
    }

    /**
     * Choosing a pipeline also chooses which stages exist, so it cannot be a plain field binding.
     *
     * The deal keeps its company. The picker offers only the selected company's pipelines, so they
     * agree; the one case they do not is a deal with no company yet (a new deal, or the Company picker
     * hidden because one company has every pipeline), which takes the selected company.
     * `DealEntityServer` refuses a company the pipeline is not linked to.
     */
    public SetPipeline(pipelineID: string | null): void {
        if (!this.Record) return;
        this.Record.PipelineID = pipelineID as string;
        const company = this.SelectedCompanyID;
        if (!this.Record.CompanyID && company && PipelineServesCompany(this.offeredPipelines, pipelineID, company)) {
            this.Record.CompanyID = company;
        }

        // A stage from the previous pipeline is meaningless now. Cleared rather than remapped: there
        // is no honest translation from one pipeline's process to another's, which is the same
        // reasoning that makes the server REFUSE a mismatch instead of correcting it.
        const stages = this.StagesForCurrentPipeline;
        if (!stages.some((st) => st.ID.toLowerCase() === String(this.Record?.PipelineStageID ?? '').toLowerCase())) {
            this.Record.PipelineStageID = null as unknown as string;
        }
        // The Bill.com check reads the deal's pipeline too.
        if (this.Record.AccountID) void this.CheckBillComCustomer();
    }

    /**
     * The stage's `Probability` and `ForecastCategoryTypeID` are the SERVER's to apply, and this does
     * not write them — `applyStageDefaults` guards a rep-typed probability that this would destroy
     * before the server ever saw it. `OnStageChange` in the workspace records the same decision.
     */
    public SetStage(stageID: string | null): void {
        if (!this.Record) return;
        this.Record.PipelineStageID = stageID as unknown as string;
    }

    /**
     * The line under Probability or Forecast category after a saved deal moves stage, saying what the
     * save will write there (sales#247). Null for every other field and whenever the save writes nothing.
     */
    public StageMoveHint(fieldName: string): string | null {
        if (fieldName !== 'Probability' && fieldName !== 'ForecastCategoryTypeID') return null;
        return this.StageMoveHints[fieldName];
    }

    public get StageMoveHints(): StageMoveHints {
        const rec = this.Record;
        if (!rec) return { Probability: null, ForecastCategoryTypeID: null };
        return StageMoveHintsFor(
            {
                IsSaved: rec.IsSaved,
                PipelineStageID: rec.PipelineStageID ?? null,
                LoadedStageID: (rec.GetFieldByName('PipelineStageID')?.OldValue as string | null | undefined) ?? null,
                ProbabilityEdited: !!rec.GetFieldByName('Probability')?.Dirty,
                ForecastCategoryEdited: !!rec.GetFieldByName('ForecastCategoryTypeID')?.Dirty,
                Probability: rec.Probability ?? null,
                ForecastCategoryTypeID: rec.ForecastCategoryTypeID ?? null,
            },
            this.stages(),
        );
    }

    /** Ids round-trip through JSON in both cases, so the select compares them the way the rest does. */
    public CompareID = (a: unknown, b: unknown): boolean =>
        String(a ?? '').toLowerCase() === String(b ?? '').toLowerCase();

    /**
     * What the read-only rendering shows. Resolved from the loaded lists rather than from the record's
     * virtual name column, so a stage belonging to ANOTHER pipeline still reads as its own name rather
     * than as a blank — a deal in that state is exactly the one whose stage a reader needs to see.
     */
    public get CurrentPipelineName(): string | null {
        const id = String(this.Record?.PipelineID ?? '').toLowerCase();
        if (!id) return null;
        const company = String(this.Record?.CompanyID ?? '').toLowerCase();
        const rows = this.pipelines().filter((p) => p.ID.toLowerCase() === id);
        const pipeline = rows.find((p) => p.CompanyID.toLowerCase() === company) ?? rows[0];
        return pipeline ? PipelineLabel(pipeline) : null;
    }

    public get CurrentStageName(): string | null {
        const id = String(this.Record?.PipelineStageID ?? '').toLowerCase();
        if (!id) return null;
        return this.stages().find((st) => st.ID.toLowerCase() === id)?.Name ?? null;
    }

    /**
     * The loaded row for the deal's current status, or null when the list does not contain it.
     *
     * One resolver, so every question below answers from the same place. Null has two causes and the
     * callers treat them alike, deliberately: the list has not resolved yet, or the deal sits in a
     * status an admin has since deactivated (the loader filters IsActive = 1). In both cases the
     * honest answer is "not known", never "not closing".
     */
    private get currentStatus(): DealStatusOption | null {
        const id = String(this.Record?.DealStatusTypeID ?? '').toLowerCase();
        if (!id) return null;
        return this.statuses().find((s) => s.ID.toLowerCase() === id) ?? null;
    }

    /**
     * Angular's select matches the model against each option by strict identity, while every getter
     * here lowercases both sides because ids arrive cased either way. Without this the control renders
     * with nothing selected on a deal that plainly has a status, while read mode two lines below shows
     * the name correctly -- one record answering differently in two places.
     */
    public readonly CompareStatus = (a: unknown, b: unknown): boolean =>
        String(a ?? '').toLowerCase() === String(b ?? '').toLowerCase();

    /**
     * The statuses a user may pick DIRECTLY — the non-locking ones.
     *
     * By FLAG, never by name, and `LocksDeal` specifically: that is the flag the server's refusal
     * reads, so this control and the save cannot disagree about which statuses are pickable.
     *
     * NOT the predicate the deal workspace uses -- it filters !IsWon && !IsLost. The two coincide on
     * today's seed and diverge on a status that locks without being either: the workspace would offer
     * it as an ordinary field write, and the server would run a full close on it. Said this way round
     * because an earlier version of this comment asserted a parity that does not exist; migrating the
     * workspace onto the flag is its own change.
     */
    public get SelectableStatuses(): DealStatusOption[] {
        // Only ACTIVE statuses may be picked as a target (#461); the deal's own deactivated status row
        // stays in `statuses()` so `currentStatus`, `CurrentStatusName`, `CurrentStatusIsClosing` and
        // `StatusIsEditable` still resolve it and let a closed deal in a deactivated status be reopened.
        const active = this.statuses().filter((s) => s.IsActive !== false);
        // A CLOSED deal may only move to a non-locking status, and that move is a reopen. Offering it
        // another closing status would be neither a close nor a reopen, and the server has no path for it.
        // A deal whose status row is gone may only move to an open one too: the server refuses a close
        // from a status it cannot read (#402).
        if (this.CurrentStatusIsClosing || this.StatusIsMissing) {
            return active.filter((s) => !s.LocksDeal);
        }
        return active;
    }

    /** The display name of whatever status the deal currently holds. */
    public get CurrentStatusName(): string {
        return this.currentStatus?.Name ?? '';
    }

    /** True when the deal already sits in a closing status, so the control is showing a frozen value. */
    public get CurrentStatusIsClosing(): boolean {
        return this.currentStatus?.LocksDeal === true;
    }

    /**
     * EDITABLE ON A LOCKED DEAL TOO, which is golive#205 D9 and #206 item 3 asking for the same thing:
     * "Deal Status should stay editable so the deal can be set back to Open, which is how a closed deal
     * is reopened."
     *
     * What makes that safe is that picking an open status here does NOT write it. {@link SetStatus}
     * holds the pick and routes it into `Sales.ReopenDeal` instead, which is the audited way through,
     * and the operation moves the status itself.
     *
     * THE SERVER WOULD NOW COPE EITHER WAY ── a status write out of a locking status is a reopen the
     * entity server runs for itself, which `close-deal.CD27` measures. Routing through the operation is
     * still what this panel does, because a reopen the server runs on its own behalf has to invent a
     * reason, and the one thing a person reopening a deal can supply that nothing else can is why.
     *
     * STILL FAILS CLOSED on a status it cannot resolve: an unknown status means the lock state is
     * unknown, and offering either path on that is guessing.
     */
    public get StatusIsEditable(): boolean {
        if (this.Busy) return false;                               // one in flight
        if (this.statuses().length === 0) return false;                 // list never resolved
        if (this.StatusIsMissing) return true;                          // the repair, see below
        if (this.Record?.IsSaved && !this.currentStatus) return false;  // status not in the active list
        return true;
    }

    /**
     * The deal's status row no longer exists, as the form's lock resolver reports it (#402).
     *
     * The deal is locked and the notice says to set the status to an open one. The server allows
     * exactly that write (`DealEntityServer.checkCloseLock`'s status repair), so the control is
     * offered with the open statuses only. Not to be confused with a status the list merely does not
     * contain -- a DEACTIVATED row still exists, says whether it locks, and stays read-only here.
     */
    public get StatusIsMissing(): boolean {
        const form = this.FormComponent as unknown as Partial<DealFormLockState> | undefined;
        return this.Record?.IsSaved === true && form?.IsStatusMissing === true;
    }

    public SetStatus(id: string | null): void {
        if (!this.Record) return;
        /**
         * The blank option exists so a NEW deal can start without a status. Writing it to a SAVED deal
         * clears the column, and the server cannot put it back: the opening default is creation-only,
         * and applyStageDefaults sees a deliberate null as caller-supplied and leaves it alone. The
         * result is the state DealEntityServer's own comment calls fatal -- a deal every IsOpen/IsWon
         * rollup skips. The option is disabled in the template as well; this is the half that does not
         * depend on a template being right.
         */
        if (id === null && this.Record.IsSaved) return;
        /**
         * ON A CLOSED DEAL THIS IS A REOPEN REQUEST, not a field edit. Writing the status directly
         * would unlock the deal with none of the reopen having run -- no event, stamps still set, order
         * still voided -- and nothing downstream would refuse it. So the pick is held, the reason is
         * asked for, and `Sales.ReopenDeal` performs the status change.
         */
        if (this.CurrentStatusIsClosing) {
            this.PendingReopenStatusID = id;
            this.ReopenReason = '';
            this.ActionMessage = '';
            this.ActionIssues = [];
            this.ActionInfoNotes = [];
            this.ActionFailed = false;
            return;
        }
        /**
         * AND A CLOSING PICK IS A CLOSE REQUEST, for the same reason (golive#205: "Changing Deal Status
         * to Won or Lost should close the deal properly").
         *
         * The server would now run the close on a bare write — `close-deal.CD27` measures that — so this
         * is not the last line of defence it once was. What it is for is the LOSS REASON. A Lost close
         * needs one, the panel has not collected it at the moment of the pick, and a status write
         * without it is refused outright before anything is saved. Holding the pick is how the reason
         * gets collected, and it is the same reason `ConfirmClose` exists rather than a plain write.
         */
        const picked = this.statuses().find((s) => s.ID.toLowerCase() === String(id).toLowerCase());
        if (picked?.LocksDeal) {
            this.PendingCloseStatusID = picked.ID;
            this.CloseDate = this.TodayBusinessDay;
            this.LossReasonID = null;
            this.LossNotes = '';
            this.CloseNotes = '';
            this.ActionMessage = '';
            this.ActionIssues = [];
            this.ActionInfoNotes = [];
            this.ActionFailed = false;
            return;
        }
        this.Record.DealStatusTypeID = id;
    }

    /* -- Closing from the Status control (golive#205, #571, #515) ------------------------ */

    /** The closing status the user picked on an open deal, held until the close is confirmed. */
    public PendingCloseStatusID: string | null = null;
    public CloseDate = '';
    public LossReasonID: string | null = null;
    public LossNotes = '';
    public CloseNotes = '';
    public readonly LossReasons = signal<LossReasonOption[]>([]);

    public get TodayBusinessDay(): string {
        return BusinessTimeZoneEngine.Instance.Today(this.Record?.CompanyID ?? undefined);
    }

    public get CloseDateLabel(): string {
        if (this.PendingCloseStatus?.IsWon) return 'Won date';
        if (this.PendingCloseStatus?.IsLost) return 'Lost date';
        return 'Close date';
    }

    public get CloseDatePriorMonthWarning(): string | null {
        return ValidateCloseDate(this.CloseDate, this.TodayBusinessDay, false).PriorMonthWarning;
    }

    public get PendingCloseStatus(): DealStatusOption | null {
        const id = String(this.PendingCloseStatusID ?? '').toLowerCase();
        if (!id) return null;
        return this.statuses().find((s) => s.ID.toLowerCase() === id) ?? null;
    }

    public get PendingCloseStatusName(): string {
        return this.PendingCloseStatus?.Name ?? '';
    }

    public get LossReasonRequiresNotes(): boolean {
        return this.LossReasons().find((r) => r.ID === this.LossReasonID)?.RequiresNotes === true;
    }

    /** The shared rule, so this surface and the Close panel cannot disagree about a complete close. */
    public get CanConfirmClose(): boolean {
        if (this.Busy) return false;
        if (!ValidateCloseDate(this.CloseDate, this.TodayBusinessDay, false).Valid) return false;
        return CloseDetailComplete(this.PendingCloseStatus, this.LossReasonID, this.LossNotes, this.LossReasons());
    }

    /** Why the close button is disabled, shown under it; null while it is enabled or busy (#371 item 6). */
    public get CloseBlockedReason(): string | null {
        if (this.Busy) return null;
        const dateCheck = ValidateCloseDate(this.CloseDate, this.TodayBusinessDay, false);
        if (!dateCheck.Valid && dateCheck.Error) return dateCheck.Error;
        return CloseDetailMissing(this.PendingCloseStatus, this.LossReasonID, this.LossNotes, this.LossReasons());
    }

    /** A reason that no longer needs notes must not carry the old ones into the close. */
    public OnLossReasonChange(): void {
        if (!this.LossReasonRequiresNotes) {
            this.LossNotes = '';
        }
    }

    public CancelClose(): void {
        this.PendingCloseStatusID = null;
        this.CloseDate = '';
        this.LossReasonID = null;
        this.LossNotes = '';
        this.CloseNotes = '';
        this.ActionMessage = '';
        this.ActionIssues = [];
        this.ActionInfoNotes = [];
        this.ActionFailed = false;
    }

    public async ConfirmClose(): Promise<void> {
        const target = this.PendingCloseStatus;
        if (!this.CanConfirmClose || !this.Record || !target) return;
        this.Busy = true;
        this.ActionMessage = '';
        this.ActionIssues = [];
        this.ActionInfoNotes = [];
        try {
            /**
             * UNSAVED EDITS ARE SAVED FIRST. A close routes the deal's lines, so closing the persisted
             * state would build an order from data the user is not looking at. `true` ends edit mode,
             * which is what lets the refresh below actually run -- `canRefreshRecord()` is
             * `record && IsSaved && !EditMode`.
             */
            if (this.EditMode || this.Record.Dirty) {
                if (!(await this.FormComponent.SaveRecord(true))) {
                    this.ActionFailed = true;
                    this.ActionMessage = 'The deal could not be saved, so it was not closed. Fix the errors above and try again.';
                    return;
                }
            }
            const result = await RunClose({
                dealID: this.Record.ID,
                target,
                lossReasonID: this.LossReasonID,
                lossNotes: this.LossNotes,
                notes: this.CloseNotes,
                actualCloseDate: this.CloseDate.trim() || null,
            });
            this.ActionFailed = !result.ok;
            this.ActionMessage = result.message;
            this.ActionIssues = result.issues;
            this.ActionInfoNotes = result.notes;
            if (result.ok) {
                this.CancelPendingOnly();
                await this.refreshQuietly();
            }
        } finally {
            this.Busy = false;
        }
    }

    /** Clears the pending pick without wiping the message the caller just set. */
    private CancelPendingOnly(): void {
        this.PendingCloseStatusID = null;
        this.LossReasonID = null;
        this.LossNotes = '';
        this.CloseNotes = '';
    }

    private async refreshQuietly(): Promise<void> {
        // The operation has committed by here; a reload that throws is a stale screen, not a failure,
        // and must not rewrite the message above it.
        try {
            await this.FormComponent.RefreshRecord();
        } catch {
            this.ActionIssues = [...this.ActionIssues, 'The deal was updated, but this page could not reload. Refresh to see it.'];
        }
    }

    /* -- Reopening from the Status control (golive#205 D9) ------------------------------- */

    /** The open status the user picked on a closed deal, held until they give a reason. */
    public PendingReopenStatusID: string | null = null;
    public ReopenReason = '';
    public Busy = false;
    public ActionMessage = '';
    public ActionFailed = false;
    public ActionIssues: string[] = [];
    public ActionInfoNotes: string[] = [];

    public get PendingReopenStatusName(): string {
        const id = String(this.PendingReopenStatusID ?? '').toLowerCase();
        return this.statuses().find((s) => s.ID.toLowerCase() === id)?.Name ?? '';
    }

    /**
     * Confirmable as soon as a target is picked. The reason is NOT part of this test.
     *
     * golive#205: "No reopen reason should be required in this path." `Sales.ReopenDeal` still refuses
     * a blank one -- CD10 pins that, and it is right for an API or agent caller, where an unexplained
     * reopen has no human at the other end to have meant anything by it. This path always sends one,
     * so both hold: nobody is made to type, and nothing lands unexplained.
     */
    public get CanConfirmReopen(): boolean {
        return !this.Busy && !!this.PendingReopenStatusID;
    }

    /** See the module-level {@link ReopenReasonOrDefault}: one rule, both panels. */
    public ResolvedReopenReason(): string {
        return ReopenReasonOrDefault(this.ReopenReason, this.PendingReopenStatusName);
    }

    public CancelReopen(): void {
        this.PendingReopenStatusID = null;
        this.ReopenReason = '';
        this.ActionMessage = '';
        this.ActionIssues = [];
        this.ActionInfoNotes = [];
        this.ActionFailed = false;
    }

    public async ConfirmReopen(): Promise<void> {
        if (!this.CanConfirmReopen || !this.Record) return;
        this.Busy = true;
        this.ActionMessage = '';
        this.ActionIssues = [];
        this.ActionInfoNotes = [];
        try {
            /**
             * WHAT THE USER TYPED IS SAVED FIRST -- see {@link MJSDealFieldPanel.SaveBeforeReload} for
             * why that is legal under the close lock, which this method's own comment used to deny.
             *
             * BEFORE THE OPERATION, NEVER AFTER, and the order is the load-bearing part. Once
             * `Sales.ReopenDeal` has committed, this record still holds the CLOSED status in both
             * `Value` and `OldValue` -- the operation moved the ROW, not the copy in the browser, and
             * {@link SetStatus} only ever HELD the pick. A save at that point writes the stale closing
             * status straight back over the reopened row.
             *
             * AND NOTHING WOULD REFUSE IT, which is what makes the ordering a correctness matter rather
             * than a tidiness one. Both halves of the status field are equal, so it is CLEAN:
             * `planStatusTransition` returns null on `!field?.Dirty` and never runs the close, and the
             * golive#205 trigger therefore never sees this at all. The write still happens — an MJ update
             * sends every field with `AllowUpdateAPI` and applies no dirty filter — so the row ends up
             * closed again with `ClosedAt` still cleared by the reopen, and no refusal anywhere. It is
             * the shape of the defect #205 was filed about, arrived at by the one route #205's own guard
             * cannot cover. The refresh below is the only thing that may follow the operation.
             */
            if (!(await this.SaveBeforeReload())) {
                this.ActionFailed = true;
                this.ActionMessage =
                    'Your unsaved changes could not be saved, so the deal was not reopened. Fix the errors above and try again.';
                return;
            }
            const result = await RunReopen(this.Record.ID, this.ResolvedReopenReason(), this.PendingReopenStatusID);
            this.ActionFailed = !result.ok;
            this.ActionMessage = result.message;
            this.ActionIssues = result.issues;
            this.ActionInfoNotes = result.notes;
            if (result.ok) {
                this.PendingReopenStatusID = null;
                this.ReopenReason = '';
                /**
                 * EDIT MODE HAS TO END BEFORE THE RELOAD, and that is load-bearing rather than tidy.
                 *
                 * `BaseFormComponent.canRefreshRecord()` is `record && record.IsSaved && !this.EditMode`,
                 * and this control renders ONLY inside `@if (EditMode)` -- so EVERY reopen that reaches
                 * here started in edit mode, `RefreshRecord()` returned false, and the form went on
                 * showing a Won, locked deal the server had already reopened: stale badges, stale stage,
                 * and a lock notice telling the user to reopen a deal that was open. It returns false
                 * rather than throwing, so the catch below never covered it either.
                 *
                 * A BARE `EndEditMode()` AND NOT `SaveRecord(true)`, but no longer because saving is
                 * forbidden here -- it is not, and {@link MJSDealFieldPanel.SaveBeforeReload} above has
                 * already done it. This call is what covers the case that method deliberately skips: a
                 * reopen with nothing dirty saves nothing, so nothing has ended edit mode yet, and
                 * without this the refresh below would reload nothing.
                 *
                 * It is a no-op on the path where the save ran -- `SaveRecord(true)` ends edit mode
                 * itself -- and calling it anyway is cheaper than asking which path we are on.
                 */
                this.FormComponent.EndEditMode();
                // The reopen is committed by now; a reload that throws afterwards is a stale screen,
                // not a failed reopen, so it must not rewrite the message above.
                try {
                    await this.FormComponent.RefreshRecord();
                } catch {
                    this.ActionIssues = [...this.ActionIssues, 'The deal was reopened, but this page could not reload. Refresh to see it.'];
                }
            }
        } finally {
            this.Busy = false;
        }
    }

    /**
     * WHILE THE DEAL IS BEING CREATED, THIS PANEL IS THE WHOLE FORM.
     *
     * Left-nav opens a new deal on Pipeline, not Overview, and what decides that sits in MJ's chrome
     * layer where an app cannot reach it (MemberJunction/MJ#4618). Rather than scatter the creation
     * fields across rail items a rep has to go and find, they are gathered into the one they land on.
     *
     * TWO THINGS CHANGE WHILE UNSAVED, both about not asking for work that is either about to be undone
     * or cannot be done yet:
     *
     *  - only the pipeline choices a REP makes are shown. Stage, forecast category and probability are
     *    derived by the server from the stage on create, so offering them invites someone to set values
     *    that are immediately overwritten. On a new deal this panel used to show exactly those three
     *    and neither of the two that matter, which was precisely backwards.
     *  - the party fields are borrowed, so the customer is set here too. The party panel drops exactly
     *    these for as long as this shows them — one binding per column, never two (golive#189/#190).
     *
     * Absence is not the same state as unsaved: a panel with no record at all gets the full list.
     */
    public get Fields(): DealFieldSpec[] {
        if (!this.Record || this.Record.IsSaved) return [...PIPELINE_FIELDS];
        return [
            ...PIPELINE_FIELDS.filter((f) => CREATION_PIPELINE_FIELDS.includes(f.name)),
            ...PARTY_FIELDS.filter((f) => CREATION_PARTY_FIELDS.includes(f.name)),
        ];
    }
}

const PIPELINE_FIELDS: readonly DealFieldSpec[] = [
        // Name and DealNumber are deliberately NOT here. The hero directly above this panel already
        // renders Name as an editable field in edit mode, and shows DealNumber beneath the title once
        // the server has assigned one. Listing them again gave the form two inputs bound to the same
        // column, and offered an empty textbox for a value the user does not get to choose.
        // PipelineID and PipelineStageID are NOT here: both are rendered as dedicated controls in
        // the template above, for the reason stated there (golive#291). Listing them here too would
        // give the panel two controls bound to one column, the way Name and DealNumber once were.
        { name: 'DealTypeID', type: 'textbox', link: 'Record' },
        { name: 'ForecastCategoryTypeID', type: 'textbox', link: 'Record' },
        { name: 'Probability', type: 'number' },
        // The business creation date the deal ages from (#532). Beside the forecast fields, because
        // aging is read alongside them. NOT a mirror of `__mj_CreatedAt`: that column is the immutable
        // row stamp, and for an imported deal it holds import day rather than deal day. This one is the
        // editable business fact, which is why it is offered here at all.
        //
        // `datepicker` RENDERS `<input type="date">`, SO EDITING DROPS THE TIME. `mj-form-field` reads
        // the value through `DateInputValue` (`toISOString().split('T')[0]`) and writes it back through
        // `OnDateChange` (`new Date('2026-11-04')`, i.e. midnight UTC), so a rep who edits this field
        // collapses its stored time. Accepted deliberately: the `GETUTCDATE()` default stores full
        // precision, only a manual edit coarsens it, and aging is day-grained either way. MJ's
        // form-field has no date+time type on the 6.1 LTS line (its Type union ends at `numerictextbox`)
        // and this app may not grow a second editable control for a field the shared one already owns.
        // Revisit when an MJ `datetimepicker` lands.
        { name: 'CreationDate', type: 'datepicker' },
        // Beside stage and probability, where a rep forecasting the deal looks for it. It sat in
        // Commercial, and a rep who could not find it typed the expected day into Actual Close Date
        // instead (#252). One binding: it is no longer in COMMERCIAL_FIELDS.
        { name: 'ExpectedCloseDate', type: 'datepicker' },
        // Where the deal came from, with the pipeline fields rather than in Motion, where sales did not
        // look for it. The detail is the specific event, campaign or person within that channel, free
        // text carried over from the CRM the deals were imported from.
        { name: 'LeadSourceTypeID', type: 'textbox', link: 'Record' },
        { name: 'LeadSourceDetail', type: 'textbox' },
];

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-party',
    skipNullKeyWarning: true,
    metadata: { entity: E, slot: 'after-fields', sortKey: 80, contributionKey: 'party', inclusion: 'Primary' },
})
@Component({
    selector: 'mjs-deal-party-panel',
    standalone: true,
    encapsulation: ViewEncapsulation.None,
    imports: [CommonModule, FormsModule, BaseFormsModule, MJSFieldHelpDirective, PartyFieldComponent, MJSPromotePartyDialog],
    styles: [FIELD_STYLES, PROMOTE_LINK_STYLES],
    template: `
        <mj-collapsible-panel SectionKey="party" SectionName="Account &amp; people" Icon="fa-solid fa-building"
            [Form]="FormComponent" [FormContext]="FormContext">
            <div class="mjs-fields">
                @for (f of Fields; track FieldTrackKey(f)) {
                    <div class="mjs-field" [class.mjs-field--span]="f.span" [attr.data-field]="f.name" [mjsFieldHelp]="Help(f.name)">
                        @if (ShowsOwnerPicker(f)) {
                            <!-- THE OWNER IS CHANGED THROUGH THE DEAL TEAM, never typed. The column is a
                                 server-maintained stamp; SetOwner swaps the owner-role team row and the
                                 server derives the stamp from it on save. Saved deals only: a new deal
                                 takes its creator as owner by default, and SetOwner reads the team first. -->
                            <div class="mj-forms-field mj-forms-field--editing">
                                <label class="mj-forms-field-label" for="mjs-deal-owner">{{ OwnerLabel }}</label>
                                <select id="mjs-deal-owner" data-testid="deal-owner-picker"
                                        [ngModel]="Record.OwnerEmployeeID" (ngModelChange)="OnOwnerChange($event)"
                                        [compareWith]="CompareID">
                                    <option [ngValue]="null">— choose —</option>
                                    @for (e of OwnerOptions(); track e.ID) {
                                        <option [ngValue]="e.ID">{{ e.Name }}</option>
                                    }
                                </select>
                                <small class="mjs-field__hint">Recorded on the deal team as owner.</small>
                                @if (OwnerError()) {
                                    <small class="mjs-field__hint" data-testid="deal-owner-error">{{ OwnerError() }}</small>
                                }
                            </div>
                        } @else if (f.party) {
                            <bizapps-party-field [Record]="Record" [FieldName]="f.name" [Kind]="f.party.Kind" [QueryName]="f.party.QueryName"
                                [EditMode]="EditMode && FieldEditable(f.name)" [FormContext]="FormContext"
                                [AllowCreate]="false"
                                (ValueChange)="OnFieldValueChange($event)" (Navigate)="FormComponent.OnFormNavigate($event)"></bizapps-party-field>
                            @if (EditMode && FieldEditable(f.name) && PromotableFieldKind(f)) {
                                <!-- The picker only offers organizations and people that ALREADY have a
                                     sales row, because it cannot mark a row unselectable (PL1/PL3). This
                                     is the way to the ones it leaves out, so the rep reaches the existing
                                     record instead of creating a second one (golive#259). -->
                                <!-- A STATIC testid, scoped by the enclosing data-field. Built as
                                     'deal-promote-' + kind it was greppable by nobody and invisible to
                                     assert-harness-selectors, which collects literal data-testid only. -->
                                <button type="button" class="mjs-promote-link"
                                        data-testid="deal-promote-party"
                                        (click)="OpenPromote(f)">{{ PromoteLinkFor(f) }}</button>
                            }
                        } @else {
                            <mj-form-field [Record]="Record" [ShowLabel]="true" [FieldName]="f.name" [Type]="f.type"
                                [EditMode]="EditMode && FieldEditable(f.name)" [FormContext]="FormContext" [LinkType]="f.link ?? 'None'"
                                (ValueChange)="OnFieldValueChange($event)" (Navigate)="FormComponent.OnFormNavigate($event)"></mj-form-field>
                            @if (EditMode && f.name === 'CompanyID') {
                                <small class="mjs-field__hint" data-testid="deal-company-hint">Change it with Company, beside the deal's stage.</small>
                            }
                        }
                    </div>
                }
                <!-- Where the rest of the people on a deal go (golive#428). Saved deals only: both
                     sections say "Save the deal first" until then. -->
                @if (ShowsMorePeoplePointer) {
                    <small class="mjs-field__hint mjs-field--span" data-testid="deal-party-more-people">Add more customer contacts under Customer contacts. Add colleagues under Internal team.</small>
                }
                @if (AccountDefaultsError()) {
                    <div class="mjs-hint" data-testid="account-defaults-error">{{ AccountDefaultsError() }}</div>
                }
                @if (BillComCustomerWarning()) {
                    <div class="mjs-hint mjs-hint--warning" role="status" data-testid="account-billcom-warning">
                        <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> {{ BillComCustomerWarning() }}
                    </div>
                }
            </div>
        </mj-collapsible-panel>
        @if (PromoteOpen) {
            <mjs-promote-party-dialog
                [PromoteKind]="PromoteKind"
                (PartyChosen)="OnPromoted($event)"
                (Closed)="ClosePromote()"></mjs-promote-party-dialog>
        }
    `,
})
export class MJSDealPartyPanel extends MJSDealFieldPanel {
    /**
     * The line pointing to Customer contacts and Internal team (golive#428). Saved deals only: until
     * then both sections say "Save the deal first", and this panel has lent its contact fields to the
     * Overview. A hint, not a panel body, so it has no empty state of its own.
     */
    public get ShowsMorePeoplePointer(): boolean {
        return this.Record?.IsSaved === true;
    }

    /**
     * Record links on these fields emit `Navigate` from `mj-form-field`. That output must be
     * forwarded to `FormComponent.OnFormNavigate`, which Explorer maps onto
     * `NavigationService.OpenEntityRecord`. Without the binding the cells look like links and
     * do nothing — the Overview / hero buttons already go through this path.
     */
    /**
     * While the deal is UNSAVED the Overview renders the party fields a person sets, so this panel
     * drops exactly those — one binding per column, never two.
     *
     * FILTERED BY THE SHARED LIST, not by restating three names. `CREATION_PARTY_FIELDS` is what the
     * Overview iterates, so a field added there leaves here automatically and the two cannot end up
     * both claiming it.
     *
     * The server-maintained pair stays either way. On a new deal both are empty, which is honest:
     * Company fills itself from the pipeline on save, and Owner comes from the deal team — which
     * cannot be edited until the deal exists.
     */
    public get Fields(): DealFieldSpec[] {
        // NO RECORD MEANS NO BORROW. `Record?.IsSaved` alone read undefined as "unsaved" and handed
        // back the filtered list to a panel that had no deal at all — hiding fields on the strength of
        // a record nobody had set yet. The borrow is a fact about an UNSAVED DEAL, not about absence.
        if (!this.Record || this.Record.IsSaved) return [...PARTY_FIELDS];
        return PARTY_FIELDS.filter((f) => !CREATION_PARTY_FIELDS.includes(f.name));
    }

    /* ── Owner picker (#253) ───────────────────────────────────────────────── */

    /** Active employees for the owner picker. A signal for the reason the Pipeline panel's lists are. */
    public readonly OwnerOptions = signal<EmployeeOption[]>([]);
    /** Why the last owner change did not apply, or null. */
    public readonly OwnerError = signal<string | null>(null);

    public async ngOnInit(): Promise<void> {
        const loaded = await LoadEmployees();
        if (loaded) {
            this.OwnerOptions.set(loaded);
        } else {
            this.OwnerError.set('The employee list could not load. Reload the page to change the owner.');
        }
    }

    /**
     * Whether the owner field renders as the picker rather than as the read-only stamp.
     *
     * Available on BOTH new and saved deals (golive#416): `SetOwner` works on an unsaved deal by
     * staging the owner team row in memory (bypassing the server's creator default), and on a closed
     * deal reassigning a rep is record-keeping (golive#206).
     */
    public ShowsOwnerPicker(f: DealFieldSpec): boolean {
        return f.name === 'OwnerEmployeeID' && this.EditMode;
    }

    /** The owner field's label, read from metadata like every other label. */
    /** "Owner", as the deal hero says. The column's own display name is "Owner Employee ID". */
    public readonly OwnerLabel = 'Owner';

    /**
     * Records the new owner through the deal team, never by writing `OwnerEmployeeID`: `SetOwner` swaps
     * the owner-role team row, and the server derives the stamp from it when the deal is saved.
     */
    public async OnOwnerChange(employeeID: string | null): Promise<void> {
        if (!this.Record) return;
        this.OwnerError.set(null);
        try {
            await this.Record.SetOwner(employeeID);
        } catch (err) {
            const reason = err instanceof Error ? err.message : String(err);
            this.OwnerError.set(`The owner was not changed: ${reason}`);
        }
    }

    public CompareID = (a: unknown, b: unknown): boolean =>
        String(a ?? '').toLowerCase() === String(b ?? '').toLowerCase();
}

/**
 * The Commercial section's fields, at module scope for the reason `PARTY_FIELDS` is: `Object.create`
 * -- how these panels are built in tests, because they inject nothing -- does NOT run property
 * initializers, so an instance-level array reads as `undefined` there. A getter over a module constant
 * has neither problem, and `FieldEditable` already guards with `this.Fields?.` because of it.
 *
 * `CurrencyID` CARRIES A LINK as of bc-aidp-next-golive#259 item 3. It rendered as a plain text box
 * because the column is a SOFT reference to accounting's currency table and CodeGen therefore set no
 * related entity; the soft FK now ships as metadata (`metadata/entity-fields/.deal-currency-soft-fk.json`),
 * which is what lets `LinkType='Record'` resolve the currency's name here and offer a picker in edit
 * mode instead of an empty box.
 */
const COMMERCIAL_FIELDS: DealFieldSpec[] = [
    { name: 'Amount', type: 'number', currency: true },
    { name: 'CurrencyID', type: 'textbox', link: 'Record' },
    { name: 'TermMonths', type: 'number' },
    { name: 'EstimatedProjectWeeks', type: 'number' },
    { name: 'MRR', type: 'number', currency: true },
    { name: 'ARR', type: 'number', currency: true },
    { name: 'StartDate', type: 'datepicker' },
    { name: 'ExecutionDate', type: 'datepicker' },
    { name: 'AutoRenew', type: 'checkbox' },
    { name: 'PaymentMethod', type: 'textbox' },
    { name: 'Description', type: 'textarea', span: true },
];

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-commercial',
    skipNullKeyWarning: true,
    metadata: { entity: E, slot: 'after-fields', sortKey: 70, contributionKey: 'commercial', inclusion: 'Primary' },
})
@Component({
    selector: 'mjs-deal-commercial-panel',
    standalone: true,
    encapsulation: ViewEncapsulation.None,
    imports: [CommonModule, BaseFormsModule, MJSFieldHelpDirective, MJOMoneyInputDirective],
    styles: [FIELD_STYLES],
    template: `
        <mj-collapsible-panel SectionKey="commercial" SectionName="Commercial" Icon="fa-solid fa-coins"
            [Form]="FormComponent" [FormContext]="FormContext">
            <div class="mjs-fields">
                @for (f of Fields; track f.name) {
                    <div class="mjs-field" [class.mjs-field--span]="f.span" [attr.data-field]="f.name" [mjsFieldHelp]="Help(f.name)">
                        @if (DrawsOwnMoney(f)) {
                            <!-- Read-only money. See DealFieldSpec.currency for why this is not
                                 mj-form-field; the class names are the shared control's own, so the
                                 row is indistinguishable from the ones around it. -->
                            @if (ShowsMoney(f)) {
                                <div class="mj-forms-field">
                                    <label class="mj-forms-field-label">{{ MoneyLabel(f) }}</label>
                                    <span class="mj-forms-field-value mjs-field__money">{{ MoneyValue(f) }}</span>
                                </div>
                            }
                        } @else if (EditsOwnMoney(f)) {
                            <!-- Editable money: a box that shows and accepts $12,500.00, as the order
                                 form's do (bc-aidp-next-golive#507). The class names are the shared
                                 control's, so the row sits with the ones around it. -->
                            <div class="mj-forms-field mj-forms-field--editing">
                                <label class="mj-forms-field-label" [attr.for]="FieldIdPrefix + '-' + f.name">{{ MoneyLabel(f) }}</label>
                                <input type="text" mjoMoneyInput class="mj-forms-field-input mjs-field__money" placeholder="$0.00"
                                    [id]="FieldIdPrefix + '-' + f.name" [mjoMoneyValue]="MoneyAmount(f)" (change)="OnMoneyChange(f, $event)" />
                            </div>
                        } @else {
                            <mj-form-field [Record]="Record" [ShowLabel]="true" [FieldName]="f.name" [Type]="f.type"
                                [EditMode]="EditMode && FieldEditable(f.name)" [FormContext]="FormContext" [LinkType]="f.link ?? 'None'"
                                (Navigate)="FormComponent.OnFormNavigate($event)"></mj-form-field>
                        }
                    </div>
                }
            </div>
        </mj-collapsible-panel>
    `,
})
export class MJSDealCommercialPanel extends MJSDealFieldPanel {
    public get Fields(): DealFieldSpec[] { return COMMERCIAL_FIELDS; }
}

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-lines',
    skipNullKeyWarning: true,
    metadata: { entity: E, slot: 'after-related', sortKey: 89, contributionKey: 'lines', inclusion: 'Primary' },
})
@Component({
    selector: 'mjs-deal-lines-panel',
    standalone: true,
    imports: [CommonModule, BaseFormsModule, MJOOrderLinesEditorComponent],
    template: `
        <mj-collapsible-panel SectionKey="lines" SectionName="What's being sold" Icon="fa-solid fa-boxes-stacked"
            Variant="related-entity" [Form]="FormComponent" [FormContext]="FormContext" [DefaultExpanded]="!Record.IsSaved"
            [BadgeCount]="FormComponent.GetSectionRowCount('lines')">
            @if (Record.IsSaved && Record.OrderID) {
                <!-- EMBEDDED ORDERS LINES EDITOR (golive#331, #508). Replaces the deal-local line
                     cards and modal editor with orders' own mjo-order-lines-editor so multi-discount
                     adjustments, full service periods, custom term end, subscription actions and
                     coverage-overlap acknowledgements all work natively on the deal. -->
                @if (IsLocked) {
                    <p class="mjs-deal-empty">
                        <i class="fa-solid fa-lock" aria-hidden="true"></i>
                        {{ LineEditBlockedReason }}
                    </p>
                }
                @if (OrderLoadError(); as loadErr) {
                    <p class="mjs-deal-empty" role="alert" data-testid="deal-lines-load-error">
                        <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i>
                        {{ loadErr }}
                    </p>
                } @else if (OrderLoading()) {
                    <p class="mjs-deal-empty" data-testid="deal-lines-loading">
                        <i class="fa-solid fa-spinner fa-spin" aria-hidden="true"></i>
                        Loading products…
                    </p>
                } @else if (Order(); as order) {
                    <div class="mjs-deal-lines-editor-wrap">
                        <mjo-order-lines-editor
                            [Order]="order"
                            [Provider]="FormComponent.ProviderToUse"
                            [EditMode]="CanEditLines"
                            (PricingChanged)="OnPricingChanged()"
                            (Navigate)="FormComponent.OnFormNavigate($event)">
                        </mjo-order-lines-editor>
                        @if (CanEditLines && OrderHasUnsavedChanges) {
                            <div class="mjs-deal-lines-bar" data-testid="deal-lines-save-bar">
                                <span class="mjs-deal-lines-bar__note">Unsaved product changes</span>
                                <div class="mjs-deal-lines-bar__actions">
                                    <button type="button" class="mjs-deal-lines-bar__save"
                                            data-testid="deal-lines-save"
                                            [disabled]="SavingLines()"
                                            (click)="SaveOrderLines()">
                                        {{ SavingLines() ? 'Saving…' : 'Save products' }}
                                    </button>
                                    <button type="button" class="mjs-deal-lines-bar__discard"
                                            data-testid="deal-lines-discard"
                                            [disabled]="SavingLines()"
                                            (click)="DiscardOrderLines()">
                                        Discard
                                    </button>
                                </div>
                            </div>
                        }
                        @if (SaveLinesError(); as saveErr) {
                            <p class="mjs-deal-empty mjs-deal-empty--error" role="alert" data-testid="deal-lines-save-error">
                                <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i>
                                {{ saveErr }}
                            </p>
                        }
                    </div>
                }
            } @else if (!Record.IsSaved) {
                <!-- One-click save-and-add flow on a brand-new deal (golive#416, #216): saves the
                     deal while staying in edit mode so its order is minted immediately and the
                     products editor opens right in place. -->
                <div class="mjs-deal-empty-action">
                    <p class="mjs-deal-empty">
                        <i class="fa-solid fa-circle-info" aria-hidden="true"></i>
                        Save this deal to create its order and start adding products right here.
                    </p>
                    <button type="button" class="mjs-deal-lines-bar__save"
                            data-testid="deal-lines-save-and-add"
                            [disabled]="SavingNewDeal()"
                            (click)="SaveDealToAddProducts()">
                        <i class="fa-solid fa-plus" aria-hidden="true"></i>
                        {{ SavingNewDeal() ? 'Saving deal…' : 'Save deal & add products' }}
                    </button>
                    @if (SaveNewDealError(); as newErr) {
                        <p class="mjs-deal-empty mjs-deal-empty--error" role="alert" data-testid="deal-lines-new-error">
                            <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i>
                            {{ newErr }}
                        </p>
                    }
                </div>
            } @else {
                <!-- Saved, but no order to hang lines on. A deal mints its order on save, so this is the
                     legacy row that closed before that was true: DealEntityServer deliberately does not
                     mint one for a deal whose whole point has passed. -->
                <p class="mjs-deal-empty">This deal has no order, so there is nothing to add products to.</p>
            }

            @if (AmountRefreshError()) {
                <p class="mjs-deal-empty" data-testid="deal-amount-refresh-error">
                    <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i>
                    {{ AmountRefreshError() }}
                </p>
            }
        </mj-collapsible-panel>
    `,
    styles: [`
        .mjs-deal-empty { margin: 0; padding: var(--mj-space-4) var(--mj-space-5); color: var(--mj-text-muted); display: flex; gap: var(--mj-space-2); align-items: baseline; }
        .mjs-deal-empty--error { color: var(--mj-status-error-text); }
        .mjs-deal-empty-action { display: flex; flex-direction: column; align-items: flex-start; gap: var(--mj-space-2); padding-bottom: var(--mj-space-4); }
        .mjs-deal-empty-action .mjs-deal-lines-bar__save { margin-left: var(--mj-space-5); }
        .mjs-deal-lines-editor-wrap { padding: var(--mj-space-3) var(--mj-space-4); display: flex; flex-direction: column; gap: var(--mj-space-3); }
        .mjs-deal-lines-bar {
            display: flex; align-items: center; justify-content: space-between; gap: var(--mj-space-3);
            padding: var(--mj-space-2) var(--mj-space-3);
            border: 1px solid var(--mj-border-default); border-radius: var(--mj-radius-md);
            background: var(--mj-bg-surface-sunken);
        }
        .mjs-deal-lines-bar__note { font-size: var(--mj-text-sm); font-weight: var(--mj-font-medium); color: var(--mj-text-secondary); }
        .mjs-deal-lines-bar__actions { display: flex; gap: var(--mj-space-2); }
        .mjs-deal-lines-bar__save {
            display: inline-flex; align-items: center; gap: var(--mj-space-2);
            padding: var(--mj-space-2) var(--mj-space-3); border: 0; border-radius: var(--mj-radius-sm);
            background: var(--mj-brand-primary); color: var(--mj-text-inverse);
            font-size: var(--mj-text-sm); font-weight: var(--mj-font-semibold); cursor: pointer;
        }
        .mjs-deal-lines-bar__save:disabled { opacity: 0.6; cursor: not-allowed; }
        .mjs-deal-lines-bar__discard {
            padding: var(--mj-space-2) var(--mj-space-3); border: 1px solid var(--mj-border-default);
            border-radius: var(--mj-radius-sm); background: var(--mj-bg-surface); color: var(--mj-text-primary);
            font-size: var(--mj-text-sm); font-weight: var(--mj-font-medium); cursor: pointer;
        }
        .mjs-deal-lines-bar__discard:disabled { opacity: 0.6; cursor: not-allowed; }
    `],
})
export class MJSDealLinesPanel extends BaseFormPanel<DealEntity> implements DoCheck {
    /**
     * Why lines cannot be changed, for the panel and for anything that needs to say so.
     *
     * Word for word what `DealLockRefusal('update')` produces on the server and what the deal
     * workspace shows, so a rep meets ONE sentence wherever the same lock refuses them. Repeated
     * rather than imported because the server helper lives in a package that cannot be bundled for a
     * browser; `deal-lock-refusal-copy` pins the copies together.
     */
    public get LineEditBlockedReason(): string {
        return 'This deal is closed. Set the status back to Open before changing what was sold.';
    }

    public get IsLocked(): boolean {
        return (this.FormComponent as unknown as Partial<DealFormLockState> | undefined)?.IsLocked === true;
    }

    /** The deal's embedded order loaded for `mjo-order-lines-editor`. */
    public readonly Order = signal<OrderHeaderEntity | null>(null);
    public readonly OrderLoading = signal<boolean>(false);
    public readonly OrderLoadError = signal<string | null>(null);
    public readonly SavingLines = signal<boolean>(false);
    public readonly SaveLinesError = signal<string | null>(null);
    public readonly SavingNewDeal = signal<boolean>(false);
    public readonly SaveNewDealError = signal<string | null>(null);

    /**
     * Why the deal's amount did not follow the last product save, or null. A signal so the OnPush host
     * repaints when it is set after the save returns.
     */
    public readonly AmountRefreshError = signal<string | null>(null);

    private loadedOrderID: string | null = null;
    private orderLoadRequestId = 0;
    private recordSavedSubscription?: { unsubscribe(): void };

    public get OrderIsBooked(): boolean {
        const status = this.Order()?.Status;
        return status ? IsBooked(status) : false;
    }

    public get CanEditLines(): boolean {
        return !this.IsLocked && !this.OrderIsBooked;
    }

    public get OrderHasUnsavedChanges(): boolean {
        const order = this.Order();
        if (!order) return false;
        return Boolean(
            order.Dirty ||
            order.Lines?.Dirty ||
            order.Adjustments?.Dirty,
        );
    }

    public ngOnInit(): void {
        this.recordSavedSubscription = this.FormComponent?.RecordSaved?.subscribe(() => {
            this.AmountRefreshError.set(null);
            this.SaveNewDealError.set(null);
            this.ensureOrderLoaded();
        });
        this.ensureOrderLoaded();
    }

    public ngDoCheck(): void {
        this.ensureOrderLoaded();
    }

    public ngOnDestroy(): void {
        this.recordSavedSubscription?.unsubscribe();
    }

    private ensureOrderLoaded(): void {
        const orderID = this.Record?.IsSaved && this.Record.OrderID ? String(this.Record.OrderID) : null;
        if (!orderID) {
            if (this.loadedOrderID !== null) {
                this.loadedOrderID = null;
                this.Order.set(null);
            }
            return;
        }
        if (orderID === this.loadedOrderID) return;
        this.loadedOrderID = orderID;
        void this.loadOrder(orderID);
    }

    private async loadOrder(orderID: string): Promise<void> {
        const requestId = ++this.orderLoadRequestId;
        this.OrderLoading.set(true);
        this.OrderLoadError.set(null);
        this.SaveLinesError.set(null);
        try {
            const md = new Metadata();
            const order = await md.GetEntityObject<OrderHeaderEntity>('MJ_BizApps_Orders: Order Headers');
            if (!(await order.Load(orderID))) {
                if (requestId !== this.orderLoadRequestId) return;
                this.Order.set(null);
                this.OrderLoadError.set('The deal order could not be loaded.');
                return;
            }
            if (!order.Lines.IsLoaded) {
                await order.Lines.Load();
            }
            if (requestId !== this.orderLoadRequestId) return;
            this.Order.set(order);
            this.FormComponent?.SetSectionRowCount?.('lines', order.Lines.Items.length);
        } catch (err) {
            if (requestId !== this.orderLoadRequestId) return;
            this.Order.set(null);
            this.OrderLoadError.set(
                `The deal order could not be loaded: ${err instanceof Error ? err.message : String(err)}`,
            );
        } finally {
            if (requestId === this.orderLoadRequestId) {
                this.OrderLoading.set(false);
            }
        }
    }

    public OnPricingChanged(): void {
        const order = this.Order();
        if (order) {
            this.FormComponent?.SetSectionRowCount?.('lines', order.Lines.Items.length);
        }
    }

    /** Saves changes made in `mjo-order-lines-editor` and refreshes the deal's cached amount. */
    public async SaveOrderLines(): Promise<void> {
        const order = this.Order();
        if (!order || this.SavingLines()) return;
        this.SavingLines.set(true);
        this.SaveLinesError.set(null);
        try {
            const saved = await order.Save();
            if (!saved) {
                const reason = order.LatestResult?.CompleteMessage?.trim() || 'The product changes could not be saved.';
                this.SaveLinesError.set(reason);
                return;
            }
            this.FormComponent?.SetSectionRowCount?.('lines', order.Lines.Items.length);
            await this.OnLineSaved();
        } catch (err) {
            this.SaveLinesError.set(
                `The product changes could not be saved: ${err instanceof Error ? err.message : String(err)}`,
            );
        } finally {
            this.SavingLines.set(false);
        }
    }

    /** Reverts unsaved line edits by reloading the order from the server. */
    public async DiscardOrderLines(): Promise<void> {
        const orderID = this.Record?.OrderID ? String(this.Record.OrderID) : null;
        if (!orderID || this.SavingLines()) return;
        await this.loadOrder(orderID);
    }

    /** Saves a new deal in place (staying in edit mode) so its order is minted for adding products (golive#416). */
    public async SaveDealToAddProducts(): Promise<void> {
        if (this.SavingNewDeal() || !this.FormComponent) return;
        this.SavingNewDeal.set(true);
        this.SaveNewDealError.set(null);
        try {
            const ok = await this.FormComponent.SaveRecord(false);
            if (!ok) {
                this.SaveNewDealError.set('Fill in the required deal fields above before adding products.');
                return;
            }
            this.ensureOrderLoaded();
        } catch (err) {
            this.SaveNewDealError.set(
                `Could not save the deal: ${err instanceof Error ? err.message : String(err)}`,
            );
        } finally {
            this.SavingNewDeal.set(false);
        }
    }

    /**
     * Refreshes the deal's cached `Amount`, `MRR` and `ARR` after the embedded order is saved.
     *
     * Uses `IgnoreDirtyState` so `DealEntityServer.refreshAmountFromOrder` runs even when none of
     * the deal's own header columns were modified.
     */
    public async OnLineSaved(): Promise<void> {
        this.AmountRefreshError.set(null);

        const record = this.Record;
        if (!record) return;
        const options = new EntitySaveOptions();
        options.IgnoreDirtyState = true;
        if (!(await record.Save(options))) {
            const reason = (record.LatestResult?.CompleteMessage || 'the save was refused').trim().replace(/\.$/, '');
            this.AmountRefreshError.set(
                `The product is saved, but the deal amount could not be updated: ${reason}. Fix the deal's fields and save it.`,
            );
            return;
        }
        await (this.FormComponent as unknown as Partial<DealFormLockState> | undefined)?.RefreshDealState?.();
    }
}

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-motion',
    skipNullKeyWarning: true,
    metadata: { entity: E, slot: 'after-fields', sortKey: 48, contributionKey: 'motion', inclusion: 'Primary' },
})
@Component({
    selector: 'mjs-deal-motion-panel',
    standalone: true,
    encapsulation: ViewEncapsulation.None,
    imports: [CommonModule, BaseFormsModule, MJSFieldHelpDirective],
    styles: [FIELD_STYLES],
    template: `
        <mj-collapsible-panel SectionKey="motion" SectionName="Motion" Icon="fa-solid fa-person-walking"
            [Form]="FormComponent" [FormContext]="FormContext">
            <div class="mjs-fields">
                @for (f of Fields; track f.name) {
                    <div class="mjs-field" [class.mjs-field--span]="f.span" [attr.data-field]="f.name" [mjsFieldHelp]="Help(f.name)">
                        <mj-form-field [Record]="Record" [ShowLabel]="true" [FieldName]="f.name" [Type]="f.type"
                            [EditMode]="EditMode && FieldEditable(f.name)" [FormContext]="FieldFormContext(f)" [LinkType]="f.link ?? 'None'"
                            (Navigate)="FormComponent.OnFormNavigate($event)"></mj-form-field>
                    </div>
                }
            </div>
        </mj-collapsible-panel>
    `,
})
export class MJSDealMotionPanel extends MJSDealFieldPanel {
    /**
     * ── THE TWO ORDER/CONTRACT CHANGES HERE (bc-aidp-next-golive#226) ───────────────────────────
     *
     * **`OrderID` CARRIES NO LINK ANY MORE** (item 4). It used to open the order from every deal,
     * including an OPEN one whose order is still a draft nobody should be editing directly. Reps
     * price inside the deal; the order becomes reachable once the deal is won, and the hero's chip
     * row is where that now happens because only it knows the outcome. The row stays as a READ of
     * the order's name — the provenance is worth showing — it is just not a way in.
     *
     * Omitting `link` was not enough, and the first version of this relied on it: `mj-form-field`
     * links any foreign key with a mapped name field regardless of `LinkType`, so the order stayed
     * one click away on every open deal (bc-aidp-next-golive#331). `noLink` is what removes it.
     * `serverMaintained` keeps it out of edit mode too: `DealEntityServer` provisions the order and
     * owns the id, so an FK search that lets a rep re-point the deal at another order is the same
     * way in by a different door.
     *
     * Deliberately not gated on `IsWon` here instead: a link that appears and disappears from a
     * field list is harder to reason about than one place that owns the rule, and the hero already
     * owns it.
     *
     * **THE TWO CONTRACT FIELDS NOW LINK** (item 3). They rendered raw GUIDs because they are SOFT
     * references — `Deal.ContractID`'s own column comment says so — so `EntityField.RelatedEntity`
     * was unset and `mj-form-field` had no name to show and nowhere to go. The soft FK now ships as
     * metadata (`metadata/entity-fields/.deal-contract-soft-fk.json`), which is what makes
     * `LinkType='Record'` resolve the contract number here AND gives the field an FK search in edit
     * mode instead of asking a rep to paste a UUID. The chips cannot serve this: `RenewsContractID`
     * has to be SET on a renewal deal, and a chip is a link.
     *
     * **`CampaignID` IS NOT SHOWN** (#371 item 1). No campaign entity exists for it to point at, so it
     * rendered as a text box asking for a raw GUID. The column and its metadata stay; the field
     * returns here once there is a campaign to pick.
     */
    public readonly Fields: DealFieldSpec[] = [
        { name: 'NextStep', type: 'textbox', span: true },
        { name: 'NextStepDate', type: 'datepicker' },
        { name: 'OrderID', type: 'textbox', noLink: true, serverMaintained: true },
        { name: 'ContractID', type: 'textbox', link: 'Record' },
        { name: 'RenewsContractID', type: 'textbox', link: 'Record' },
        { name: 'ContractVariances', type: 'textarea', span: true },
    ];
}

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-close',
    skipNullKeyWarning: true,
    metadata: { entity: E, slot: 'after-fields', sortKey: 60, contributionKey: 'close', inclusion: 'Primary' },
})
@Component({
    selector: 'mjs-deal-close-panel',
    standalone: true,
    encapsulation: ViewEncapsulation.None,
    imports: [CommonModule, FormsModule, BaseFormsModule, MJSFieldHelpDirective],
    styles: [FIELD_STYLES, CLOSE_ACTION_STYLES],
    template: `
        <mj-collapsible-panel SectionKey="close" SectionName="Close" Icon="fa-solid fa-flag-checkered"
            [Form]="FormComponent" [FormContext]="FormContext">

            <!-- THE ACTION, not a status field (bc-aidp-next-golive#205).
                 The deal workspace closes through Sales.CloseDeal and its status dropdown has never
                 offered a closing status. This form filters the same way now, which left it with no way
                 to close a deal at all -- the panel below is fields, and fields are not an action.
                 So the door the workspace uses is put here too. -->
            @if (CanClose) {
                <div class="mjs-close-action">
                    @if (!PanelOpen) {
                        <button type="button" class="mjs-close-action__start" data-testid="close-open" (click)="OpenPanel()">
                            <i class="fa-solid fa-flag-checkered" aria-hidden="true"></i> Close this deal
                        </button>
                        <small class="mjs-close-action__hint">
                            Records the outcome in the stage history and locks the deal. A won deal also
                            gets its follow-up tasks, and a contract when its pipeline creates one.
                        </small>
                    } @else {
                        <div class="mjs-close-action__form" data-testid="close-panel">
                            <!-- The real closing statuses, by name, from the flags. A Won/Lost pair
                                 could not express a deployment with more than one losing status, and
                                 this one has two: Lost and Abandoned both carry IsLost, so resolving
                                 the target with find(IsLost) picked whichever sorted first and left
                                 Abandoned unreachable from the form entirely. -->
                            <!-- A fieldset, so a screen reader announces the group's name with each
                                 radio (#371 item 8). -->
                            <fieldset class="mjs-close-action__outcome">
                            <legend class="mjs-close-action__legend">Outcome</legend>
                            <div class="mjs-close-action__row">
                                @for (s of ClosingStatuses; track s.ID) {
                                    <label>
                                        <!-- data-status-id is an ATTRIBUTE binding on purpose. The value binding here
                                             feeds Angular's radio value accessor, which declares its own value input, so
                                             the id never reaches the DOM property -- anything reading input.value sees
                                             the browser default "on". The attribute is how a test names WHICH status this
                                             is without keying on the label, which is vocabulary. -->
                                        <input type="radio" name="dealCloseTarget" data-testid="close-target" [value]="s.ID"
                                               [attr.data-status-id]="s.ID"
                                               [(ngModel)]="TargetStatusID" (ngModelChange)="OnTargetChange()"
                                               [disabled]="Closing" /> {{ s.Name }}
                                    </label>
                                }
                            </div>
                            </fieldset>

                            <label class="mjs-close-action__field">
                                <span>{{ CloseDateLabel }}</span>
                                <input type="date" data-testid="close-date"
                                       [(ngModel)]="CloseDate" [max]="TodayBusinessDay" [disabled]="Closing" />
                            </label>
                            @if (CloseDatePriorMonthWarning; as warn) {
                                <div class="mjs-close-action__note" data-testid="close-date-warning">
                                    <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> {{ warn }}
                                </div>
                            }

                            @if (SelectedStatus?.IsLost) {
                                <label class="mjs-close-action__field">
                                    <span>Loss reason <em>(required)</em></span>
                                    <select data-testid="close-loss-reason" [(ngModel)]="LossReasonID" (ngModelChange)="OnLossReasonChange()"
                                            required aria-required="true" [disabled]="Closing">
                                        <option [ngValue]="null">— choose —</option>
                                        @for (r of LossReasons(); track r.ID) {
                                            <option [ngValue]="r.ID">{{ r.Name }}</option>
                                        }
                                    </select>
                                </label>
                                @if (LossReasonRequiresNotes) {
                                    <label class="mjs-close-action__field">
                                        <span>Loss notes <em>(required for this reason)</em></span>
                                        <textarea data-testid="close-loss-notes" rows="2" [(ngModel)]="LossNotes" [disabled]="Closing"></textarea>
                                    </label>
                                }
                            }

                            <label class="mjs-close-action__field">
                                <span>Notes <em>(optional)</em></span>
                                <textarea data-testid="close-notes" rows="2" [(ngModel)]="Notes" [disabled]="Closing"></textarea>
                            </label>

                            <div class="mjs-close-action__row">
                                <button type="button" class="mjs-close-action__confirm" data-testid="close-confirm"
                                        [disabled]="!CanConfirm" (click)="ConfirmClose()"
                                        [attr.aria-describedby]="CloseBlockedReason ? FieldIdPrefix + '-close-blocked' : null">
                                    {{ Closing ? 'Closing…' : 'Close deal' }}
                                </button>
                                <button type="button" class="mjs-close-action__cancel"
                                        [disabled]="Closing" (click)="CancelClose()">Cancel</button>
                            </div>
                            @if (CloseBlockedReason; as why) {
                                <div class="mjs-close-action__note" data-testid="close-blocked" [id]="FieldIdPrefix + '-close-blocked'">{{ why }}</div>
                            }
                        </div>
                    }

                </div>
            }

            <!-- REOPENING, the other half of bc-aidp-next-golive#205 (golive#206 item 3 keeps Deal
                 Status frozen, so this is the only way back). The report named two defects, not one:
                 "no contract was created ... and there is no way to reopen it". Filtering the closing
                 statuses out fixed the first and left the second exactly as it was, while the Status
                 hint now tells the user to reopen the deal — a promise the form could not keep. -->
            @if (CanReopen) {
                <div class="mjs-close-action">
                    @if (!ReopenPanelOpen && !ChangeDatePanelOpen) {
                        <div class="mjs-close-action__row">
                            <button type="button" class="mjs-close-action__start" data-testid="reopen-open" (click)="OpenReopenPanel()">
                                <i class="fa-solid fa-rotate-left" aria-hidden="true"></i> Reopen this deal
                            </button>
                            @if (CanCorrectCloseDate) {
                                <button type="button" class="mjs-close-action__start" data-testid="change-close-date-open" (click)="OpenChangeDatePanel()">
                                    <i class="fa-solid fa-calendar-day" aria-hidden="true"></i> Change close date
                                </button>
                            }
                        </div>
                        <small class="mjs-close-action__hint">
                            Records the reason in the stage history, clears the close date and returns the
                            deal to its previous stage. Not available once the order is confirmed.
                        </small>
                    } @else if (ReopenPanelOpen) {
                        <div class="mjs-close-action__form" data-testid="reopen-panel">
                            <label class="mjs-close-action__field">
                                <span>Reason <em>(optional)</em></span>
                                <textarea data-testid="reopen-reason" rows="2" [(ngModel)]="ReopenReason" [disabled]="Closing"></textarea>
                            </label>
                            <div class="mjs-close-action__row">
                                <button type="button" class="mjs-close-action__confirm" data-testid="reopen-confirm"
                                        [disabled]="!CanConfirmReopen" (click)="ConfirmReopen()">
                                    {{ Closing ? 'Reopening…' : 'Reopen deal' }}
                                </button>
                                <button type="button" class="mjs-close-action__cancel"
                                        [disabled]="Closing" (click)="CancelReopen()">Cancel</button>
                            </div>
                        </div>
                    } @else if (ChangeDatePanelOpen) {
                        <div class="mjs-close-action__form" data-testid="change-close-date-panel">
                            <label class="mjs-close-action__field">
                                <span>New close date <em>(required)</em></span>
                                <input type="date" data-testid="change-close-date-input"
                                       [(ngModel)]="CorrectionDate" [max]="TodayBusinessDay" [disabled]="Closing" />
                            </label>
                            @if (CorrectionPriorMonthWarning; as warn) {
                                <div class="mjs-close-action__note" data-testid="change-close-date-warning">
                                    <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> {{ warn }}
                                </div>
                            }
                            <label class="mjs-close-action__field">
                                <span>Execution date <em>(optional)</em></span>
                                <input type="date" data-testid="change-execution-date-input"
                                       [(ngModel)]="CorrectionExecutionDate" [disabled]="Closing" />
                            </label>
                            <label class="mjs-close-action__field">
                                <span>Reason <em>(required)</em></span>
                                <textarea data-testid="change-close-date-reason" rows="2" [(ngModel)]="CorrectionReason" [disabled]="Closing"></textarea>
                            </label>
                            <div class="mjs-close-action__row">
                                <button type="button" class="mjs-close-action__confirm" data-testid="change-close-date-confirm"
                                        [disabled]="!CanConfirmChangeDate" (click)="ConfirmChangeCloseDate()">
                                    {{ Closing ? 'Saving…' : 'Save close date' }}
                                </button>
                                <button type="button" class="mjs-close-action__cancel"
                                        [disabled]="Closing" (click)="CancelChangeDate()">Cancel</button>
                            </div>
                            @if (ChangeDateBlockedReason; as why) {
                                <div class="mjs-close-action__note" data-testid="change-close-date-blocked">{{ why }}</div>
                            }
                        </div>
                    }
                </div>
            }

            <!-- OUTSIDE both gates, deliberately. These used to sit inside the CanClose block, and
                 ConfirmClose ends with RefreshRecord() - which locks the deal, flips CanClose to false
                 and unmounted the whole block. The confirmation and every warning the close produced
                 were destroyed by the refresh that produced them, so a close whose contract was stubbed
                 or whose finance task could not be routed reported NOTHING. golive#205 asks for exactly
                 the opposite: "Any downstream step that did not happen ... should show on the form
                 after the save." -->
            @if (Message || Issues.length || InfoNotes.length) {
                <div class="mjs-close-action">
                    @if (Message) {
                        <div class="mjs-close-action__msg" data-testid="close-message" [class.is-error]="MessageIsError">{{ Message }}</div>
                    }
                    <!-- Tracked by index: the operation pushes one issue per task, so two tasks
                         failing the same way produce two identical strings, and tracking by the string
                         itself is a duplicate-key error. -->
                    @for (i of Issues; track $index) {
                        <div class="mjs-close-action__issue">{{ i }}</div>
                    }
                    @for (n of InfoNotes; track $index) {
                        <div class="mjs-close-action__note" data-testid="close-note">
                            <i class="fa-solid fa-circle-info" aria-hidden="true"></i> {{ n }}
                        </div>
                    }
                </div>
            }

            <div class="mjs-fields">
                @for (f of Fields; track f.name) {
                    <div class="mjs-field" [class.mjs-field--span]="f.span" [attr.data-field]="f.name" [mjsFieldHelp]="Help(f.name)">
                        <mj-form-field [Record]="Record" [ShowLabel]="true" [FieldName]="f.name" [Type]="f.type"
                            [EditMode]="EditMode && FieldEditable(f.name)" [FormContext]="FormContext" [LinkType]="f.link ?? 'None'"
                            (Navigate)="FormComponent.OnFormNavigate($event)"></mj-form-field>
                    </div>
                }
            </div>
        </mj-collapsible-panel>
    `,
})
export class MJSDealClosePanel extends MJSDealFieldPanel {
    public PanelOpen = false;
    public ReopenPanelOpen = false;
    public ReopenReason = '';
    public ChangeDatePanelOpen = false;
    public CloseDate = '';
    public CorrectionDate = '';
    public CorrectionExecutionDate = '';
    public CorrectionReason = '';
    /**
     * One in-flight flag for BOTH operations, not two.
     *
     * Close and reopen are mutually exclusive by lock state — `CanClose` and `CanReopen` can never be
     * true at once — so a second flag could only ever disagree with this one. It keeps its name because
     * the close came first; the button label says which is running.
     */
    public Closing = false;
    public TargetStatusID: string | null = null;
    public LossReasonID: string | null = null;
    public LossNotes = '';
    public Notes = '';
    public Message = '';
    public MessageIsError = false;
    public Issues: string[] = [];
    public InfoNotes: string[] = [];
    /** Signals for the same reason the Pipeline panel uses them -- see the note on `statuses` there. */
    public readonly LossReasons = signal<LossReasonOption[]>([]);

    private readonly statuses = signal<DealStatusOption[]>([]);

    public async ngOnInit(): Promise<void> {
        /**
         * Settled rather than all-or-nothing. `Promise.all` rejects on the first failure, and an
         * unhandled rejection in `ngOnInit` left BOTH lists empty with nothing on screen to say so --
         * a loss-reason outage would have taken the close action down with it. Each list now fails on
         * its own, and `CanClose` treats an unresolved status list as "not offerable" rather than
         * guessing.
         */
        const settled = await Promise.allSettled([
            LoadDealStatusOptions(undefined, this.Record?.DealStatusTypeID),
            LoadLossReasons(),
        ]);
        const valueOf = <T>(r: PromiseSettledResult<T>): T | null =>
            r.status === 'fulfilled' ? r.value : null; // vocabulary-grep-allow: PromiseSettledResult discriminant, not a domain status

        const loadedStatuses = valueOf(settled[0] as PromiseSettledResult<DealStatusOption[]>);
        const loadedReasons = valueOf(settled[1] as PromiseSettledResult<LossReasonOption[]>);
        if (loadedStatuses) {
            this.statuses.set(loadedStatuses);
        }
        if (loadedReasons) {
            this.LossReasons.set(loadedReasons);
        }
        if (!loadedStatuses || !loadedReasons) {
            this.Fail('Some of this panel could not load. Reload the page before closing this deal.');
        }
    }

    /**
     * The loaded row for the deal's current status, or null when the list does not contain it.
     *
     * Same resolver, same reasoning as the Pipeline panel: an unresolved status means "not known", and
     * both actions below treat not-knowing as a reason to offer nothing.
     */
    private get currentStatus(): DealStatusOption | null {
        const id = String(this.Record?.DealStatusTypeID ?? '').toLowerCase();
        if (!id) return null;
        return this.statuses().find((s) => s.ID.toLowerCase() === id) ?? null;
    }

    /**
     * Only an open, saved deal can be closed — and FAILS CLOSED on a status it cannot resolve.
     *
     * The earlier version asked `!some(locks)`, so an empty or still-loading list answered "nothing
     * locks, therefore it is open" and offered Close on a deal that was already closed. That is the
     * same fail-open shape the Pipeline panel had, and the two now agree: unknown means neither action.
     */
    public get CanClose(): boolean {
        if (!this.Record?.IsSaved) return false;
        const current = this.currentStatus;
        return current !== null && !current.LocksDeal;
    }

    /**
     * The mirror of {@link CanClose}: only a saved, CLOSED deal can be reopened.
     *
     * Deliberately NOT `!CanClose` — that would offer the action on an unsaved deal, which has nothing
     * to reopen, and on a deal whose status list failed to load, where nothing is known to lock. Both
     * read the same resolver, so a status that vanishes from the list leaves BOTH actions hidden rather
     * than leaving the form offering one the server would refuse.
     */
    public get CanReopen(): boolean {
        if (!this.Record?.IsSaved) return false;
        return this.currentStatus?.LocksDeal === true;
    }

    /**
     * Confirmable as soon as the panel is open. The reason is NOT part of this test, for the same
     * reason it is not on the Pipeline panel -- see the module-level {@link ReopenReasonOrDefault}.
     * This panel used to demand one while that one did not, which a user saw as the same button
     * working in one place and not the other.
     */
    public get CanConfirmReopen(): boolean {
        return !this.Closing;
    }

    /** See the module-level {@link ReopenReasonOrDefault}: one rule, both panels. */
    public ResolvedReopenReason(): string {
        return ReopenReasonOrDefault(this.ReopenReason, null);
    }

    /** The active statuses a close may land in, by flag (#461). Their names are the user's choice of outcome. */
    public get ClosingStatuses(): DealStatusOption[] {
        return this.statuses().filter((s) => s.LocksDeal && s.IsActive !== false);
    }

    /** The row the user picked, or null before they pick one. */
    public get SelectedStatus(): DealStatusOption | null {
        if (!this.TargetStatusID) return null;
        const id = this.TargetStatusID.toLowerCase();
        return this.statuses().find((s) => s.ID.toLowerCase() === id) ?? null;
    }

    public get LossReasonRequiresNotes(): boolean {
        return this.LossReasons().find((r) => r.ID === this.LossReasonID)?.RequiresNotes === true;
    }

    /**
     * Changing the outcome drops the loss detail that belonged to the old one.
     *
     * The notes field only RENDERS while a reason needing notes is selected, so a user who typed notes
     * against "Competitor" and then switched to "Price" could not see that the text was still there --
     * and it was still submitted, against a reason that contradicts it. Nothing downstream could tell.
     */
    public OnTargetChange(): void {
        if (!this.SelectedStatus?.IsLost) {
            this.LossReasonID = null;
            this.LossNotes = '';
        }
    }

    public OnLossReasonChange(): void {
        if (!this.LossReasonRequiresNotes) {
            this.LossNotes = '';
        }
    }

    public get TodayBusinessDay(): string {
        return BusinessTimeZoneEngine.Instance.Today(this.Record?.CompanyID ?? undefined);
    }

    public get CloseDateLabel(): string {
        if (this.SelectedStatus?.IsWon) return 'Won date';
        if (this.SelectedStatus?.IsLost) return 'Lost date';
        return 'Close date';
    }

    public get CloseDatePriorMonthWarning(): string | null {
        return ValidateCloseDate(this.CloseDate, this.TodayBusinessDay, false).PriorMonthWarning;
    }

    public get CanCorrectCloseDate(): boolean {
        return CanCorrectDealCloseDate(Metadata.Provider?.CurrentUser);
    }

    public get CorrectionPriorMonthWarning(): string | null {
        return ValidateCloseDate(this.CorrectionDate, this.TodayBusinessDay, true).PriorMonthWarning;
    }

    public get CanConfirmChangeDate(): boolean {
        if (this.Closing) return false;
        if (!ValidateCloseDate(this.CorrectionDate, this.TodayBusinessDay, true).Valid) return false;
        return this.CorrectionReason.trim().length > 0;
    }

    public get ChangeDateBlockedReason(): string | null {
        if (this.Closing) return null;
        const check = ValidateCloseDate(this.CorrectionDate, this.TodayBusinessDay, true);
        if (!check.Valid && check.Error) return check.Error;
        if (this.CorrectionReason.trim().length === 0) return 'Enter a reason for changing the close date.';
        return null;
    }

    /**
     * What the operation will refuse anyway, refused here first.
     *
     * Not a second rule: `Sales.CloseDeal` validates the same things and is the one that matters,
     * since an import or an agent never comes through this panel. This only spares the round trip.
     */
    public get CanConfirm(): boolean {
        if (this.Closing) return false;
        if (!ValidateCloseDate(this.CloseDate, this.TodayBusinessDay, false).Valid) return false;
        return CloseDetailComplete(this.SelectedStatus, this.LossReasonID, this.LossNotes, this.LossReasons());
    }

    /** Why "Close deal" is disabled, shown under it; null while it is enabled or closing (#371 item 6). */
    public get CloseBlockedReason(): string | null {
        if (this.Closing) return null;
        const dateCheck = ValidateCloseDate(this.CloseDate, this.TodayBusinessDay, false);
        if (!dateCheck.Valid && dateCheck.Error) return dateCheck.Error;
        return CloseDetailMissing(this.SelectedStatus, this.LossReasonID, this.LossNotes, this.LossReasons());
    }

    public OpenPanel(): void {
        this.PanelOpen = true;
        this.TargetStatusID = null;
        this.CloseDate = this.TodayBusinessDay;
        this.LossReasonID = null;
        this.LossNotes = '';
        this.Notes = '';
        this.Message = '';
        this.Issues = [];
        this.InfoNotes = [];
    }

    public CancelClose(): void {
        this.PanelOpen = false;
        this.CloseDate = '';
        this.Message = '';
        this.Issues = [];
        this.InfoNotes = [];
    }

    public OpenChangeDatePanel(): void {
        this.ChangeDatePanelOpen = true;
        this.ReopenPanelOpen = false;
        this.CorrectionDate = ToCalendarDay(this.Record?.ActualCloseDate) ?? this.TodayBusinessDay;
        this.CorrectionExecutionDate = ToCalendarDay(this.Record?.ExecutionDate) ?? '';
        this.CorrectionReason = '';
        this.Message = '';
        this.MessageIsError = false;
        this.Issues = [];
        this.InfoNotes = [];
    }

    public CancelChangeDate(): void {
        this.ChangeDatePanelOpen = false;
        this.CorrectionReason = '';
        this.Message = '';
        this.MessageIsError = false;
        this.Issues = [];
        this.InfoNotes = [];
    }

    public async ConfirmChangeCloseDate(): Promise<void> {
        if (!this.CanConfirmChangeDate || !this.Record) return;
        this.Closing = true;
        this.Message = '';
        this.Issues = [];
        this.InfoNotes = [];
        try {
            const newDay = this.CorrectionDate.trim();
            const execDay = this.CorrectionExecutionDate.trim();
            const currentExecDay = ToCalendarDay(this.Record.ExecutionDate) ?? '';
            const input: SalesCorrectCloseDateInput = {
                DealID: String(this.Record.ID),
                ActualCloseDate: newDay,
                Reason: this.CorrectionReason.trim(),
                ...(execDay !== currentExecDay ? { ExecutionDate: execDay || null } : {}),
            };
            const router = Metadata.Provider as unknown as DealCloseOperationRouter;
            if (typeof router?.RouteOperation !== 'function') {
                this.Fail('The close date service is not available.');
                return;
            }
            const envelope = await router.RouteOperation<SalesCorrectCloseDateInput, SalesCorrectCloseDateOutput>(
                'Sales.CorrectCloseDate',
                input,
            );
            const result = envelope?.Result;
            if (!envelope?.Success || !result?.Success) {
                const issues = result?.Issues ?? [];
                this.Issues = issues.filter((i) => i.Severity !== 'info').map((i) => i.Message);
                const fallback = envelope?.ErrorMessage || this.Issues[0] || 'The close date could not be updated.';
                this.Fail(fallback);
                return;
            }
            const warnings = (result.Issues ?? [])
                .filter((i) => i.Severity === 'warning' || i.Severity === 'info')
                .map((i) => i.Message);
            this.InfoNotes = warnings;
            this.ChangeDatePanelOpen = false;
            this.CorrectionReason = '';
            this.MessageIsError = false;
            this.Message = `Close date updated to ${newDay}.`;
            this.FormComponent.EndEditMode();
            await this.refreshQuietly();
        } catch (err) {
            this.Fail(`The close date could not be updated: ${err instanceof Error ? err.message : String(err)}`);
        } finally {
            this.Closing = false;
        }
    }

    /**
     * Close the deal through the operation.
     *
     * UNSAVED EDITS ARE SAVED FIRST, for the reason the workspace records: a close routes the deal's
     * lines, so closing the persisted state would build an order from data the user is not looking at,
     * and discarding the edits would drop work silently. If the save is refused the close is NOT
     * attempted and the refusal stands on screen, with the deal intact and still open.
     *
     * THE TARGET STATUS IS FOUND BY FLAG. A deployment may call its winning status "Signed"; matching
     * on the word would report "no such status" on a perfectly good database.
     */
    public async ConfirmClose(): Promise<void> {
        if (!this.CanConfirm || !this.Record) return;

        const target = this.SelectedStatus;
        if (!target) {
            this.Fail('Pick an outcome first.');
            return;
        }

        this.Closing = true;
        this.Message = '';
        this.Issues = [];
        this.InfoNotes = [];
        try {
            /**
             * `true` ENDS EDIT MODE, and that is load-bearing rather than cosmetic.
             *
             * `BaseFormComponent.canRefreshRecord()` is `record && record.IsSaved && !this.EditMode`,
             * so with edit mode still on, the `RefreshRecord()` at the end of this method returned
             * false and reloaded nothing -- on exactly the path that took it. The form went on showing
             * the pre-close record: old status, blank close stamps, and `CanClose` still true, so the
             * button re-rendered and a second click fired `Sales.CloseDeal` at a locked deal.
             */
            if (this.EditMode || this.Record.Dirty) {
                if (!(await this.FormComponent.SaveRecord(true))) {
                    this.Fail('The deal could not be saved, so it was not closed. Fix the errors above and try again.');
                    return;
                }
            }

            /**
             * TWO LAYERS OF SUCCESS, and checking only the outer one is a mistake this repo has made
             * before: `Success` on the envelope means the operation RAN. Whether the deal actually
             * closed is `Output.Success`.
             */
            const router = Metadata.Provider as unknown as DealCloseOperationRouter;
            const envelope = await router.RouteOperation<SalesCloseDealInputWithDate, SalesCloseDealOutput>(
                'Sales.CloseDeal',
                {
                    DealID: this.Record.ID,
                    DealStatusTypeID: target.ID,
                    LossReasonID: target.IsLost ? this.LossReasonID : null,
                    LossNotes: target.IsLost ? (this.LossNotes.trim() || null) : null,
                    Notes: this.Notes.trim() || null,
                    ActualCloseDate: this.CloseDate.trim() || null,
                },
            );
            if (!envelope.Success) {
                this.Fail(envelope.ErrorMessage ?? 'Sales.CloseDeal could not be reached.');
                return;
            }
            const out = envelope.Output;
            if (!out?.Success) {
                const refusal = splitRefusal(out?.Issues, 'The deal could not be closed.');
                ({ issues: this.Issues, notes: this.InfoNotes } = refusal);
                this.Fail(refusal.message);
                return;
            }

            this.PanelOpen = false;
            this.MessageIsError = false;
            this.Message = `Deal closed as ${target.Name}.`;
            // WARNINGS ON A SUCCESSFUL CLOSE are the interesting ones -- a stubbed downstream, a finance
            // task that could not be routed, an order status orders refused. Reporting only failures
            // would call a half-done close clean.
            ({ issues: this.Issues, notes: this.InfoNotes } = splitIssues(out.Issues));
            // OUTSIDE the try that wraps the operation. The close is committed by this point, and a
            // reload that throws afterwards is a display problem -- letting it reach the catch below
            // replaced "Deal closed as Won." with "The close did not complete", on a deal that closed.
            await this.refreshQuietly();
        } catch (err) {
            this.Fail(`The close did not complete: ${err instanceof Error ? err.message : String(err)}`);
        } finally {
            this.Closing = false;
        }
    }

    public OpenReopenPanel(): void {
        this.ReopenPanelOpen = true;
        this.ReopenReason = '';
        this.Message = '';
        this.MessageIsError = false;
        this.Issues = [];
        this.InfoNotes = [];
    }

    public CancelReopen(): void {
        this.ReopenPanelOpen = false;
        this.ReopenReason = '';
        this.Message = '';
        this.MessageIsError = false;
        this.Issues = [];
        this.InfoNotes = [];
    }

    /**
     * The audited way back through the lock (bc-aidp-next-golive#205).
     *
     * Mirrors {@link ConfirmClose}, including the part that is easy to drop: a reopen can return
     * `Success: true` WITH issues, and those are the ones that matter most. The deal reopens
     * regardless of what the order does, because an order-side refusal must never block a stage
     * change — so this list is the only thing standing between the rep and a live deal pointing at a
     * dead order.
     *
     * THIS USED TO SAY the reopen "asks the order to come back while it sits at `Voided`, which orders
     * treats as terminal". It does not: `TRANSITIONS.Voided` is `['Draft', 'Quoted']`, so
     * `IsTerminal('Voided')` is FALSE and `Confirmed` is the terminal status. Recorded once in
     * `docs/DECISIONS.md` D-OS4; KI-27 is the lifecycle collapse that caused it, not the transition
     * fact itself. The cases that genuinely leave an order behind are a BOOKED order, which the reopen
     * refuses outright, and — until golive#205 — a restored stage that declared nothing, which asked
     * the order for nothing and said nothing either.
     *
     * IT DOES SAVE FIRST, which this comment used to say it must not. The old reasoning was that "a
     * locked deal has almost nothing editable, and the close lock would refuse the save anyway". Both
     * halves were wrong in the same direction: the carve-out is six fields and this panel renders one
     * of them (Loss Notes, on a lost deal), and the lock refuses only a DIRTY FROZEN field -- see
     * {@link MJSDealFieldPanel.SaveBeforeReload}.
     *
     * UNLIKE THE STATUS CONTROL, this button is not inside `@if (EditMode)`, so it is reachable in read
     * mode as well. There the record is clean, nothing is saved and nothing changes. In EDIT mode it
     * used to reopen the deal and then reload nothing at all -- `canRefreshRecord()` is false while
     * edit mode is on -- leaving a reopened deal rendered as closed and locked, which is the same stale
     * screen the Pipeline panel's reopen fixed for itself and this one was left with.
     */
    public async ConfirmReopen(): Promise<void> {
        if (!this.CanConfirmReopen || !this.Record) return;

        this.Closing = true;
        this.Message = '';
        this.Issues = [];
        this.InfoNotes = [];
        try {
            // Before the operation, never after: the record still holds the CLOSED status afterwards,
            // so a save then would write it back over the reopened row. Same reasoning as the Pipeline
            // panel's reopen, which spells it out.
            if (!(await this.SaveBeforeReload())) {
                this.Fail('Your unsaved changes could not be saved, so the deal was not reopened. Fix the errors above and try again.');
                return;
            }
            // The SAME runner the Status control uses. Two surfaces reach the reopen now and a second
            // copy of the envelope-versus-Output handling is exactly the drift the review found between
            // this form and the deal workspace. No target status: this door does not choose one, so the
            // operation applies its own default.
            const result = await RunReopen(this.Record.ID, this.ResolvedReopenReason(), null);
            this.Issues = result.issues;
            this.InfoNotes = result.notes;
            if (!result.ok) {
                this.Fail(result.message);
                return;
            }
            this.ReopenPanelOpen = false;
            this.ReopenReason = '';
            this.MessageIsError = false;
            this.Message = result.message;
            // Covers the reopen that had nothing to save, exactly as it does on the Pipeline panel: with
            // edit mode still on, `refreshQuietly()` reloads nothing and reports no failure either.
            this.FormComponent.EndEditMode();
            await this.refreshQuietly();
        } finally {
            this.Closing = false;
        }
    }

    /**
     * Reload the record without letting a reload failure rewrite the outcome.
     *
     * Both operations commit server-side before this runs, so a throw here means the screen is stale,
     * not that the deal did not close. The message already on screen is the true one; this only adds a
     * line saying the view is behind.
     */
    private async refreshQuietly(): Promise<void> {
        try {
            await this.FormComponent.RefreshRecord();
        } catch {
            this.Issues = [...this.Issues, 'The deal was updated, but this page could not reload. Refresh to see it.'];
        }
    }

    private Fail(message: string): void {
        this.MessageIsError = true;
        this.Message = message;
    }

    public readonly Fields: DealFieldSpec[] = [
        { name: 'ActualCloseDate', type: 'datepicker' },
        { name: 'ClosedAt', type: 'datepicker' },
        { name: 'ClosedByUserID', type: 'textbox', link: 'Record' },
        { name: 'LossReasonID', type: 'textbox', link: 'Record' },
        { name: 'StandardAgreementModified', type: 'checkbox' },
        { name: 'AnnualIncreasePctOverride', type: 'number' },
        { name: 'CancellationNoticeDaysOverride', type: 'number' },
        { name: 'LossNotes', type: 'textarea', span: true },
    ];
}

/* ── Related, renamed ─────────────────────────────────────────────────────── */

/** One active deal role for the inline Internal team editor (golive#426). */
interface DealRoleOption {
    ID: string;
    Name: string;
    IsOwnerRole: boolean;
    AllowsMultiplePerDeal: boolean;
}

/** One persisted DealTeamMember row displayed in the inline Internal team editor. */
interface DealTeamMemberRow {
    ID: string;
    EmployeeID: string | null;
    Employee: string | null;
    PersonID: string | null;
    Person: string | null;
    DealRoleID: string;
    DealRole: string | null;
    AttributionPct: number | null;
    IsActive: boolean;
}

/** A colleague staged on an unsaved deal before its first save (golive#416, #426). */
interface StagedTeamMember {
    Key: string;
    EmployeeID: string;
    EmployeeName: string;
    DealRoleID: string;
    RoleName: string;
    AttributionPct: number | null;
}

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-related-internal-team',
    skipNullKeyWarning: true,
    metadata: {
        entity: E, slot: 'after-related', sortKey: 50, contributionKey: 'internal-team', inclusion: 'Primary',
        relatedEntity: MJS_ENTITIES.DealTeamMember, relatedJoinField: 'DealID',
    },
})
@Component({
    selector: 'mjs-deal-internal-team-panel',
    standalone: true,
    imports: [CommonModule, FormsModule, BaseFormsModule],
    template: `
        <mj-collapsible-panel SectionKey="internal-team" SectionName="Internal team" Icon="fa-solid fa-users"
            Variant="related-entity" [Form]="FormComponent" [FormContext]="FormContext" [DefaultExpanded]="!Record.IsSaved"
            [BadgeCount]="FormComponent.GetSectionRowCount('internal-team')">
            <div class="mjs-team" data-testid="deal-internal-team-editor">
                @if (TeamError(); as err) {
                    <div class="mjs-team__error" role="alert" data-testid="deal-team-error">
                        <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> {{ err }}
                    </div>
                }

                @if (Record.IsSaved) {
                    @if (TeamLoading()) {
                        <p class="mjs-deal-empty">Loading team…</p>
                    } @else if (Members().length === 0) {
                        <p class="mjs-deal-empty" data-testid="deal-team-empty">No internal team members yet. Add a colleague below.</p>
                    } @else {
                        <table class="mjs-team__table" data-testid="deal-team-table">
                            <thead>
                                <tr>
                                    <th>Member</th>
                                    <th>Role</th>
                                    <th class="is-num">Attribution %</th>
                                    <th class="is-act"></th>
                                </tr>
                            </thead>
                            <tbody>
                                @for (m of Members(); track m.ID) {
                                    <tr [attr.data-member-id]="m.ID">
                                        <td>{{ m.Employee || m.Person || '—' }}</td>
                                        <td>
                                            <select class="mjs-team__select"
                                                    [ngModel]="m.DealRoleID"
                                                    [disabled]="TeamBusy()"
                                                    (ngModelChange)="UpdateMemberRole(m, $event)">
                                                @for (r of Roles(); track r.ID) {
                                                    <option [ngValue]="r.ID">{{ r.Name }}</option>
                                                }
                                            </select>
                                        </td>
                                        <td class="is-num">
                                            <input type="number" class="mjs-team__pct" min="0" max="100" step="1"
                                                   [ngModel]="m.AttributionPct"
                                                   [disabled]="TeamBusy()"
                                                   (change)="UpdateMemberAttribution(m, $event)" />
                                        </td>
                                        <td class="is-act">
                                            <button type="button" class="mjs-team__remove" title="Remove team member"
                                                    data-testid="deal-team-remove"
                                                    [disabled]="TeamBusy()"
                                                    (click)="RemoveMember(m)">
                                                <i class="fa-solid fa-trash" aria-hidden="true"></i>
                                            </button>
                                        </td>
                                    </tr>
                                }
                            </tbody>
                        </table>
                    }
                } @else {
                    <p class="mjs-team__hint" data-testid="deal-team-new-hint">
                        <i class="fa-solid fa-circle-info" aria-hidden="true"></i>
                        The deal owner is added to the internal team automatically when this deal is saved.
                        Stage any additional colleagues below and they will be added with it.
                    </p>
                    @if (StagedMembers().length > 0) {
                        <table class="mjs-team__table" data-testid="deal-team-staged-table">
                            <thead>
                                <tr>
                                    <th>Member</th>
                                    <th>Role</th>
                                    <th class="is-num">Attribution %</th>
                                    <th class="is-act"></th>
                                </tr>
                            </thead>
                            <tbody>
                                @for (s of StagedMembers(); track s.Key) {
                                    <tr>
                                        <td>{{ s.EmployeeName }}</td>
                                        <td>{{ s.RoleName }}</td>
                                        <td class="is-num">{{ s.AttributionPct ?? '—' }}</td>
                                        <td class="is-act">
                                            <button type="button" class="mjs-team__remove" title="Remove staged member"
                                                    (click)="RemoveStagedMember(s.Key)">
                                                <i class="fa-solid fa-trash" aria-hidden="true"></i>
                                            </button>
                                        </td>
                                    </tr>
                                }
                            </tbody>
                        </table>
                    }
                }

                <div class="mjs-team__add" data-testid="deal-team-add-row">
                    <select class="mjs-team__select" data-testid="deal-team-employee"
                            [(ngModel)]="NewEmployeeID" [disabled]="TeamBusy()">
                        <option [ngValue]="null">— choose colleague —</option>
                        @for (e of Employees(); track e.ID) {
                            <option [ngValue]="e.ID">{{ e.Name }}</option>
                        }
                    </select>
                    <select class="mjs-team__select" data-testid="deal-team-role"
                            [(ngModel)]="NewRoleID" [disabled]="TeamBusy()">
                        <option [ngValue]="null">— choose role —</option>
                        @for (r of Roles(); track r.ID) {
                            <option [ngValue]="r.ID">{{ r.Name }}</option>
                        }
                    </select>
                    <input type="number" class="mjs-team__pct" min="0" max="100" step="1" placeholder="%"
                           data-testid="deal-team-pct"
                           [(ngModel)]="NewAttributionPct" [disabled]="TeamBusy()" />
                    <button type="button" class="mjs-team__add-btn" data-testid="deal-team-add"
                            [disabled]="TeamBusy() || !NewEmployeeID || !NewRoleID"
                            (click)="AddMember()">
                        <i class="fa-solid fa-plus" aria-hidden="true"></i> Add
                    </button>
                </div>
            </div>
        </mj-collapsible-panel>
    `,
    styles: [EMPTY_STATE_STYLES, `
        .mjs-team { padding: var(--mj-space-3) var(--mj-space-4); display: flex; flex-direction: column; gap: var(--mj-space-3); }
        .mjs-team__hint { margin: 0; font-size: var(--mj-text-sm); color: var(--mj-text-muted); display: flex; gap: var(--mj-space-2); align-items: baseline; }
        .mjs-team__error {
            padding: var(--mj-space-2) var(--mj-space-3); border-radius: var(--mj-radius-sm);
            background: var(--mj-status-error-bg); color: var(--mj-status-error-text);
            font-size: var(--mj-text-sm); display: flex; gap: var(--mj-space-2); align-items: baseline;
        }
        .mjs-team__table { width: 100%; border-collapse: collapse; font-size: var(--mj-text-sm); }
        .mjs-team__table th, .mjs-team__table td {
            padding: var(--mj-space-2) var(--mj-space-2); text-align: left;
            border-bottom: 1px solid var(--mj-border-subtle); vertical-align: middle;
        }
        .mjs-team__table th { color: var(--mj-text-muted); font-weight: var(--mj-font-medium); }
        .mjs-team__table .is-num { text-align: right; width: 108px; }
        .mjs-team__table .is-act { text-align: right; width: 40px; }
        .mjs-team__select, .mjs-team__pct {
            padding: var(--mj-space-1) var(--mj-space-2);
            border: 1px solid var(--mj-border-default); border-radius: var(--mj-radius-sm);
            background: var(--mj-bg-surface); color: var(--mj-text-primary);
            font-size: var(--mj-text-sm); font-family: inherit;
        }
        .mjs-team__pct { width: 76px; text-align: right; }
        .mjs-team__add { display: flex; flex-wrap: wrap; gap: var(--mj-space-2); align-items: center; }
        .mjs-team__add-btn {
            display: inline-flex; align-items: center; gap: var(--mj-space-1);
            padding: var(--mj-space-1) var(--mj-space-3); border: 0; border-radius: var(--mj-radius-sm);
            background: var(--mj-brand-primary); color: var(--mj-text-inverse);
            font-size: var(--mj-text-sm); font-weight: var(--mj-font-semibold); cursor: pointer;
        }
        .mjs-team__add-btn:disabled { opacity: 0.55; cursor: not-allowed; }
        .mjs-team__remove {
            padding: var(--mj-space-1) var(--mj-space-2); border: 0; background: transparent;
            color: var(--mj-text-muted); cursor: pointer; border-radius: var(--mj-radius-sm);
        }
        .mjs-team__remove:hover:not(:disabled) { color: var(--mj-status-error-text); background: var(--mj-bg-surface-hover); }
        .mjs-team__remove:disabled { opacity: 0.45; cursor: not-allowed; }
    `],
})
export class MJSDealTeamGridPanel extends BaseFormPanel<DealEntity> implements DoCheck {
    public readonly Entity = MJS_ENTITIES.DealTeamMember;
    public readonly Members = signal<DealTeamMemberRow[]>([]);
    public readonly StagedMembers = signal<StagedTeamMember[]>([]);
    public readonly Roles = signal<DealRoleOption[]>([]);
    public readonly Employees = signal<EmployeeOption[]>([]);
    public readonly TeamLoading = signal<boolean>(false);
    public readonly TeamBusy = signal<boolean>(false);
    public readonly TeamError = signal<string | null>(null);

    public NewEmployeeID: string | null = null;
    public NewRoleID: string | null = null;
    public NewAttributionPct: number | null = null;

    private loadedDealID: string | null = null;
    private lookupsLoaded = false;
    private recordSavedSubscription?: { unsubscribe(): void };

    public async ngOnInit(): Promise<void> {
        this.recordSavedSubscription = this.FormComponent?.RecordSaved?.subscribe(() => {
            void this.flushStagedAndReload();
        });
        await this.ensureLookups();
        this.ensureMembersLoaded();
    }

    public ngDoCheck(): void {
        this.ensureMembersLoaded();
    }

    public ngOnDestroy(): void {
        this.recordSavedSubscription?.unsubscribe();
    }

    public OnDataLoad(event: AfterDataLoadEventArgs): void {
        this.FormComponent.SetSectionRowCount('internal-team', event.totalRowCount);
        void this.refreshOwnerIfTheRosterMovedIt();
    }

    private async ensureLookups(): Promise<void> {
        if (this.lookupsLoaded) return;
        this.lookupsLoaded = true;
        const [employees, rolesResult] = await Promise.all([
            LoadEmployees(),
            new RunView().RunView<{ ID: string; Name: string; IsOwnerRole?: boolean; AllowsMultiplePerDeal?: boolean }>({
                EntityName: 'MJ_BizApps_Sales: Deal Roles',
                ExtraFilter: 'IsActive = 1',
                OrderBy: 'DisplayRank ASC, Name ASC',
                ResultType: 'simple',
                Fields: ['ID', 'Name', 'IsOwnerRole', 'AllowsMultiplePerDeal'],
            }),
        ]);
        if (employees) {
            this.Employees.set(employees);
        }
        if (rolesResult?.Success) {
            const mapped: DealRoleOption[] = (rolesResult.Results ?? []).map((r) => ({
                ID: String(r.ID),
                Name: String(r.Name),
                IsOwnerRole: r.IsOwnerRole === true,
                AllowsMultiplePerDeal: r.AllowsMultiplePerDeal !== false,
            }));
            this.Roles.set(mapped);
            if (!this.NewRoleID && mapped.length > 0) {
                const defaultRole = mapped.find((r) => !r.IsOwnerRole) ?? mapped[0];
                this.NewRoleID = defaultRole.ID;
            }
        }
    }

    private ensureMembersLoaded(): void {
        const dealID = this.Record?.IsSaved && this.Record.ID ? String(this.Record.ID) : null;
        if (!dealID) {
            this.loadedDealID = null;
            return;
        }
        if (dealID === this.loadedDealID) return;
        this.loadedDealID = dealID;
        void this.loadMembers(dealID);
    }

    private async loadMembers(dealID: string): Promise<void> {
        this.TeamLoading.set(true);
        this.TeamError.set(null);
        try {
            const res = await new RunView().RunView<DealTeamMemberRow>({
                EntityName: MJS_ENTITIES.DealTeamMember,
                ExtraFilter: `DealID = '${dealID}'`,
                OrderBy: '__mj_CreatedAt ASC',
                ResultType: 'simple',
                Fields: ['ID', 'EmployeeID', 'Employee', 'PersonID', 'Person', 'DealRoleID', 'DealRole', 'AttributionPct', 'IsActive'],
            });
            if (!res?.Success) {
                this.TeamError.set(res?.ErrorMessage || 'Could not load the internal team.');
                return;
            }
            const rows = res.Results ?? [];
            this.Members.set(rows);
            this.FormComponent?.SetSectionRowCount?.('internal-team', rows.length);
            void this.refreshOwnerIfTheRosterMovedIt();
        } catch (err) {
            this.TeamError.set(`Could not load the internal team: ${err instanceof Error ? err.message : String(err)}`);
        } finally {
            this.TeamLoading.set(false);
        }
    }

    public async AddMember(): Promise<void> {
        if (!this.NewEmployeeID || !this.NewRoleID || this.TeamBusy()) return;
        this.TeamError.set(null);

        if (!this.Record?.IsSaved) {
            const emp = this.Employees().find((e) => e.ID.toLowerCase() === this.NewEmployeeID!.toLowerCase());
            const role = this.Roles().find((r) => r.ID.toLowerCase() === this.NewRoleID!.toLowerCase());
            const key = `${this.NewEmployeeID}|${this.NewRoleID}`;
            if (this.StagedMembers().some((s) => s.Key === key)) {
                this.TeamError.set('That colleague and role are already staged.');
                return;
            }
            const next = [
                ...this.StagedMembers(),
                {
                    Key: key,
                    EmployeeID: this.NewEmployeeID,
                    EmployeeName: emp?.Name ?? '(employee)',
                    DealRoleID: this.NewRoleID,
                    RoleName: role?.Name ?? '(role)',
                    AttributionPct: this.NewAttributionPct,
                },
            ];
            this.StagedMembers.set(next);
            this.FormComponent?.SetSectionRowCount?.('internal-team', next.length);
            this.NewEmployeeID = null;
            this.NewAttributionPct = null;
            return;
        }

        this.TeamBusy.set(true);
        try {
            const md = new Metadata();
            const member = await md.GetEntityObject<DealTeamMemberEntity>(MJS_ENTITIES.DealTeamMember);
            member.NewRecord();
            member.DealID = this.Record.ID;
            member.EmployeeID = this.NewEmployeeID;
            member.PersonID = null;
            member.DealRoleID = this.NewRoleID;
            member.AttributionPct = this.NewAttributionPct ?? null;
            member.IsActive = true;
            if (!(await member.Save())) {
                this.TeamError.set(member.LatestResult?.CompleteMessage?.trim() || 'Could not add team member.');
                return;
            }
            this.NewEmployeeID = null;
            this.NewAttributionPct = null;
            await this.loadMembers(String(this.Record.ID));
        } catch (err) {
            this.TeamError.set(`Could not add team member: ${err instanceof Error ? err.message : String(err)}`);
        } finally {
            this.TeamBusy.set(false);
        }
    }

    public RemoveStagedMember(key: string): void {
        const next = this.StagedMembers().filter((s) => s.Key !== key);
        this.StagedMembers.set(next);
        this.FormComponent?.SetSectionRowCount?.('internal-team', next.length);
    }

    public async UpdateMemberRole(row: DealTeamMemberRow, roleID: string): Promise<void> {
        if (!roleID || roleID === row.DealRoleID || this.TeamBusy()) return;
        this.TeamBusy.set(true);
        this.TeamError.set(null);
        try {
            const md = new Metadata();
            const member = await md.GetEntityObject<DealTeamMemberEntity>(MJS_ENTITIES.DealTeamMember);
            if (!(await member.Load(row.ID))) {
                this.TeamError.set('Could not load team member to update.');
                return;
            }
            member.DealRoleID = roleID;
            if (!(await member.Save())) {
                this.TeamError.set(member.LatestResult?.CompleteMessage?.trim() || 'Could not update team member role.');
                await this.loadMembers(String(this.Record.ID));
                return;
            }
            await this.loadMembers(String(this.Record.ID));
        } catch (err) {
            this.TeamError.set(`Could not update role: ${err instanceof Error ? err.message : String(err)}`);
        } finally {
            this.TeamBusy.set(false);
        }
    }

    public async UpdateMemberAttribution(row: DealTeamMemberRow, event: Event): Promise<void> {
        if (this.TeamBusy()) return;
        const raw = (event.target as HTMLInputElement).value.trim();
        const parsed = raw === '' ? null : Number(raw);
        if (parsed !== null && (Number.isNaN(parsed) || parsed < 0 || parsed > 100)) {
            this.TeamError.set('Attribution % must be between 0 and 100.');
            return;
        }
        this.TeamBusy.set(true);
        this.TeamError.set(null);
        try {
            const md = new Metadata();
            const member = await md.GetEntityObject<DealTeamMemberEntity>(MJS_ENTITIES.DealTeamMember);
            if (!(await member.Load(row.ID))) {
                this.TeamError.set('Could not load team member to update.');
                return;
            }
            member.AttributionPct = parsed;
            if (!(await member.Save())) {
                this.TeamError.set(member.LatestResult?.CompleteMessage?.trim() || 'Could not update attribution %.');
                await this.loadMembers(String(this.Record.ID));
                return;
            }
            await this.loadMembers(String(this.Record.ID));
        } catch (err) {
            this.TeamError.set(`Could not update attribution %: ${err instanceof Error ? err.message : String(err)}`);
        } finally {
            this.TeamBusy.set(false);
        }
    }

    public async RemoveMember(row: DealTeamMemberRow): Promise<void> {
        if (this.TeamBusy()) return;
        this.TeamBusy.set(true);
        this.TeamError.set(null);
        try {
            const md = new Metadata();
            const member = await md.GetEntityObject<DealTeamMemberEntity>(MJS_ENTITIES.DealTeamMember);
            if (!(await member.Load(row.ID))) {
                this.TeamError.set('Could not load team member to remove.');
                return;
            }
            if (!(await member.Delete())) {
                this.TeamError.set(member.LatestResult?.CompleteMessage?.trim() || 'Could not remove team member.');
                return;
            }
            await this.loadMembers(String(this.Record.ID));
        } catch (err) {
            this.TeamError.set(`Could not remove team member: ${err instanceof Error ? err.message : String(err)}`);
        } finally {
            this.TeamBusy.set(false);
        }
    }

    private async flushStagedAndReload(): Promise<void> {
        const dealID = this.Record?.IsSaved && this.Record.ID ? String(this.Record.ID) : null;
        if (!dealID) return;
        const staged = this.StagedMembers();
        const failures: string[] = [];
        if (staged.length > 0) {
            this.StagedMembers.set([]);
            const md = new Metadata();
            for (const s of staged) {
                try {
                    const member = await md.GetEntityObject<DealTeamMemberEntity>(MJS_ENTITIES.DealTeamMember);
                    member.NewRecord();
                    member.DealID = dealID;
                    member.EmployeeID = s.EmployeeID;
                    member.PersonID = null;
                    member.DealRoleID = s.DealRoleID;
                    member.AttributionPct = s.AttributionPct;
                    member.IsActive = true;
                    if (!(await member.Save())) {
                        const detail = member.LatestResult?.CompleteMessage?.trim() || 'could not be saved';
                        failures.push(`${s.EmployeeName} (${s.RoleName}): ${detail}`);
                    }
                } catch (err) {
                    const detail = err instanceof Error ? err.message : String(err);
                    failures.push(`${s.EmployeeName} (${s.RoleName}): ${detail}`);
                }
            }
        }
        this.loadedDealID = dealID;
        await this.loadMembers(dealID);
        if (failures.length > 0) {
            this.TeamError.set(`Some staged team members could not be added: ${failures.join('; ')}`);
        }
    }

    /**
     * Bring the page's owner up to date after the inline team editor changed the roster.
     */
    private async refreshOwnerIfTheRosterMovedIt(): Promise<void> {
        const record = this.Record;
        if (!record?.IsSaved || record.Dirty) {
            return;
        }
        const id = record.ID;
        if (!id) {
            return;
        }

        const read = await new RunView().RunView<{ OwnerEmployeeID: string | null }>({
            EntityName: MJS_ENTITIES.Deal,
            ExtraFilter: `ID = '${id}'`,
            ResultType: 'simple',
            Fields: ['OwnerEmployeeID'],
        });
        if (!read.Success) {
            return;   // a failed read is not evidence the owner moved; leave the page as it is
        }

        const stored = String((read.Results ?? [])[0]?.OwnerEmployeeID ?? '').toLowerCase();
        const shown = String(record.OwnerEmployeeID ?? '').toLowerCase();
        if (stored === shown) {
            return;
        }
        await record.Load(id);
    }
}

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-related-buying-team',
    skipNullKeyWarning: true,
    metadata: {
        entity: E, slot: 'after-related', sortKey: 52, contributionKey: 'buying-team', inclusion: 'Primary',
        relatedEntity: MJS_ENTITIES.DealContactRole, relatedJoinField: 'DealID',
    },
})
@Component({
    selector: 'mjs-deal-buying-team-panel',
    standalone: true,
    imports: [CommonModule, BaseFormsModule],
    template: `
        <mj-collapsible-panel SectionKey="buying-team" SectionName="Customer contacts" Icon="fa-solid fa-user-tag"
            Variant="related-entity" [Form]="FormComponent" [FormContext]="FormContext" [DefaultExpanded]="!Record.IsSaved"
            [BadgeCount]="FormComponent.GetSectionRowCount('buying-team')">
            @if (Record.IsSaved) {
                <!-- golive#428: reps read "Buying team" as roles only, and could not see the deal's
                     primary and billing contacts here. Those two are fields on the deal, not rows in
                     this grid, so they are shown above it and set in Account & people. What may be
                     printed is decided in deal-contacts-summary.ts. -->
                @if (ContactsSummary; as summary) {
                    <p class="mjs-deal-hint" data-testid="deal-contacts-summary">{{ summary }}. Set them under Account &amp; people.</p>
                }
                <p class="mjs-deal-hint" data-testid="deal-contacts-hint">Add anyone else involved on the customer side. A buying role is optional.</p>
                <mj-explorer-entity-data-grid
                    [Params]="FormComponent.BuildRelationshipViewParamsByEntityName(Entity, 'DealID')"
                    [NewRecordValues]="FormComponent.NewRecordValues(Entity, 'DealID')"
                    [AllowLoad]="FormComponent.IsSectionExpanded('buying-team')"
                    [ShowToolbar]="true"
                    (Navigate)="FormComponent.OnFormNavigate($event)"
                    (AfterDataLoad)="OnDataLoad($event)">
                </mj-explorer-entity-data-grid>
            } @else {
                <p class="mjs-deal-empty">Save the deal first. Contacts are linked to it once it exists.</p>
            }
        </mj-collapsible-panel>
    `,
    styles: [EMPTY_STATE_STYLES, CONTACTS_HINT_STYLES],
})
export class MJSDealBuyingTeamPanel extends BaseFormPanel<DealEntity> {
    public readonly Entity = MJS_ENTITIES.DealContactRole;
    public OnDataLoad(event: AfterDataLoadEventArgs): void {
        this.FormComponent.SetSectionRowCount('buying-team', event.totalRowCount);
    }

    /** The deal's primary and billing contacts, as the line above the grid. See `deal-contacts-summary.ts`. */
    public get ContactsSummary(): string | null {
        return DealContactsSummary([
            this.contactPart('Primary contact', 'PrimaryContactID', 'PrimaryContact'),
            this.contactPart('Billing contact', 'BillingContactID', 'BillingContact'),
        ]);
    }

    /** Reads the name only when field-level security allows it: `Get()` throws for a denied field (#403). */
    private contactPart(label: string, idField: string, nameField: 'PrimaryContact' | 'BillingContact'): DealContactSummaryPart {
        const provider = this.FormComponent?.ProviderToUse ?? Metadata.Provider;
        const readable = IsFieldReadable(this.Record?.EntityInfo, nameField, provider?.CurrentUser);
        return {
            Label: label,
            Name: readable ? this.Record[nameField] : null,
            Readable: readable,
            Changed: this.Record.GetFieldByName(idField)?.Dirty === true,
        };
    }
}

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-related-activity',
    skipNullKeyWarning: true,
    metadata: {
        entity: E, slot: 'after-related', sortKey: 46, contributionKey: 'activity', inclusion: 'Primary',
        relatedEntity: MJS_FOREIGN_ENTITIES.ActivityLink, relatedJoinField: 'RecordID',
    },
})
@Component({
    selector: 'mjs-deal-activity-panel',
    standalone: true,
    encapsulation: ViewEncapsulation.None,
    imports: [CommonModule, BaseFormsModule, EntityViewerModule, DealActivityTimelineComponent],
    template: `
        <mj-collapsible-panel SectionKey="activity" SectionName="Activity" Icon="fa-solid fa-timeline"
            Variant="related-entity" [Form]="FormComponent" [FormContext]="FormContext" [DefaultExpanded]="true">
            @if (Record.IsSaved) {
                <div class="mjs-deal-activity">
                    <mjs-deal-activity-timeline #compose [DealID]="Record.ID" [ComposeOnly]="true"
                        (Logged)="OnLogged()"></mjs-deal-activity-timeline>
                    <!-- Mounted only once the deal's view exists: with no view the viewer loads every
                         activity, and a view bound during that load is dropped (golive#432). -->
                    @if (ActivityEntity && ActivityView) {
                        <div class="mjs-deal-activity__viewer">
                            <!-- New goes to the compose form above: it is the only path that links the new
                                 activity to this deal. -->
                            <mj-entity-viewer
                                [Entity]="ActivityEntity"
                                [ViewEntity]="ActivityView"
                                (RecordSelected)="OnActivitySelected($event)"
                                (RecordOpened)="OnActivityOpened($event)"
                                (OpenRelatedRecordRequested)="OnActivityRelatedRecord($event)"
                                (CreateRecordRequested)="compose.FocusCompose()">
                            </mj-entity-viewer>
                        </div>
                        <!-- Who the selected activity is linked to (#408): the grid has no column for it. -->
                        <div class="mjs-deal-activity__links">
                            @if (!Linked) {
                                <span class="mjs-deal-activity__hint">Select an activity to see who it is linked to.</span>
                            } @else {
                                <span class="mjs-deal-activity__hint">Linked to:</span>
                                @for (party of Linked; track $index) {
                                    <span class="mjs-deal-activity__party" [title]="party.Role">
                                        <i class="fa-solid" aria-hidden="true"
                                            [class.fa-user]="party.Icon === 'person'"
                                            [class.fa-building]="party.Icon === 'organization'"
                                            [class.fa-at]="party.Icon === 'other'"></i>
                                        {{ party.Name }}
                                    </span>
                                } @empty {
                                    <span>this deal only</span>
                                }
                            }
                        </div>
                    }
                </div>
            } @else {
                <p class="mjs-deal-empty">Save the deal first. Activity is logged against it from then on.</p>
            }
        </mj-collapsible-panel>
    `,
    styles: [EMPTY_STATE_STYLES, `
        .mjs-deal-activity { display: flex; flex-direction: column; gap: var(--mj-space-3); padding: var(--mj-space-3) var(--mj-space-4) var(--mj-space-5); min-height: 0; }
        .mjs-deal-activity__viewer {
            min-height: 420px; height: 480px;
            display: flex; flex-direction: column;
            border: 1px solid var(--mj-border-default); border-radius: var(--mj-radius-md); overflow: hidden;
        }
        .mjs-deal-activity__links { display: flex; flex-wrap: wrap; align-items: center; gap: var(--mj-space-2); font-size: 0.8125rem; color: var(--mj-text-primary); }
        .mjs-deal-activity__hint { color: var(--mj-text-muted); }
        .mjs-deal-activity__party {
            display: inline-flex; align-items: center; gap: 4px; padding: 2px 8px;
            border: 1px solid var(--mj-border-default); border-radius: var(--mj-radius-sm);
        }
        .mjs-deal-activity__viewer mj-entity-viewer {
            display: flex; flex-direction: column; flex: 1 1 auto; height: 100%; width: 100%;
        }
    `],
})
export class MJSDealActivityPanel extends BaseFormPanel<DealEntity> {
    private readonly cdr = inject(ChangeDetectorRef);
    public ActivityEntity: EntityInfo | null = null;
    public ActivityView: ReturnType<typeof SyntheticActivityView> | null = null;

    public async ngOnInit(): Promise<void> {
        const md = new Metadata();
        this.ActivityEntity = md.Entities.find((e) => e.Name === MJS_FOREIGN_ENTITIES.Activity) ?? null;
        await this.refreshView();
    }

    public override OnRecordRefreshed(_record: DealEntity): void {
        void this.refreshView();
    }

    /** The selected activity's links, or null when none is selected. */
    public Linked: LinkedParty[] | null = null;
    private selectedActivityID: string | null = null;

    public OnLogged(): void {
        this.selectedActivityID = null;
        this.Linked = null;
        void this.refreshView();
    }

    public async OnActivitySelected(event: RecordSelectedEvent): Promise<void> {
        const id = String(event.compositeKey?.GetValueByFieldName('ID') ?? event.record?.['ID'] ?? '');
        if (!id) return;
        this.selectedActivityID = id;
        const linked = await this.readLinkedParties(id);
        if (this.selectedActivityID !== id) return; // a later click won
        this.Linked = linked;
        this.cdr.detectChanges();
    }

    /** One read of the activity's links, then one `RunViews` for the people's and organizations' names. */
    private async readLinkedParties(activityID: string): Promise<LinkedParty[] | null> {
        const md = new Metadata();
        const idOf = (name: string): string => md.Entities.find((e) => e.Name === name)?.ID ?? '';
        const ids = { Deal: idOf(MJS_ENTITIES.Deal), Person: idOf(MJS_FOREIGN_ENTITIES.Person), Organization: idOf(MJS_FOREIGN_ENTITIES.Organization) };
        const rv = new RunView();
        const links = await rv.RunView<ActivityLinkFields>({
            EntityName: MJS_FOREIGN_ENTITIES.ActivityLink,
            ExtraFilter: `ActivityID = '${activityID.replace(/'/g, "''")}'`,
            Fields: ['Role', 'EntityID', 'RecordID', 'IdentityValue', 'Entity'],
            OrderBy: 'Sequence',
            ResultType: 'simple',
        });
        if (!links.Success) {
            console.error('Deal activity: could not read the activity links', links.ErrorMessage);
            return null;
        }
        const rows = links.Results ?? [];
        const inList = (entityID: string): string =>
            rows.filter((l) => l.EntityID?.toLowerCase() === entityID.toLowerCase() && l.RecordID)
                .map((l) => `'${String(l.RecordID).replace(/'/g, "''")}'`).join(', ') || 'NULL';
        const [people, orgs] = await rv.RunViews([
            { EntityName: MJS_FOREIGN_ENTITIES.Person, ExtraFilter: `ID IN (${inList(ids.Person)})`, Fields: ['ID', 'DisplayName'], ResultType: 'simple' },
            { EntityName: MJS_FOREIGN_ENTITIES.Organization, ExtraFilter: `ID IN (${inList(ids.Organization)})`, Fields: ['ID', 'Name'], ResultType: 'simple' },
        ]);
        for (const r of [people, orgs].filter((x) => !x?.Success)) {
            console.error('Deal activity: could not read linked names; showing IDs', r?.ErrorMessage);
        }
        const names = new Map<string, string>();
        for (const r of (people?.Results ?? []) as { ID: string; DisplayName: string }[]) names.set(r.ID.toLowerCase(), r.DisplayName);
        for (const r of (orgs?.Results ?? []) as { ID: string; Name: string }[]) names.set(r.ID.toLowerCase(), r.Name);
        return LinkedParties(rows, ids, String(this.Record.ID), names);
    }

    public OnActivityOpened(event: RecordOpenedEvent): void {
        const id = (event.compositeKey?.GetValueByFieldName('ID') ?? event.record?.['ID']) as string | undefined;
        if (!id) return;
        this.FormComponent.OnFormNavigate({
            Kind: 'record',
            EntityName: MJS_FOREIGN_ENTITIES.Activity,
            PrimaryKey: CompositeKey.FromID(id),
        });
    }

    /** A linked cell in the Activity grid, opened the way a row double-click is. */
    public OnActivityRelatedRecord(nav: ViewRelatedRecordNavigation): void {
        const target = RelatedRecordTarget(nav);
        if (target) {
            this.FormComponent.OnFormNavigate({ Kind: 'record', EntityName: target.EntityName, PrimaryKey: target.Key });
        }
    }

    private async refreshView(): Promise<void> {
        if (!this.ActivityEntity || !this.Record?.ID) {
            this.ActivityView = null;
            return;
        }
        const md = new Metadata();
        const dealEntityID = md.Entities.find((e) => e.Name === MJS_ENTITIES.Deal)?.ID;
        if (!dealEntityID) {
            this.ActivityView = SyntheticActivityView(this.ActivityEntity, '1 = 0');
            this.cdr.detectChanges();
            return;
        }
        const rv = new RunView();
        const anchors = await rv.RunView<{ ActivityID: string }>({
            EntityName: MJS_FOREIGN_ENTITIES.ActivityLink,
            ExtraFilter: `EntityID = '${dealEntityID.replace(/'/g, "''")}' AND RecordID = '${String(this.Record.ID).replace(/'/g, "''")}'`,
            Fields: ['ActivityID'],
            ResultType: 'simple',
        });
        const ids = anchors.Success
            ? [...new Set((anchors.Results ?? []).map((r) => String(r.ActivityID)).filter(Boolean))]
            : [];
        const where = ids.length
            ? `ID IN (${ids.map((id) => `'${id.replace(/'/g, "''")}'`).join(',')})`
            : '1 = 0';
        this.ActivityView = SyntheticActivityView(this.ActivityEntity, where);
        this.cdr.detectChanges();
    }
}

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-related-stage-history',
    skipNullKeyWarning: true,
    metadata: {
        entity: E, slot: 'after-related', sortKey: 44, contributionKey: 'stage-history', inclusion: 'Primary',
        relatedEntity: MJS_ENTITIES.DealStageEvent, relatedJoinField: 'DealID',
    },
})
@Component({
    selector: 'mjs-deal-history-panel',
    standalone: true,
    imports: [CommonModule, BaseFormsModule],
    template: `
        <mj-collapsible-panel SectionKey="stage-history" SectionName="Stage history" Icon="fa-solid fa-clock-rotate-left"
            Variant="related-entity" [Form]="FormComponent" [FormContext]="FormContext" [DefaultExpanded]="!Record.IsSaved"
            [BadgeCount]="FormComponent.GetSectionRowCount('stage-history')">
            @if (Record.IsSaved) {
                <mj-explorer-entity-data-grid
                    [Params]="FormComponent.BuildRelationshipViewParamsByEntityName(Entity, 'DealID')"
                    [NewRecordValues]="FormComponent.NewRecordValues(Entity, 'DealID')"
                    [AllowLoad]="FormComponent.IsSectionExpanded('stage-history')"
                    [ShowToolbar]="true"
                    [ShowNewButton]="false"
                    [ShowDeleteButton]="false"
                    (Navigate)="FormComponent.OnFormNavigate($event)"
                    (AfterDataLoad)="OnDataLoad($event)">
                </mj-explorer-entity-data-grid>
            } @else {
                <p class="mjs-deal-empty">Save the deal first. Stage changes are recorded from then on.</p>
            }
        </mj-collapsible-panel>
    `,
    styles: [EMPTY_STATE_STYLES],
})
/**
 * READ-ONLY ON EVERY DEAL, open or closed (bc-aidp-next-golive#206 item 5).
 *
 * These rows are written by the server as part of each save -- they are the deal's audit trail, and a
 * hand-typed one is a lie about what happened. The toolbar stays for search and export; only the two
 * write affordances go.
 *
 * `ShowDeleteButton` already defaults to false. It is set anyway, because a default is not a decision
 * and this panel should not quietly grow a delete button if that default ever changes.
 */
export class MJSDealHistoryPanel extends BaseFormPanel<DealEntity> {
    public readonly Entity = MJS_ENTITIES.DealStageEvent;
    public OnDataLoad(event: AfterDataLoadEventArgs): void {
        this.FormComponent.SetSectionRowCount('stage-history', event.totalRowCount);
    }
}

/** How the Payment schedule panel prints the order's amounts and days: the way the order form does. */
const SCHEDULE_FORMAT: DealOrderScheduleFormat = {
    Money: (amount) => FormatMoney(amount),
    Day: (day) => FormatDate(day, { Numeric: true }),
};

@RegisterClassEx(BaseFormPanel, {
    key: 'sales:deal-related-payment-schedule',
    skipNullKeyWarning: true,
    metadata: {
        entity: E, slot: 'after-related', sortKey: 88, contributionKey: 'payment-schedule', inclusion: 'Primary',
        // Still claimed, so the generic grid over the deal's own (now unused) schedule table stays off the form.
        relatedEntity: MJS_ENTITIES.DealPaymentSchedule, relatedJoinField: 'DealID',
    },
})
@Component({
    selector: 'mjs-deal-schedule-panel',
    standalone: true,
    imports: [CommonModule, BaseFormsModule, MJOPaymentScheduleEditorComponent],
    template: `
        <mj-collapsible-panel SectionKey="payment-schedule" SectionName="Payment schedule" Icon="fa-solid fa-calendar-week"
            Variant="related-entity" [Form]="FormComponent" [FormContext]="FormContext" [DefaultExpanded]="!Record.IsSaved"
            [BadgeCount]="FormComponent.GetSectionRowCount('payment-schedule')">
            @if (Record.IsSaved && Record.OrderID) {
                <!-- THE ORDER'S SCHEDULE, not a copy of it (bc-aidp-next-golive#507). The table is read
                     with orders' loader and the editor below is orders' own, so the deal form and the
                     order form show and change the same rows. Mounted on first expand and kept, so
                     collapsing the section does not throw away an edit in progress. -->
                @if (Opened) {
                    @if (LoadError) {
                        <p class="mjs-deal-empty" role="alert" data-testid="deal-schedule-error">
                            <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i> {{ LoadError }}
                        </p>
                    } @else if (Schedule && !Editing) {
                        @if (Rows.length) {
                            <div class="mjs-deal-schedule-wrap">
                                <table class="mjs-deal-schedule" data-testid="deal-schedule-table">
                                    <thead>
                                        <tr>
                                            <th>Installment</th>
                                            <th>Due</th>
                                            <th class="is-num">Amount</th>
                                            <th>Status</th>
                                            <th>Invoice</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        @for (row of Rows; track row.Key) {
                                            <tr>
                                                <td>{{ row.Number }}</td>
                                                <td>{{ row.Due }}</td>
                                                <td class="is-num">{{ row.Amount }}</td>
                                                <td>{{ row.Status }}</td>
                                                <td>{{ row.Invoice }}</td>
                                            </tr>
                                            @if (row.Note) {
                                                <tr class="mjs-deal-schedule__note"><td></td><td colspan="4">Internal note: {{ row.Note }}</td></tr>
                                            }
                                        }
                                    </tbody>
                                </table>
                            </div>
                            @if (GapSentence) {
                                <p class="mjs-deal-schedule-gap" role="status" data-testid="deal-schedule-gap">
                                    <i class="fa-solid fa-triangle-exclamation" aria-hidden="true"></i>
                                    <span>{{ GapSentence }} The deal cannot be closed as won until they match.</span>
                                </p>
                            }
                        } @else {
                            <p class="mjs-deal-empty" data-testid="deal-schedule-none">No installments scheduled. The order is billed in full on one invoice.</p>
                        }
                    }
                    <div class="mjs-deal-schedule-editor">
                        <mjo-payment-schedule-editor
                            [OrderHeaderID]="Record.OrderID"
                            [RefreshKey]="RefreshKey"
                            (Saved)="OnScheduleSaved()"
                            (EditingChange)="OnEditingChange($event)">
                        </mjo-payment-schedule-editor>
                    </div>
                }
            } @else if (!Record.IsSaved) {
                <p class="mjs-deal-empty">A payment schedule cannot be created until the deal is saved.</p>
            } @else {
                <!-- Saved with no order: the legacy deal that closed before a save minted one. -->
                <p class="mjs-deal-empty">This deal has no order, so a payment schedule cannot be created.</p>
            }
        </mj-collapsible-panel>
    `,
    styles: [EMPTY_STATE_STYLES, `
        .mjs-deal-schedule-wrap { width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch; }
        .mjs-deal-schedule { width: 100%; border-collapse: collapse; font-size: var(--mj-text-sm); }
        .mjs-deal-schedule th, .mjs-deal-schedule td {
            padding: var(--mj-space-2) var(--mj-space-3); text-align: left; border-bottom: 1px solid var(--mj-border-subtle);
            white-space: nowrap;
        }
        .mjs-deal-schedule th { color: var(--mj-text-muted); font-weight: var(--mj-font-medium); }
        .mjs-deal-schedule .is-num { text-align: right; font-variant-numeric: tabular-nums; }
        .mjs-deal-schedule__note td { color: var(--mj-text-muted); padding-top: 0; white-space: normal; }
        .mjs-deal-schedule-gap {
            display: flex; gap: var(--mj-space-2); align-items: baseline;
            margin: var(--mj-space-3) 0 0; padding: var(--mj-space-2) var(--mj-space-3);
            border-radius: var(--mj-radius-sm); border-left: 3px solid var(--mj-status-warning);
            background: var(--mj-status-warning-bg); color: var(--mj-status-warning-text); font-size: var(--mj-text-sm);
        }
        .mjs-deal-schedule-editor { margin-top: var(--mj-space-3); }
    `],
})
export class MJSDealSchedulePanel extends BaseFormPanel<DealEntity> implements DoCheck {
    private readonly cdr = inject(ChangeDetectorRef);
    private requestId = 0;
    private loadedKey: string | null = null;
    private savedCount = 0;

    /** The order's schedule as orders last read it. Null before the first read and after a failed one. */
    public Schedule: PaymentScheduleDraft | null = null;
    /** Why the schedule could not be read, or null. */
    public LoadError: string | null = null;
    /** True while orders' editor is open: it lists every installment itself, so the table is hidden. */
    public Editing = false;
    /** True from the first time the section is expanded. Nothing is read for a section nobody opened. */
    public Opened = false;

    /** The installments as the read-only table prints them. */
    public get Rows(): DealOrderScheduleRow[] {
        return this.Schedule ? DealOrderScheduleRows(this.Schedule, SCHEDULE_FORMAT) : [];
    }

    /** One sentence on installments that do not add up to the order, or null. */
    public get GapSentence(): string | null {
        return this.Schedule ? DealOrderScheduleGapSentence(this.Schedule, SCHEDULE_FORMAT) : null;
    }

    /**
     * Changes whenever the deal is saved or the schedule is, so the table and the editor read again.
     *
     * A product added or changed on the deal saves the deal (`MJSDealLinesPanel.OnLineSaved`), which
     * moves `__mj_UpdatedAt`; that is how a new order total reaches this panel.
     */
    public get RefreshKey(): string {
        const record = this.Record;
        const saved = record?.__mj_UpdatedAt instanceof Date ? record.__mj_UpdatedAt.getTime() : '';
        return `${record?.OrderID ?? ''}|${saved}|${this.savedCount}`;
    }

    /** Read on first expand, and again whenever {@link RefreshKey} moves; never under an open editor. */
    public ngDoCheck(): void {
        if (!this.Record?.IsSaved || !this.Record.OrderID) return;
        if (!this.Opened && !this.FormComponent?.IsSectionExpanded('payment-schedule')) return;
        this.Opened = true;
        if (this.Editing || this.RefreshKey === this.loadedKey) return;
        this.loadedKey = this.RefreshKey;
        void this.read(String(this.Record.OrderID));
    }

    public OnScheduleSaved(): void {
        this.savedCount++;
    }

    public OnEditingChange(editing: boolean): void {
        this.Editing = editing;
        this.cdr.detectChanges();
    }

    /**
     * Read the order's schedule with orders' loader. Guarded by a request counter so an earlier read
     * still in flight cannot overwrite a newer one.
     */
    private async read(orderID: string): Promise<void> {
        const requestId = ++this.requestId;
        let schedule: PaymentScheduleDraft | null = null;
        let error: string | null = null;
        try {
            schedule = await LoadPaymentScheduleDraft(orderID);
        } catch (err) {
            error = err instanceof Error ? err.message : String(err);
        }
        if (requestId !== this.requestId) return;
        this.Schedule = schedule;
        this.LoadError = error;
        this.FormComponent.SetSectionRowCount('payment-schedule', schedule?.Rows.length ?? 0);
        this.cdr.detectChanges();
    }
}
