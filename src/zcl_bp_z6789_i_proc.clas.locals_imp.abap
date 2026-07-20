
CLASS lhc_ProcurementRequest DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ProcurementRequest
      RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ProcurementRequest RESULT result.

    METHODS Approve FOR MODIFY
      IMPORTING keys FOR ACTION ProcurementRequest~Approve RESULT result.

    METHODS Complete FOR MODIFY
      IMPORTING keys FOR ACTION ProcurementRequest~Complete RESULT result.

    METHODS Reject FOR MODIFY
      IMPORTING keys FOR ACTION ProcurementRequest~Reject RESULT result.

    METHODS SetDefaults FOR DETERMINE ON SAVE
      IMPORTING keys FOR ProcurementRequest~SetDefaults.

    METHODS SetBizDefaults FOR DETERMINE ON SAVE
      IMPORTING keys FOR ProcurementRequest~SetBizDefaults.

    METHODS ValidateTitle FOR VALIDATE ON SAVE
      IMPORTING keys FOR ProcurementRequest~ValidateTitle.

    METHODS ValidateAmount FOR VALIDATE ON SAVE
      IMPORTING keys FOR ProcurementRequest~ValidateAmount.

    METHODS ValidateReject FOR VALIDATE ON SAVE
      IMPORTING keys FOR ProcurementRequest~ValidateReject.

    METHODS ValidateCompany FOR VALIDATE ON SAVE
      IMPORTING keys FOR ProcurementRequest~ValidateCompany.

    METHODS ValidateCostCtr FOR VALIDATE ON SAVE
      IMPORTING keys FOR ProcurementRequest~ValidateCostCtr.

    METHODS ValidateQuantity FOR VALIDATE ON SAVE
      IMPORTING keys FOR ProcurementRequest~ValidateQuantity.

    METHODS ValidateCurrency FOR VALIDATE ON SAVE
      IMPORTING keys FOR ProcurementRequest~ValidateCurrency.

ENDCLASS.

CLASS lhc_ProcurementRequest IMPLEMENTATION.

  METHOD get_global_authorizations.
    result-%create          = if_abap_behv=>auth-allowed.
    result-%update          = if_abap_behv=>auth-allowed.
    result-%delete          = if_abap_behv=>auth-allowed.
    result-%action-Approve  = if_abap_behv=>auth-allowed.
    result-%action-Reject   = if_abap_behv=>auth-allowed.
    result-%action-Complete = if_abap_behv=>auth-allowed.
  ENDMETHOD.

  METHOD get_instance_authorizations.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_row LIKE LINE OF lt_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( status )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_row.
      APPEND VALUE #(
        %tky    = ls_row-%tky
        %update = COND #( WHEN ls_row-status = 'COMPLETED' OR ls_row-status = 'REJECTED'
                          THEN if_abap_behv=>auth-unauthorized
                          ELSE if_abap_behv=>auth-allowed )
        %delete = COND #( WHEN ls_row-status <> 'OPEN'
                          THEN if_abap_behv=>auth-unauthorized
                          ELSE if_abap_behv=>auth-allowed )
        %action-Approve = COND #( WHEN ls_row-status = 'OPEN' OR ls_row-status = 'PENDING'
                                  THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized )
        %action-Reject = COND #( WHEN ls_row-status = 'OPEN' OR ls_row-status = 'PENDING'
                                 THEN if_abap_behv=>auth-allowed
                                 ELSE if_abap_behv=>auth-unauthorized )
        %action-Complete = COND #( WHEN ls_row-status = 'APPROVED' OR ls_row-status = 'IN_PROCESS'
                                   THEN if_abap_behv=>auth-allowed
                                   ELSE if_abap_behv=>auth-unauthorized )
      ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD ValidateTitle.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_req LIKE LINE OF lt_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( title material_text )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_req.
      IF ls_req-title IS INITIAL.
        APPEND VALUE #( %tky = ls_req-%tky ) TO failed-procurementrequest.
        APPEND VALUE #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Title is required' )
                        %element-title = if_abap_behv=>mk-on )
          TO reported-procurementrequest.
      ENDIF.
      IF ls_req-material_text IS INITIAL.
        APPEND VALUE #( %tky = ls_req-%tky ) TO failed-procurementrequest.
        APPEND VALUE #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Material text is required' )
                        %element-material_text = if_abap_behv=>mk-on )
          TO reported-procurementrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD ValidateAmount.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_req LIKE LINE OF lt_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( est_amount status )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_req.
      IF ls_req-est_amount <= 0 AND ls_req-status <> 'OPEN'.
        APPEND VALUE #( %tky = ls_req-%tky ) TO failed-procurementrequest.
        APPEND VALUE #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Amount must be greater than zero' )
                        %element-est_amount = if_abap_behv=>mk-on )
          TO reported-procurementrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD ValidateReject.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_req LIKE LINE OF lt_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( status reject_reason )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_req.
      IF ls_req-status = 'REJECTED' AND ls_req-reject_reason IS INITIAL.
        APPEND VALUE #( %tky = ls_req-%tky ) TO failed-procurementrequest.
        APPEND VALUE #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Reject reason is required' )
                        %element-reject_reason = if_abap_behv=>mk-on )
          TO reported-procurementrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD ValidateCompany.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_req LIKE LINE OF lt_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( company_code )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_req.
* Required only; existence via VH Z6789_CO_CODE.
* No SELECT in validation (transactional contract / RAISE_SHORTDUMP).
      IF ls_req-company_code IS INITIAL.
        APPEND VALUE #( %tky = ls_req-%tky ) TO failed-procurementrequest.
        APPEND VALUE #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Company code is required' )
                        %element-company_code = if_abap_behv=>mk-on )
          TO reported-procurementrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD ValidateCostCtr.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_req LIKE LINE OF lt_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( cost_center )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_req.
      IF ls_req-cost_center IS INITIAL.
        APPEND VALUE #( %tky = ls_req-%tky ) TO failed-procurementrequest.
        APPEND VALUE #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Cost center is required' )
                        %element-cost_center = if_abap_behv=>mk-on )
          TO reported-procurementrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD ValidateQuantity.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_req LIKE LINE OF lt_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( quantity status )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_req.
      IF ls_req-quantity <= 0 AND ls_req-status <> 'OPEN'.
        APPEND VALUE #( %tky = ls_req-%tky ) TO failed-procurementrequest.
        APPEND VALUE #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Quantity must be greater than zero' )
                        %element-quantity = if_abap_behv=>mk-on )
          TO reported-procurementrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD ValidateCurrency.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_req LIKE LINE OF lt_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( currency )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_req.
* Required only; existence via VH I_Currency. No SELECT in validation.
      IF ls_req-currency IS INITIAL.
        APPEND VALUE #( %tky = ls_req-%tky ) TO failed-procurementrequest.
        APPEND VALUE #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Currency is required' )
                        %element-currency = if_abap_behv=>mk-on )
          TO reported-procurementrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD SetDefaults.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_row LIKE LINE OF lt_req.
    DATA lt_update TYPE TABLE FOR UPDATE z6789_i_proc_req.
    DATA lv_user TYPE syuname.
    DATA lv_tstmp TYPE utclong.

    lv_user  = cl_abap_context_info=>get_user_technical_name( ).
    lv_tstmp = utclong_current( ).

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( requester created_at changed_at status )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_row.
* Update only when empty to avoid determination re-entry.
      IF ls_row-requester IS INITIAL
      OR ls_row-created_at IS INITIAL
      OR ls_row-changed_at IS INITIAL
      OR ls_row-status IS INITIAL.
        APPEND VALUE #(
          %tky       = ls_row-%tky
          requester  = COND #( WHEN ls_row-requester IS INITIAL THEN lv_user ELSE ls_row-requester )
          created_at = COND #( WHEN ls_row-created_at IS INITIAL THEN lv_tstmp ELSE ls_row-created_at )
          changed_at = COND #( WHEN ls_row-changed_at IS INITIAL THEN lv_tstmp ELSE ls_row-changed_at )
          status     = COND #( WHEN ls_row-status IS INITIAL THEN 'OPEN' ELSE ls_row-status )
        ) TO lt_update.
      ENDIF.
    ENDLOOP.

    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF z6789_i_proc_req IN LOCAL MODE
        ENTITY ProcurementRequest
        UPDATE FIELDS ( requester created_at changed_at status )
        WITH lt_update.
    ENDIF.
  ENDMETHOD.

  METHOD SetBizDefaults.
    DATA lt_req TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_row LIKE LINE OF lt_req.
    DATA lt_update TYPE TABLE FOR UPDATE z6789_i_proc_req.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      FIELDS ( quantity unit currency )
      WITH CORRESPONDING #( keys )
      RESULT lt_req.

    LOOP AT lt_req INTO ls_row.
* Fill empty defaults only; avoid re-trigger loops.
      IF ls_row-quantity IS INITIAL OR ls_row-quantity <= 0
      OR ls_row-unit IS INITIAL
      OR ls_row-currency IS INITIAL.
        APPEND VALUE #(
          %tky     = ls_row-%tky
          quantity = COND #( WHEN ls_row-quantity IS INITIAL OR ls_row-quantity <= 0
                             THEN 1
                             ELSE ls_row-quantity )
          unit     = COND #( WHEN ls_row-unit IS INITIAL THEN 'EA' ELSE ls_row-unit )
          currency = COND #( WHEN ls_row-currency IS INITIAL THEN 'EUR' ELSE ls_row-currency )
        ) TO lt_update.
      ENDIF.
    ENDLOOP.

    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF z6789_i_proc_req IN LOCAL MODE
        ENTITY ProcurementRequest
        UPDATE FIELDS ( quantity unit currency )
        WITH lt_update.
    ENDIF.
  ENDMETHOD.

  METHOD Approve.
    DATA lt_update TYPE TABLE FOR UPDATE z6789_i_proc_req.
    DATA lt_result TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_key LIKE LINE OF keys.
    DATA lv_user TYPE syuname.
    DATA lv_tstmp TYPE utclong.

    lv_user  = cl_abap_context_info=>get_user_technical_name( ).
    lv_tstmp = utclong_current( ).

    LOOP AT keys INTO ls_key.
      APPEND VALUE #(
        %tky        = ls_key-%tky
        status      = 'APPROVED'
        approver    = lv_user
        approved_at = lv_tstmp
        changed_at  = lv_tstmp
      ) TO lt_update.
    ENDLOOP.

    MODIFY ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      UPDATE FIELDS ( status approver approved_at changed_at )
      WITH lt_update
      FAILED failed
      REPORTED reported.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT lt_result.

    result = CORRESPONDING #( lt_result ).
  ENDMETHOD.

  METHOD Reject.
    DATA lt_update TYPE TABLE FOR UPDATE z6789_i_proc_req.
    DATA lt_result TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_key LIKE LINE OF keys.
    DATA lv_tstmp TYPE utclong.

    lv_tstmp = utclong_current( ).

    LOOP AT keys INTO ls_key.
      APPEND VALUE #(
        %tky       = ls_key-%tky
        status     = 'REJECTED'
        changed_at = lv_tstmp
      ) TO lt_update.
    ENDLOOP.

    MODIFY ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      UPDATE FIELDS ( status changed_at )
      WITH lt_update
      FAILED failed
      REPORTED reported.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT lt_result.

    result = CORRESPONDING #( lt_result ).
  ENDMETHOD.

  METHOD Complete.
    DATA lt_update TYPE TABLE FOR UPDATE z6789_i_proc_req.
    DATA lt_result TYPE TABLE FOR READ RESULT z6789_i_proc_req.
    DATA ls_key LIKE LINE OF keys.
    DATA lv_tstmp TYPE utclong.

    lv_tstmp = utclong_current( ).

    LOOP AT keys INTO ls_key.
      APPEND VALUE #(
        %tky         = ls_key-%tky
        status       = 'COMPLETED'
        completed_at = lv_tstmp
        changed_at   = lv_tstmp
      ) TO lt_update.
    ENDLOOP.

    MODIFY ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      UPDATE FIELDS ( status completed_at changed_at )
      WITH lt_update
      FAILED failed
      REPORTED reported.

    READ ENTITIES OF z6789_i_proc_req IN LOCAL MODE
      ENTITY ProcurementRequest
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT lt_result.

    result = CORRESPONDING #( lt_result ).
  ENDMETHOD.

ENDCLASS.


