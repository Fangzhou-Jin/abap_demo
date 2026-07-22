@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Procurement Request Projection'
@Metadata.allowExtensions: true
define root view entity Z6789_C_PROC_REQ
  provider contract transactional_query
  as projection on Z6789_I_PROC_REQ
{
  key req_uuid,
      @EndUserText.label: 'Request ID'
      req_id,
      @EndUserText.label: 'Title'
      title,
      @EndUserText.label: 'Material / Service'
      material_text,
      @EndUserText.label: 'Quantity'
      quantity,
      @EndUserText.label: 'Unit'
      // Optional Unit VH: add only if Z6789_I_UnitVH is active
      unit,
      @EndUserText.label: 'Estimated Amount'
      @Semantics.amount.currencyCode: 'currency'
      est_amount,
      @EndUserText.label: 'Currency'
      @Consumption.valueHelpDefinition: [ {
        entity: { name: 'Z6789_I_CurrencyVH', element: 'Currency' }
      } ]
      currency,
      @EndUserText.label: 'Company Code'
      @Consumption.valueHelpDefinition: [ {
        entity: { name: 'Z6789_I_CompanyVH', element: 'CompanyCode' }
      } ]
      company_code,
      @EndUserText.label: 'Cost Center'
      cost_center,
      @EndUserText.label: 'Requester'
      requester,
      @EndUserText.label: 'Approver'
      approver,
      @EndUserText.label: 'Status'
      @Consumption.valueHelpDefinition: [ {
        entity: { name: 'Z6789_I_StatusVH', element: 'Status' }
      } ]
      status,
      @EndUserText.label: 'Reject Reason'
      reject_reason,
      created_at,
      changed_at,
      approved_at,
      completed_at
}
