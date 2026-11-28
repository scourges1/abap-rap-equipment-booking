@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Equipment booking - projection'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHK_C_Booking
  provider contract transactional_query
  as projection on ZHK_R_Booking
{
  key BookingUUID,
      @Search.defaultSearchElement: true
      BookingID,
      @Search.defaultSearchElement: true
      EquipmentName,
      EquipmentType,
      @Search.defaultSearchElement: true
      EmployeeName,
      DateFrom,
      DateTo,
      Status,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LocalLastChangedAt,
      LastChangedAt
}
