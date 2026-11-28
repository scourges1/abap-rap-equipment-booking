"! Executes the action returnEquipment on booking 00000001 using EML.
"! Run with F9 in ADT (console application).
CLASS zcl_hk_booking_return_demo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_hk_booking_return_demo IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    " 1. Find the booking
    SELECT SINGLE FROM zhk_r_booking
      FIELDS BookingUUID, Status
      WHERE BookingID = '00000001'
      INTO @DATA(booking).

    IF sy-subrc <> 0.
      out->write( 'Booking 00000001 not found. Run ZCL_HK_BOOKING_DEMO_DATA first.' ).
      RETURN.
    ENDIF.

    out->write( |Status before: { booking-Status }| ).

    " 2. Execute the action
    MODIFY ENTITIES OF zhk_r_booking
      ENTITY Booking
        EXECUTE returnEquipment FROM VALUE #( ( BookingUUID = booking-BookingUUID ) )
      FAILED DATA(failed).

    IF failed IS NOT INITIAL.
      out->write( 'Action failed.' ).
      RETURN.
    ENDIF.

    " 3. Save
    COMMIT ENTITIES.

    " 4. Show the new status
    SELECT SINGLE FROM zhk_r_booking
      FIELDS Status
      WHERE BookingUUID = @booking-BookingUUID
      INTO @DATA(new_status).

    out->write( |Status after: { new_status }| ).
  ENDMETHOD.

ENDCLASS.
