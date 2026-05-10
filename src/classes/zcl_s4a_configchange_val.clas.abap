*"* Four-eyes rule lives here — the behavior pool validation handler only delegates (per task: not inside the action handler).
CLASS zcl_s4a_configchange_val DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS four_eyes_violation
      IMPORTING
        !iv_requesting TYPE syuname
        !iv_approver   TYPE syuname
      RETURNING
        VALUE(rv_violation) TYPE abap_bool .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_s4a_configchange_val IMPLEMENTATION.

  METHOD four_eyes_violation.
    rv_violation = xsdbool(
      iv_requesting IS NOT INITIAL AND
      iv_requesting = iv_approver ).
  ENDMETHOD.

ENDCLASS.
