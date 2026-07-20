@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Currency Value Help'
@Search.searchable: true
define view entity Z6789_I_CurrencyVH
  as select from I_Currency
{
  @Search.defaultSearchElement: true
  @EndUserText.label: 'Currency'
  key Currency
}
