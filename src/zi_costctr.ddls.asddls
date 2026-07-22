@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cost code master data'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_COSTCTR 
as select from ztadv_costctr

{
    key cost_center as CostCenter,
        company_code as CompanyCode,
        cost_ctr_name as CostCtrName,
        is_blocked as IsBlocked,
        @Semantics.amount.currencyCode: 'Currency'
        plan_amount as PlanAmount,
        @Semantics.amount.currencyCode: 'Currency'
        actual_amount as ActualAmount,
        currency as Currency
    
}
