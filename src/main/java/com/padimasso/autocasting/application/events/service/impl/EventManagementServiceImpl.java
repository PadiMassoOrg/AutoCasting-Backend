package com.padimasso.autocasting.application.events.service.impl;

import com.padimasso.autocasting.application.auth.context.AuthContext;
import com.padimasso.autocasting.application.auth.model.UserEntity;
import com.padimasso.autocasting.application.castings.util.CastingDeadlines;
import com.padimasso.autocasting.application.events.dto.request.EventUpsertRequest;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;
import com.padimasso.autocasting.application.events.mapper.EventMapper;
import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.events.service.EventManagementService;
import com.padimasso.autocasting.application.events.service.internal.EventDataApplier;
import com.padimasso.autocasting.application.events.service.internal.EventImageCleanup;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Objects;
import java.util.UUID;

import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_NOT_FOUND;

@Service
@RequiredArgsConstructor
public class EventManagementServiceImpl implements EventManagementService {

    private final EventRepository eventRepository;
    private final EventMapper eventMapper;
    private final AuthContext authContext;
    private final EventDataApplier eventDataApplier;
    private final EventImageCleanup eventImageCleanup;

    @Override
    @Transactional
    public EventDetailsResponse createEvent(EventUpsertRequest request) {
        UserEntity owner = authContext.getCurrentUserOrThrow();

        EventEntity event = EventEntity.builder().user(owner).build();
        eventDataApplier.apply(event, request, owner.getId());

        return eventMapper.toDetailsResponse(eventRepository.save(event));
    }

    @Override
    @Transactional
    public EventDetailsResponse updateEvent(UUID eventId, EventUpsertRequest request) {
        UUID userId = authContext.getCurrentUserOrThrow().getId();
        EventEntity event = findOwnedActiveOrThrow(eventId, userId);
        String previousImageUrl = event.getImageUrl();

        eventDataApplier.apply(event, request, userId);
        EventEntity saved = eventRepository.save(event);

        if (!Objects.equals(previousImageUrl, saved.getImageUrl())) {
            eventImageCleanup.deleteUploadedImageAfterCommit(previousImageUrl);
        }
        return eventMapper.toDetailsResponse(saved);
    }

    @Override
    @Transactional
    public void deleteEvent(UUID eventId) {
        UUID userId = authContext.getCurrentUserOrThrow().getId();
        EventEntity event = findOwnedActiveOrThrow(eventId, userId);
        eventRepository.softDelete(event);
        eventImageCleanup.deleteUploadedImageAfterCommit(event.getImageUrl());
    }

    private EventEntity findOwnedActiveOrThrow(UUID eventId, UUID userId) {
        return eventRepository.findOwnedActive(eventId, userId, CastingDeadlines.today())
            .orElseThrow(() -> new IllegalArgumentException(EVENTS_NOT_FOUND));
    }
}
