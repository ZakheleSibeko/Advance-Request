@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for interface'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_TRAVELADVANCEREQUEST
  provider contract transactional_query as projection on ZI_TravelAdvanceRequest
 
{
    key RequestId,
    EmployeeId,
    CostCenter,
    CompanyCode,
    @Semantics.amount.currencyCode: 'Currency'
    Amount,
    Currency,
    TripPurpose,
    Status,
    MgrApproved,
    MgrApprovedBy,
    MgrApprovedAt,
    FinApproved,
    FinApprovedBy,
    FinApprovedAt,
    FiDocNumber,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    /* Associations */
    _CompanyCode,
    _CostCenter
}
