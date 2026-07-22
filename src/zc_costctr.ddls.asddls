@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for ZI_COSTCTR'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZC_COSTCTR
  provider contract transactional_query as projection on ZI_COSTCTR
 
{
    key CostCenter,
    CompanyCode,
    CostCtrName,
    IsBlocked,
    @Semantics.amount.currencyCode: 'Currency'
    PlanAmount,
    @Semantics.amount.currencyCode: 'Currency'
    ActualAmount,
    Currency
}
