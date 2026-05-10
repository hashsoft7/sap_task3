@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'S4A Config Change (transport governance)'
define root view entity Z_S4A_ConfigChange
  as select from z_s4a_config_root
{
      key change_id,
      short_description,
      requesting_user,
      approver_user,
      payload_hash,
      transport_no,
      last_changed_at,
      local_last_changed_at
}
