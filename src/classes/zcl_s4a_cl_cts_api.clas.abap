*"* Central CTS call site for Task 3.
*"*
*"* Hard constraint from the exercise: use the modern OO CTS stack (CL_CTS_API family), not TR_* function modules.
*"* In several S/4 and embedded stacks the documented entry class is CL_CTS_API; in others you only see CL_CTS_TRANSPORT_FACTORY.
*"* Open SE24 on CL_CTS_API in *your* CAL image and replace the CREATE_TRANSPORT_REQUEST delegation below with the
*"* static/instance method your release exposes — keep this class as the single gateway so the behavior pool stays clean.
CLASS zcl_s4a_cl_cts_api DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    "! Unreleased / modifiable request only — no release API is invoked anywhere in this repository.
    CLASS-METHODS create_unreleased_draft
      IMPORTING
        iv_line  TYPE string
        iv_owner TYPE syuname DEFAULT sy-uname
      RETURNING
        VALUE(rv_trkorr) TYPE trkorr
      RAISING
        cx_cts_transport_request .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_s4a_cl_cts_api IMPLEMENTATION.

  METHOD create_unreleased_draft.
    DATA(lv_line) = CONV char60( substring( val = iv_line len = 60 ) ).

    DATA(lt_desc) = VALUE if_cts_transport_request=>ty_description(
                        ( langu = sy-langu lfd = 1 line = lv_line ) ).

    DATA(ls_type) = VALUE if_cts_transport_request=>ty_request_type( trfunction = 'W' ).

    " Placeholder for CL_CTS_API=>… (verify signature via SE24). Factory call shown because it is OSS-documented.
    DATA(lo_req) = cl_cts_transport_factory=>create_transport_request(
                        description = lt_desc
                        owner         = iv_owner
                        type          = ls_type ).

    rv_trkorr = CONV trkorr( lo_req->if_cts_transport_entity~get_id( ) ).
  ENDMETHOD.

ENDCLASS.
