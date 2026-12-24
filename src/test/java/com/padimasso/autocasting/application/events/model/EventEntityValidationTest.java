package com.padimasso.autocasting.application.events.model;

import com.padimasso.autocasting.application.sitemetadata.model.EntryAccessOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.model.EventTypeOptionEntity;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class EventEntityValidationTest {

    private static final Validator VALIDATOR = Validation.buildDefaultValidatorFactory().getValidator();
    private static final LocalDate START = LocalDate.of(2026, 10, 12);
    private static final LocalDate END = LocalDate.of(2026, 10, 14);

    private static EntryAccessOptionEntity access(String code) {
        EntryAccessOptionEntity option = new EntryAccessOptionEntity();
        option.setId(UUID.randomUUID());
        option.setStringCode("sitemetadata.entry_access." + code);
        return option;
    }

    private static EventTypeOptionEntity type() {
        EventTypeOptionEntity option = new EventTypeOptionEntity();
        option.setId(UUID.randomUUID());
        option.setStringCode("sitemetadata.event_type.theatre");
        return option;
    }

    private static EventEntity.EventEntityBuilder valid() {
        return EventEntity.builder()
            .name("Muestra de teatro")
            .eventType(type())
            .entryAccess(access("free"))
            .startDate(START)
            .endDate(END)
            .location("Teatro del Abasto, Buenos Aires")
            .imageUrl("https://example.com/events/image.jpeg");
    }

    private static List<String> violations(EventEntity event) {
        return VALIDATOR.validate(event).stream().map(v -> v.getMessage()).sorted().toList();
    }

    @Test
    void validEvent_hasNoViolations() {
        assertTrue(violations(valid().build()).isEmpty());
    }

    @Test
    void datesInfoAndDescription_areOptional() {
        assertTrue(violations(valid().datesInfo(null).description(null).build()).isEmpty());
    }

    @Test
    void name_blank_isRejected() {
        assertEquals(List.of("events.name.required"), violations(valid().name("  ").build()));
    }

    @Test
    void name_missing_isRejected() {
        assertEquals(List.of("events.name.required"), violations(valid().name(null).build()));
    }

    @Test
    void eventType_missing_isRejected() {
        assertEquals(List.of("events.event_type.required"), violations(valid().eventType(null).build()));
    }

    @Test
    void entryAccess_missing_isRejected() {
        assertEquals(List.of("events.entry_access.required"), violations(valid().entryAccess(null).build()));
    }

    @Test
    void startDate_missing_isRejected() {
        assertEquals(List.of("events.start_date.required"), violations(valid().startDate(null).build()));
    }

    @Test
    void endDate_missing_isRejected() {
        assertEquals(List.of("events.end_date.required"), violations(valid().endDate(null).build()));
    }

    @Test
    void location_blank_isRejected() {
        assertEquals(List.of("events.location.required"), violations(valid().location(" ").build()));
    }

    @Test
    void location_missing_isRejected() {
        assertEquals(List.of("events.location.required"), violations(valid().location(null).build()));
    }

    @Test
    void imageUrl_blank_isRejected() {
        assertEquals(List.of("events.image_url.required"), violations(valid().imageUrl(" ").build()));
    }

    @Test
    void imageUrl_missing_isRejected() {
        assertEquals(List.of("events.image_url.required"), violations(valid().imageUrl(null).build()));
    }

    @Test
    void endDate_beforeStartDate_isRejected() {
        assertEquals(List.of("events.date_range.invalid"), violations(valid().startDate(END).endDate(START).build()));
    }

    @Test
    void endDate_sameAsStartDate_isAccepted() {
        assertTrue(violations(valid().startDate(START).endDate(START).build()).isEmpty());
    }

    @Test
    void contactAccess_withoutContact_isRejected() {
        assertEquals(List.of("events.reservation_contact.invalid"),
            violations(valid().entryAccess(access("online")).ticketUrl(null).build()));
        assertEquals(List.of("events.reservation_contact.invalid"),
            violations(valid().entryAccess(access("free_with_reservation")).ticketUrl("  ").build()));
    }

    @Test
    void contactAccess_withTicketUrlOrPhone_isAccepted() {
        assertTrue(violations(valid().entryAccess(access("online")).ticketUrl("https://example.com/tickets/1").build()).isEmpty());
        assertTrue(violations(valid().entryAccess(access("free_with_reservation")).reservationPhone("+54 11 5555 0101").build()).isEmpty());
    }

    @Test
    void contactAccess_withTicketUrlAndPhone_isRejected() {
        assertEquals(List.of("events.reservation_contact.invalid"),
            violations(valid().entryAccess(access("online")).ticketUrl("https://example.com/tickets/1").reservationPhone("+54 11 5555 0101").build()));
    }

    @Test
    void accessWithoutContact_withTicketUrlOrPhone_isRejected() {
        assertEquals(List.of("events.reservation_contact.invalid"),
            violations(valid().entryAccess(access("free")).ticketUrl("https://example.com/tickets/1").build()));
        assertEquals(List.of("events.reservation_contact.invalid"),
            violations(valid().entryAccess(access("pay_at_door")).reservationPhone("+54 11 5555 0101").build()));
    }
}
