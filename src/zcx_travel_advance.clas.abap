CLASS zcx_travel_advance DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_abap_behv_message .

    CONSTANTS: BEGIN OF amount_invalid,
                 msgid TYPE symsgid VALUE 'ZTADV_MSG',
                 msgno TYPE symsgno VALUE '001',
                 attr1 TYPE scx_attrname VALUE '',
                 attr2 TYPE scx_attrname VALUE '',
                 attr3 TYPE scx_attrname VALUE '',
                 attr4 TYPE scx_attrname VALUE '',
               END OF amount_invalid,

               BEGIN OF cost_center_invalid,
                 msgid TYPE symsgid VALUE 'ZTADV_MSG',
                 msgno TYPE symsgno VALUE '002',
                 attr1 TYPE scx_attrname VALUE '',
                 attr2 TYPE scx_attrname VALUE '',
                 attr3 TYPE scx_attrname VALUE '',
                 attr4 TYPE scx_attrname VALUE '',
               END OF cost_center_invalid,

               BEGIN OF edit_not_allowed,
                 msgid TYPE symsgid VALUE 'ZTADV_MSG',
                 msgno TYPE symsgno VALUE '003',
                 attr1 TYPE scx_attrname VALUE '',
                 attr2 TYPE scx_attrname VALUE '',
                 attr3 TYPE scx_attrname VALUE '',
                 attr4 TYPE scx_attrname VALUE '',
               END OF edit_not_allowed,

               BEGIN OF not_authorized_to_approve,
                 msgid TYPE symsgid VALUE 'ZTADV_MSG',
                 msgno TYPE symsgno VALUE '004',
                 attr1 TYPE scx_attrname VALUE '',
                 attr2 TYPE scx_attrname VALUE '',
                 attr3 TYPE scx_attrname VALUE '',
                 attr4 TYPE scx_attrname VALUE '',
               END OF not_authorized_to_approve.

               METHODS constructor
               IMPORTING
               textid  LIKE if_t100_message~t100key OPTIONAL
               previous LIKE previous OPTIONAL
               severity TYPE if_abap_behv_message=>t_severity DEFAULT if_abap_behv_message=>severity-error.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcx_travel_advance IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.

    super->constructor( previous = previous ).
    if_abap_behv_message~m_severity = severity.
    CLEAR me->textid.

    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
