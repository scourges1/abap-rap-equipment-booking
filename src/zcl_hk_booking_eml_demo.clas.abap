"! Tests the booking business object without a UI, using EML.
"! Run with F9 in ADT (console application).
CLASS zcl_hk_booking_eml_demo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_hk_booking_eml_demo IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA(today) = cl_abap_context_info=>get_system_date( ).

    " 1. Create a booking through the RAP business object
    MODIFY ENTITIES OF zhk_r_booking
      ENTITY Booking
        CREATE FIELDS ( EquipmentName EquipmentType EmployeeName DateFrom DateTo )
        WITH VALUE #( ( %cid          = 'NEW_BOOKING'
                        EquipmentName = 'HP EliteBook 840'
                        EquipmentType = 'LAPTOP'
                        EmployeeName  = 'Max Mustermann'
                        DateFrom      = today
                        DateTo        = today + 7 ) )
      MAPPED DATA(mapped)
      FAILED DATA(failed).

    IF failed IS NOT INITIAL.
      out->write( 'Create failed.' ).
      RETURN.
    ENDIF.

    " 2. Save to the database
    COMMIT ENTITIES RESPONSE OF zhk_r_booking
      FAILED DATA(commit_failed).

    IF commit_failed IS NOT INITIAL.
      out->write( 'Save failed.' ).
      RETURN.
    ENDIF.

    out->write( |Booking created with UUID { mapped-booking[ 1 ]-BookingUUID }.| ).

    " 3. Show all bookings
    SELECT FROM zhk_r_booking
      FIELDS BookingID, EquipmentName, EmployeeName, DateFrom, DateTo, Status, CreatedBy
      ORDER BY DateFrom
      INTO TABLE @DATA(bookings).

    out->write( bookings ).
  ENDMETHOD.

ENDCLASS.
