" zcl_fi_mock_posting - trial stand-in for a real FI posting API.
" Deliberately kept trivial: increments a running counter in
" ztadv_posted_docs and writes a header data there. Delete this whole
" class the day I connect to a real FI system
CLASS zcl_fi_mock_posting DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
   CLASS-METHODS simulate_posting
        IMPORTING
           company_code TYPE bukrs
           cost_center   TYPE kostl
           amount        TYPE pcf_amount
           currency      TYPE waers
        RETURNING VALUE(doc_number) TYPE belnr_d
        RAISING cx_uuid_error.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_fi_mock_posting IMPLEMENTATION.
  METHOD simulate_posting.
     TRY.
      DATA(next_number) = cl_system_uuid=>create_uuid_x16_static(  ).
        doc_number = next_number(10).

     INSERT ztadv_posted_doc FROM @( VALUE #(
       doc_number   = doc_number
       company_code = company_code
       cost_center  = cost_center
       amount       = amount
       currency     = currency
       posted_at    = cl_abap_context_info=>get_system_date(  ) ) ).
      CATCH cx_uuid_error.
     ENDTRY.
  ENDMETHOD.

ENDCLASS.
