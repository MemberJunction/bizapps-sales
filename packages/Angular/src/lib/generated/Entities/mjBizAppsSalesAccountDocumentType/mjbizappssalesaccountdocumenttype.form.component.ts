import { Component } from '@angular/core';
import { mjBizAppsSalesAccountDocumentTypeEntity } from '@mj-biz-apps/sales-entities';
import { RegisterClass } from '@memberjunction/global';
import { BaseFormComponent } from '@memberjunction/ng-base-forms';
import {  } from "@memberjunction/ng-entity-viewer"

@RegisterClass(BaseFormComponent, 'MJ_BizApps_Sales: Account Document Types') // Tell MemberJunction about this class
@Component({
    standalone: false,
    selector: 'gen-mjbizappssalesaccountdocumenttype-form',
    templateUrl: './mjbizappssalesaccountdocumenttype.form.component.html'
})
export class mjBizAppsSalesAccountDocumentTypeFormComponent extends BaseFormComponent {
    public record!: mjBizAppsSalesAccountDocumentTypeEntity;

    override async ngOnInit() {
        await super.ngOnInit();
        this.initSections([
            { sectionKey: 'details', sectionName: 'Details', isExpanded: true },
            { sectionKey: 'mJBizAppsSalesSalesAccountDocuments', sectionName: 'Sales Account Documents', isExpanded: false }
        ]);
    }
}

