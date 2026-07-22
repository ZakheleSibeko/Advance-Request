@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Company code master data'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_COMPCODE 
 as select from ztadv_compcode

{
    key company_code as CompanyCode,
        conpany_name as ConpanyName,
        currency as Currency    
}
