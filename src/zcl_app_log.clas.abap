CLASS zcl_app_log DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS write_error
      IMPORTING
                request_id TYPE sysuuid_x16
                message    TYPE string
      RAISING   cx_uuid_error.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_app_log IMPLEMENTATION.
  METHOD write_error.
    TRY.
        INSERT ztadv_applog FROM @( VALUE #(
        log_id       = cl_system_uuid=>create_uuid_x16_static(  )
        request_id   = request_id
        nessage      = message
        logged_at    = cl_abap_context_info=>get_system_time(  )
            ) ).
      CATCH cx_uuid_error.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
