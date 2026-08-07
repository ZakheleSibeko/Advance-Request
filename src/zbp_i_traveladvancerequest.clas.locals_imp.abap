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
    " A single "Approve" action, shared by both roles - zcl_auth_helper tells
    " us which one is actually calling right now, based on the authorization
    " object ZTADV_AUTH (section 8). This is what lets what Fiori button serve
    " both personas : a manager and a finance controller each stamp their own
    " sign-off field, and the request reaches APPROVED once both are true.

    DATA(is_manager) = zcl_auth_helper=>is_authorized( actvt = '02' ).
    DATA(is_finance) = zcl_auth_helper=>is_authorized( actvt = '04' ).

    IF is_manager = abap_false AND is_finance = abap_false.
      " Neither role - report a business exception and do nothing further
      LOOP AT keys INTO DATA(unauth_key).
       APPEND VALUE #( %tky = unauth_key-%tky ) TO failed-traveladvancerequest.
       APPEND VALUE #( %tky = unauth_key-%tky
                       %msg = NEW zcx_travel_advance(
                                      severity = if_abap_behv_message=>severity-error
                                      textid   = zcx_travel_advance=>not_authorized_to_approve )
                                      ) TO  reported-traveladvancerequest.
      ENDLOOP.
      RETURN.
    ENDIF.

    READ ENTITIES OF ZI_TravelAdvancerequest IN LOCAL MODE
              ENTITY TravelAdvanceRequest
              ALL FIELDS WITH CORRESPONDING #( keys )
              RESULT DATA(current).

    LOOP AT current INTO DATA(req).
      DATA(mgr_approved) = COND #( WHEN is_manager = abap_true THEN abap_true ELSE abap_false ).
      DATA(fin_approved) = COND #( WHEN is_finance = abap_true THEN abap_true ELSE abap_false ).
      DATA(new_status)   = COND #( WHEN mgr_approved = abap_true AND fin_approved = abap_true THEN 'APPROVED' ELSE 'IN-PROCESS' ).

      MODIFY ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
                  ENTITY TravelAdvanceRequest
                  UPDATE FIELDS ( Status MgrApproved MgrApprovedBy MgrApprovedAt FinApproved FinApprovedBy FinApprovedAt )
                  WITH VALUE #( ( %tky = req-%tky
                                Status = new_status
                                MgrApproved   = mgr_approved
                                MgrApprovedBy = COND #( WHEN is_manager = abap_true THEN sy-uname ELSE req-MgrApprovedBy )
                                MgrApprovedAt = COND #( WHEN is_manager = abap_true THEN utclong_current(  ) ELSE req-MgrApprovedAt )

                                FinApproved   = fin_approved
                                FinApprovedBy = COND #( WHEN is_finance = abap_true THEN sy-uname ELSE req-FinApprovedBy )
                                FinApprovedAt = COND #( WHEN is_finance = abap_true THEN utclong_current(  ) ELSE req-FinApprovedAt )
                                  ) ).
    ENDLOOP.

    " Read the full data ourselves and hand the FI class only plain values -
    " never the framework 'keys' parameters ( see the section 6.1  note on
    " why that causes a " TABLE OF <flat> unsuitable error ).

    READ ENTITIES OF zi_TravelAdvanceRequest IN LOCAL MODE
             ENTITY TravelAdvanceRequest
             ALL FIELDS WITH CORRESPONDING #( keys )
             RESULT DATA(updated).

    " Only kick of FI posting for request that just became fully approved -
    " a single sign-off ( manager-only or finance-only) must not post anything.
    " DATA(fully_approved) = FILTER #( updated WHERE status = 'APPROVED' ).
    DATA fully_approved TYPE TABLE FOR READ RESULT zi_TravelAdvanceRequest.
    fully_approved = VALUE #( FOR u IN updated WHERE ( status = 'APPROVED' ) ( u ) ).
    IF fully_approved IS NOT INITIAL.
     TRY.
           zcl_fi_advance_posting=>post_advances(
                  VALUE #( FOR u IN fully_approved ( request_id   = u-RequestId
                                                     company_code = u-CompanyCode
                                                     cost_center  = u-CostCenter
                                                     amount       = u-Amount
                                                     currency     = u-Currency ) ) ).
          CATCH zcx_fi_posting_error cx_uuid_error.

     ENDTRY.
    ENDIF.

    result  = VALUE #( FOR u IN updated ( %tky = u-%tky %param = u ) ).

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
    " Either approver can reject outright - no need for both to agree
    " on a rejection the way both agree to approve.
    DATA(is_manager) = zcl_auth_helper=>is_authorized( actvt = '02' ).
    DATA(is_finance) = zcl_auth_helper=>is_authorized( actvt = '04' ).

    IF is_manager = abap_false AND is_manager = abap_false.
      LOOP AT keys INTO DATA(unauth_keys).
        APPEND VALUE #( %tky = unauth_keys-%tky ) TO failed-traveladvancerequest.
        APPEND VALUE #( %tky = unauth_keys-%tky
                        %msg = NEW zcx_travel_advance(
                                          severity = if_abap_behv_message=>severity-error
                                          textid   = zcx_travel_advance=>not_authorized_to_approve )
                                           ) TO reported-traveladvancerequest.
      ENDLOOP.
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF zi_TravelAdvanceRequest IN LOCAL MODE
               ENTITY TravelAdvanceRequest
               UPDATE FIELDS ( Status )
               WITH VALUE #( FOR key IN keys ( %tky = key-%tky status = 'REJECTED' ) ).

    READ ENTITIES OF zi_TravelAdvanceRequest IN LOCAL MODE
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
    DATA over_budget_keys TYPE TABLE FOR ACTION IMPORT ZI_TravelAdvanceRequest~submit.

    READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
              ENTITY TravelAdvanceRequest
              FIELDS ( RequestId CostCenter Amount Currency  )
              WITH CORRESPONDING #( keys )
              RESULT DATA(advances).

    LOOP AT advances INTO DATA(advance).
    " Skips check if Cost center or Amount are not yet filled in
     IF advance-CostCenter IS INITIAL OR advance-Amount <= 0.
      CONTINUE.
     ENDIF.

     " Skip terminal/completed status
     IF advance-Status = 'REJECTED' OR advance-Status = 'COMPLETED'.
      CONTINUE.
     ENDIF.

     " Perfom budget evaluation via helper
     DATA(is_available) = zcl_co_budget_check=>is_budget_available(
                                                                     iv_cost_center = advance-CostCenter
                                                                     iv_request_id  = advance-RequestId
                                                                     iv_amount      = advance-Amount
                                                                     iv_currency    = advance-Currency ).
      " Collect keys where budget is exceeded
      IF is_available = abap_false.
         APPEND VALUE #( %tky = advance-%tky ) TO over_budget_keys.
      ENDIF.

    ENDLOOP.

    " Update status dynamically only if over budget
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

      DATA(lo_Budget_check) = NEW zcl_co_budget_check(  ).

      " Read request information for validation.
      READ ENTITIES OF ZI_TravelAdvanceRequest IN LOCAL MODE
             ENTITY TravelAdvanceRequest
             FIELDS ( RequestId CostCenter Amount Currency )
             WITH CORRESPONDING #( keys )
             RESULT DATA(lt_advances).

      LOOP AT lt_advances INTO DATA(ls_advance).
         IF ls_advance-Amount <= 0.
           APPEND VALUE #( %tky = ls_advance-%tky ) TO failed-traveladvancerequest.
           APPEND VALUE #( %tky = ls_advance-%tky
                           %msg = NEW zcx_travel_advance(
                                                        severity = if_abap_behv_message=>severity-error
                                                        textid   = zcx_travel_advance=>amount_invalid )
                                                        %element-Amount = if_abap_behv=>mk-on
                                                        ) TO reported-traveladvancerequest.
                                                        CONTINUE.
         ENDIF.

         " Skip terminal or completed statuses
         IF ls_advance-Status = 'REJECTED' OR ls_advance-Status = 'COMPLETED'.
          CONTINUE.
         ENDIF.

         " -------------- Budget validation via helper method -------------- "
         DATA(ls_budget_result) = lo_budget_check->check_budget(
           iv_cost_center = ls_advance-CostCenter
           iv_request_id  = ls_advance-RequestId
           iv_req_amount  = ls_advance-Amount
           iv_currency    = ls_advance-Currency
         ).

         " Evaluate if active request + new amount exceed planned amoount
         IF ls_budget_result-is_exceeded = abap_true.
           APPEND VALUE #( %tky = ls_advance-%tky
                           %msg = new_message_with_text(
                                  severity = if_abap_behv_message=>severity-error
                                  text     = |Budget exceeded for Cost center { ls_advance-CostCenter }. | &&
                                             |Requested total: { ls_budget_result-requested_amount }, planned: { ls_budget_result-planned_amount } | )
                                              ) TO reported-traveladvancerequest.
         ENDIF.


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
             RESULT DATA(Advances).

   IF advances IS INITIAL.
    RETURN.
   ENDIF.

   " bULK select all matching Cost center outside the loop to avoid SELECT within LOOP/IF.
   SELECT cost_center, company_code, is_blocked
     FROM ztadv_costctr
     FOR ALL ENTRIES IN @advances
     WHERE cost_center  = @advances-CostCenter
       AND company_code = @advances-CompanyCode
       INTO TABLE @DATA(lt_valid_cost_center).

   " Sort to allow binary search or fast table reads
   SORT lt_valid_cost_center BY cost_center company_code.

   LOOP AT Advances INTO DATA(ls_advance).
    "Handle missing cost center entry
     IF ls_advance-CostCenter IS INITIAL.
       APPEND VALUE #( %tky = ls_advance-%tky ) TO failed-traveladvancerequest.
       APPEND VALUE #( %tky = ls_advance-%tky
                       %msg = NEW zcx_travel_advance(
                              severity = if_abap_behv_message=>severity-error
                              textid   = zcx_travel_advance=>cost_center_invalid )
                              ) TO reported-traveladvancerequest.
       CONTINUE.
     ENDIF.

     "validate existing against pre-fetched internal table
     READ TABLE lt_valid_cost_center INTO DATA(ls_valid_cc)
       WITH KEY cost_center  = ls_advance-CostCenter
                company_code = ls_advance-CompanyCode
       BINARY SEARCH.

     IF sy-subrc <> 0.
       " Invalid cost center / company code combination
       APPEND VALUE #( %tky = ls_advance-%tky ) TO failed-traveladvancerequest.
       APPEND VALUE #( %tky = ls_advance-%tky
                       %msg = NEW zcx_travel_advance(
                                      severity = if_abap_behv_message=>severity-error
                                      textid   = zcx_travel_advance=>cost_center_invalid )
                                      %element-CostCenter = if_abap_behv=>mk-on
                                      ) TO reported-traveladvancerequest.
        ELSEIF ls_valid_cc-is_blocked = abap_true.
          APPEND VALUE #( %tky = ls_advance-%tky ) TO failed-traveladvancerequest.
          APPEND VALUE #( %tky = ls_advance-%tky
                          %msg = new_message_with_text(
                                           severity = if_abap_behv_message=>severity-error
                                           text     = '| Cost center { ls_advance-CostCenter } is blocked for posting. |' )
                                           %element-Costcenter = if_abap_behv=>mk-on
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

  " Bulk SELECT executed unconditionally outside of IF
  " using COND / VALUE to handle the empty advances safely without IF-gatting
  SELECT cost_center, company_code
    FROM ztadv_costctr
    FOR ALL ENTRIES IN @advances
    WHERE cost_center = @advances-CostCenter
      AND company_code = @advances-CompanyCode
      INTO TABLE @DATA(lt_valid_cost_center).

  " Process the results using efficient Internal table lookup
  LOOP AT advances INTO DATA(advance).
   " check directly using line_exists
    IF NOT line_exists( lt_valid_cost_center[ cost_center  = advance-CostCenter
                                              company_code = advance-CompanyCode  ]  ).
       APPEND VALUE #( %tky = advance-%tky ) TO failed-traveladvancerequest.
       APPEND VALUE #( %tky = advance-%tky
                       %msg = NEW zcx_travel_advance(
                                        severity = if_abap_behv_message=>severity-error
                                        textid   = zcx_travel_advance=>edit_not_allowed )
                                        ) TO reported-traveladvancerequest.
    ENDIF.
  ENDLOOP.

  ENDMETHOD.

ENDCLASS.
