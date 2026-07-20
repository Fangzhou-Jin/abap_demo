@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Internal Procurement Request'
define root view entity Z6789_I_PROC_REQ
  as select from z6789_proc_req as _Req
{
  key req_uuid,
      req_id,
      title,
      material_text,
      quantity,
      unit,
      est_amount,
      currency,
      company_code,
      cost_center,
      requester,
      approver,
      status,
      reject_reason,
      created_at,
      changed_at,
      approved_at,
      completed_at
}
