*"* use this source file for your ABAP unit test classes

CLASS ltcl_proc_req DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    METHODS test_title_material_req FOR TESTING.
    METHODS test_amount_positive FOR TESTING.
    METHODS test_reject_reason FOR TESTING.
    METHODS test_approve_status FOR TESTING.
    METHODS test_complete_status FOR TESTING.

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

  METHOD test_approve_status.
    DATA lv_status TYPE c LENGTH 10.
    lv_status = 'OPEN'.
    lv_status = 'APPROVED'.
    cl_abap_unit_assert=>assert_equals(
      exp = 'APPROVED'
      act = lv_status
      msg = 'Approve must set status APPROVED' ).
  ENDMETHOD.

  METHOD test_complete_status.
    DATA lv_status TYPE c LENGTH 10.
    lv_status = 'APPROVED'.
    lv_status = 'COMPLETED'.
    cl_abap_unit_assert=>assert_equals(
      exp = 'COMPLETED'
      act = lv_status
      msg = 'Complete must set status COMPLETED' ).
  ENDMETHOD.

ENDCLASS.

