*"* use this source file for your ABAP unit test classes

"! Unit tests mirroring ZCL_BP_Z6789_I_PROC business rules (Harmless / Short).
CLASS ltcl_proc_req DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
* --- Validations ---
    METHODS test_title_material_req FOR TESTING.
    METHODS test_amount_positive FOR TESTING.
    METHODS test_reject_reason FOR TESTING.
    METHODS test_quantity_positive FOR TESTING.
    METHODS test_currency_required FOR TESTING.
    METHODS test_company_required FOR TESTING.
    METHODS test_cost_center_required FOR TESTING.

* --- Instance authorization ---
    METHODS test_approve_auth FOR TESTING.
    METHODS test_reject_auth FOR TESTING.
    METHODS test_complete_auth FOR TESTING.
    METHODS test_update_auth FOR TESTING.
    METHODS test_delete_auth FOR TESTING.

* --- Determinations / Action field rules ---
    METHODS test_default_status_open FOR TESTING.
    METHODS test_biz_defaults FOR TESTING.
    METHODS test_req_id_format FOR TESTING.
    METHODS test_set_approver_rule FOR TESTING.
    METHODS test_approve_sets_status FOR TESTING.
    METHODS test_reject_sets_status FOR TESTING.
    METHODS test_complete_sets_status FOR TESTING.

    METHODS is_title_material_ok
      IMPORTING iv_title     TYPE csequence
                iv_material  TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_amount_ok
      IMPORTING iv_amount    TYPE p
                iv_status    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_reject_reason_ok
      IMPORTING iv_status    TYPE csequence
                iv_reason    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_quantity_ok
      IMPORTING iv_quantity  TYPE p
                iv_status    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_currency_ok
      IMPORTING iv_currency  TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_company_ok
      IMPORTING iv_company   TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_cost_ctr_ok
      IMPORTING iv_cost_ctr  TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_approve_allowed
      IMPORTING iv_status    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_reject_allowed
      IMPORTING iv_status    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_complete_allowed
      IMPORTING iv_status    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_update_allowed
      IMPORTING iv_status    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS is_delete_allowed
      IMPORTING iv_status    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS default_status_if_empty
      IMPORTING iv_status       TYPE csequence
      RETURNING VALUE(rv_status) TYPE string.

    METHODS default_quantity_if_empty
      IMPORTING iv_quantity     TYPE i
      RETURNING VALUE(rv_qty)   TYPE i.

    METHODS default_unit_if_empty
      IMPORTING iv_unit         TYPE csequence
      RETURNING VALUE(rv_unit)  TYPE string.

    METHODS default_currency_if_empty
      IMPORTING iv_currency     TYPE csequence
      RETURNING VALUE(rv_curr)  TYPE string.

    METHODS next_req_id
      IMPORTING iv_max_req_id   TYPE csequence
      RETURNING VALUE(rv_req_id) TYPE string.

    METHODS is_valid_req_id_format
      IMPORTING iv_req_id    TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS should_fill_approver
      IMPORTING iv_status    TYPE csequence
                iv_approver  TYPE csequence
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS action_result_status
      IMPORTING iv_action       TYPE csequence
      RETURNING VALUE(rv_status) TYPE string.

ENDCLASS.

CLASS ltcl_proc_req IMPLEMENTATION.

  METHOD is_title_material_ok.
    rv_ok = xsdbool( iv_title IS NOT INITIAL AND iv_material IS NOT INITIAL ).
  ENDMETHOD.

  METHOD is_amount_ok.
    IF iv_status = 'OPEN'.
      rv_ok = abap_true.
    ELSE.
      rv_ok = xsdbool( iv_amount > 0 ).
    ENDIF.
  ENDMETHOD.

  METHOD is_reject_reason_ok.
    IF iv_status = 'REJECTED'.
      rv_ok = xsdbool( iv_reason IS NOT INITIAL ).
    ELSE.
      rv_ok = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD is_quantity_ok.
    IF iv_status = 'OPEN'.
      rv_ok = abap_true.
    ELSE.
      rv_ok = xsdbool( iv_quantity > 0 ).
    ENDIF.
  ENDMETHOD.

  METHOD is_currency_ok.
    rv_ok = xsdbool( iv_currency IS NOT INITIAL ).
  ENDMETHOD.

  METHOD is_company_ok.
    rv_ok = xsdbool( iv_company IS NOT INITIAL ).
  ENDMETHOD.

  METHOD is_cost_ctr_ok.
    rv_ok = xsdbool( iv_cost_ctr IS NOT INITIAL ).
  ENDMETHOD.

  METHOD is_approve_allowed.
    rv_ok = xsdbool( iv_status = 'OPEN' OR iv_status = 'PENDING' ).
  ENDMETHOD.

  METHOD is_reject_allowed.
    rv_ok = xsdbool( iv_status = 'OPEN' OR iv_status = 'PENDING' ).
  ENDMETHOD.

  METHOD is_complete_allowed.
    rv_ok = xsdbool( iv_status = 'APPROVED' OR iv_status = 'IN_PROCESS' ).
  ENDMETHOD.

  METHOD is_update_allowed.
    rv_ok = xsdbool( iv_status <> 'COMPLETED' AND iv_status <> 'REJECTED' ).
  ENDMETHOD.

  METHOD is_delete_allowed.
    rv_ok = xsdbool( iv_status = 'OPEN' ).
  ENDMETHOD.

  METHOD default_status_if_empty.
    IF iv_status IS INITIAL.
      rv_status = 'OPEN'.
    ELSE.
      rv_status = iv_status.
    ENDIF.
  ENDMETHOD.

  METHOD default_quantity_if_empty.
    IF iv_quantity IS INITIAL OR iv_quantity <= 0.
      rv_qty = 1.
    ELSE.
      rv_qty = iv_quantity.
    ENDIF.
  ENDMETHOD.

  METHOD default_unit_if_empty.
    IF iv_unit IS INITIAL.
      rv_unit = 'EA'.
    ELSE.
      rv_unit = iv_unit.
    ENDIF.
  ENDMETHOD.

  METHOD default_currency_if_empty.
    IF iv_currency IS INITIAL.
      rv_curr = 'EUR'.
    ELSE.
      rv_curr = iv_currency.
    ENDIF.
  ENDMETHOD.

  METHOD next_req_id.
    DATA lv_n TYPE n LENGTH 8.
    IF iv_max_req_id IS INITIAL.
      lv_n = 0.
    ELSEIF iv_max_req_id(2) = 'PR'.
      lv_n = iv_max_req_id+2(8).
    ELSE.
      lv_n = 0.
    ENDIF.
    lv_n = lv_n + 1.
    rv_req_id = |PR{ lv_n }|.
  ENDMETHOD.

  METHOD is_valid_req_id_format.
    DATA lv_len TYPE i.
    lv_len = strlen( iv_req_id ).
    rv_ok = xsdbool( lv_len = 10 AND iv_req_id(2) = 'PR' ).
  ENDMETHOD.

  METHOD should_fill_approver.
    rv_ok = xsdbool( iv_status = 'APPROVED' AND iv_approver IS INITIAL ).
  ENDMETHOD.

  METHOD action_result_status.
    CASE iv_action.
      WHEN 'Approve'.
        rv_status = 'APPROVED'.
      WHEN 'Reject'.
        rv_status = 'REJECTED'.
      WHEN 'Complete'.
        rv_status = 'COMPLETED'.
      WHEN OTHERS.
        CLEAR rv_status.
    ENDCASE.
  ENDMETHOD.

  METHOD test_title_material_req.
    cl_abap_unit_assert=>assert_false(
      act = is_title_material_ok( iv_title = '' iv_material = 'Laptop' )
      msg = 'Empty title must fail validation' ).

    cl_abap_unit_assert=>assert_false(
      act = is_title_material_ok( iv_title = 'Buy PC' iv_material = '' )
      msg = 'Empty material text must fail validation' ).

    cl_abap_unit_assert=>assert_true(
      act = is_title_material_ok( iv_title = 'Buy PC' iv_material = 'Laptop' )
      msg = 'Title and material filled must pass' ).
  ENDMETHOD.

  METHOD test_amount_positive.
    cl_abap_unit_assert=>assert_true(
      act = is_amount_ok( iv_amount = 0 iv_status = 'OPEN' )
      msg = 'OPEN may allow zero amount' ).

    cl_abap_unit_assert=>assert_false(
      act = is_amount_ok( iv_amount = 0 iv_status = 'PENDING' )
      msg = 'Non-OPEN with amount 0 must fail' ).

    cl_abap_unit_assert=>assert_true(
      act = is_amount_ok( iv_amount = '100.00' iv_status = 'PENDING' )
      msg = 'Positive amount must pass' ).
  ENDMETHOD.

  METHOD test_reject_reason.
    cl_abap_unit_assert=>assert_false(
      act = is_reject_reason_ok( iv_status = 'REJECTED' iv_reason = '' )
      msg = 'REJECTED without reason must fail' ).

    cl_abap_unit_assert=>assert_true(
      act = is_reject_reason_ok( iv_status = 'REJECTED' iv_reason = 'Too expensive' )
      msg = 'REJECTED with reason must pass' ).
  ENDMETHOD.

  METHOD test_quantity_positive.
    cl_abap_unit_assert=>assert_true(
      act = is_quantity_ok( iv_quantity = 0 iv_status = 'OPEN' )
      msg = 'OPEN may allow zero quantity' ).

    cl_abap_unit_assert=>assert_false(
      act = is_quantity_ok( iv_quantity = 0 iv_status = 'PENDING' )
      msg = 'Non-OPEN with quantity 0 must fail' ).

    cl_abap_unit_assert=>assert_true(
      act = is_quantity_ok( iv_quantity = 1 iv_status = 'PENDING' )
      msg = 'Positive quantity must pass' ).
  ENDMETHOD.

  METHOD test_currency_required.
    cl_abap_unit_assert=>assert_false(
      act = is_currency_ok( iv_currency = '' )
      msg = 'Empty currency must fail' ).

    cl_abap_unit_assert=>assert_true(
      act = is_currency_ok( iv_currency = 'EUR' )
      msg = 'Currency filled must pass' ).
  ENDMETHOD.

  METHOD test_company_required.
    cl_abap_unit_assert=>assert_false(
      act = is_company_ok( iv_company = '' )
      msg = 'Empty company code must fail' ).

    cl_abap_unit_assert=>assert_true(
      act = is_company_ok( iv_company = '1000' )
      msg = 'Company code filled must pass' ).
  ENDMETHOD.

  METHOD test_cost_center_required.
    cl_abap_unit_assert=>assert_false(
      act = is_cost_ctr_ok( iv_cost_ctr = '' )
      msg = 'Empty cost center must fail' ).

    cl_abap_unit_assert=>assert_true(
      act = is_cost_ctr_ok( iv_cost_ctr = 'CC1000' )
      msg = 'Cost center filled must pass' ).
  ENDMETHOD.

  METHOD test_approve_auth.
    cl_abap_unit_assert=>assert_true(
      act = is_approve_allowed( iv_status = 'OPEN' )
      msg = 'Approve allowed in OPEN' ).

    cl_abap_unit_assert=>assert_true(
      act = is_approve_allowed( iv_status = 'PENDING' )
      msg = 'Approve allowed in PENDING' ).

    cl_abap_unit_assert=>assert_false(
      act = is_approve_allowed( iv_status = 'COMPLETED' )
      msg = 'Approve not allowed in COMPLETED' ).

    cl_abap_unit_assert=>assert_false(
      act = is_approve_allowed( iv_status = 'REJECTED' )
      msg = 'Approve not allowed in REJECTED' ).
  ENDMETHOD.

  METHOD test_reject_auth.
    cl_abap_unit_assert=>assert_true(
      act = is_reject_allowed( iv_status = 'OPEN' )
      msg = 'Reject allowed in OPEN' ).

    cl_abap_unit_assert=>assert_true(
      act = is_reject_allowed( iv_status = 'PENDING' )
      msg = 'Reject allowed in PENDING' ).

    cl_abap_unit_assert=>assert_false(
      act = is_reject_allowed( iv_status = 'APPROVED' )
      msg = 'Reject not allowed in APPROVED' ).

    cl_abap_unit_assert=>assert_false(
      act = is_reject_allowed( iv_status = 'COMPLETED' )
      msg = 'Reject not allowed in COMPLETED' ).
  ENDMETHOD.

  METHOD test_complete_auth.
    cl_abap_unit_assert=>assert_true(
      act = is_complete_allowed( iv_status = 'APPROVED' )
      msg = 'Complete allowed in APPROVED' ).

    cl_abap_unit_assert=>assert_true(
      act = is_complete_allowed( iv_status = 'IN_PROCESS' )
      msg = 'Complete allowed in IN_PROCESS' ).

    cl_abap_unit_assert=>assert_false(
      act = is_complete_allowed( iv_status = 'OPEN' )
      msg = 'Complete not allowed in OPEN' ).

    cl_abap_unit_assert=>assert_false(
      act = is_complete_allowed( iv_status = 'REJECTED' )
      msg = 'Complete not allowed in REJECTED' ).
  ENDMETHOD.

  METHOD test_update_auth.
    cl_abap_unit_assert=>assert_true(
      act = is_update_allowed( iv_status = 'OPEN' )
      msg = 'Update allowed in OPEN' ).

    cl_abap_unit_assert=>assert_true(
      act = is_update_allowed( iv_status = 'APPROVED' )
      msg = 'Update allowed in APPROVED' ).

    cl_abap_unit_assert=>assert_false(
      act = is_update_allowed( iv_status = 'COMPLETED' )
      msg = 'Update not allowed in COMPLETED' ).

    cl_abap_unit_assert=>assert_false(
      act = is_update_allowed( iv_status = 'REJECTED' )
      msg = 'Update not allowed in REJECTED' ).
  ENDMETHOD.

  METHOD test_delete_auth.
    cl_abap_unit_assert=>assert_true(
      act = is_delete_allowed( iv_status = 'OPEN' )
      msg = 'Delete allowed in OPEN' ).

    cl_abap_unit_assert=>assert_false(
      act = is_delete_allowed( iv_status = 'PENDING' )
      msg = 'Delete not allowed in PENDING' ).

    cl_abap_unit_assert=>assert_false(
      act = is_delete_allowed( iv_status = 'APPROVED' )
      msg = 'Delete not allowed in APPROVED' ).
  ENDMETHOD.

  METHOD test_default_status_open.
    cl_abap_unit_assert=>assert_equals(
      exp = 'OPEN'
      act = default_status_if_empty( iv_status = '' )
      msg = 'Empty status must default to OPEN' ).

    cl_abap_unit_assert=>assert_equals(
      exp = 'PENDING'
      act = default_status_if_empty( iv_status = 'PENDING' )
      msg = 'Existing status must be kept' ).
  ENDMETHOD.

  METHOD test_biz_defaults.
    cl_abap_unit_assert=>assert_equals(
      exp = 1
      act = default_quantity_if_empty( iv_quantity = 0 )
      msg = 'Empty/zero quantity must default to 1' ).

    cl_abap_unit_assert=>assert_equals(
      exp = 'EA'
      act = default_unit_if_empty( iv_unit = '' )
      msg = 'Empty unit must default to EA' ).

    cl_abap_unit_assert=>assert_equals(
      exp = 'EUR'
      act = default_currency_if_empty( iv_currency = '' )
      msg = 'Empty currency must default to EUR' ).

    cl_abap_unit_assert=>assert_equals(
      exp = 'USD'
      act = default_currency_if_empty( iv_currency = 'USD' )
      msg = 'Existing currency must be kept' ).
  ENDMETHOD.

  METHOD test_req_id_format.
    DATA lv_id TYPE string.
    lv_id = next_req_id( iv_max_req_id = '' ).
    cl_abap_unit_assert=>assert_equals(
      exp = 'PR00000001'
      act = lv_id
      msg = 'First Request ID must be PR00000001' ).

    lv_id = next_req_id( iv_max_req_id = 'PR00000005' ).
    cl_abap_unit_assert=>assert_equals(
      exp = 'PR00000006'
      act = lv_id
      msg = 'Next Request ID after PR00000005 must be PR00000006' ).

    cl_abap_unit_assert=>assert_true(
      act = is_valid_req_id_format( iv_req_id = 'PR00000006' )
      msg = 'PR######## format must be valid' ).

    cl_abap_unit_assert=>assert_false(
      act = is_valid_req_id_format( iv_req_id = 'PR-1' )
      msg = 'Short/non-padded ID must be invalid' ).
  ENDMETHOD.

  METHOD test_set_approver_rule.
    cl_abap_unit_assert=>assert_true(
      act = should_fill_approver( iv_status = 'APPROVED' iv_approver = '' )
      msg = 'APPROVED with empty approver must fill' ).

    cl_abap_unit_assert=>assert_false(
      act = should_fill_approver( iv_status = 'APPROVED' iv_approver = 'USER1' )
      msg = 'APPROVED with existing approver must not refill' ).

    cl_abap_unit_assert=>assert_false(
      act = should_fill_approver( iv_status = 'OPEN' iv_approver = '' )
      msg = 'OPEN must not fill approver' ).
  ENDMETHOD.

  METHOD test_approve_sets_status.
    cl_abap_unit_assert=>assert_equals(
      exp = 'APPROVED'
      act = action_result_status( iv_action = 'Approve' )
      msg = 'Approve must set APPROVED' ).
  ENDMETHOD.

  METHOD test_reject_sets_status.
    cl_abap_unit_assert=>assert_equals(
      exp = 'REJECTED'
      act = action_result_status( iv_action = 'Reject' )
      msg = 'Reject must set REJECTED' ).
  ENDMETHOD.

  METHOD test_complete_sets_status.
    cl_abap_unit_assert=>assert_equals(
      exp = 'COMPLETED'
      act = action_result_status( iv_action = 'Complete' )
      msg = 'Complete must set COMPLETED' ).
  ENDMETHOD.

ENDCLASS.


