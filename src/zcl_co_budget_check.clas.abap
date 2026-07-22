CLASS zcl_co_budget_check DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

  CLASS-METHODS:
         is_budget_available
             IMPORTING
                cost_center TYPE kostl
                amount      TYPE pcf_amount
                currency    TYPE waers
             RETURNING VALUE(result) TYPE abap_bool.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_co_budget_check IMPLEMENTATION.

  METHOD is_budget_available.
   " Trial system version: budget lives in your own ztadv_coststr table
   " ( plan_amount / actual_amount ), not in a real CO totals table.
   " swap this SELECT for a real CO availability-control API once
   " there's access to a system with FI/CO content.

    SELECT SINGLE PlanAmount, ActualAmount
             FROM ZI_COSTCTR
            WHERE CostCenter = @cost_center
             INTO @DATA(budget).

     DATA(available) = budget-PlanAmount - budget-ActualAmount.
     "DATA available TYPE pcf_amount.
     "available = budget-PlanAmount - budget-ActualAmount.
     result = COND #( WHEN available >= amount THEN abap_true ELSE abap_false ).

  ENDMETHOD.

ENDCLASS.
