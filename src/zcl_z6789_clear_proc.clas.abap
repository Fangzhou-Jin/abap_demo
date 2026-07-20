
CLASS zcl_z6789_clear_proc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_z6789_clear_proc IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    DATA lt_req TYPE STANDARD TABLE OF z6789_proc_req WITH EMPTY KEY.
    DATA lv_user TYPE syuname.
    DATA lv_now TYPE utclong.
    DATA lv_uuid TYPE sysuuid_x16.
    DATA lv_active TYPE i.
    DATA lv_draft TYPE i.

    " --- 1) Clear ---
    SELECT COUNT( * ) FROM z6789_proc_req INTO @lv_active.
    SELECT COUNT( * ) FROM z6789_proc_d INTO @lv_draft.
    out->write( |Before clear: active={ lv_active }, draft={ lv_draft }| ).

    DELETE FROM z6789_proc_req.
    out->write( |Deleted Z6789_PROC_REQ: { sy-dbcnt }| ).

    DELETE FROM z6789_proc_d.
    out->write( |Deleted Z6789_PROC_D: { sy-dbcnt }| ).

    " --- 2) Ensure company codes for VH ---
    SELECT COUNT( * ) FROM z6789_co_code INTO @DATA(lv_co).
    IF lv_co = 0.
      INSERT z6789_co_code FROM TABLE @(
        VALUE #(
          ( company_code = '1000' company_name = 'Demo Company DE' )
          ( company_code = '2000' company_name = 'Demo Company US' )
          ( company_code = '3000' company_name = 'Demo Company CN' )
        )
      ).
      out->write( |Seeded Z6789_CO_CODE: { sy-dbcnt }| ).
    ENDIF.

    " --- 3) Insert demo requests ---
    lv_user = cl_abap_context_info=>get_user_technical_name( ).
    lv_now  = utclong_current( ).

    TRY.
        lv_uuid = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        out->write( 'UUID generation failed' ).
        RETURN.
    ENDTRY.
    APPEND VALUE #(
      req_uuid = lv_uuid req_id = 'PR00000001'
      title = 'Office Laptops' material_text = 'Notebook 14 inch'
      quantity = 5 unit = 'EA' est_amount = '4500.00' currency = 'EUR'
      company_code = '1000' cost_center = 'CC1000'
      requester = lv_user status = 'OPEN'
      created_at = lv_now changed_at = lv_now
    ) TO lt_req.

    TRY.
        lv_uuid = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        out->write( 'UUID generation failed' ).
        RETURN.
    ENDTRY.
    APPEND VALUE #(
      req_uuid = lv_uuid req_id = 'PR00000002'
      title = 'Meeting Room Screen' material_text = '55 inch Display'
      quantity = 2 unit = 'EA' est_amount = '1800.00' currency = 'EUR'
      company_code = '1000' cost_center = 'CC2000'
      requester = lv_user status = 'PENDING'
      created_at = lv_now changed_at = lv_now
    ) TO lt_req.

    TRY.
        lv_uuid = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        out->write( 'UUID generation failed' ).
        RETURN.
    ENDTRY.
    APPEND VALUE #(
      req_uuid = lv_uuid req_id = 'PR00000003'
      title = 'Office Chairs' material_text = 'Ergonomic Chair'
      quantity = 10 unit = 'EA' est_amount = '3200.00' currency = 'USD'
      company_code = '2000' cost_center = 'CC3000'
      requester = lv_user approver = lv_user status = 'APPROVED'
      created_at = lv_now changed_at = lv_now approved_at = lv_now
    ) TO lt_req.

    TRY.
        lv_uuid = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        out->write( 'UUID generation failed' ).
        RETURN.
    ENDTRY.
    APPEND VALUE #(
      req_uuid = lv_uuid req_id = 'PR00000004'
      title = 'Printer Toner' material_text = 'Toner Cartridge Set'
      quantity = 20 unit = 'EA' est_amount = '600.00' currency = 'CNY'
      company_code = '3000' cost_center = 'CC4000'
      requester = lv_user status = 'REJECTED'
      reject_reason = 'Budget exceeded'
      created_at = lv_now changed_at = lv_now
    ) TO lt_req.

    TRY.
        lv_uuid = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        out->write( 'UUID generation failed' ).
        RETURN.
    ENDTRY.
    APPEND VALUE #(
      req_uuid = lv_uuid req_id = 'PR00000005'
      title = 'Whiteboard Kits' material_text = 'Magnetic Whiteboard'
      quantity = 3 unit = 'EA' est_amount = '450.00' currency = 'EUR'
      company_code = '1000' cost_center = 'CC1000'
      requester = lv_user approver = lv_user status = 'COMPLETED'
      created_at = lv_now changed_at = lv_now
      approved_at = lv_now completed_at = lv_now
    ) TO lt_req.

    INSERT z6789_proc_req FROM TABLE @lt_req.
    COMMIT WORK.

    out->write( |Inserted demo requests: { sy-dbcnt }| ).
    out->write( 'Statuses: OPEN / PENDING / APPROVED / REJECTED / COMPLETED' ).
    out->write( 'Refresh Fiori Preview → Go' ).

  ENDMETHOD.

ENDCLASS.


