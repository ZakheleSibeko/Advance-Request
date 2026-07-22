@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for ZC_COMPCODE'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZC_COMPCODE
  provider contract transactional_query as projection on ZI_COMPCODE
{
    key CompanyCode,
    ConpanyName,
    Currency
}
