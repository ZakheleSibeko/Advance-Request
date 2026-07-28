CLASS zcl_co_budget_check DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_budget_results,
             is_exceeded      TYPE abap_boolean,
             planned_amount   TYPE p LENGTH 12 DECIMALS 2,
             active_amount    TYPE p LENGTH 12 DECIMALS 2,
             requested_amount TYPE p LENGTH 12 DECIMALS 2,
             available_budget TYPE p LENGTH 12 DECIMALS 2,
           END OF ty_budget_results.

           CLASS-METHODS check_budget
              IMPORTING
                  iv_cost_center TYPE ztadv_request-cost_center
                  iv_request_id  TYPE ztadv_request-request_id
                  iv_req_amount  TYPE ztadv_request-amount
                  iv_currency    TYPE ztadv_request-currency
                  RETURNING VALUE(rs_result) TYPE ty_budget_results.


           CLASS-METHODS is_budget_available
              IMPORTING
                  iv_cost_center TYPE ztadv_request-cost_center
                  iv_request_id  TYPE ztadv_request-request_id
                  iv_amount      TYPE ztadv_request-amount
                  iv_currency    TYPE ztadv_request-currency
                  RETURNING VALUE(rv_available) TYPE abap_bool.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_co_budget_check IMPLEMENTATION.

  METHOD check_budget.

   DATA: lv_planned_amount TYPE p LENGTH 12 DECIMALS 2,
         lv_active_total   TYPE p LENGTH 12 DECIMALS 2.

   " Retrieve planned budget amount directly from zi_costctr cds view.
   SELECT SINGLE planAmount
            FROM zi_costctr
            WHERE CostCenter = @iv_cost_center
            INTO @lv_planned_amount.

   IF sy-subrc <> 0.
     lv_planned_amount = 0.
   ENDIF.

   " Calculate the total sum of existing active/submitted requests for this cost center
   " Filter out inactive/termial statuses ( "REJECTED", "SETTLED" )
   " Exclude current request_id to prevent double-counting during update
   SELECT SUM( Amount )
         FROM ztadv_request
        WHERE cost_center = @iv_cost_center
          AND Status IN ( 'SUBMITTED', 'APPROVED', 'IN-PROCESS' )
          AND request_id <> @iv_request_id
          INTO @lv_active_total.

   IF lv_active_total IS INITIAL.
    lv_active_total = 0.
   ENDIF.

   " Populate result structure
   rs_result-planned_amount   = lv_planned_amount.
   rs_result-active_amount    = lv_active_total.
   rs_result-requested_amount = lv_active_total + iv_req_amount.
   rs_result-available_budget = lv_planned_amount - lv_active_total.

   " Evaluate whether total requested amount exceeds planned budget
   IF rs_result-requested_amount > rs_result-planned_amount.
     rs_result-is_exceeded = abap_true.
     ELSE.
     rs_result-is_exceeded = abap_false.
   ENDIF.

  ENDMETHOD.

  METHOD is_budget_available.

   " Helper wrapper that delegates to check_budget
   DATA(ls_results) = check_budget(
         iv_cost_center = iv_cost_center
         iv_request_id  = iv_request_id
         iv_req_amount  = iv_amount
         iv_currency    = iv_currency ).

    IF ls_results-is_exceeded = abap_true.
      rv_available = abap_false.
      ELSE.
      rv_available = abap_true.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
