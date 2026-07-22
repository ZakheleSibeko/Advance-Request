CLASS zcx_fi_posting_error DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    METHODS constructor
      IMPORTING
         previous TYPE REF TO cx_root OPTIONAL
         msgtext  TYPE string OPTIONAL.

    METHODS get_text REDEFINITION.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA msgtext TYPE string.
ENDCLASS.



CLASS zcx_fi_posting_error IMPLEMENTATION.
  METHOD constructor ##ADT_SUPPRESS_GENERATION.

    super->constructor( textid = textid previous = previous ).
    me->msgtext = msgtext.
  ENDMETHOD.

  METHOD get_text.
     result = COND #( WHEN msgtext IS NOT INITIAL THEN msgtext ELSE super->get_text(  ) ).
  ENDMETHOD.

ENDCLASS.
