CLASS zcl_tadv_data_generator DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_tadv_data_generator IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

  " Delete existing test data
  DELETE FROM ztadv_costctr.
  DELETE FROM ztadv_compcode.

  " Populate Company Code
  DATA lt_compcode TYPE TABLE OF ztadv_compcode.
  lt_compcode = VALUE #(
              ( client = sy-mandt company_code = '1010' conpany_name = 'ZA' currency = 'ZAR' )
*              ( client = sy-mandt company_code = '1020' conpany_name = 'US' currency = 'USD' )
*              ( client = sy-mandt company_code = '1030' conpany_name = 'AU' currency = 'AUD' )
*              ( client = sy-mandt company_code = '1040' conpany_name = 'UK' currency = 'GBP' )
*              ( client = sy-mandt company_code = '1050' conpany_name = 'CN' currency = 'CNY' )
*              ( client = sy-mandt company_code = '1060' conpany_name = 'JP' currency = 'JPY' )
*              ( client = sy-mandt company_code = '1070' conpany_name = 'RS' currency = 'RSR' )
*              ( client = sy-mandt company_code = '1080' conpany_name = 'NZ' currency = 'NZD' )
*              ( client = sy-mandt company_code = '1090' conpany_name = 'TW' currency = 'TWD' )
*              ( client = sy-mandt company_code = '1100' conpany_name = 'CD' currency = 'CAD' )
  ).

  INSERT ztadv_compcode FROM TABLE @lt_compcode.
  out->write( |Inserted { sy-dbcnt } company code| ).

  " Populate Cost code
  DATA lt_costctr TYPE TABLE OF ztadv_costctr.
  lt_costctr = VALUE #(

    (
     cost_center = '1010900201'
     company_code = '1010'
     cost_ctr_name = 'Finance ZA'
     is_blocked    = abap_false
     plan_amount   = '5000.00'
     actual_amount = '12000.00'
    )

*    (
*     cost_center = '1020900201'
*     company_code = '1020'
*     cost_ctr_name = 'Finance US'
*     is_blocked    = abap_false
*     plan_amount   = '1000.00'
*     actual_amount = '4000.00'
*    )
*
*    (
*     cost_center = '1030900201'
*     company_code = '1030'
*     cost_ctr_name = 'Finance AU'
*     is_blocked    = abap_false
*     plan_amount   = '1500.00'
*     actual_amount = '5000.00'
*    )
*
*    (
*     cost_center = '1040900201'
*     company_code = '1040'
*     cost_ctr_name = 'Finance UK'
*     is_blocked    = abap_false
*     plan_amount   = '1800.00'
*     actual_amount = '2000.00'
*    )
*
*    (
*     cost_center = '1050900201'
*     company_code = '1050'
*     cost_ctr_name = 'Finance CN'
*     is_blocked    = abap_false
*     plan_amount   = '500.00'
*     actual_amount = '2500.00'
*    )
*
*    (
*     cost_center = '1060900201'
*     company_code = '1060'
*     cost_ctr_name = 'Finance JP'
*     is_blocked    = abap_false
*     plan_amount   = '800.00'
*     actual_amount = '6000.00'
*    )
*
*    (
*     cost_center = '1070900201'
*     company_code = '1070'
*     cost_ctr_name = 'Finance RS'
*     is_blocked    = abap_false
*     plan_amount   = '3000.00'
*     actual_amount = '9000.00'
*    )
*
*    (
*     cost_center = '1080900201'
*     company_code = '1080'
*     cost_ctr_name = 'Finance NZ'
*     is_blocked    = abap_false
*     plan_amount   = '900.00'
*     actual_amount = '3500.00'
*    )
*
*    (
*     cost_center = '1090900201'
*     company_code = '1090'
*     cost_ctr_name = 'Finance TW'
*     is_blocked    = abap_false
*     plan_amount   = '5000.00'
*     actual_amount = '12000.00'
*    )
*
*    (
*     cost_center = '1100900201'
*     company_code = '1100'
*     cost_ctr_name = 'Finance CA'
*     is_blocked    = abap_false
*     plan_amount   = '6000.00'
*     actual_amount = '9500.00'
*    )
  ).

  INSERT ztadv_costctr FROM TABLE @lt_costctr.
  out->write( |Inserted { sy-dbcnt } cost center| ).

  ENDMETHOD.
ENDCLASS.
