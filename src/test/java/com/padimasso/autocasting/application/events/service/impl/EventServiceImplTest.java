package com.padimasso.autocasting.application.events.service.impl;

import com.padimasso.autocasting.application.auth.context.AuthContext;
import com.padimasso.autocasting.application.auth.model.UserEntity;
import com.padimasso.autocasting.application.castings.util.CastingDeadlines;
import com.padimasso.autocasting.application.events.dto.EventFilter;
import com.padimasso.autocasting.application.events.dto.response.EventCardResponse;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;
import com.padimasso.autocasting.application.events.mapper.EventMapper;
import com.padimasso.autocasting.application.sitemetadata.model.EntryAccessOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.model.EventTypeOptionEntity;
import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.shared.web.SliceResponse;
import com.padimasso.autocasting.exception.ApiException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static com.padimasso.autocasting.config.AppConstants.MAX_PAGE_SIZE;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.AUTH_NOT_AUTHENTICATED;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_NOT_FOUND;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.GENERAL_SLUG_REQUIRED;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class EventServiceImplTest {

    @Mock
    private EventRepository eventRepository;

    @Mock
    private AuthContext authContext;

    private EventServiceImpl service;

    @BeforeEach
    void setUp() {
        service = new EventServiceImpl(eventRepository, new EventMapper(), authContext);
    }

    private static EntryAccessOptionEntity access(String code) {
        EntryAccessOptionEntity option = new EntryAccessOptionEntity();
        option.setId(UUID.randomUUID());
        option.setStringCode("sitemetadata.entry_access." + code);
        option.setCategoryStringCode("sitemetadata.entry_access");
        return option;
    }

    private static EventTypeOptionEntity type(String code) {
        EventTypeOptionEntity option = new EventTypeOptionEntity();
        option.setId(UUID.randomUUID());
        option.setStringCode("sitemetadata.event_type." + code);
        option.setCategoryStringCode("sitemetadata.event_type");
        return option;
    }

    private static EventEntity event(String name, EntryAccessOptionEntity access, LocalDate start, LocalDate end) {
        return EventEntity.builder()
            .id(UUID.randomUUID())
            .slug("E-" + name.hashCode())
            .name(name)
            .eventType(type("theatre"))
            .entryAccess(access)
            .startDate(start)
            .endDate(end)
            .datesInfo("Lun-Mar 20:30hs")
            .location("Teatro San Martín, Buenos Aires")
            .imageUrl("https://example.com/events/" + name.hashCode() + ".jpeg")
            .description("not exposed in the card")
            .build();
    }

    private static Specification<EventEntity> anySpec() {
        return any();
    }

    private Pageable capturePageable() {
        ArgumentCaptor<Pageable> captor = ArgumentCaptor.forClass(Pageable.class);
        verify(eventRepository).findAll(anySpec(), captor.capture());
        return captor.getValue();
    }

    @Test
    void search_mapsEventsToCardsAndReportsSliceMetadata() {
        EventEntity first = event("Muestra de teatro", access("free"), LocalDate.of(2026, 10, 12), LocalDate.of(2026, 10, 14));
        EventEntity second = event("Workshop", access("online"), LocalDate.of(2026, 10, 20), LocalDate.of(2026, 10, 20));
        when(eventRepository.findAll(anySpec(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of(first, second), PageRequest.of(0, 2), 5));

        SliceResponse<EventCardResponse> response = service.search(new EventFilter(null, null, null), 0, 2);

        assertEquals(2, response.items().size());
        assertEquals(first.getId(), response.items().getFirst().id());
        assertEquals(first.getSlug(), response.items().getFirst().slug());
        assertEquals("Muestra de teatro", response.items().getFirst().name());
        assertEquals(second.getSlug(), response.items().get(1).slug());
        assertEquals(LocalDate.of(2026, 10, 12), response.items().getFirst().startDate());
        assertEquals(LocalDate.of(2026, 10, 14), response.items().getFirst().endDate());
        assertEquals("Lun-Mar 20:30hs", response.items().getFirst().datesInfo());
        assertEquals("Teatro San Martín, Buenos Aires", response.items().getFirst().location());
        assertEquals(first.getImageUrl(), response.items().getFirst().imageUrl());
        assertTrue(response.hasNext());
        assertEquals(0, response.page());
        assertEquals(2, response.size());
        assertEquals(5L, response.totalCount());
    }

    @Test
    void search_lastPage_reportsNoNext() {
        EventEntity only = event("Estreno", access("pay_at_door"), LocalDate.of(2026, 11, 1), LocalDate.of(2026, 11, 1));
        when(eventRepository.findAll(anySpec(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of(only), PageRequest.of(1, 8), 9));

        SliceResponse<EventCardResponse> response = service.search(null, 1, 8);

        assertFalse(response.hasNext());
        assertEquals(1, response.page());
    }

    @Test
    void search_usesAnUnsortedPageRequestBecauseTheCatalogOrderLivesInTheSpecification() {
        when(eventRepository.findAll(anySpec(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of()));

        service.search(new EventFilter(null, null, null), 0, 8);

        assertFalse(capturePageable().getSort().isSorted());
    }

    @Test
    void search_clampsPageSizeToMax() {
        when(eventRepository.findAll(anySpec(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of()));

        service.search(new EventFilter(null, null, null), 0, 500);

        assertEquals(MAX_PAGE_SIZE, capturePageable().getPageSize());
    }

    @Test
    void search_clampsPageSizeToAtLeastOne() {
        when(eventRepository.findAll(anySpec(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of()));

        service.search(new EventFilter(null, null, null), 0, 0);

        assertEquals(1, capturePageable().getPageSize());
    }

    @Test
    void searchMine_resolvesTheAuthenticatedUserAndMapsTheirEventsToCards() {
        UserEntity owner = new UserEntity();
        owner.setId(UUID.randomUUID());
        when(authContext.getCurrentUserOrThrow()).thenReturn(owner);
        EventEntity mine = event("Mi muestra", access("free"), LocalDate.of(2026, 12, 1), LocalDate.of(2026, 12, 3));
        when(eventRepository.findAll(anySpec(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of(mine), PageRequest.of(0, 8), 1));

        SliceResponse<EventCardResponse> response = service.searchMine(new EventFilter(null, null, null), 0, 8);

        verify(authContext).getCurrentUserOrThrow();
        assertEquals(1, response.items().size());
        assertEquals(mine.getSlug(), response.items().getFirst().slug());
        assertFalse(response.hasNext());
        assertEquals(1L, response.totalCount());
    }

    @Test
    void searchMine_clampsPageSizeAndOrdersByNewestCreatedFirst() {
        UserEntity owner = new UserEntity();
        owner.setId(UUID.randomUUID());
        when(authContext.getCurrentUserOrThrow()).thenReturn(owner);
        when(eventRepository.findAll(anySpec(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of()));

        service.searchMine(null, 0, 500);

        Pageable pageable = capturePageable();
        assertEquals(MAX_PAGE_SIZE, pageable.getPageSize());
        assertEquals(Sort.by(Sort.Order.desc("createdAt"), Sort.Order.asc("id")), pageable.getSort());
    }

    @Test
    void searchMine_withoutAnAuthenticatedUser_failsBeforeQueryingEvents() {
        when(authContext.getCurrentUserOrThrow()).thenThrow(ApiException.unauthorized(AUTH_NOT_AUTHENTICATED));

        assertThrows(ApiException.class, () -> service.searchMine(null, 0, 8));

        verify(eventRepository, never()).findAll(anySpec(), any(Pageable.class));
    }

    @Test
    void getBySlug_returnsFullEventDetails() {
        EventEntity event = event("Muestra de teatro", access("online"), LocalDate.of(2026, 10, 12), LocalDate.of(2026, 10, 14));
        event.setTicketUrl("https://example.com/tickets/1");
        when(eventRepository.findPublicBySlug(eq(event.getSlug()), any(LocalDate.class))).thenReturn(Optional.of(event));

        EventDetailsResponse response = service.getBySlug(" " + event.getSlug() + " ");

        assertEquals(event.getId(), response.id());
        assertEquals(event.getSlug(), response.slug());
        assertEquals(event.getEventType().getId(), response.eventType().id());
        assertEquals("sitemetadata.event_type.theatre", response.eventType().stringCode());
        assertEquals(event.getEntryAccess().getId(), response.entryAccess().id());
        assertEquals("sitemetadata.entry_access.online", response.entryAccess().stringCode());
        assertEquals("https://example.com/tickets/1", response.ticketUrl());
        assertEquals("not exposed in the card", response.description());
        assertEquals(event.getImageUrl(), response.imageUrl());
        assertEquals(event.getLocation(), response.location());
    }

    @Test
    void getBySlug_unknownSlug_throwsNotFound() {
        when(eventRepository.findPublicBySlug(eq("E-UNKNOWN"), any(LocalDate.class))).thenReturn(Optional.empty());

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class, () -> service.getBySlug("E-UNKNOWN"));

        assertEquals(EVENTS_NOT_FOUND, ex.getMessage());
    }

    @Test
    void getBySlug_blankSlug_throwsSlugRequired() {
        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class, () -> service.getBySlug("  "));

        assertEquals(GENERAL_SLUG_REQUIRED, ex.getMessage());
    }

    @Test
    void getBySlug_looksTheEventUpWithTodayInTheBusinessZoneSoEndedEventsAreNotFound() {
        when(eventRepository.findPublicBySlug(eq("E-ENDED"), any(LocalDate.class))).thenReturn(Optional.empty());
        LocalDate before = CastingDeadlines.today();

        assertThrows(IllegalArgumentException.class, () -> service.getBySlug("E-ENDED"));

        LocalDate after = CastingDeadlines.today();
        ArgumentCaptor<LocalDate> today = ArgumentCaptor.forClass(LocalDate.class);
        verify(eventRepository).findPublicBySlug(eq("E-ENDED"), today.capture());
        assertFalse(today.getValue().isBefore(before));
        assertFalse(today.getValue().isAfter(after));
    }
}
