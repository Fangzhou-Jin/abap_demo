@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Company Code Value Help'
@Search.searchable: true
define view entity Z6789_I_CompanyVH
  as select from z6789_co_code
{
  @Search.defaultSearchElement: true
  @EndUserText.label: 'Company Code'
  key company_code as CompanyCode,

  @Search.defaultSearchElement: true
  @EndUserText.label: 'Company Name'
      company_name as CompanyName
}
