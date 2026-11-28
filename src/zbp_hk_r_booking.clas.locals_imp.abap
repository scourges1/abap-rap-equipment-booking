CLASS lhc_booking DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Booking RESULT result.

    METHODS setinitialvalues FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Booking~setInitialValues.

    METHODS validatedates FOR VALIDATE ON SAVE
      IMPORTING keys FOR Booking~validateDates.

    METHODS returnequipment FOR MODIFY
      IMPORTING keys FOR ACTION Booking~returnEquipment RESULT result.
ENDCLASS.


CLASS lhc_booking IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Demo app: every user may create, change and delete bookings.
    result = VALUE #( %create = if_abap_behv=>auth-allowed
                      %update = if_abap_behv=>auth-allowed
                      %delete = if_abap_behv=>auth-allowed ).
  ENDMETHOD.

  METHOD setinitialvalues.
    DATA updates TYPE TABLE FOR UPDATE zhk_r_booking.
    DATA max_id TYPE zhk_booking-booking_id.

    " Read the new bookings
    READ ENTITIES OF zhk_r_booking IN LOCAL MODE
      ENTITY Booking
        FIELDS ( BookingID Status ) WITH CORRESPONDING #( keys )
      RESULT DATA(bookings).

    " Only bookings without a number need one
    DELETE bookings WHERE BookingID IS NOT INITIAL.
    IF bookings IS INITIAL.
      RETURN.
    ENDIF.

    " Simple numbering for the demo; a real app would use a number range object
    SELECT SINGLE FROM zhk_booking FIELDS MAX( booking_id ) INTO @max_id.

    LOOP AT bookings INTO DATA(booking).
      max_id = max_id + 1.
      APPEND VALUE #( %tky      = booking-%tky
                      BookingID = max_id
                      Status    = 'B' ) TO updates.
    ENDLOOP.

    MODIFY ENTITIES OF zhk_r_booking IN LOCAL MODE
      ENTITY Booking
        UPDATE FIELDS ( BookingID Status ) WITH updates.
  ENDMETHOD.

  METHOD validatedates.
    READ ENTITIES OF zhk_r_booking IN LOCAL MODE
      ENTITY Booking
        FIELDS ( DateFrom DateTo ) WITH CORRESPONDING #( keys )
      RESULT DATA(bookings).

    LOOP AT bookings INTO DATA(booking).
      IF booking-DateFrom IS INITIAL
      OR booking-DateTo IS INITIAL
      OR booking-DateTo < booking-DateFrom.

        APPEND VALUE #( %tky = booking-%tky ) TO failed-booking.

        APPEND VALUE #( %tky            = booking-%tky
                        %msg            = new_message_with_text(
                                            severity = if_abap_behv_message=>severity-error
                                            text     = 'Enter a valid period: To date must not be before From date' )
                        %element-DateTo = if_abap_behv=>mk-on ) TO reported-booking.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD returnequipment.
    " Set the status of the selected bookings to Returned
    MODIFY ENTITIES OF zhk_r_booking IN LOCAL MODE
      ENTITY Booking
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys ( %tky   = key-%tky
                                        Status = 'R' ) ).

    " Read the changed bookings and return them to the UI
    READ ENTITIES OF zhk_r_booking IN LOCAL MODE
      ENTITY Booking
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(bookings).

    result = VALUE #( FOR booking IN bookings ( %tky   = booking-%tky
                                                %param = booking ) ).
  ENDMETHOD.

ENDCLASS.
