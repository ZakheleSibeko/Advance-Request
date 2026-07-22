CLASS lhc_RequestAndSettlement DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR TravelAdvanceRequest RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR TravelAdvanceRequest RESULT result.

    METHODS approve FOR MODIFY
      IMPORTING keys FOR ACTION TravelAdvanceRequest~approve RESULT result.

    METHODS mark_posted FOR MODIFY
      IMPORTING keys FOR ACTION TravelAdvanceRequest~mark_posted RESULT result.

    METHODS reject FOR MODIFY
      IMPORTING keys FOR ACTION TravelAdvanceRequest~reject RESULT result.

    METHODS submit FOR MODIFY
      IMPORTING keys FOR ACTION TravelAdvanceRequest~submit RESULT result.

    METHODS check_budget FOR DETERMINE ON MODIFY
      IMPORTING keys FOR TravelAdvanceRequest~check_budget.

    METHODS set_initial_value FOR DETERMINE ON MODIFY
      IMPORTING keys FOR TravelAdvanceRequest~set_initial_value.

    METHODS validate_amount FOR VALIDATE ON SAVE
      IMPORTING keys FOR TravelAdvanceRequest~validate_amount.

    METHODS validate_cost_code FOR VALIDATE ON SAVE
      IMPORTING keys FOR TravelAdvanceRequest~validate_cost_code.

    METHODS validate_not_locked_for_edit FOR VALIDATE ON SAVE
      IMPORTING keys FOR TravelAdvanceRequest~validate_not_locked_for_edit.

ENDCLASS.

CLASS lhc_RequestAndSettlement IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD approve.
  TRY.
   MODIFY ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
               ENTITY TravelAdvanceRequest
               UPDATE FIELDS ( Status )
               WITH VALUE #( FOR key IN keys
                           ( %tky = key-%tky
                             Status = 'APPROVED' ) ).

   " Read the full data and hand the FI class only plain values -
   " never the framework 'keys' parameters (see the Section 6.1 note on
   " why that causes a "TABLE OF <flat> unsuitable" error).
   READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
             ENTITY TravelAdvanceRequest
             ALL FIELDS WITH CORRESPONDING #( keys )
             RESULT DATA(updated).


       zcl_fi_advance_posting=>post_advances(
                      VALUE #( FOR u IN updated (
                                                 amount = u-Amount
                                                 request_id = u-RequestId
                                                 cost_center = u-CostCenter
                                                 company_code = u-CompanyCode
                                                 currency     = u-Currency ) )  ).

      result = VALUE #( FOR u IN updated ( %tky = u-%tky %param = u ) ).

     CATCH ZCX_FI_POSTING_ERROR CX_UUID_ERROR INTO DATA(lx_error).
      " Catch checked exceptions and return them via reported structure to Fiori UI

     LOOP AT keys INTO DATA(k).
       APPEND VALUE #( %tky = k-%tky ) TO failed-traveladvancerequest.
       APPEND VALUE #( %tky = k-%tky
                       %msg = new_message_with_text(
                                severity = if_abap_behv_message=>severity-error
                                text     = lx_error->get_text(  ) )
                                ) TO reported-traveladvancerequest.
     ENDLOOP.
   ENDTRY.
  ENDMETHOD.

  METHOD mark_posted.
   READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
              ENTITY TravelAdvanceRequest
              FIELDS ( Status )
              WITH CORRESPONDING #( keys )
              RESULT DATA(updated).
    result = VALUE #( FOR u IN keys ( %tky = u-%tky %param = CORRESPONDING #( U ) ) ).
  ENDMETHOD.

  METHOD reject.
   MODIFY ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
                ENTITY TravelAdvanceRequest
                UPDATE FIELDS ( Status )
                WITH VALUE #( FOR key IN keys
                            ( %tky = key-%tky
                              Status = 'REJECTED' ) ).

   READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
             ENTITY TravelAdvanceRequest
             ALL FIELDS WITH CORRESPONDING #( keys )
             RESULT DATA(updated).

   result = VALUE #( FOR u IN updated ( %tky = u-%tky %param = u ) ).

  ENDMETHOD.

  METHOD submit.
   " Set status to IN-APPROVAL
    MODIFY ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
                ENTITY TravelAdvanceRequest
                UPDATE FIELDS ( Status )
                WITH VALUE #( FOR key IN keys
                            ( %tky = key-%tky
                              Status = 'IN-APPROVAL' ) ).

     " Raised a business event -> this is what the Flexible workflow scenario
     " is configured to listen for.
    RAISE ENTITY EVENT ZI_TravelAdvanceRequest~submitted
      FROM VALUE #( FOR key IN keys
                    ( %key = key-%key ) ).

     " Read updated entities to populate the action result for the UI
     READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
                ENTITY TravelAdvanceRequest
                ALL FIELDS WITH CORRESPONDING #( keys )
                RESULT DATA(updated).

    result = VALUE #( FOR u IN updated ( %tky = u-%tky %param = u ) ).

  ENDMETHOD.

  METHOD check_budget.
   " read the fields we need ourselves - never hand the framework's keys
   " parameter to an external class ( see the note in the section 6.1 on why
   " that fails ). zcl_co_budget_check gets only plain scalar values.
    DATA over_budget_keys LIKE keys.

    READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
              ENTITY TravelAdvanceRequest
              FIELDS ( CostCenter Amount Currency )
              WITH CORRESPONDING #( keys )
              RESULT DATA(advances).

    LOOP AT advances INTO DATA(advance).
      DATA(is_available) = zcl_co_budget_check=>is_budget_available(
                                                                     cost_center = advance-CostCenter
                                                                     amount      = advance-Amount
                                                                     currency    = advance-Currency ).
      IF is_available = abap_false.
         APPEND VALUE #( %tky = advance-%tky ) TO over_budget_keys.
      ENDIF.

    ENDLOOP.

    IF over_budget_keys IS NOT INITIAL.
      MODIFY ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
                  ENTITY TravelAdvanceRequest
                  UPDATE FIELDS ( Status )
                  WITH VALUE #( FOR k IN over_budget_keys
                              ( %tky = k-%tky
                                Status = 'BUDGET EXCEEDED' ) ).
    ENDIF.

  ENDMETHOD.

  METHOD set_initial_value.
   MODIFY ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
               ENTITY TravelAdvanceRequest
               UPDATE FIELDS ( Status )
               WITH VALUE #( FOR key IN keys
                           ( %tky   = key-%tky
                             status = 'NEW' ) ).
  ENDMETHOD.

  METHOD validate_amount.
    READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
               ENTITY TravelAdvanceRequest
               FIELDS ( Amount )
               WITH CORRESPONDING #( keys )
               RESULT DATA(advances).

     LOOP AT advances INTO DATA(advance) WHERE Amount <= 0.
       APPEND VALUE #( %tky = advance-%tky ) TO failed-TravelAdvanceRequest.
       APPEND VALUE #(
                       %tky = advance-%tky
                       %msg = new_message_with_text(
                                                    severity = if_abap_behv_message=>severity-error
                                                    text     = 'Amount invalid'
                                                   )
                                                  ) TO reported-TravelAdvanceRequest.
     ENDLOOP.

  ENDMETHOD.

  METHOD validate_cost_code.
   " trial-system version: validate against local ztadv_costctr table.
   " On a real system, swap the SELECT for a call/replication
   " check against other released cost center OData v4 service instead -
   " the validation logic and error handling below stay identical.

   READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
              ENTITY TravelAdvanceRequest
              FIELDS ( CostCenter CompanyCode )
              WITH CORRESPONDING #( keys )
              RESULT DATA(advances).

   IF advances IS NOT INITIAL.
    " Bulk select all valid, unblocked cost centers matching the request
     SELECT CostCenter, CompanyCode
      FROM ZI_COSTCTR WITH PRIVILEGED ACCESS
      FOR ALL ENTRIES IN @Advances
      WHERE CostCenter  = @advances-CostCenter
        AND CompanyCode = @advances-CompanyCode
        INTO TABLE @DATA(valid_cost_center).
    ENDIF.

    LOOP AT advances INTO DATA(advance).
     IF NOT LINE_EXISTS( valid_cost_center[ CostCenter  = advance-CostCenter
                                            CompanyCode = advance-CompanyCode ] ).
       APPEND VALUE #( %tky = advance-%tky ) TO failed-traveladvancerequest.
       APPEND VALUE #( %tky = advance-%tky
                       %msg = NEW zcx_travel_advance(
                                            severity = if_abap_behv_message=>severity-error
                                            textid = zcx_travel_advance=>cost_center_invalid )
                                            ) TO reported-traveladvancerequest.
     ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD validate_not_locked_for_edit.
   " Trial-system version: validate against local ztadv_costctr table
   " On a real system, swap the SELECT for a call/replication
   " check against the released cost center Odata v4 service include -
   " the validation logic and error handling below stays identical
   READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
             Entity TravelAdvanceRequest
             FIELDS ( CostCenter CompanyCode )
             WITH CORRESPONDING #( keys )
             RESULT DATA(advances).

   IF advances IS NOT INITIAL.
    " bulk SELECT all cost center records in one database hit.
    SELECT cost_center, company_code
      FROM ztadv_costctr WITH PRIVILEGED ACCESS
      FOR ALL ENTRIES IN @advances
      WHERE cost_center  = @advances-CostCenter
       AND  company_code = @Advances-CompanyCode
       INTO TABLE @DATA(valid_cost_center).
   ENDIF.

   " Process the results using an efficient internal table lookup
   LOOP AT Advances INTO DATA(Advance).
   " Check directly using the line_exists within the IF condition
     IF NOT LINE_EXISTS( valid_cost_center[ cost_center  = advance-CostCenter
                                        company_code = advance-CompanyCode ]  ).
        APPEND VALUE #( %tky = advance-%tky ) TO failed-traveladvancerequest.
        APPEND VALUE #( %tky = advance-%tky
                        %msg = NEW zcx_travel_advance(
                                         severity = if_abap_behv_message=>severity-error
                                         textid     = zcx_travel_advance=>cost_center_invalid )
                                         ) TO reported-traveladvancerequest.
     ENDIF.
   ENDLOOP.

  ENDMETHOD.

ENDCLASS.
