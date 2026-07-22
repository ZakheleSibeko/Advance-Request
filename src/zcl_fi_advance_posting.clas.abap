CLASS zcl_fi_advance_posting DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_advance,
             request_id   TYPE sysuuid_x16,
             company_code TYPE bukrs,
             cost_center  TYPE kostl,
             amount       TYPE pcf_amount,
             currency     TYPE waers,
           END OF ty_advance,
           tt_advance TYPE STANDARD TABLE OF ty_advance WITH EMPTY KEY.

     CLASS-METHODS: post_advances
              IMPORTING
                advances TYPE tt_advance
                RAISING zcx_fi_posting_error cx_uuid_error.

           PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_fi_advance_posting IMPLEMENTATION.

  METHOD post_advances.
    LOOP AT advances INTO DATA(advance).
      TRY.
       " ------Trial system mock -----------
       " Generate a fake document number and writes a row to your own
       " ztadv_posted_docs table, simulating what a real FI posting API
       " would return, replace the body of this TRY block (only) with
       " a real BAPI/API call once you have FI access, the calling
       " code and error handling stays the same.
        DATA(doc_number) = zcl_fi_mock_posting=>simulate_posting(
             company_code = advance-company_code
             cost_center  = advance-cost_center
             amount       = advance-amount
             currency     = advance-currency
         ).
         " %tky isn't available here( because were are outside the behavior handler),
         " safe because %tky's components names always match the entity's own key
         " fields names ( RequestID here ).
         MODIFY ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
                     ENTITY TravelAdvanceRequest
                     UPDATE FIELDS ( FiDocNumber Status )
                     WITH VALUE #( ( %tky = VALUE #(
                                                  RequestId  = advance-request_id )
                                  FiDocNumber = doc_number
                                  Status      = 'POSTED' ) ).
       CATCH zcx_fi_posting_error INTO DATA(fi_error).

      zcl_app_log=>write_error( request_id = advance-request_id message = fi_error->get_text(  ) ).

      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
