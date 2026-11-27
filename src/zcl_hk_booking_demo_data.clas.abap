"! Fills table ZHK_BOOKING with demo bookings.
"! Run with F9 in ADT (console application).
CLASS zcl_hk_booking_demo_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_hk_booking_demo_data IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA bookings TYPE STANDARD TABLE OF zhk_booking WITH EMPTY KEY.
    DATA now TYPE timestampl.

    DATA(today) = cl_abap_context_info=>get_system_date( ).
    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).
    GET TIME STAMP FIELD now.

    bookings = VALUE #(
      ( booking_id = '00000001' equipment_name = 'Lenovo ThinkPad T14'  equipment_type = 'LAPTOP'
        employee_name = 'Anna Schmidt'   date_from = today - 10 date_to = today + 5  status = 'B' )
      ( booking_id = '00000002' equipment_name = 'Dell UltraSharp 27'   equipment_type = 'MONITOR'
        employee_name = 'Lukas Weber'    date_from = today - 3  date_to = today + 30 status = 'B' )
      ( booking_id = '00000003' equipment_name = 'Jabra Evolve2 65'     equipment_type = 'HEADSET'
        employee_name = 'Sophie Wagner'  date_from = today - 40 date_to = today - 20 status = 'R' )
      ( booking_id = '00000004' equipment_name = 'Apple MacBook Pro 14' equipment_type = 'LAPTOP'
        employee_name = 'Jonas Becker'   date_from = today + 2  date_to = today + 12 status = 'B' )
      ( booking_id = '00000005' equipment_name = 'Epson EB-W51'         equipment_type = 'PROJECTOR'
        employee_name = 'Mia Hoffmann'   date_from = today - 15 date_to = today - 14 status = 'R' ) ).

    LOOP AT bookings ASSIGNING FIELD-SYMBOL(<booking>).
      TRY.
          <booking>-booking_uuid = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          out->write( 'Could not create a UUID.' ).
          RETURN.
      ENDTRY.
      <booking>-created_by            = user.
      <booking>-created_at            = now.
      <booking>-last_changed_by       = user.
      <booking>-local_last_changed_at = now.
      <booking>-last_changed_at       = now.
    ENDLOOP.

    DELETE FROM zhk_booking.
    INSERT zhk_booking FROM TABLE @bookings.

    out->write( |{ lines( bookings ) } demo bookings inserted into ZHK_BOOKING.| ).
  ENDMETHOD.

ENDCLASS.
