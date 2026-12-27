package com.padimasso.autocasting.application.admin.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.padimasso.autocasting.application.admin.dto.request.AdminEventDeleteRequest;
import com.padimasso.autocasting.application.admin.dto.request.AdminEventUpdateRequest;
import com.padimasso.autocasting.application.admin.dto.response.AdminDeleteExpiredEventsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventDetailsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventRowResponse;
import com.padimasso.autocasting.application.admin.mapper.AdminEventMapper;
import com.padimasso.autocasting.application.admin.repository.specification.AdminEventSpecs;
import com.padimasso.autocasting.application.events.repository.specification.EventSpecs;
import com.padimasso.autocasting.application.admin.service.AdminEventService;
import com.padimasso.autocasting.application.admin.util.ProfileChangeDiff;
import com.padimasso.autocasting.application.castings.util.CastingDeadlines;
import com.padimasso.autocasting.application.common.dto.PageResponse;
import com.padimasso.autocasting.application.common.model.EntityType;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;
import com.padimasso.autocasting.application.events.mapper.EventMapper;
import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.events.service.EventExpirationService;
import com.padimasso.autocasting.application.events.service.internal.EventDataApplier;
import com.padimasso.autocasting.application.events.service.internal.EventImageCleanup;
import com.padimasso.autocasting.application.history.dto.HistoryChangeEntry;
import com.padimasso.autocasting.application.history.service.HistoryService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.UUID;

import static com.padimasso.autocasting.config.AppConstants.MAX_PAGE_SIZE;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_NOT_FOUND;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.GENERAL_SLUG_REQUIRED;

@Service
@RequiredArgsConstructor
@Slf4j
public class AdminEventServiceImpl implements AdminEventService {

    // Identifiers, not data: they never change and stay out of the history.
    private static final List<String> SNAPSHOT_IGNORED_FIELDS = List.of("id", "slug");

    private final EventRepository eventRepository;
    private final AdminEventMapper adminEventMapper;
    private final EventMapper eventMapper;
    private final EventExpirationService eventExpirationService;
    private final EventDataApplier eventDataApplier;
    private final EventImageCleanup eventImageCleanup;
    private final HistoryService historyService;
    private final ObjectMapper objectMapper;

    @Override
    @Transactional(readOnly = true)
    public PageResponse<AdminEventRowResponse> listEvents(
        int page, int size, String q, LocalDate dateFrom, LocalDate dateTo, List<UUID> eventTypeIds
    ) {
        int normalizedSize = Math.min(Math.max(size, 1), MAX_PAGE_SIZE);
        int normalizedPage = Math.max(page, 0);

        var pageable = PageRequest.of(normalizedPage, normalizedSize, Sort.by(Sort.Direction.DESC, "createdAt", "id"));
        var spec = AdminEventSpecs.fromSearchText(q).and(EventSpecs.fetchEventType()).and(EventSpecs.fetchUser());
        if (dateFrom != null || dateTo != null) {
            spec = spec.and(AdminEventSpecs.overlapsDateWindow(dateFrom, dateTo));
        }
        if (eventTypeIds != null && !eventTypeIds.isEmpty()) {
            spec = spec.and(AdminEventSpecs.hasEventType(eventTypeIds));
        }

        var result = eventRepository.findAll(spec, pageable);

        var items = result.getContent().stream()
            .map(adminEventMapper::toRowResponse)
            .toList();

        return adminEventMapper.toPageResponse(items, result);
    }

    @Override
    @Transactional(readOnly = true)
    public AdminEventDetailsResponse getEventDetailsBySlug(String slug) {
        if (slug == null || slug.isBlank()) throw new IllegalArgumentException(GENERAL_SLUG_REQUIRED);

        return eventRepository.findAdminBySlug(slug.trim())
            .map(event -> toAdminDetails(event, eventMapper.toDetailsResponse(event)))
            .orElseThrow(() -> new IllegalArgumentException(EVENTS_NOT_FOUND));
    }

    @Override
    public AdminDeleteExpiredEventsResponse deleteExpiredEvents() {
        var today = CastingDeadlines.today();
        int deletedCount = eventExpirationService.deleteExpiredEvents(today);
        log.info("Expired events cleanup executed. trigger=admin, date={}, deletedEvents={}", today, deletedCount);
        return new AdminDeleteExpiredEventsResponse(deletedCount);
    }

    @Override
    @Transactional
    public AdminEventDetailsResponse updateEvent(UUID eventId, AdminEventUpdateRequest request) {
        EventEntity event = findAdminByIdOrThrow(eventId);
        String previousImageUrl = event.getImageUrl();
        JsonNode before = snapshot(eventMapper.toDetailsResponse(event));

        // The owner's rules apply; a new photo is uploaded to the owner's folder.
        eventDataApplier.apply(event, request.event(), event.getUser().getId());
        EventEntity saved = eventRepository.saveAndFlush(event);

        if (!Objects.equals(previousImageUrl, saved.getImageUrl())) {
            eventImageCleanup.deleteUploadedImageAfterCommit(previousImageUrl);
        }

        EventDetailsResponse after = eventMapper.toDetailsResponse(saved);
        recordHistory(eventId, request.reason(), ProfileChangeDiff.diff(objectMapper, "event", before, snapshot(after)));
        return toAdminDetails(saved, after);
    }

    @Override
    @Transactional
    public void deleteEvent(UUID eventId, AdminEventDeleteRequest request) {
        EventEntity event = findAdminByIdOrThrow(eventId);
        JsonNode before = snapshot(eventMapper.toDetailsResponse(event));

        eventRepository.softDelete(event);
        eventImageCleanup.deleteUploadedImageAfterCommit(event.getImageUrl());

        var changes = new ArrayList<>(ProfileChangeDiff.diff(objectMapper, "event", before, null));
        changes.add(new HistoryChangeEntry("event.deleted", false, true));
        recordHistory(eventId, request.reason(), changes);
    }

    private EventEntity findAdminByIdOrThrow(UUID eventId) {
        return eventRepository.findAdminById(eventId)
            .orElseThrow(() -> new IllegalArgumentException(EVENTS_NOT_FOUND));
    }

    private static AdminEventDetailsResponse toAdminDetails(EventEntity event, EventDetailsResponse details) {
        return new AdminEventDetailsResponse(details, event.getUser().getId());
    }

    private JsonNode snapshot(EventDetailsResponse details) {
        ObjectNode snapshot = objectMapper.valueToTree(details);
        snapshot.remove(SNAPSHOT_IGNORED_FIELDS);
        return snapshot;
    }

    private void recordHistory(UUID eventId, String reason, List<HistoryChangeEntry> changes) {
        if (!changes.isEmpty()) {
            historyService.createHistoryEntry(EntityType.EVENT, eventId, reason, changes);
        }
    }
}
