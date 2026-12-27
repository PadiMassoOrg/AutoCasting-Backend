package com.padimasso.autocasting.application.events.controller;

import com.padimasso.autocasting.application.events.dto.EventFilter;
import com.padimasso.autocasting.application.events.dto.request.EventUpsertRequest;
import com.padimasso.autocasting.application.events.dto.response.EventCardResponse;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;
import com.padimasso.autocasting.application.events.service.EventManagementService;
import com.padimasso.autocasting.application.events.service.EventService;
import com.padimasso.autocasting.application.shared.web.SliceResponse;
import com.padimasso.autocasting.config.AppConstants;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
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

@RestController
@RequiredArgsConstructor
@Tag(name = "Events", description = "Public event discovery and the authenticated user's own events.")
@SuppressWarnings("unused")
public class EventController {

    private final EventService eventService;
    private final EventManagementService eventManagementService;

    @Operation(summary = "Search public events (only events that have not ended; overlap with dateFrom/dateTo)")
    @GetMapping(AppConstants.EVENTS_API_URL)
    public SliceResponse<EventCardResponse> searchEvents(
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "8") int size,
        @RequestParam(required = false) LocalDate dateFrom,
        @RequestParam(required = false) LocalDate dateTo,
        @RequestParam(required = false, name = "eventTypeId") List<UUID> eventTypeIds
    ) {
        return eventService.search(new EventFilter(dateFrom, dateTo, eventTypeIds), page, size);
    }

    @Operation(summary = "Search the events created by the authenticated user (same visibility and filters as the catalog, newest created first)")
    @GetMapping(AppConstants.MY_EVENTS_API_URL)
    public SliceResponse<EventCardResponse> searchMyEvents(
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "8") int size,
        @RequestParam(required = false) LocalDate dateFrom,
        @RequestParam(required = false) LocalDate dateTo,
        @RequestParam(required = false, name = "eventTypeId") List<UUID> eventTypeIds
    ) {
        return eventService.searchMine(new EventFilter(dateFrom, dateTo, eventTypeIds), page, size);
    }

    @Operation(summary = "Get a public event by slug")
    @GetMapping(AppConstants.EVENTS_API_URL + "/{slug}")
    public EventDetailsResponse getEvent(@PathVariable String slug) {
        return eventService.getBySlug(slug);
    }

    @Operation(summary = "Create an event owned by the authenticated user", security = @SecurityRequirement(name = "bearerAuth"))
    @PostMapping(AppConstants.EVENTS_API_URL)
    public ResponseEntity<EventDetailsResponse> createEvent(@Valid @RequestBody EventUpsertRequest request) {
        return ResponseEntity.ok(eventManagementService.createEvent(request));
    }

    @Operation(summary = "Update an event of the authenticated user that has not ended", security = @SecurityRequirement(name = "bearerAuth"))
    @PutMapping(AppConstants.EVENTS_API_URL + "/{eventId}")
    public ResponseEntity<EventDetailsResponse> updateEvent(@PathVariable UUID eventId, @Valid @RequestBody EventUpsertRequest request) {
        return ResponseEntity.ok(eventManagementService.updateEvent(eventId, request));
    }

    @Operation(summary = "Delete an event of the authenticated user that has not ended, with its uploaded image", security = @SecurityRequirement(name = "bearerAuth"))
    @DeleteMapping(AppConstants.EVENTS_API_URL + "/{eventId}")
    public ResponseEntity<Void> deleteEvent(@PathVariable UUID eventId) {
        eventManagementService.deleteEvent(eventId);
        return ResponseEntity.noContent().build();
    }
}
