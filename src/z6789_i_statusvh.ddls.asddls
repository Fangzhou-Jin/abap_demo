@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Procurement Status Value Help'
define view entity Z6789_I_StatusVH
  as select from z6789_status
{
  @EndUserText.label: 'Status'
  key status_code as Status,

  @EndUserText.label: 'Status Text'
      status_text as StatusText
}
