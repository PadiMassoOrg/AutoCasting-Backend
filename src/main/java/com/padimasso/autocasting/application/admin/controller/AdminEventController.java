package com.padimasso.autocasting.application.admin.controller;

import com.padimasso.autocasting.application.admin.dto.request.AdminEventDeleteRequest;
import com.padimasso.autocasting.application.admin.dto.request.AdminEventUpdateRequest;
import com.padimasso.autocasting.application.admin.dto.response.AdminDeleteExpiredEventsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventDetailsResponse;
import com.padimasso.autocasting.application.admin.dto.response.AdminEventRowResponse;
import com.padimasso.autocasting.application.admin.service.AdminEventService;
import com.padimasso.autocasting.application.common.dto.PageResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import static com.padimasso.autocasting.config.AppConstants.ADMIN_EVENTS_API_URL;
import static com.padimasso.autocasting.config.AppConstants.ADMIN_EVENT_API_URL;
import static com.padimasso.autocasting.config.AppConstants.ADMIN_EVENTS_DELETE_EXPIRED_API_URL;
import static com.padimasso.autocasting.config.AppConstants.ADMIN_EVENT_DETAILS_API_URL;

@RestController
@RequiredArgsConstructor
@Tag(name = "Admin", description = "Administrative event endpoints.")
public class AdminEventController {

    private final AdminEventService adminEventService;

    @Operation(
        summary = "List events (paginated)",
        description = "Returns every event that is not deleted, including ended ones, for administrative review.",
        security = @SecurityRequirement(name = "bearerAuth")
    )
    @GetMapping(ADMIN_EVENTS_API_URL)
    public PageResponse<AdminEventRowResponse> listEvents(
        @Parameter(description = "Page index, starting from 0.") @RequestParam(defaultValue = "0") int page,
        @Parameter(description = "Page size.") @RequestParam(defaultValue = "20") int size,
        @Parameter(description = "Free text search over event name and slug.") @RequestParam(required = false) String q,
        @Parameter(description = "Only events that end on or after this date.") @RequestParam(required = false) LocalDate dateFrom,
        @Parameter(description = "Only events that start on or before this date.") @RequestParam(required = false) LocalDate dateTo,
        @Parameter(description = "Event type IDs (sitemetadata).") @RequestParam(required = false, name = "eventTypeId")
        List<UUID> eventTypeIds
    ) {
        return adminEventService.listEvents(page, size, q, dateFrom, dateTo, eventTypeIds);
    }

    @Operation(
        summary = "Get event details for admin",
        description = "Returns the same event details as the public endpoint plus the owner's ID, even when the event already ended.",
        security = @SecurityRequirement(name = "bearerAuth")
    )
    @GetMapping(ADMIN_EVENT_DETAILS_API_URL)
    public AdminEventDetailsResponse getEventDetails(@Parameter(description = "Event slug.") @PathVariable String slug) {
        return adminEventService.getEventDetailsBySlug(slug);
    }

    @Operation(
        summary = "Delete expired events",
        description = "Soft deletes every event that ended before today (Buenos Aires date) and removes its uploaded image "
            + "from storage. Placeholder images are never removed. Ended events are already hidden from the public "
            + "catalog, so this only cleans up data and storage.",
        security = @SecurityRequirement(name = "bearerAuth")
    )
    @PostMapping(ADMIN_EVENTS_DELETE_EXPIRED_API_URL)
    public AdminDeleteExpiredEventsResponse deleteExpiredEvents() {
        return adminEventService.deleteExpiredEvents();
    }

    @Operation(
        summary = "Update an event",
        description = "Replaces any event that is not deleted, ended ones included, with the owner's rules: the end date "
            + "can't be in the past and a new image must be uploaded to the owner's folder. The replaced image is "
            + "removed from storage after the save. Records the history entry with the admin's reason.",
        security = @SecurityRequirement(name = "bearerAuth")
    )
    @PutMapping(ADMIN_EVENT_API_URL)
    public AdminEventDetailsResponse updateEvent(
        @Parameter(description = "Event ID.") @PathVariable UUID eventId,
        @Valid @RequestBody AdminEventUpdateRequest request
    ) {
        return adminEventService.updateEvent(eventId, request);
    }

    @Operation(
        summary = "Delete an event",
        description = "Soft deletes any event that is not deleted, ended ones included, and removes its uploaded image "
            + "from storage after the save. Placeholder images are never removed. Records the history entry with the "
            + "admin's reason.",
        security = @SecurityRequirement(name = "bearerAuth")
    )
    @DeleteMapping(ADMIN_EVENT_API_URL)
    public void deleteEvent(
        @Parameter(description = "Event ID.") @PathVariable UUID eventId,
        @Valid @RequestBody AdminEventDeleteRequest request
    ) {
        adminEventService.deleteEvent(eventId, request);
    }
}
