package com.padimasso.autocasting.application.admin.service.impl;

import com.padimasso.autocasting.application.admin.dto.response.AdminDeleteExpiredEventsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventRowResponse;
import com.padimasso.autocasting.application.admin.mapper.AdminEventMapper;
import com.padimasso.autocasting.application.admin.repository.specification.AdminEventSpecs;
import com.padimasso.autocasting.application.events.repository.specification.EventSpecs;
import com.padimasso.autocasting.application.admin.service.AdminEventService;
import com.padimasso.autocasting.application.castings.util.CastingDeadlines;
import com.padimasso.autocasting.application.common.dto.PageResponse;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;
import com.padimasso.autocasting.application.events.mapper.EventMapper;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.events.service.EventExpirationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import static com.padimasso.autocasting.config.AppConstants.MAX_PAGE_SIZE;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_NOT_FOUND;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.GENERAL_SLUG_REQUIRED;

@Service
@RequiredArgsConstructor
@Slf4j
public class AdminEventServiceImpl implements AdminEventService {

    private final EventRepository eventRepository;
    private final AdminEventMapper adminEventMapper;
    private final EventMapper eventMapper;
    private final EventExpirationService eventExpirationService;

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
    public EventDetailsResponse getEventDetailsBySlug(String slug) {
        if (slug == null || slug.isBlank()) throw new IllegalArgumentException(GENERAL_SLUG_REQUIRED);

        return eventRepository.findAdminBySlug(slug.trim())
            .map(eventMapper::toDetailsResponse)
            .orElseThrow(() -> new IllegalArgumentException(EVENTS_NOT_FOUND));
    }

    @Override
    public AdminDeleteExpiredEventsResponse deleteExpiredEvents() {
        var today = CastingDeadlines.today();
        int deletedCount = eventExpirationService.deleteExpiredEvents(today);
        log.info("Expired events cleanup executed. trigger=admin, date={}, deletedEvents={}", today, deletedCount);
        return new AdminDeleteExpiredEventsResponse(deletedCount);
    }
}
