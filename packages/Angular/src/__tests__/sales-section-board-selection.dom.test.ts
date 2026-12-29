// @vitest-environment jsdom
import '@angular/compiler';
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest';
import { TestBed } from '@angular/core/testing';
import { BaseEntity, BaseEntityEvent, Metadata } from '@memberjunction/core';
import { MJEventType, MJGlobal } from '@memberjunction/global';

import { MJS_ENTITIES } from '../lib/data/entity-names';

import { BoardPipelines, DealBoardComponent } from '../lib/board/deal-board.component';
import { MJSSalesSectionComponent } from '../lib/sections/sales-section.component';
import { NO_FILTERS } from '../lib/pages/dashboard-filters';
import type { MJLeftNavItem } from '@memberjunction/ng-ui-components';
import type { DealRosterRow } from '../lib/workspace/deal-workspace.service';
import {
    configureSection,
    initSectionTestEnvironment,
    mountSection as mount,
    stubService,
    visiblePage,
    type StubService,
} from './helpers/sales-section-mount';

/**
 * A DRAG ON THE SECOND PIPELINE RELOADED THE BOARD ONTO THE FIRST.
 *
 * The board held the selected company and pipeline itself, and the section rebuilt the board on every
 * reload, so a successful drag on any pipeline but the first showed the first one afterwards. The
 * section now owns the choice, and a drag re-reads without the spinner so the board stays mounted.
 *
 * The board is an unknown element in this mount, so its bound inputs land as DOM properties and the
 * test can read them off the element.
 */

type BoardElement = HTMLElement & {
    SelectedPipelineID?: string | null;
    Deals?: DealRosterRow[];
    CompanyIDs?: readonly string[];
    PipelineIDs?: readonly string[];
};

let service: StubService;

beforeAll(initSectionTestEnvironment);

beforeEach(() => {
    service = stubService();
    vi.spyOn(Metadata.prototype, 'Entities', 'get').mockReturnValue([]);
    configureSection(service);
});

afterEach(() => {
    TestBed.resetTestingModule();
    vi.restoreAllMocks();
});

function board(fixture: Awaited<ReturnType<typeof mount>>): BoardElement | null {
    return visiblePage(fixture).querySelector('mjs-deal-board') as BoardElement | null;
}

describe('the board selection, owned by the section', () => {
    it('survives the header Refresh, which rebuilds the board', async () => {
        const fixture = await mount('board');
        const section = fixture.componentInstance;
        section.BoardPipelineID = 'pipeline-2';
        const before = board(fixture);

        await section.Refresh();

        const after = board(fixture);
        expect(after, 'the board is back').not.toBeNull();
        expect(after, 'a full refresh rebuilds it').not.toBe(before);
        expect(after?.SelectedPipelineID).toBe('pipeline-2');
    });

    it('re-reads quietly after a drag, keeping the same board and no spinner', async () => {
        const fixture = await mount('board');
        const section = fixture.componentInstance;
        section.BoardPipelineID = 'pipeline-2';
        const before = board(fixture);

        let release: (rows: DealRosterRow[]) => void = () => undefined;
        service.LoadRoster.mockReturnValueOnce(new Promise<DealRosterRow[]>((r) => (release = r)));
        const pending = section.Refresh(true);

        expect(visiblePage(fixture).querySelector('mj-loading'), 'no spinner while it re-reads').toBeNull();
        expect(board(fixture), 'the board stays mounted').toBe(before);

        release([]);
        await pending;
        expect(board(fixture)).toBe(before);
        expect(board(fixture)?.SelectedPipelineID).toBe('pipeline-2');
        expect(service.LoadRoster).toHaveBeenCalledTimes(2);
    });
});

/**
 * AN OWNER OR STAGE SAVED IN A DEAL TAB NEVER REACHED THE BOARD (bc-aidp-next-golive#419).
 *
 * The section re-read only after its own board's drag. It now re-reads quietly after any deal save in
 * this browser, once per burst, and stops listening when it is destroyed.
 */
describe('the section re-reads after a deal is saved anywhere', () => {
    function raiseDealSave(entityName = MJS_ENTITIES.Deal): void {
        const record = { EntityInfo: { Name: entityName }, Get: (f: string) => (f === 'ID' || f === 'DealID' ? 'DEAL-1' : null) } as unknown as BaseEntity;
        const args = new BaseEntityEvent();
        args.type = 'save';
        args.baseEntity = record;
        MJGlobal.Instance.RaiseEvent({ component: record, event: MJEventType.ComponentEvent, eventCode: BaseEntity.BaseEventCode, args });
    }

    it('re-reads the roster once for a burst of saves, without the spinner', async () => {
        const fixture = await mount('board');
        const before = board(fixture);
        expect(service.LoadRoster).toHaveBeenCalledTimes(1);

        raiseDealSave(MJS_ENTITIES.DealTeamMember);
        raiseDealSave();
        await vi.waitFor(() => expect(service.LoadRoster).toHaveBeenCalledTimes(2));

        await new Promise((r) => setTimeout(r, 400));
        expect(service.LoadRoster, 'one burst, one re-read').toHaveBeenCalledTimes(2);
        expect(board(fixture), 'a quiet re-read keeps the board mounted').toBe(before);
    });

    it('stops listening when destroyed', async () => {
        const fixture = await mount('board');
        fixture.destroy();

        raiseDealSave();
        await new Promise((r) => setTimeout(r, 400));
        expect(service.LoadRoster).toHaveBeenCalledTimes(1);
    });
});

describe('the filter bar carries over between the Dashboard and the Board (bc-aidp-next-golive#351)', () => {
    const row = (id: string): DealRosterRow => ({ ID: id }) as DealRosterRow;

    it('gives the Board the filters picked on the Dashboard, and the deals read with them', async () => {
        const fixture = await mount('dashboard');
        const section = fixture.componentInstance;
        service.LoadRoster.mockResolvedValue([row('deal-acme')]);

        section.ToggleFilter('CompanyIDs', 'company-2');
        section.ToggleFilter('PipelineIDs', 'pipeline-2');
        await vi.waitFor(() => expect(section.PeriodLoading).toBe(false));
        section.OnNav({ id: 'board' } as MJLeftNavItem);
        fixture.detectChanges();

        const b = board(fixture);
        expect(b?.CompanyIDs).toEqual(['company-2']);
        expect(b?.PipelineIDs).toEqual(['pipeline-2']);
        expect(b?.Deals?.map((d) => d.ID)).toEqual(['deal-acme']);
        // The Board's deals are the read made with those filters and the period's both bounds.
        expect(section.Window.End, 'the default period has an end').not.toBeNull();
        expect(service.LoadRoster).toHaveBeenLastCalledWith(
            section.Window.Start,
            { CompanyIDs: ['company-2'], ProductCompanyIDs: [], OwnerEmployeeIDs: [], PipelineIDs: ['pipeline-2'], StageIDs: [] },
            section.Window.End,
        );
    });

    it('keeps a filter picked on the Board when moving back to the Dashboard', async () => {
        const fixture = await mount('board');
        const section = fixture.componentInstance;
        section.ToggleFilter('OwnerEmployeeIDs', 'E1');
        section.OnNav({ id: 'dashboard' } as MJLeftNavItem);

        expect(section.Filters.OwnerEmployeeIDs).toEqual(['E1']);
        expect(section.CurrentUrlState.Owners).toEqual(['E1']);
        expect(section.CurrentUrlState.Page).toBeNull();
    });

    it('mounts one filter bar, on the page that shows it', async () => {
        const fixture = await mount('board');
        fixture.detectChanges();
        expect(fixture.nativeElement.querySelectorAll('mjs-sales-filter-bar')).toHaveLength(1);
        expect(visiblePage(fixture).querySelector('mjs-sales-filter-bar')).not.toBeNull();

        fixture.componentInstance.OnNav({ id: 'list' } as MJLeftNavItem);
        fixture.detectChanges();
        expect(fixture.nativeElement.querySelectorAll('mjs-sales-filter-bar'), 'All deals has its own copy (bc-aidp-next-golive#453)').toHaveLength(1);
        expect(visiblePage(fixture).querySelector('mjs-sales-filter-bar')).not.toBeNull();
    });
});

describe('the Board tabs (bc-aidp-next-golive#351)', () => {
    const P = (ID: string, CompanyID: string, IsDefault = false) => ({
        ID, Name: ID, Code: ID, CompanyID, CompanyName: CompanyID, IsDefault, DisplayRank: 0,
    });
    const PIPELINES = [P('p-b1', 'company-b'), P('p-a1', 'company-a', true), P('p-a2', 'company-a')];

    it('offers every pipeline with no filter, default company first', () => {
        expect(BoardPipelines(PIPELINES, [], []).map((p) => p.ID)).toEqual(['p-a1', 'p-a2', 'p-b1']);
    });

    it('narrows tabs only by picked pipelines, keeping every pipeline for any company pick (golive #484)', () => {
        expect(BoardPipelines(PIPELINES, ['company-b'], []).map((p) => p.ID)).toEqual(['p-a1', 'p-a2', 'p-b1']);
        expect(BoardPipelines(PIPELINES, ['harbor-house'], []).map((p) => p.ID)).toEqual(['p-a1', 'p-a2', 'p-b1']);
        expect(BoardPipelines(PIPELINES, [], ['P-B1', 'p-a2']).map((p) => p.ID)).toEqual(['p-a2', 'p-b1']);
        expect(BoardPipelines(PIPELINES, ['company-a'], ['p-b1']).map((p) => p.ID)).toEqual(['p-b1']);
    });

    function boardWith(selected: string | null, companyIDs: string[], pipelineIDs: string[], pipelines = PIPELINES, stageIDs: string[] = []) {
        const b = Object.create(DealBoardComponent.prototype) as DealBoardComponent;
        Object.assign(b, {
            Pipelines: pipelines,
            Stages: [
                { ID: 's1', PipelineID: 'p-a2', DisplayOrder: 1 },
                { ID: 's3', PipelineID: 'p-a2', DisplayOrder: 2 },
                { ID: 's2', PipelineID: 'p-b1', DisplayOrder: 1 },
            ],
            DealStatusTypes: [],
            Deals: [],
            CompanyIDs: companyIDs,
            PipelineIDs: pipelineIDs,
            StageIDs: stageIDs,
            SelectedPipelineID: selected,
        });
        return b;
    }

    describe('with stages picked (bc-aidp-next-golive#488)', () => {
        it('shows only the pipelines with a picked stage, No stage included, and only the picked columns', () => {
            const board = boardWith(null, [], [], PIPELINES, ['s3']);
            expect(board.TabPipelines.map((p) => p.ID)).toEqual(['p-a2']);
            expect(board.Columns.map((c) => c.StageID)).toEqual(['s3']);
            expect(boardWith(null, [], [], PIPELINES, ['unstaged:p-b1']).TabPipelines.map((p) => p.ID)).toEqual(['p-b1']);
        });

        it('shows every column with no stage picked', () => {
            expect(boardWith('p-a2', [], []).Columns.map((c) => c.StageID)).toEqual(['s1', 's3']);
        });
    });

    it('shows the chosen tab while the filters allow it, else the first tab with stages', () => {
        expect(boardWith('p-b1', [], []).ActivePipelineID).toBe('p-b1');
        expect(boardWith('p-b1', ['company-a'], []).ActivePipelineID, 'company pick does not hide another pipeline').toBe('p-b1');
        expect(boardWith('p-b1', [], ['p-a2']).ActivePipelineID, 'ruled out by the pipeline filter').toBe('p-a2');
        expect(boardWith(null, [], ['p-b1']).ActivePipelineID).toBe('p-b1');
    });

    it('shows a deal matched by a listed-only company with no pipeline of its own (golive #484)', () => {
        const fabPipeline = P('p-fab', 'fabrikam', true);
        const b = Object.create(DealBoardComponent.prototype) as DealBoardComponent;
        Object.assign(b, {
            Pipelines: [fabPipeline],
            Stages: [{ ID: 's-fab', PipelineID: 'p-fab', Name: 'Qualified', SortOrder: 1, DefaultProbability: 20 }],
            DealStatusTypes: [],
            Deals: [{
                ID: 'd-harbor', Name: 'Harbor Deal', PipelineID: 'p-fab', PipelineStageID: 's-fab',
                CompanyID: 'fabrikam', IsOpen: true, ExpectedCloseDate: null,
            }],
            CompanyIDs: ['harbor-house'],
            PipelineIDs: [],
            StageIDs: [],
            SelectedPipelineID: null,
        });
        expect(b.TabPipelines.map((p) => p.ID)).toEqual(['p-fab']);
        expect(b.ActivePipelineID).toBe('p-fab');
        expect(b.Columns.flatMap((c) => c.Cards).map((d) => d.ID)).toEqual(['d-harbor']);
    });

    it('selects the chosen tab whatever the case of its ID, and answers with the pipeline\'s own ID', () => {
        expect(boardWith('P-B1', [], []).ActivePipelineID).toBe('p-b1');
        expect(boardWith('P-B1', [], ['p-b1']).ActivePipelineID).toBe('p-b1');
    });

    it('names the company on a tab only when the tabs span companies', () => {
        expect(boardWith(null, [], []).TabLabel(PIPELINES[0])).toBe('p-b1 (company-b)');
        expect(boardWith(null, [], ['p-a1', 'p-a2']).TabLabel(PIPELINES[1])).toBe('p-a1');
    });

    /** A pipeline linked to two companies is one lookup row per company; the board shows it as one tab. */
    describe('a pipeline shared by two companies', () => {
        const SHARED = [...PIPELINES, P('p-shared', 'company-a'), P('P-SHARED', 'company-b')];

        it('is one tab, under no filter or any company', () => {
            expect(BoardPipelines(SHARED, [], []).map((p) => p.ID)).toEqual(['p-a1', 'p-a2', 'p-shared', 'p-b1']);
            expect(BoardPipelines(SHARED, ['company-a', 'company-b'], []).filter((p) => p.ID.toLowerCase() === 'p-shared')).toHaveLength(1);
            expect(BoardPipelines(SHARED, ['company-b'], []).map((p) => p.ID)).toEqual(['p-a1', 'p-a2', 'p-shared', 'p-b1']);
            expect(BoardPipelines(SHARED, [], ['p-shared'])).toHaveLength(1);
        });

        it('names no company on its tab, since it sells as either', () => {
            const board = boardWith(null, [], [], SHARED);
            expect(board.TabLabel(SHARED[3])).toBe('p-shared');
            // The other tabs still name theirs: the tabs span companies.
            expect(board.TabLabel(PIPELINES[0])).toBe('p-b1 (company-b)');
        });

        it('still names the company on a one-company tab when only the shared tab spans both', () => {
            // A shared pipeline whose first row is company-b, beside a pipeline only company-b uses:
            // the tabs span two companies through the shared one, so the single-company tab says whose it is.
            const pipelines = [P('p-shared', 'company-b'), P('p-shared', 'company-a'), P('p-b-only', 'company-b')];
            const board = boardWith(null, [], [], pipelines);
            expect(board.TabLabel(pipelines[2])).toBe('p-b-only (company-b)');
            expect(board.TabLabel(pipelines[0])).toBe('p-shared');
        });
    });
});

describe('the Sales section\'s Pipeline filter, over a pipeline shared by two companies', () => {
    const P = (ID: string, CompanyID: string, IsDefault = false) => ({
        ID, Name: ID, Code: ID, CompanyID, CompanyName: CompanyID, IsDefault, DisplayRank: 0,
    });
    const PIPELINES = [P('p-a1', 'company-a', true), P('p-shared', 'company-a'), P('p-shared', 'company-b'), P('p-b1', 'company-b')];

    function sectionWith(companyIDs: string[]): MJSSalesSectionComponent {
        const section = Object.create(MJSSalesSectionComponent.prototype) as MJSSalesSectionComponent;
        Object.assign(section, { Pipelines: PIPELINES, Filters: { ...NO_FILTERS, CompanyIDs: companyIDs } });
        return section;
    }

    it('offers it once, named without a company', () => {
        expect(sectionWith([]).PipelineOptions).toEqual([
            { ID: 'p-a1', Name: 'p-a1 (company-a)' },
            { ID: 'p-shared', Name: 'p-shared' },
            { ID: 'p-b1', Name: 'p-b1 (company-b)' },
        ]);
    });

    it('offers every pipeline once under any company pick (golive #484)', () => {
        expect(sectionWith(['company-b']).PipelineOptions.map((o) => o.ID)).toEqual(['p-a1', 'p-shared', 'p-b1']);
    });

    it('folds legacy productCompanies URL values into CompanyIDs (golive #484)', () => {
        const section = Object.create(MJSSalesSectionComponent.prototype) as unknown as {
            filtersOf(url: { Companies: string[]; ProductCompanies: string[]; Owners: string[]; Pipelines: string[] }): {
                CompanyIDs: string[];
                ProductCompanyIDs: string[];
                OwnerEmployeeIDs: string[];
                PipelineIDs: string[];
            };
        };
        expect(section.filtersOf({
            Companies: ['c1'],
            ProductCompanies: ['c2', 'C1'],
            Owners: [],
            Pipelines: [],
        })).toEqual({
            CompanyIDs: ['c1', 'c2'],
            ProductCompanyIDs: [],
            OwnerEmployeeIDs: [],
            PipelineIDs: [],
        });
    });

    it('drops picked stages whose pipeline the Pipeline filter rules out, while keeping them on Company changes (golive #484)', () => {
        const S = (ID: string, PipelineID: string) => ({
            ID, Name: ID, PipelineID, DisplayOrder: 1, Probability: null, ForecastCategoryTypeID: null, DealStatusTypeID: null, RottingDays: null,
        });
        const stages = [S('s-a1', 'p-a1'), S('s-shared', 'p-shared'), S('s-b1', 'p-b1')];
        const make = (stageIDs: string[]): MJSSalesSectionComponent => {
            const section = sectionWith([]);
            Object.assign(section, {
                Stages: stages,
                Filters: { ...NO_FILTERS, StageIDs: stageIDs },
                emitUrlState: vi.fn(),
                reloadFigures: vi.fn(),
                reloadAllDeals: vi.fn(),
            });
            return section;
        };

        // Selecting a Company does not narrow pipelines (a deal on another pipeline can match via DealCompany or order lines).
        const byCompany = make(['s-a1', 's-shared', 's-b1', 'unstaged:p-a1', 'unstaged:p-b1']);
        byCompany.ToggleFilter('CompanyIDs', 'company-b');
        expect(byCompany.Filters.StageIDs).toEqual(['s-a1', 's-shared', 's-b1', 'unstaged:p-a1', 'unstaged:p-b1']);

        const byPipeline = make(['s-a1', 's-shared', 's-b1', 'unstaged:p-a1', 'unstaged:p-b1']);
        byPipeline.ToggleFilter('PipelineIDs', 'p-b1');
        expect(byPipeline.Filters.StageIDs).toEqual(['s-b1', 'unstaged:p-b1']);
    });
});

describe('the board reports a choice to the section', () => {
    it('emits the pipeline a rep picks', () => {
        const b = Object.create(DealBoardComponent.prototype) as DealBoardComponent;
        Object.assign(b, { SelectedPipelineIDChange: { emit: vi.fn() }, cdr: { detectChanges: vi.fn() } });
        b.SelectPipeline('pipeline-2');
        expect(b.SelectedPipelineIDChange.emit).toHaveBeenCalledWith('pipeline-2');
    });
});
