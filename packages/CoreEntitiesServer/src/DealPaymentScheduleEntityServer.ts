/**
 * @fileoverview The deal's own schedule table, kept but no longer used (bc-aidp-next-golive#507).
 *
 * A deal's installments are its ORDER's now: the deal form edits them in orders' payment schedule
 * editor, and nothing copies rows from this table to the order any more. The table and its entity stay
 * so that rows written before the change remain readable and a deal that has them can still be deleted.
 * All this class still does is number a new row, so rows on one date keep their entry order (#444).
 *
 * @module @mj-biz-apps/sales-core-entities-server
 */
import {
    BaseEntity,
    BaseEntityResult,
    type EntitySaveOptions,
    type IRunViewProvider,
    LogError,
} from '@memberjunction/core';
import { RegisterClass } from '@memberjunction/global';
import { DealPaymentScheduleEntity } from '@mj-biz-apps/sales-entities';

const DEAL_PAYMENT_SCHEDULE_ENTITY = 'MJ_BizApps_Sales: Deal Payment Schedules';

@RegisterClass(BaseEntity, DEAL_PAYMENT_SCHEDULE_ENTITY)
export class DealPaymentScheduleEntityServer extends DealPaymentScheduleEntity {
    public override async Save(options?: EntitySaveOptions): Promise<boolean> {
        if (!this.IsSaved && (this.DisplayOrder === null || this.DisplayOrder === undefined || this.DisplayOrder === 0)) {
            const assigned = await this.assignNextDisplayOrder();
            if (!assigned) {
                return false;
            }
        }
        return super.Save(options);
    }

    /**
     * When a new row arrives with DisplayOrder 0 or null (the Explorer grid's inline insert path),
     * assign max(DisplayOrder) + 1 for the deal so same-date instalments keep their entry order (#444).
     */
    private async assignNextDisplayOrder(): Promise<boolean> {
        const dealID = this.DealID?.trim();
        if (!dealID) {
            this.DisplayOrder = 1;
            return true;
        }
        const safeDealID = dealID.replace(/'/g, "''");
        const view = this.ProviderToUse as unknown as IRunViewProvider;
        const read = await view.RunView<{ DisplayOrder: number | null }>(
            {
                EntityName: DEAL_PAYMENT_SCHEDULE_ENTITY,
                ExtraFilter: `DealID = '${safeDealID}'`,
                OrderBy: 'DisplayOrder DESC',
                Fields: ['DisplayOrder'],
                MaxRows: 1,
                ResultType: 'simple',
                BypassCache: true,
            },
            this.ContextCurrentUser,
        );
        if (!read.Success) {
            return this.refuse(
                'save',
                `This instalment could not be numbered because the deal's existing schedule could not be read: ${read.ErrorMessage ?? 'unknown error'}`,
            );
        }
        const currentMax = Number(read.Results?.[0]?.DisplayOrder ?? 0);
        this.DisplayOrder = (Number.isFinite(currentMax) && currentMax > 0 ? currentMax : 0) + 1;
        return true;
    }

    /** Log it, register a failed result, return false — the same contract as the deal's own refusals. */
    private refuse(type: 'save', message: string): false {
        LogError(`DealPaymentScheduleEntityServer.${type} refused: ${message}`);
        const failed = new BaseEntityResult();
        failed.Success = false;
        failed.Type = this.IsSaved ? 'update' : 'create';
        failed.Message = message;
        failed.StartedAt = new Date();
        failed.EndedAt = new Date();
        failed.OriginalValues = this.Fields.map((f) => ({ FieldName: f.CodeName, Value: f.OldValue }));
        this.RegisterResultHistoryEntry(failed);
        return false;
    }
}

/** Anti-tree-shake anchor; see `LoadSalesCoreEntitiesServer`. */
export function LoadDealPaymentScheduleEntityServer(): void {
    void DealPaymentScheduleEntityServer;
}
