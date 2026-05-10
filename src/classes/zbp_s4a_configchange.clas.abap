CLASS lhc_configchange DEFINITION INHERITING FROM cl_abap_behavior_validation FINAL.

  PRIVATE SECTION.
    METHODS validatefoureyes
      FOR VALIDATE ON ACTION requesttransport
      IMPORTING keys FOR ConfigChange~requesttransport .

ENDCLASS.



CLASS lhc_configchange IMPLEMENTATION.

  METHOD validatefoureyes.
    READ ENTITIES OF Z_S4A_ConfigChange IN LOCAL MODE
      ENTITY ConfigChange
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_ent)
      FAILED DATA(f_read).

    IF f_read IS NOT INITIAL.
      APPEND LINES OF f_read-configchange TO failed-configchange.
      RETURN.
    ENDIF.

    LOOP AT lt_ent INTO DATA(ls_ent).
      IF zcl_s4a_configchange_val=>four_eyes_violation(
           iv_requesting = ls_ent-requesting_user
           iv_approver   = ls_ent-approver_user ) = abap_true.

        APPEND VALUE #( %tky = ls_ent-%tky ) TO failed-configchange.

        APPEND VALUE #(
          %tky = ls_ent-%tky
          %msg = cl_abap_behv_message=>create_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = |Four-eyes: requesting user and approver must differ| )
        ) TO reported-configchange.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.



CLASS zbp_s4a_configchange DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC
  INHERITING FROM cl_abap_behavior_handler .

  PRIVATE SECTION.

    METHODS requesttransport FOR MODIFY
      IMPORTING keys FOR ACTION ConfigChange~requesttransport RESULT result .

ENDCLASS.



CLASS zbp_s4a_configchange IMPLEMENTATION.

  METHOD requesttransport.
    CLEAR failed.
    CLEAR reported.

    READ ENTITIES OF Z_S4A_ConfigChange IN LOCAL MODE
      ENTITY ConfigChange
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_ent)
      FAILED DATA(f_read).

    IF f_read IS NOT INITIAL.
      APPEND LINES OF f_read-configchange TO failed-configchange.
      RETURN.
    ENDIF.

    LOOP AT lt_ent INTO DATA(ls_ent).
      TRY.
          DATA(ls_db) = VALUE z_s4a_config_root( ).
          zcl_s4a_transport_lock=>lock_and_read(
            EXPORTING
              iv_change_id = ls_ent-change_id
            IMPORTING
              es_row       = ls_db ).

          IF ls_db-transport_no IS NOT INITIAL.
            CONTINUE.
          ENDIF.

          DATA(lv_desc) = |S4A ({ ls_ent-change_id }) - { ls_db-short_description }|.

          DATA(lv_tr) = zcl_s4a_cl_cts_api=>create_unreleased_draft(
              iv_line  = lv_desc
              iv_owner = ls_db-requesting_user ).

          GET TIME STAMP FIELD DATA(lv_ts).

          MODIFY ENTITIES OF Z_S4A_ConfigChange IN LOCAL MODE
            ENTITY ConfigChange
              UPDATE FIELDS ( transport_no last_changed_at local_last_changed_at )
                WITH VALUE #( ( %tky               = ls_ent-%tky
                                 transport_no       = lv_tr
                                 last_changed_at    = lv_ts
                                 local_last_changed_at = lv_ts ) )
            FAILED DATA(f_upd)
            REPORTED DATA(r_upd).

          IF f_upd IS NOT INITIAL.
            APPEND LINES OF f_upd-configchange TO failed-configchange.
            APPEND LINES OF r_upd-configchange TO reported-configchange.
          ENDIF.

        CATCH cx_cts_transport_request INTO DATA(lx_cts).
          APPEND VALUE #( %tky = ls_ent-%tky ) TO failed-configchange.
          APPEND VALUE #(
            %tky = ls_ent-%tky
            %msg = cl_abap_behv_message=>create_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = lx_cts->get_text( ) )
          ) TO reported-configchange.
        CATCH zcx_s4a_transport_gov INTO DATA(lx_lock).
          APPEND VALUE #( %tky = ls_ent-%tky ) TO failed-configchange.
          APPEND VALUE #(
            %tky = ls_ent-%tky
            %msg = cl_abap_behv_message=>create_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = lx_lock->get_text( ) )
          ) TO reported-configchange.
      ENDTRY.
    ENDLOOP.

    READ ENTITIES OF Z_S4A_ConfigChange IN LOCAL MODE
      ENTITY ConfigChange
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT result
      FAILED DATA(f_res).

    IF f_res IS NOT INITIAL.
      APPEND LINES OF f_res-configchange TO failed-configchange.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
