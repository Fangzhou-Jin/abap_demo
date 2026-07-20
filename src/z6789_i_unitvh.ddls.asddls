@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Unit of Measure Value Help'
@Search.searchable: true
define view entity Z6789_I_UnitVH
  as select from I_UnitOfMeasure
{
  @Search.defaultSearchElement: true
  @EndUserText.label: 'Unit'
  key UnitOfMeasure as Unit
}
