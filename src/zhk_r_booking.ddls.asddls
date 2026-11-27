@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Equipment booking'
define root view entity ZHK_R_Booking
  as select from zhk_booking
{
  key booking_uuid          as BookingUUID,
      booking_id            as BookingID,
      equipment_name        as EquipmentName,
      equipment_type        as EquipmentType,
      employee_name         as EmployeeName,
      date_from             as DateFrom,
      date_to               as DateTo,
      status                as Status,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt
}
