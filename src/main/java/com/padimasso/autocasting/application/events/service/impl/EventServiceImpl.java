package com.padimasso.autocasting.application.events.service.impl;

import com.padimasso.autocasting.application.auth.context.AuthContext;
import com.padimasso.autocasting.application.castings.util.CastingDeadlines;
import com.padimasso.autocasting.application.events.dto.EventFilter;
import com.padimasso.autocasting.application.events.dto.response.EventCardResponse;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;
import com.padimasso.autocasting.application.events.mapper.EventMapper;
import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.events.repository.specification.EventSpecs;
import com.padimasso.autocasting.application.events.service.EventService;
import com.padimasso.autocasting.application.shared.web.SliceResponse;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import static com.padimasso.autocasting.config.AppConstants.MAX_PAGE_SIZE;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_NOT_FOUND;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.GENERAL_SLUG_REQUIRED;

@Service
@RequiredArgsConstructor
@SuppressWarnings("unused")
public class EventServiceImpl implements EventService {

    private static final Sort MY_EVENTS_ORDER = Sort.by(Sort.Order.desc("createdAt"), Sort.Order.asc("id"));

    private final EventRepository eventRepository;
    private final EventMapper eventMapper;
    private final AuthContext authContext;

    @Override
    @Transactional
    public SliceResponse<EventCardResponse> search(EventFilter filter, int page, int size) {
        LocalDate today = CastingDeadlines.today();
        return searchCards(EventSpecs.fromFilter(filter, today).and(EventSpecs.catalogOrder(today)), Sort.unsorted(), page, size);
    }

    // Same visibility rule as the catalog (ended events do not exist, not even for their owner), scoped to the
    // events the authenticated user created, regardless of the active profile. Newest created first.
    @Override
    @Transactional
    public SliceResponse<EventCardResponse> searchMine(EventFilter filter, int page, int size) {
        UUID userId = authContext.getCurrentUserOrThrow().getId();
        var spec = EventSpecs.fromFilter(filter, CastingDeadlines.today()).and(EventSpecs.ownedBy(userId));
        return searchCards(spec, MY_EVENTS_ORDER, page, size);
    }

    // The catalog passes Sort.unsorted(): its order is applied by EventSpecs.catalogOrder.
    private SliceResponse<EventCardResponse> searchCards(Specification<EventEntity> spec, Sort sort, int page, int size) {
        int ps = Math.min(Math.max(size, 1), MAX_PAGE_SIZE);

        var result = eventRepository.findAll(spec.and(EventSpecs.fetchEventType()), PageRequest.of(page, ps, sort));

        List<EventCardResponse> items = result.getContent().stream()
            .map(eventMapper::toCardResponse)
            .toList();

        return new SliceResponse<>(items, result.hasNext(), page, ps, result.getTotalElements());
    }

    @Override
    @Transactional
    public EventDetailsResponse getBySlug(String slug) {
        if (slug == null || slug.isBlank()) throw new IllegalArgumentException(GENERAL_SLUG_REQUIRED);

        return eventRepository.findPublicBySlug(slug.trim(), CastingDeadlines.today())
            .map(eventMapper::toDetailsResponse)
            .orElseThrow(() -> new IllegalArgumentException(EVENTS_NOT_FOUND));
    }
}
