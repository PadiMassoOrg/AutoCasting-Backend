package com.padimasso.autocasting.application.events.service;

import com.padimasso.autocasting.application.events.dto.request.EventUpsertRequest;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;

import java.util.UUID;

public interface EventManagementService {
    EventDetailsResponse createEvent(EventUpsertRequest request);

    EventDetailsResponse updateEvent(UUID eventId, EventUpsertRequest request);

    void deleteEvent(UUID eventId);
}
