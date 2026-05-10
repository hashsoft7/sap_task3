CLASS zcl_s4a_transport_lock DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    "! One round-trip: pessimistic row lock + current transport + fields needed for CTS text / owner.
    CLASS-METHODS lock_and_read
      IMPORTING
        iv_change_id TYPE char40
      EXPORTING
        es_row       TYPE z_s4a_config_root
      RAISING
        zcx_s4a_transport_gov .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_s4a_transport_lock IMPLEMENTATION.

  METHOD lock_and_read.
    SELECT SINGLE FROM z_s4a_config_root
      FIELDS *
      WHERE client = @sy-mandt AND change_id = @iv_change_id
      FOR UPDATE
      INTO @es_row.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_s4a_transport_gov.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
