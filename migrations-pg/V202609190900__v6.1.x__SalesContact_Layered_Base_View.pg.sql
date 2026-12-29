-- @mj-pg-provenance: split-bake v1 source=V202609190900__v6.1.x__SalesContact_Layered_Base_View.sql source-sha256=647adec280c76f2fdc31b8e2b2f3853fd7741e9f3af6546073190ede09b52c13 mode=baked
-- =============================================================================
-- PostgreSQL counterpart of V202609190900__v6.1.x__SalesContact_Layered_Base_View.sql
-- Moves Sales Contacts to a layered base view (vwSalesContactsGenerated owned by
-- CodeGen, vwSalesContacts owned by the application).
-- =============================================================================

SET standard_conforming_strings = on;

UPDATE ${mjSchema}."Entity"
   SET "BaseViewGenerated" = FALSE,
       "GeneratedBaseViewName" = 'vwSalesContactsGenerated'
 WHERE "Name" = 'MJ_BizApps_Sales: Sales Contacts'
   AND ("BaseViewGenerated" IS DISTINCT FROM FALSE
        OR "GeneratedBaseViewName" IS NULL
        OR "GeneratedBaseViewName" <> 'vwSalesContactsGenerated');

CREATE OR REPLACE VIEW __mj_bizappssales."vwSalesContactsGenerated"
AS
SELECT
    s.*,
    __mj_isa_p1."FirstName",
    __mj_isa_p1."LastName",
    __mj_isa_p1."MiddleName",
    __mj_isa_p1."Prefix",
    __mj_isa_p1."Suffix",
    __mj_isa_p1."PreferredName",
    __mj_isa_p1."Title",
    __mj_isa_p1."Email",
    __mj_isa_p1."Phone",
    __mj_isa_p1."DateOfBirth",
    __mj_isa_p1."Gender",
    __mj_isa_p1."PhotoURL",
    __mj_isa_p1."Bio",
    __mj_isa_p1."LinkedUserID",
    __mj_isa_p1."Status",
    __mj_isa_p1."DisplayName",
    __mj_isa_p1."SeniorityLevelID",
    __mj_isa_p1."EmailDomain",
    MJEmployee_OwnerEmployeeID."FirstLast" AS "OwnerEmployee",
    mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID."Name" AS "LifecycleStageType",
    mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID."Name" AS "BuyingRoleType",
    mjBizAppsSalesLeadSourceType_LeadSourceTypeID."Name" AS "LeadSourceType"
FROM
    __mj_bizappssales."SalesContact" AS s
INNER JOIN
    __mj_bizappscommon."Person" AS __mj_isa_p1
  ON
    s."ID" = __mj_isa_p1."ID"
LEFT OUTER JOIN
    ${mjSchema}."vwEmployees" AS MJEmployee_OwnerEmployeeID
  ON
    s."OwnerEmployeeID" = MJEmployee_OwnerEmployeeID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."LifecycleStageType" AS mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID
  ON
    s."LifecycleStageTypeID" = mjBizAppsSalesLifecycleStageType_LifecycleStageTypeID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."BuyingRoleType" AS mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID
  ON
    s."BuyingRoleTypeID" = mjBizAppsSalesBuyingRoleType_BuyingRoleTypeID."ID"
LEFT OUTER JOIN
    __mj_bizappssales."LeadSourceType" AS mjBizAppsSalesLeadSourceType_LeadSourceTypeID
  ON
    s."LeadSourceTypeID" = mjBizAppsSalesLeadSourceType_LeadSourceTypeID."ID";
