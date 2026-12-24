package com.padimasso.autocasting.application.events.util;

import java.util.Set;

import static com.padimasso.autocasting.config.AppConstants.ENTRY_ACCESS_FREE_WITH_RESERVATION;
import static com.padimasso.autocasting.config.AppConstants.ENTRY_ACCESS_ONLINE;

/**
 * Free with reservation and online payment need exactly one reservation contact: a web link ({@code ticketUrl})
 * or a phone ({@code reservationPhone}). Any other entry access has no contact.
 */
public final class EventReservationContact {

    private static final Set<String> ACCESS_WITH_CONTACT = Set.of(ENTRY_ACCESS_FREE_WITH_RESERVATION, ENTRY_ACCESS_ONLINE);

    private EventReservationContact() {
    }

    public static boolean isRequiredFor(String entryAccessCode) {
        return entryAccessCode != null && ACCESS_WITH_CONTACT.contains(entryAccessCode);
    }

    public static boolean isConsistent(String entryAccessCode, String ticketUrl, String reservationPhone) {
        boolean hasTicketUrl = !isBlank(ticketUrl);
        boolean hasPhone = !isBlank(reservationPhone);
        if (isRequiredFor(entryAccessCode)) return hasTicketUrl != hasPhone;
        return ticketUrl == null && reservationPhone == null;
    }

    private static boolean isBlank(String value) {
        return value == null || value.isBlank();
    }
}
