/**
 * @fileoverview The close lock's field rule, in ONE place.
 *
 * WHY THIS IS NOT A PRIVATE STATIC ANY MORE. The lock is enforced in
 * `DealEntityServer.Save()` — deliberately, so an Action, an agent and a raw `BaseEntity.Save()` all hit
 * the same wall (master plan §7.3, L-17). But the Explorer form has to know the SAME rule to be usable:
 * a form that presents a frozen field as editable invites someone to type into it, press Save, and be
 * refused by the server. That is a correct refusal delivered at the worst possible moment.
 *
 * Two copies of this list would drift, and the drift would be invisible until a user hit it — the form
 * would offer a field the server refuses, or grey out one it would have accepted. So the server reads
 * this and the form reads this, and there is nothing to keep in sync.
 *
 * It lives in `sales-entities` because that is the only package both the entity server and the Angular
 * layer already depend on.
 *
 * ── THE RULE ────────────────────────────────────────────────────────────────────────────────────
 *
 * When a deal enters a status whose `DealStatusType.LocksDeal` is set, the deal, its lines and its team
 * become immutable — **except** for these fields. The lock is field-by-field rather than a wall because
 * a closed deal still needs notes: someone has to be able to write "customer asked about renewal"
 * without reopening the deal and falsifying its provenance. Everything a contract or an order was
 * derived from is frozen.
 *
 * Reopening is the one audited way back through, via `Sales.ReopenDeal`, which records a reason.
 *
 * @module @mj-biz-apps/sales-entities
 */
import { Metadata, RunView, type UserInfo } from '@memberjunction/core';
import { UUIDsEqual } from '@memberjunction/global';
import type { SalesCloseDealInput } from './generated/remote_operations.js';
import { SalesEngineBase } from './sales-engine-base.js';

/**
 * The deal fields that stay editable while the deal is locked, on ANY locked deal.
 *
 * Pinned by integration check CD14, which closes a deal and then proves each of these is genuinely
 * accepted and that a field outside the set is genuinely refused — so this cannot quietly stop
 * describing what the server does.
 */
const EDITABLE_ON_ANY_LOCKED_DEAL: ReadonlySet<string> = new Set<string>([
    // Commentary. A closed deal still gets notes, and forcing a reopen to add one would corrupt the
    // reopen record with administrative noise.
    'Description',
    // Follow-up. NextStepDate is here because leaving one of the pair open and the other frozen makes
    // no sense -- a next step nobody may date is half a field.
    'NextStep',
    'NextStepDate',
    // Attribution and bookkeeping. Nothing downstream reads these, and they are routinely corrected
    // after the fact: the contract takes the PRIMARY contact, not the billing one, and Lead Source and
    // Campaign exist for reporting.
    'BillingContactID',
    'LeadSourceTypeID',
    'CampaignID',
    // Signed date is routinely known or corrected after a win without reopening (golive#515).
    'ExecutionDate',
]);

/**
 * The fields that stay editable only on a LOST deal.
 *
 * golive#206's field table says "Loss Notes (Lost deals only)", and item 3 asks that the server's
 * list "match this list exactly". An earlier version of this module put `LossNotes` in the flat set
 * above and said so out loud: a conditional member would need the form and the server to evaluate the
 * same condition, which is the drift this module exists to prevent.
 *
 * That reasoning was weaker than it read. THIS module is exactly where such a condition belongs --
 * the same place that already owns "how you decide a deal is locked at all". Both sides now pass a
 * flag they already hold, from the same resolver, and the condition itself lives here once.
 *
 * `LossReasonID` stays frozen on every deal, lost included: the close event records which reason was
 * chosen, and rewriting it would make that event dishonest. Notes are the channel for corrections.
 */
const EDITABLE_ON_A_LOST_DEAL: ReadonlySet<string> = new Set<string>(['LossNotes']);

/**
 * Every field a locked deal still accepts, given its outcome and whether its persisted account is blank.
 *
 * Takes the flags rather than exposing a flat set, so a caller cannot read the list and forget the
 * condition. That is not hypothetical: four call sites used to read the flat constant directly.
 *
 * @param isLost - whether the deal's PERSISTED status carries `IsLost`. When it cannot be determined,
 *                 pass `false`: refusing an edit to a closed deal is the cheaper mistake.
 * @param accountBlank - whether the deal's PERSISTED `AccountID` is blank, allowing a closed deal with
 *                       no account to be linked to one once without reopening (golive#306).
 */
export function DealFieldsEditableWhileLocked(isLost: boolean, accountBlank = false): ReadonlySet<string> {
    if (!isLost && !accountBlank) {
        return EDITABLE_ON_ANY_LOCKED_DEAL;
    }
    return new Set<string>([
        ...EDITABLE_ON_ANY_LOCKED_DEAL,
        ...(isLost ? EDITABLE_ON_A_LOST_DEAL : []),
        ...(accountBlank ? ['AccountID'] : []),
    ]);
}

/**
 * Whether `fieldName` may still be edited on a locked deal with this outcome.
 *
 * Callers should prefer this to reaching into the sets, so the membership test stays in one place.
 */
export function IsDealFieldEditableWhileLocked(
    fieldName: string,
    isLost: boolean,
    accountBlank = false,
): boolean {
    return (
        EDITABLE_ON_ANY_LOCKED_DEAL.has(fieldName) ||
        (isLost && EDITABLE_ON_A_LOST_DEAL.has(fieldName)) ||
        (accountBlank && fieldName === 'AccountID')
    );
}

/**
 * The close stamps: written by `Sales.CloseDeal`, cleared by `Sales.ReopenDeal`, and by nothing else
 * (bizapps-sales#252).
 *
 * Not a lock rule -- they are frozen on an OPEN deal too. Every surface that asks "has this deal
 * closed?" reads these stamps, because they are what the close writes when it actually runs. A stamp
 * typed onto an open deal therefore made the whole header call it closed: a rep looking for where to
 * enter an expected close found Actual Close Date, typed a future day, and the deal read "Closed".
 *
 * Here for the reason the lock's own list is: the entity server refuses a direct write and the form
 * renders the fields read-only, and both read this one set.
 */
const DEAL_CLOSE_STAMP_FIELDS: ReadonlySet<string> = new Set<string>(['ClosedAt', 'ActualCloseDate', 'ClosedByUserID']);

/** Every close stamp, for a caller that has to walk them. */
export function DealCloseStampFields(): readonly string[] {
    return [...DEAL_CLOSE_STAMP_FIELDS];
}

/** Whether `fieldName` is a close stamp, which only the close and the reopen may write. */
export function IsDealCloseStamp(fieldName: string): boolean {
    return DEAL_CLOSE_STAMP_FIELDS.has(fieldName);
}

/**
 * What each editable-while-locked field is CALLED on screen.
 *
 * The lock notice used to interpolate the raw field names, so a user read "only Description and
 * NextStep can still be changed" — `NextStep` being a column name that appears nowhere on the form.
 * golive#207 asks for the labels a salesperson sees.
 *
 * Falling back to the field name is deliberate rather than throwing: a field added to the set without
 * a label here should read slightly wrong, not take the whole notice down. `DealFieldLabel` is
 * exported so a test can prove every member of the set has one.
 */
const DEAL_FIELD_LABELS: Readonly<Record<string, string>> = {
    Description: 'Description',
    NextStep: 'Next Step',
    NextStepDate: 'Next Step Date',
    BillingContactID: 'Billing Contact',
    LeadSourceTypeID: 'Lead Source',
    CampaignID: 'Campaign',
    LossNotes: 'Loss Notes',
    // The two below match the relabels in metadata/entity-fields/.deal-field-labels.json, which set
    // them on the virtual name fields (DealStatusType, ForecastCategoryType) the form reads. A test
    // pins every override to that file, so a relabel there cannot leave a notice naming a field the
    // form no longer shows (#387).
    DealStatusTypeID: 'Status',
    ForecastCategoryTypeID: 'Forecast Category',
    // The close stamps, named in the refusal a direct write gets (#252).
    ClosedByUserID: 'Closed By',
};

/**
 * Splits a column name into words and drops a trailing `ID`: `ExpectedCloseDate` -> `Expected Close
 * Date`, `BillingContactID` -> `Billing Contact`.
 *
 * THIS EXISTS BECAUSE THE MAP ABOVE COVERS THE WRONG HALF OF THE RULE. It holds the fields the lock
 * leaves EDITABLE -- what row 16 lists. Row 18 names the FROZEN fields, and there are far more of
 * those, none of them in the map: `Amount`, `ExpectedCloseDate`, `AnnualIncreasePctOverride` and every
 * other column a form or an importer can set. Falling back to the raw field name meant row 18 read
 * "ExpectedCloseDate, AnnualIncreasePctOverride cannot be changed" -- the exact "NextStep being a
 * column name that appears nowhere on the form" complaint the map was added to answer, on the message
 * a user is far more likely to see.
 *
 * Deriving rather than hand-listing the frozen set, because a hand list would have to be extended
 * every time a column is added and would read correctly right up until somebody forgot -- the same
 * shape as the gap it is replacing. The map stays for the two labels a split cannot produce
 * (`LeadSourceTypeID` -> "Lead Source", not "Lead Source Type") and is now an override rather than
 * the only source of a label.
 */
function SplitFieldName(fieldName: string): string {
    return fieldName
        .replace(/ID$/, '')
        .replace(/([a-z0-9])([A-Z])/g, '$1 $2')
        .replace(/([A-Z]+)([A-Z][a-z])/g, '$1 $2')
        .trim();
}

/** The on-screen label for a deal field: the override if there is one, else the field name split into words. */
export function DealFieldLabel(fieldName: string): string {
    return DEAL_FIELD_LABELS[fieldName] ?? SplitFieldName(fieldName);
}

/**
 * What the lock notice lists as still editable.
 *
 * DEAL STATUS IS IN HERE AND NOT IN `DealFieldsEditableWhileLocked`, which looks like a
 * contradiction and is not. That set is what the SERVER accepts in a bare save, and golive#205 asks
 * for a bare status write to be refused on every path — the status moves through `Sales.CloseDeal`
 * and `Sales.ReopenDeal`, which the form's status control routes to. So the field IS editable to a
 * person and IS NOT writable by a raw save, and one set cannot say both.
 *
 * The notice describes what a PERSON can do, so it is the one that carries the status.
 *
 * It takes `isLost` because the set it wraps does: golive#206 keeps Loss Notes editable on a lost
 * deal and frozen on a won one, so the notice must name it on one and not the other.
 */
export function DealFieldsListedAsEditable(isLost: boolean, accountBlank = false): readonly string[] {
    return ['DealStatusTypeID', ...DealFieldsEditableWhileLocked(isLost, accountBlank)];
}

/**
 * Refusal when a second close or a stale pre-close save hits a deal that is already Won (golive#387).
 *
 * Names the deal and, when one was created, the contract number so a retry after a timeout tells the
 * rep that the first close already succeeded instead of presenting a generic lock wall.
 */
export function AlreadyWonRefusal(dealLabel?: string | null, contractNumber?: string | null): string {
    const deal = dealLabel?.trim() || 'This deal';
    const contract = contractNumber?.trim() || null;
    return contract
        ? `${deal} is already Won; contract ${contract} was created.`
        : `${deal} is already Won.`;
}

/**
 * Join labels the way a sentence does: "A, B and C".
 *
 * Oxford-comma-free and with "and" before the last, because this lands mid-sentence in prose a tester
 * wrote, not in a bulleted list.
 */
export function JoinLabels(labels: readonly string[]): string {
    if (labels.length === 0) return '';
    if (labels.length === 1) return labels[0];
    return `${labels.slice(0, -1).join(', ')} and ${labels[labels.length - 1]}`;
}

/** Sales' deal-status type table. Named here so the lock lookup below has one spelling of it. */
const E_DEAL_STATUS_TYPE = 'MJ_BizApps_Sales: Deal Status Types';

/** What a surface needs to know to render the lock: whether it is on, and what to say about it. */
export interface DealLockState {
    IsLocked: boolean;
    /** The status' display name, for the notice. Null when not locked. */
    StatusName: string | null;
    /**
     * Whether the locking status carries `IsLost`, which decides one field: golive#206 keeps Loss
     * Notes editable on a lost deal and frozen on a won one.
     *
     * Resolved HERE rather than by each surface, for the same reason `IsLocked` is: it is read off the
     * status ROW by flag, from the PERSISTED status, and a second implementation gets one of those
     * quietly wrong. `false` on an open deal and on a status that cannot be read — refusing an edit to
     * a closed deal is the cheaper mistake.
     */
    IsLost: boolean;
    /**
     * Whether the PERSISTED status carries `IsWon` — the outcome, not the lock.
     *
     * UNLIKE EVERY OTHER MEMBER HERE, THIS IS NOT GATED ON `LocksDeal`, and the difference is the
     * whole reason it exists. The rest of this shape answers "what may still be edited", a question
     * only a locked deal has. `IsWon` answers "did we win", which an OPEN deal can also answer, and
     * golive#226 asks the Deal header for chips that appear on a won deal and on no other. Gating it
     * on the lock would tie a header decision to a field-editing one, so a deployment whose winning
     * status does not freeze the deal would lose its Order and Contract chips with nothing on screen
     * to explain it.
     *
     * Read off the status ROW by FLAG, like its siblings. Nothing anywhere compares a status name —
     * a deployment may call its winning status "Signed" (§3), and `test:vocabulary-gate` enforces it.
     *
     * `false` when the status cannot be read: a chip that is missing costs a click, and one that
     * should not be there says a deal was won when it was not.
     *
     * golive#231's outcome tiles read it too, and are unaffected by the ungating: every one of those
     * getters tests the CLOSE STAMPS first, so an open won-status deal still reads "Closes".
     */
    IsWon: boolean;
    /**
     * Whether the PERSISTED status carries `IsOpen` (#460).
     *
     * Like `IsWon`, this is a fact about the status row itself and is NOT gated on `LocksDeal` — in
     * fact, an open status does not lock the deal. The Deal header's `StatusTone` reads `IsOpen`,
     * `IsWon`, `IsLost` and `IsLocked` instead of matching the status name against English words.
     */
    IsOpen: boolean;
    /**
     * The deal points at a status row that no longer exists (#402). Locked like a closed deal, with
     * one difference the server makes too: `DealStatusTypeID` itself may be written, to an OPEN
     * status, because that is how the orphan is repaired. A surface reads this to leave its status
     * control usable, which the notice below tells the user to do.
     */
    IsStatusMissing: boolean;
    /** A ready-to-render explanation, or null when the deal is open. */
    Notice: string | null;
}

/**
 * Resolves whether a PERSISTED status locks the deal.
 *
 * ── WHY THE LOOKUP IS SHARED, NOT JUST THE FIELD LIST ───────────────────────────────────────────
 *
 * Sharing `DEAL_FIELDS_EDITABLE_WHILE_LOCKED` alone would still leave two copies of the more subtle
 * half — *how you decide a deal is locked at all*: read `LocksDeal` off the status ROW, by FLAG, and
 * off the **persisted** status rather than whatever the user just picked in a dropdown. Both of those
 * are easy to get quietly wrong in a second implementation, and a surface that resolved the lock from
 * the pending status would unlock a deal the moment someone changed the dropdown.
 *
 * So every surface calls this. The Explorer record form and the deal workspace now share one answer.
 *
 * Reads the FLAG, never a status name — a deployment may call its winning status "Signed" (§3).
 *
 * @param persistedStatusID - `DealStatusTypeID`'s **OldValue**, not its current value.
 * @param contextUser - Server callers must pass one; the browser omits it.
 */
export async function ResolveDealLockState(
    persistedStatusID: string | null | undefined,
    contextUser?: UserInfo,
    accountBlank = false,
): Promise<DealLockState> {
    const open: DealLockState = {
        IsLocked: false,
        StatusName: null,
        IsLost: false,
        IsWon: false,
        IsOpen: false,
        IsStatusMissing: false,
        Notice: null,
    };
    if (!persistedStatusID) {
        return open;
    }

    let readSucceeded = false;
    let row:
        | {
              LocksDeal: boolean;
              Name: string;
              IsLost: boolean;
              IsWon: boolean;
              IsOpen: boolean;
          }
        | undefined;

    const engine = SalesEngineBase.Instance;
    if (await engine.EnsurePropertyLoaded('_DealStatusTypes', contextUser)) {
        readSucceeded = true;
        const cached = engine.DealStatusTypeById(persistedStatusID);
        if (cached) {
            row = {
                LocksDeal: cached.LocksDeal === true,
                Name: cached.Name,
                IsLost: cached.IsLost === true,
                IsWon: cached.IsWon === true,
                IsOpen: cached.IsOpen === true,
            };
        }
    } else {
        const rv = typeof RunView.FromMetadataProvider === 'function'
            ? RunView.FromMetadataProvider(Metadata.Provider)
            : new RunView();
        const result = await rv.RunView<{
            LocksDeal: boolean;
            Name: string;
            IsLost: boolean;
            IsWon: boolean;
            IsOpen: boolean;
        }>(
            {
                EntityName: E_DEAL_STATUS_TYPE,
                ExtraFilter: `ID = '${String(persistedStatusID).replace(/'/g, "''")}'`,
                ResultType: 'simple',
                Fields: ['LocksDeal', 'Name', 'IsLost', 'IsWon', 'IsOpen'],
            },
            contextUser,
        );
        readSucceeded = result?.Success === true;
        row = readSucceeded ? (result.Results ?? [])[0] : undefined;
    }

    /**
     * A STATUS ROW THAT IS ABSENT LOCKS THE DEAL, as `DealEntityServer.checkCloseLock` does.
     *
     * The read succeeded and found nothing, so nothing can prove the deal is open. The server locks it
     * with the ordinary editable set of a deal that is not lost, and this reports the same so no surface
     * offers a field the server then refuses. Setting the status to an open one is the way out.
     */
    if (readSucceeded && !row) {
        const editable = JoinLabels(DealFieldsListedAsEditable(false, accountBlank).map(DealFieldLabel));
        return {
            IsLocked: true,
            StatusName: null,
            IsLost: false,
            IsWon: false,
            IsOpen: false,
            IsStatusMissing: true,
            Notice:
                `This deal's status could not be found, so it is treated as closed. Only ${editable} can be ` +
                'edited. To change anything else, set the status to an open one.',
        };
    }

    /**
     * THE OUTCOME SURVIVES THE EARLY RETURN, THE LOCK DOES NOT.
     *
     * `IsWon` is a fact about the status itself, so it is carried out of every exit below rather than
     * being reset to `false` by the unlocked one. The cost of getting this backwards is silent: the
     * header would simply draw no chips on a won-but-unlocked deal, which looks exactly like a deal
     * with no order and no contract.
     */
    const isWon = row?.IsWon === true;
    const isOpen = row?.IsOpen === true;
    if (!row?.LocksDeal) {
        return { ...open, IsWon: isWon, IsOpen: isOpen };
    }

    /**
     * golive#207 row 16, in the tester's words: "This deal is closed (Won). Only Deal Status,
     * Description and Next Step can be edited. To change anything else, set the status back to Open."
     *
     * DERIVED rather than hardcoded to those three. The tester wrote that list when the editable set
     * held two fields; golive#206 item 3 expands it. A hardcoded sentence would have started lying the
     * moment that landed, and the lie would be invisible — it reads perfectly either way.
     *
     * What went, and why it is no loss: the old notice explained WHY the deal is frozen ("a contract or
     * an order was derived from it"). A person who has just been stopped wants to know what they can do,
     * not the provenance argument, and the reason is one click away in the close history.
     */
    const isLost = row.IsLost === true;
    const editable = JoinLabels(DealFieldsListedAsEditable(isLost, accountBlank).map(DealFieldLabel));
    return {
        IsLocked: true,
        StatusName: row.Name,
        IsLost: isLost,
        IsWon: isWon,
        IsOpen: isOpen,
        IsStatusMissing: false,
        Notice:
            `This deal is closed (${row.Name}). Only ${editable} can be edited. ` +
            'To change anything else, set the status back to Open.',
    };
}

/** One row of the deal-status list, with the flag that decides whether it may be picked. */
export interface DealStatusOption {
    ID: string;
    Name: string;
    /** Entering this status closes and freezes the deal. Enforced server-side. */
    LocksDeal: boolean;
    /**
     * The OUTCOME flags, carried so a close action can find the status to close INTO by flag rather
     * than by name. A deployment may call its winning status "Signed"; nothing may match on the word.
     */
    IsWon: boolean;
    IsLost: boolean;
    /**
     * Whether the status is currently active (#461). Omitted on legacy test fixtures, where undefined
     * means active; `LoadDealStatusOptions` sets it from the row so a deal sitting in a deactivated
     * status still resolves its own row without offering that status as a new choice.
     */
    IsActive?: boolean;
}

/**
 * Every active deal status (plus `currentStatusID` when supplied), with its lock flag, for a surface
 * that has to offer a choice (#461).
 *
 * RETURNS ALL OF THEM AND LETS THE CALLER FILTER, deliberately. A closed deal still has to SHOW the
 * status it is in — a control that simply dropped the locking ones would render a won deal as blank
 * or "— choose —", which reads as data loss. And a deal sitting in a status an admin has since
 * deactivated (`IsActive = 0`) still has to resolve its own status row so `StatusIsEditable` and
 * `CanReopen` can offer the reopen path out of it rather than stranding the deal (#461).
 *
 * `LocksDeal` rather than `IsWon || IsLost`, because that is the flag the server's refusal reads.
 * They coincide on today's data — Won, Lost and Abandoned carry both — but a surface filtering on a
 * different flag would eventually offer a status the server then refuses, which is the drift this
 * module exists to prevent.
 */
export async function LoadDealStatusOptions(
    contextUser?: UserInfo,
    currentStatusID?: string | null,
): Promise<DealStatusOption[]> {
    const trimmedCurrent = currentStatusID?.trim();
    const engine = SalesEngineBase.Instance;
    if (await engine.EnsurePropertyLoaded('_DealStatusTypes', contextUser)) {
        return engine.DealStatusTypes
            .filter((r) => r.IsActive === true || (Boolean(trimmedCurrent) && UUIDsEqual(r.ID, trimmedCurrent)))
            .map((r) => ({
                ID: String(r.ID),
                Name: String(r.Name),
                LocksDeal: r.LocksDeal === true,
                IsWon: r.IsWon === true,
                IsLost: r.IsLost === true,
                IsActive: r.IsActive !== false,
            }));
    }

    const filter = trimmedCurrent
        ? `IsActive = 1 OR ID = '${trimmedCurrent.replace(/'/g, "''")}'`
        : 'IsActive = 1';
    const rv = typeof RunView.FromMetadataProvider === 'function'
        ? RunView.FromMetadataProvider(Metadata.Provider)
        : new RunView();
    const result = await rv.RunView<{
        ID: string;
        Name: string;
        LocksDeal: boolean;
        IsWon: boolean;
        IsLost: boolean;
        IsActive?: boolean;
    }>(
        {
            EntityName: E_DEAL_STATUS_TYPE,
            ExtraFilter: filter,
            OrderBy: 'DisplayRank',
            ResultType: 'simple',
            // Every field read below must be listed here. A field declared on the row type and left
            // out of this list arrives `undefined`, and a flag check against it quietly never fires --
            // which is how ActivitySyncProviderType.IsActive did nothing for a release.
            Fields: ['ID', 'Name', 'LocksDeal', 'IsWon', 'IsLost', 'IsActive'],
        },
        contextUser,
    );
    if (!result?.Success) {
        // An empty list leaves the control with nothing to offer, which is visibly wrong and therefore
        // reportable. Inventing a list from somewhere else would hide a failed lookup behind a control
        // that looks like it is working.
        return [];
    }
    return (result.Results ?? []).map((r) => ({
        ID: String(r.ID),
        Name: String(r.Name),
        LocksDeal: r.LocksDeal === true,
        IsWon: r.IsWon === true,
        IsLost: r.IsLost === true,
        IsActive: r.IsActive !== false,
    }));
}

/**
 * Close-deal input extended with the optional `ActualCloseDate` calendar day (`YYYY-MM-DD`, golive#571, #515).
 * Defined alongside the generated `SalesCloseDealInput` until the next CodeGen pass emits it from
 * `metadata/remote-operations/types/sales-close-deal.input.ts`.
 */
export interface SalesCloseDealInputWithDate extends SalesCloseDealInput {
    ActualCloseDate?: string | null;
}

/** Result of validating a chosen or corrected close date against the business day. */
export interface CloseDateValidationResult {
    Valid: boolean;
    /** Calendar day (`YYYY-MM-DD`) to store, or null when invalid/omitted. */
    NormalizedDay: string | null;
    /** Blocking error when invalid or in the future. */
    Error: string | null;
    /** Non-blocking warning when the date falls in a prior calendar month. */
    PriorMonthWarning: string | null;
}

const CALENDAR_DAY_SHAPE = /^(\d{4})-(\d{2})-(\d{2})$/;

function isRealCalendarDay(day: string): boolean {
    const match = CALENDAR_DAY_SHAPE.exec(day);
    if (!match) return false;
    const year = Number(match[1]);
    const month = Number(match[2]);
    const dom = Number(match[3]);
    const probe = new Date(Date.UTC(year, month - 1, dom));
    return (
        probe.getUTCFullYear() === year &&
        probe.getUTCMonth() === month - 1 &&
        probe.getUTCDate() === dom
    );
}

/**
 * Validates a close date (`YYYY-MM-DD`) against `todayDay` (company business day, `YYYY-MM-DD`).
 *
 * - Blank/null is valid when optional (`required = false`), meaning "default to today".
 * - Future dates (`closeDay > todayDay`) are always refused (golive#571, #515).
 * - Prior-month dates (`YYYY-MM < todayYYYY-MM`) are allowed with a non-blocking warning.
 */
export function ValidateCloseDate(
    closeDay: string | null | undefined,
    todayDay: string,
    required = false,
): CloseDateValidationResult {
    const trimmed = closeDay?.trim() ?? '';
    if (!trimmed) {
        if (required) {
            return { Valid: false, NormalizedDay: null, Error: 'Choose a close date.', PriorMonthWarning: null };
        }
        return { Valid: true, NormalizedDay: null, Error: null, PriorMonthWarning: null };
    }
    if (!isRealCalendarDay(trimmed)) {
        return {
            Valid: false,
            NormalizedDay: null,
            Error: 'Enter a valid close date (YYYY-MM-DD).',
            PriorMonthWarning: null,
        };
    }
    if (trimmed > todayDay) {
        return {
            Valid: false,
            NormalizedDay: null,
            Error: 'Close date cannot be in the future.',
            PriorMonthWarning: null,
        };
    }
    const priorMonthWarning =
        trimmed.slice(0, 7) < todayDay.slice(0, 7)
            ? `Close date ${trimmed} is in a prior month. Verify that bookings and reporting for that period are still open.`
            : null;
    return {
        Valid: true,
        NormalizedDay: trimmed,
        Error: null,
        PriorMonthWarning: priorMonthWarning,
    };
}

/**
 * Roles permitted to correct `ActualCloseDate` on an already-closed deal without reopening it
 * (golive#515, #571). Shared between `DealEntityServer` and the Deal form so both enforce one rule.
 */
const CLOSE_DATE_CORRECTION_ROLES: ReadonlySet<string> = new Set<string>([
    'sales admin',
    'finance',
    'finance admin',
    'administrator',
    'developer',
]);

/** Whether `user` may correct `ActualCloseDate` on an already-closed deal without reopening. */
export function CanCorrectDealCloseDate(user: UserInfo | null | undefined): boolean {
    if (!user) return false;
    const roles = user.UserRoles ?? [];
    return roles.some((ur) => {
        const name = (ur.Role ?? '').trim().toLowerCase();
        return CLOSE_DATE_CORRECTION_ROLES.has(name);
    });
}

