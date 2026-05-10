*"* Root persistence for RAP entity Z_S4A_ConfigChange (idempotency + state)
@EndUserText.label : 'S4A config change root'
define table z_s4a_config_root {
  key client            : mandt not null;
  key change_id         : char40 not null;
  short_description     : char60 not null;
  requesting_user       : syuname not null;
  approver_user         : syuname not null;
  payload_hash          : char64 not null;
  transport_no          : trkorr;
  last_changed_at       : timestampl not null;
  local_last_changed_at : timestampl not null;
}
