CLASS zcl_auth_helper DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

   CLASS-METHODS is_authorized
      IMPORTING actvt TYPE activ_auth
      RETURNING VALUE(results) TYPE abap_boolean.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_auth_helper IMPLEMENTATION.
  METHOD is_authorized.
    AUTHORITY-CHECK OBJECT 'ZTADV_AUTH'
      ID 'ACTVT' FIELD actvt.
      results = COND #( WHEN sy-subrc = 0 THEN abap_true ELSE abap_false ).
  ENDMETHOD.

ENDCLASS.
