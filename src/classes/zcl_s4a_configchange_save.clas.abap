CLASS zcl_s4a_configchange_save DEFINITION
  PUBLIC
  INHERITING FROM cl_abap_behavior_saver
  FINAL
  CREATE PUBLIC .

  PROTECTED SECTION.
    METHODS save_modified REDEFINITION .
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_s4a_configchange_save IMPLEMENTATION.

  METHOD save_modified.
    LOOP AT update-configchange INTO DATA(ls_u).
      IF ls_u-%control-transport_no <> if_abap_behv=>mk-on.
        CONTINUE.
      ENDIF.
      IF ls_u-transport_no IS INITIAL.
        CONTINUE.
      ENDIF.

      GET TIME STAMP FIELD DATA(lv_ts).

      INSERT z_s4a_audit_log FROM @(
        VALUE #(
          client            = sy-mandt
          audit_uuid        = cl_system_uuid=>create_uuid_x16_static( )
          change_id         = ls_u-change_id
          transport_no      = ls_u-transport_no
          requesting_user   = ls_u-requesting_user
          approver_user     = ls_u-approver_user
          created_at        = lv_ts
          payload_hash      = ls_u-payload_hash ) ).
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE zcx_s4a_transport_gov.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
