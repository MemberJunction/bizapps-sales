import { Component } from '@angular/core';
import { mjBizAppsSalesSalesAccountDocumentEntity } from '@mj-biz-apps/sales-entities';
import { RegisterClass } from '@memberjunction/global';
import { BaseFormComponent } from '@memberjunction/ng-base-forms';

@RegisterClass(BaseFormComponent, 'MJ_BizApps_Sales: Sales Account Documents') // Tell MemberJunction about this class
@Component({
    standalone: false,
    selector: 'gen-mjbizappssalessalesaccountdocument-form',
    templateUrl: './mjbizappssalessalesaccountdocument.form.component.html'
})
export class mjBizAppsSalesSalesAccountDocumentFormComponent extends BaseFormComponent {
    public record!: mjBizAppsSalesSalesAccountDocumentEntity;

    override async ngOnInit() {
        await super.ngOnInit();
        this.initSections([
            { sectionKey: 'details', sectionName: 'Details', isExpanded: true }
        ]);
    }
}

