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
import com.padimasso.autocasting.application.events.util.EventImageKeys;
import com.padimasso.autocasting.application.events.util.EventImageUrlPolicy;
import com.padimasso.autocasting.application.events.util.EventReservationContact;
import com.padimasso.autocasting.application.shared.storage.SupabaseStorageClient;
import com.padimasso.autocasting.application.shared.util.TextNormalizer;
import com.padimasso.autocasting.application.shared.validation.ValidationPatterns;
import com.padimasso.autocasting.application.sitemetadata.model.EntryAccessOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.model.EventTypeOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.repository.EventTypeOptionRepository;
import com.padimasso.autocasting.application.sitemetadata.service.SiteMetadataResolver;
import com.padimasso.autocasting.config.AppProperties;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.List;
import java.util.Objects;
import java.util.UUID;

import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_END_DATE_PAST;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_IMAGE_URL_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_NOT_FOUND;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_CONTACT_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_CONTACT_REQUIRED;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_PHONE_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_TICKET_URL_INVALID;

@Slf4j
@Service
@RequiredArgsConstructor
public class EventManagementServiceImpl implements EventManagementService {

    private final EventRepository eventRepository;
    private final EventMapper eventMapper;
    private final AuthContext authContext;
    private final SiteMetadataResolver siteMetadataResolver;
    private final EventTypeOptionRepository eventTypeOptionRepository;
    private final SupabaseStorageClient storageClient;
    private final AppProperties appProperties;

    @Override
    @Transactional
    public EventDetailsResponse createEvent(EventUpsertRequest request) {
        UserEntity owner = authContext.getCurrentUserOrThrow();

        EventEntity event = EventEntity.builder().user(owner).build();
        applyEventData(event, request, owner.getId());

        return eventMapper.toDetailsResponse(eventRepository.save(event));
    }

    @Override
    @Transactional
    public EventDetailsResponse updateEvent(UUID eventId, EventUpsertRequest request) {
        UUID userId = authContext.getCurrentUserOrThrow().getId();
        EventEntity event = findOwnedActiveOrThrow(eventId, userId);
        String previousImageUrl = event.getImageUrl();

        applyEventData(event, request, userId);
        EventEntity saved = eventRepository.save(event);

        if (!Objects.equals(previousImageUrl, saved.getImageUrl())) {
            deleteUploadedImageAfterCommit(previousImageUrl);
        }
        return eventMapper.toDetailsResponse(saved);
    }

    @Override
    @Transactional
    public void deleteEvent(UUID eventId) {
        UUID userId = authContext.getCurrentUserOrThrow().getId();
        EventEntity event = findOwnedActiveOrThrow(eventId, userId);
        eventRepository.softDelete(event);
        deleteUploadedImageAfterCommit(event.getImageUrl());
    }

    private EventEntity findOwnedActiveOrThrow(UUID eventId, UUID userId) {
        return eventRepository.findOwnedActive(eventId, userId, CastingDeadlines.today())
            .orElseThrow(() -> new IllegalArgumentException(EVENTS_NOT_FOUND));
    }

    private void applyEventData(EventEntity event, EventUpsertRequest request, UUID ownerId) {
        if (request.endDate().isBefore(CastingDeadlines.today())) {
            throw new IllegalArgumentException(EVENTS_END_DATE_PAST);
        }

        EventTypeOptionEntity eventType = siteMetadataResolver.resolveEventTypeOrThrow(request.eventTypeId());
        EntryAccessOptionEntity entryAccess = siteMetadataResolver.resolveEntryAccessOrThrow(request.entryAccessId());
        String imageUrl = resolveImageUrl(request.imageUrl(), eventType, ownerId, event.getImageUrl());
        ReservationContact contact = resolveReservationContact(entryAccess, request.ticketUrl(), request.reservationPhone());

        event.setName(TextNormalizer.normalizeNullable(request.name()));
        event.setEventType(eventType);
        event.setEntryAccess(entryAccess);
        event.setTicketUrl(contact.ticketUrl());
        event.setReservationPhone(contact.phone());
        event.setStartDate(request.startDate());
        event.setEndDate(request.endDate());
        event.setDatesInfo(TextNormalizer.normalizeNullable(request.datesInfo()));
        event.setLocation(TextNormalizer.normalizeNullable(request.location()));
        event.setImageUrl(imageUrl);
        event.setDescription(TextNormalizer.normalizeNullable(request.description()));
    }

    // A placeholder sent back by an edit form counts as "no own image", so a type change swaps it.
    private String resolveImageUrl(String rawImageUrl, EventTypeOptionEntity eventType, UUID ownerId, String currentImageUrl) {
        String imageUrl = TextNormalizer.normalizeNullable(rawImageUrl);
        if (imageUrl == null || eventTypeOptionRepository.existsByPlaceholderImageUrl(imageUrl)) {
            return eventType.getPlaceholderImageUrl();
        }
        if (imageUrl.equals(currentImageUrl)) return imageUrl;

        var supabase = appProperties.getSupabase();
        if (!EventImageUrlPolicy.isOwnUpload(imageUrl, supabase.getUrl(), supabase.getMediaBucket(), ownerId)) {
            throw new IllegalArgumentException(EVENTS_IMAGE_URL_INVALID);
        }
        return imageUrl;
    }

    private static ReservationContact resolveReservationContact(EntryAccessOptionEntity entryAccess, String rawTicketUrl, String rawPhone) {
        if (!EventReservationContact.isRequiredFor(entryAccess.getStringCode())) return new ReservationContact(null, null);

        String ticketUrl = TextNormalizer.normalizeNullable(rawTicketUrl);
        String phone = TextNormalizer.normalizeNullable(rawPhone);
        if (ticketUrl == null && phone == null) throw new IllegalArgumentException(EVENTS_RESERVATION_CONTACT_REQUIRED);
        if (ticketUrl != null && phone != null) throw new IllegalArgumentException(EVENTS_RESERVATION_CONTACT_INVALID);
        if (ticketUrl != null && !ticketUrl.matches(ValidationPatterns.HTTP_URL)) {
            throw new IllegalArgumentException(EVENTS_TICKET_URL_INVALID);
        }
        if (phone != null && !phone.matches(ValidationPatterns.PHONE)) {
            throw new IllegalArgumentException(EVENTS_RESERVATION_PHONE_INVALID);
        }
        return new ReservationContact(ticketUrl, phone);
    }

    private record ReservationContact(String ticketUrl, String phone) {
    }

    // After commit: a failed save never points to a removed file; a Storage failure only leaves an orphan.
    private void deleteUploadedImageAfterCommit(String imageUrl) {
        List<String> keys = EventImageKeys.uploadedImageKeys(imageUrl, storageClient.mediaBucket());
        if (keys.isEmpty()) return;

        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                deleteObjects(keys);
            }
        });
    }

    private void deleteObjects(List<String> keys) {
        if (!storageClient.isConfigured()) {
            log.warn("Supabase media storage is not configured; event image {} was not deleted", keys);
            return;
        }
        try {
            storageClient.deleteObjects(keys);
        } catch (Exception ex) {
            log.warn("Could not delete event image {} from Supabase", keys, ex);
        }
    }
}
