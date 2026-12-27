package com.padimasso.autocasting.application.admin.service;

import com.padimasso.autocasting.application.admin.dto.request.AdminEventDeleteRequest;
import com.padimasso.autocasting.application.admin.dto.request.AdminEventUpdateRequest;
import com.padimasso.autocasting.application.admin.dto.response.AdminDeleteExpiredEventsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventDetailsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventRowResponse;
import com.padimasso.autocasting.application.common.dto.PageResponse;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public interface AdminEventService {
    PageResponse<AdminEventRowResponse> listEvents(
        int page, int size, String q, LocalDate dateFrom, LocalDate dateTo, List<UUID> eventTypeIds
    );
    AdminEventDetailsResponse getEventDetailsBySlug(String slug);
    AdminDeleteExpiredEventsResponse deleteExpiredEvents();
    AdminEventDetailsResponse updateEvent(UUID eventId, AdminEventUpdateRequest request);
    void deleteEvent(UUID eventId, AdminEventDeleteRequest request);
}
