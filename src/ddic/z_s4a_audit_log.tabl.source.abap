*"* USE AT OWN RISK — import via ADT / abapGit as transparent table Z_S4A_AUDIT_LOG
*"* Key: client + audit_uuid (one row per successful action invocation that persisted)
@EndUserText.label : 'S4A transport governance audit'
define table z_s4a_audit_log {
  key client            : mandt not null;
  key audit_uuid        : sysuuid_x16 not null;
  change_id             : char40 not null;
  transport_no          : trkorr not null;
  requesting_user       : syuname not null;
  approver_user         : syuname not null;
  created_at            : timestampl not null;
  payload_hash          : char64 not null;
}
