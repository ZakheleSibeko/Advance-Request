@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Travel Advance Request'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_TravelAdvanceRequest
  as select from ztadv_request
  association [1..1] to ZI_COMPCODE as _CompanyCode on $projection.CompanyCode = _CompanyCode.CompanyCode
  association [1..1] to ZI_COSTCTR  as _CostCenter  on $projection.CostCenter = _CostCenter.CostCenter
{
  key request_id      as RequestId,
      employee_id     as EmployeeId,
      cost_center     as CostCenter,
      company_code    as CompanyCode,
      @Semantics.amount.currencyCode: 'Currency'
      amount          as Amount,
      currency        as Currency,
      trip_purpose    as TripPurpose,
      status          as Status,
      mgr_approved    as MgrApproved,
      mgr_approved_by as MgrApprovedBy,
      mgr_approved_at as MgrApprovedAt,
      fin_approved    as FinApproved,
      fin_approved_by as FinApprovedBy,
      fin_approved_at as FinApprovedAt,
      fi_doc_number   as FiDocNumber,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt,
      _CompanyCode,
      _CostCenter
}
