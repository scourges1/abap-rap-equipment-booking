"! Unit tests for the booking business object (EML + SQL test double).
"! Run with Ctrl+Shift+F10 in ADT.
CLASS ztc_hk_booking DEFINITION
  PUBLIC
  FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CONSTANTS test_uuid TYPE sysuuid_x16 VALUE '11111111111111111111111111111111'.

    CLASS-DATA sql_environment TYPE REF TO if_osql_test_environment.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS teardown.

    METHODS create_sets_number_and_status FOR TESTING.
    METHODS invalid_dates_are_rejected FOR TESTING.
    METHODS return_sets_status_returned FOR TESTING.
ENDCLASS.


CLASS ztc_hk_booking IMPLEMENTATION.

  METHOD class_setup.
    " Redirect all SQL access to ZHK_BOOKING to an empty test table
    sql_environment = cl_osql_test_environment=>create(
                        i_dependency_list = VALUE #( ( 'ZHK_BOOKING' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    sql_environment->destroy( ).
  ENDMETHOD.

  METHOD setup.
    sql_environment->clear_doubles( ).
  ENDMETHOD.

  METHOD teardown.
    ROLLBACK ENTITIES.
  ENDMETHOD.

  METHOD create_sets_number_and_status.
    DATA(today) = cl_abap_context_info=>get_system_date( ).

    " Given / When: a new booking is created and saved
    MODIFY ENTITIES OF zhk_r_booking
      ENTITY Booking
        CREATE FIELDS ( EquipmentName EmployeeName DateFrom DateTo )
        WITH VALUE #( ( %cid          = 'B1'
                        EquipmentName = 'Test laptop'
                        EmployeeName  = 'Test user'
                        DateFrom      = today
                        DateTo        = today + 3 ) )
      MAPPED DATA(mapped)
      FAILED DATA(failed).
    cl_abap_unit_assert=>assert_initial( failed ).

    COMMIT ENTITIES RESPONSE OF zhk_r_booking FAILED DATA(commit_failed).
    cl_abap_unit_assert=>assert_initial( commit_failed ).

    " Then: the determination has set number and status
    READ ENTITIES OF zhk_r_booking
      ENTITY Booking
        FIELDS ( BookingID Status )
        WITH VALUE #( ( BookingUUID = mapped-booking[ 1 ]-BookingUUID ) )
      RESULT DATA(bookings).

    cl_abap_unit_assert=>assert_equals( exp = '00000001' act = bookings[ 1 ]-BookingID ).
    cl_abap_unit_assert=>assert_equals( exp = 'B'        act = bookings[ 1 ]-Status ).
  ENDMETHOD.

  METHOD invalid_dates_are_rejected.
    DATA(today) = cl_abap_context_info=>get_system_date( ).

    " Given / When: a booking ends before it starts
    MODIFY ENTITIES OF zhk_r_booking
      ENTITY Booking
        CREATE FIELDS ( EquipmentName EmployeeName DateFrom DateTo )
        WITH VALUE #( ( %cid          = 'B1'
                        EquipmentName = 'Test laptop'
                        EmployeeName  = 'Test user'
                        DateFrom      = today
                        DateTo        = today - 1 ) ).

    COMMIT ENTITIES RESPONSE OF zhk_r_booking FAILED DATA(commit_failed).

    " Then: the validation stops the save
    cl_abap_unit_assert=>assert_not_initial( commit_failed-booking ).
  ENDMETHOD.

  METHOD return_sets_status_returned.
    DATA test_data TYPE STANDARD TABLE OF zhk_booking WITH EMPTY KEY.

    " Given: a booked item in the test table
    test_data = VALUE #( ( booking_uuid = test_uuid
                           booking_id   = '00000001'
                           status       = 'B' ) ).
    sql_environment->insert_test_data( test_data ).

    " When: the action is executed and saved
    MODIFY ENTITIES OF zhk_r_booking
      ENTITY Booking
        EXECUTE returnEquipment FROM VALUE #( ( BookingUUID = test_uuid ) )
      FAILED DATA(failed).
    cl_abap_unit_assert=>assert_initial( failed ).

    COMMIT ENTITIES.

    " Then: the status is Returned
    READ ENTITIES OF zhk_r_booking
      ENTITY Booking
        FIELDS ( Status )
        WITH VALUE #( ( BookingUUID = test_uuid ) )
      RESULT DATA(bookings).

    cl_abap_unit_assert=>assert_equals( exp = 'R' act = bookings[ 1 ]-Status ).
  ENDMETHOD.

ENDCLASS.
