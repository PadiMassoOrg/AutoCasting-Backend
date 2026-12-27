package com.padimasso.autocasting.application.events.service.internal;

import com.padimasso.autocasting.application.castings.util.CastingDeadlines;
import com.padimasso.autocasting.application.events.dto.request.EventUpsertRequest;
import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.util.EventImageUrlPolicy;
import com.padimasso.autocasting.application.events.util.EventReservationContact;
import com.padimasso.autocasting.application.shared.util.TextNormalizer;
import com.padimasso.autocasting.application.shared.validation.ValidationPatterns;
import com.padimasso.autocasting.application.sitemetadata.model.EntryAccessOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.model.EventTypeOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.repository.EventTypeOptionRepository;
import com.padimasso.autocasting.application.sitemetadata.service.SiteMetadataResolver;
import com.padimasso.autocasting.config.AppProperties;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.UUID;

import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_END_DATE_PAST;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_IMAGE_URL_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_CONTACT_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_CONTACT_REQUIRED;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_PHONE_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_TICKET_URL_INVALID;

/** Applies an event form to an entity with the same rules for the owner and for an admin. */
@Component
@RequiredArgsConstructor
public class EventDataApplier {

    private final SiteMetadataResolver siteMetadataResolver;
    private final EventTypeOptionRepository eventTypeOptionRepository;
    private final AppProperties appProperties;

    /** {@code ownerId} is the event's owner: an uploaded image must live in that user's folder. */
    public void apply(EventEntity event, EventUpsertRequest request, UUID ownerId) {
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
}
