package com.padimasso.autocasting.application.admin.service;

import com.padimasso.autocasting.application.admin.dto.response.AdminDeleteExpiredEventsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventRowResponse;
import com.padimasso.autocasting.application.common.dto.PageResponse;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public interface AdminEventService {
    PageResponse<AdminEventRowResponse> listEvents(
        int page, int size, String q, LocalDate dateFrom, LocalDate dateTo, List<UUID> eventTypeIds
    );
    EventDetailsResponse getEventDetailsBySlug(String slug);
    AdminDeleteExpiredEventsResponse deleteExpiredEvents();
}
