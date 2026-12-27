package com.padimasso.autocasting.application.admin.service.impl;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.padimasso.autocasting.application.admin.dto.request.AdminEventDeleteRequest;
import com.padimasso.autocasting.application.admin.dto.request.AdminEventUpdateRequest;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventDetailsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventRowResponse;
import com.padimasso.autocasting.application.admin.mapper.AdminEventMapper;
import com.padimasso.autocasting.application.auth.model.UserEntity;
import com.padimasso.autocasting.application.common.dto.PageResponse;
import com.padimasso.autocasting.application.common.model.EntityType;
import com.padimasso.autocasting.application.events.dto.request.EventUpsertRequest;
import com.padimasso.autocasting.application.events.mapper.EventMapper;
import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.events.service.EventExpirationService;
import com.padimasso.autocasting.application.events.service.internal.EventDataApplier;
import com.padimasso.autocasting.application.events.service.internal.EventImageCleanup;
import com.padimasso.autocasting.application.history.dto.HistoryChangeEntry;
import com.padimasso.autocasting.application.history.service.HistoryService;
import com.padimasso.autocasting.application.sitemetadata.model.EntryAccessOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.model.EventTypeOptionEntity;
import jakarta.persistence.criteria.CriteriaBuilder;
import jakarta.persistence.criteria.CriteriaQuery;
import jakarta.persistence.criteria.Root;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static com.padimasso.autocasting.config.AppConstants.MAX_PAGE_SIZE;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_NOT_FOUND;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.GENERAL_SLUG_REQUIRED;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AdminEventServiceImplTest {

    @Mock
    private EventRepository eventRepository;

    @Mock
    private EventExpirationService eventExpirationService;

    @Mock
    private EventDataApplier eventDataApplier;

    @Mock
    private EventImageCleanup eventImageCleanup;

    @Mock
    private HistoryService historyService;

    private AdminEventServiceImpl service;

    @BeforeEach
    void setUp() {
        var objectMapper = new ObjectMapper().findAndRegisterModules().disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
        service = new AdminEventServiceImpl(
            eventRepository,
            new AdminEventMapper(),
            new EventMapper(),
            eventExpirationService,
            eventDataApplier,
            eventImageCleanup,
            historyService,
            objectMapper
        );
    }

    private static EventEntity event(String slug, LocalDate start, LocalDate end) {
        EntryAccessOptionEntity access = new EntryAccessOptionEntity();
        access.setId(UUID.randomUUID());
        access.setStringCode("sitemetadata.entry_access.free");
        access.setCategoryStringCode("sitemetadata.entry_access");

        EventTypeOptionEntity type = new EventTypeOptionEntity();
        type.setId(UUID.randomUUID());
        type.setStringCode("sitemetadata.event_type.theatre");
        type.setCategoryStringCode("sitemetadata.event_type");

        return EventEntity.builder()
            .id(UUID.randomUUID())
            .user(UserEntity.builder().id(UUID.randomUUID()).email("owner@example.com").build())
            .slug(slug)
            .name("Muestra de teatro")
            .eventType(type)
            .entryAccess(access)
            .startDate(start)
            .endDate(end)
            .datesInfo("Lun-Mar 20:30hs")
            .location("Teatro San Martín, Buenos Aires")
            .imageUrl("https://example.com/events/1.jpeg")
            .description("Una muestra")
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
    void listEvents_mapsRowsAndPageMetadata() {
        EventEntity ended = event("E-ENDED01", LocalDate.of(2026, 1, 1), LocalDate.of(2026, 1, 2));
        when(eventRepository.findAll(anySpec(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of(ended), PageRequest.of(0, 20), 41));

        PageResponse<AdminEventRowResponse> response = service.listEvents(0, 20, null, null, null, null);

        AdminEventRowResponse row = response.items().getFirst();
        assertEquals(ended.getId(), row.id());
        assertEquals("E-ENDED01", row.slug());
        assertEquals("Muestra de teatro", row.name());
        assertEquals(ended.getEventType().getId(), row.eventType().id());
        assertEquals("sitemetadata.event_type.theatre", row.eventType().stringCode());
        assertEquals(LocalDate.of(2026, 1, 1), row.startDate());
        assertEquals(LocalDate.of(2026, 1, 2), row.endDate());
        assertEquals("owner@example.com", row.ownerEmail());
        assertEquals(41L, response.totalElements());
        assertEquals(3, response.totalPages());
        assertTrue(response.hasNext());
    }

    @Test
    void listEvents_newestCreatedFirstAndClampsPageAndSize() {
        when(eventRepository.findAll(anySpec(), any(Pageable.class))).thenReturn(new PageImpl<>(List.of()));

        service.listEvents(-3, 500, "teatro", null, null, null);

        Pageable pageable = capturePageable();
        assertEquals(0, pageable.getPageNumber());
        assertEquals(MAX_PAGE_SIZE, pageable.getPageSize());
        assertEquals(Sort.by(Sort.Direction.DESC, "createdAt", "id"), pageable.getSort());
    }

    @Test
    @SuppressWarnings({"unchecked", "rawtypes"})
    void listEvents_appliesTheDateWindowToTheSpecification() {
        when(eventRepository.findAll(anySpec(), any(Pageable.class))).thenReturn(new PageImpl<>(List.of()));
        CriteriaBuilder cb = mock(CriteriaBuilder.class);
        Root<EventEntity> root = mock(Root.class);
        CriteriaQuery<?> query = mock(CriteriaQuery.class);

        // An inverted window is the only one that is observable without a persistence context: it matches nothing.
        service.listEvents(0, 20, null, LocalDate.of(2026, 10, 20), LocalDate.of(2026, 10, 12), null);
        ArgumentCaptor<Specification<EventEntity>> inverted = ArgumentCaptor.forClass(Specification.class);
        verify(eventRepository).findAll(inverted.capture(), any(Pageable.class));
        inverted.getValue().toPredicate(root, query, cb);

        verify(cb).disjunction();
    }

    @Test
    @SuppressWarnings({"unchecked", "rawtypes"})
    void listEvents_withoutDatesDoesNotNarrowTheSpecification() {
        when(eventRepository.findAll(anySpec(), any(Pageable.class))).thenReturn(new PageImpl<>(List.of()));
        CriteriaBuilder cb = mock(CriteriaBuilder.class);
        Root<EventEntity> root = mock(Root.class);
        CriteriaQuery<?> query = mock(CriteriaQuery.class);

        service.listEvents(0, 20, null, null, null, null);
        ArgumentCaptor<Specification<EventEntity>> spec = ArgumentCaptor.forClass(Specification.class);
        verify(eventRepository).findAll(spec.capture(), any(Pageable.class));
        spec.getValue().toPredicate(root, query, cb);

        verify(cb, never()).disjunction();
        verify(cb, never()).conjunction();
    }

    @Test
    void getEventDetailsBySlug_returnsEventEvenWhenEnded() {
        EventEntity ended = event("E-ENDED01", LocalDate.of(2026, 1, 1), LocalDate.of(2026, 1, 2));
        when(eventRepository.findAdminBySlug(eq("E-ENDED01"))).thenReturn(Optional.of(ended));

        AdminEventDetailsResponse response = service.getEventDetailsBySlug(" E-ENDED01 ");

        assertEquals(ended.getId(), response.event().id());
        assertEquals("Una muestra", response.event().description());
        assertEquals(ended.getUser().getId(), response.ownerId());
        assertEquals("Lun-Mar 20:30hs", response.event().datesInfo());
        assertEquals("sitemetadata.entry_access.free", response.event().entryAccess().stringCode());
    }

    @Test
    void getEventDetailsBySlug_unknownSlug_throwsNotFound() {
        when(eventRepository.findAdminBySlug("E-UNKNOWN")).thenReturn(Optional.empty());

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class, () -> service.getEventDetailsBySlug("E-UNKNOWN"));

        assertEquals(EVENTS_NOT_FOUND, ex.getMessage());
    }

    @Test
    void getEventDetailsBySlug_blankSlug_throwsSlugRequiredWithoutQuerying() {
        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class, () -> service.getEventDetailsBySlug("  "));

        assertEquals(GENERAL_SLUG_REQUIRED, ex.getMessage());
        verifyNoInteractions(eventRepository);
    }

    @Test
    void deleteExpiredEvents_delegatesWithTodayAndReturnsTheCount() {
        when(eventExpirationService.deleteExpiredEvents(any(LocalDate.class))).thenReturn(3);

        var response = service.deleteExpiredEvents();

        assertEquals(3, response.deletedCount());
        verify(eventExpirationService).deleteExpiredEvents(any(LocalDate.class));
    }

    private static AdminEventUpdateRequest updateRequest(String reason) {
        var event = new EventUpsertRequest(
            "Nuevo nombre", UUID.randomUUID(), UUID.randomUUID(), null, null,
            LocalDate.now().plusDays(1), LocalDate.now().plusDays(2), null, "Teatro", null, null
        );
        return new AdminEventUpdateRequest(reason, event);
    }

    @SuppressWarnings("unchecked")
    private List<HistoryChangeEntry> recordedChanges(UUID eventId, String reason) {
        ArgumentCaptor<Object> changes = ArgumentCaptor.forClass(Object.class);
        verify(historyService).createHistoryEntry(eq(EntityType.EVENT), eq(eventId), eq(reason), changes.capture());
        return (List<HistoryChangeEntry>) changes.getValue();
    }

    @Test
    void updateEvent_appliesTheOwnerRulesForTheOwnerAndRecordsTheChangesWithTheReason() {
        EventEntity event = event("e-1", LocalDate.now().minusDays(5), LocalDate.now().minusDays(1));
        AdminEventUpdateRequest request = updateRequest("typo");
        when(eventRepository.findAdminById(event.getId())).thenReturn(Optional.of(event));
        when(eventRepository.saveAndFlush(event)).thenReturn(event);
        doAnswer(invocation -> {
            invocation.<EventEntity>getArgument(0).setName("Nuevo nombre");
            return null;
        }).when(eventDataApplier).apply(event, request.event(), event.getUser().getId());

        AdminEventDetailsResponse response = service.updateEvent(event.getId(), request);

        assertEquals("Nuevo nombre", response.event().name());
        assertEquals(event.getUser().getId(), response.ownerId());
        List<HistoryChangeEntry> changes = recordedChanges(event.getId(), "typo");
        assertEquals(List.of(new HistoryChangeEntry("event.name", "Muestra de teatro", "Nuevo nombre")), changes);
        verify(eventImageCleanup, never()).deleteUploadedImageAfterCommit(anyString());
    }

    @Test
    void updateEvent_replacedImage_removesThePreviousOneAfterTheSave() {
        EventEntity event = event("e-1", LocalDate.now(), LocalDate.now().plusDays(1));
        String previousImage = event.getImageUrl();
        AdminEventUpdateRequest request = updateRequest("new photo");
        when(eventRepository.findAdminById(event.getId())).thenReturn(Optional.of(event));
        when(eventRepository.saveAndFlush(event)).thenReturn(event);
        doAnswer(invocation -> {
            invocation.<EventEntity>getArgument(0).setImageUrl("https://example.com/events/2.webp");
            return null;
        }).when(eventDataApplier).apply(any(), any(), any());

        service.updateEvent(event.getId(), request);

        verify(eventImageCleanup).deleteUploadedImageAfterCommit(previousImage);
    }

    @Test
    void updateEvent_withoutChanges_recordsNoHistory() {
        EventEntity event = event("e-1", LocalDate.now(), LocalDate.now().plusDays(1));
        when(eventRepository.findAdminById(event.getId())).thenReturn(Optional.of(event));
        when(eventRepository.saveAndFlush(event)).thenReturn(event);

        service.updateEvent(event.getId(), updateRequest("nothing"));

        verifyNoInteractions(historyService);
    }

    @Test
    void updateEvent_missingEvent_throwsNotFound() {
        UUID eventId = UUID.randomUUID();
        when(eventRepository.findAdminById(eventId)).thenReturn(Optional.empty());

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class,
            () -> service.updateEvent(eventId, updateRequest("typo")));

        assertEquals(EVENTS_NOT_FOUND, ex.getMessage());
        verifyNoInteractions(eventDataApplier, historyService);
    }

    @Test
    void deleteEvent_softDeletesRemovesTheImageAndRecordsTheDeletionWithTheReason() {
        EventEntity event = event("e-1", LocalDate.now().minusDays(5), LocalDate.now().minusDays(1));
        when(eventRepository.findAdminById(event.getId())).thenReturn(Optional.of(event));

        service.deleteEvent(event.getId(), new AdminEventDeleteRequest("spam"));

        verify(eventRepository).softDelete(event);
        verify(eventImageCleanup).deleteUploadedImageAfterCommit(event.getImageUrl());
        List<HistoryChangeEntry> changes = recordedChanges(event.getId(), "spam");
        assertTrue(changes.contains(new HistoryChangeEntry("event.deleted", false, true)));
        assertTrue(changes.stream().anyMatch(change -> change.fieldKey().equals("event.name")));
    }

    @Test
    void deleteEvent_missingEvent_throwsNotFoundWithoutDeleting() {
        UUID eventId = UUID.randomUUID();
        when(eventRepository.findAdminById(eventId)).thenReturn(Optional.empty());

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class,
            () -> service.deleteEvent(eventId, new AdminEventDeleteRequest("spam")));

        assertEquals(EVENTS_NOT_FOUND, ex.getMessage());
        verify(eventRepository, never()).softDelete(any());
        verifyNoInteractions(eventImageCleanup, historyService);
    }

    @Test
    void adminEventDetails_serializeFlatWithTheOwnerId() {
        EventEntity event = event("e-1", LocalDate.of(2026, 1, 10), LocalDate.of(2026, 1, 12));
        var details = new AdminEventDetailsResponse(new EventMapper().toDetailsResponse(event), event.getUser().getId());

        var json = new ObjectMapper().findAndRegisterModules().valueToTree(details);

        assertEquals("Muestra de teatro", json.get("name").asText());
        assertEquals(event.getUser().getId().toString(), json.get("ownerId").asText());
        assertTrue(json.get("event") == null);
    }
}
