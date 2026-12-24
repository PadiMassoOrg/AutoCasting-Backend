package com.padimasso.autocasting.application.events.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class EventReservationContactTest {

    private static final String FREE = "sitemetadata.entry_access.free";
    private static final String FREE_WITH_RESERVATION = "sitemetadata.entry_access.free_with_reservation";
    private static final String PAY_AT_DOOR = "sitemetadata.entry_access.pay_at_door";
    private static final String ONLINE = "sitemetadata.entry_access.online";
    private static final String URL = "https://tickets.example.com";
    private static final String PHONE = "+54 11 5555 0101";

    @Test
    void isRequiredFor_onlyFreeWithReservationAndOnline() {
        assertTrue(EventReservationContact.isRequiredFor(FREE_WITH_RESERVATION));
        assertTrue(EventReservationContact.isRequiredFor(ONLINE));
        assertFalse(EventReservationContact.isRequiredFor(FREE));
        assertFalse(EventReservationContact.isRequiredFor(PAY_AT_DOOR));
        assertFalse(EventReservationContact.isRequiredFor(null));
    }

    @Test
    void isConsistent_reservationAccessNeedsExactlyOneContact() {
        assertTrue(EventReservationContact.isConsistent(ONLINE, URL, null));
        assertTrue(EventReservationContact.isConsistent(FREE_WITH_RESERVATION, null, PHONE));
        assertFalse(EventReservationContact.isConsistent(ONLINE, null, null));
        assertFalse(EventReservationContact.isConsistent(ONLINE, " ", null));
        assertFalse(EventReservationContact.isConsistent(FREE_WITH_RESERVATION, URL, PHONE));
    }

    @Test
    void isConsistent_otherAccessHasNoContact() {
        assertTrue(EventReservationContact.isConsistent(FREE, null, null));
        assertFalse(EventReservationContact.isConsistent(FREE, URL, null));
        assertFalse(EventReservationContact.isConsistent(PAY_AT_DOOR, null, PHONE));
    }
}
