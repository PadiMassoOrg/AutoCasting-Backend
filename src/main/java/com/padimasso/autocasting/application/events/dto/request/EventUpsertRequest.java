package com.padimasso.autocasting.application.events.dto.request;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.util.UUID;

public record EventUpsertRequest(
    @NotBlank(message = "events.name.required")
    @Size(max = 120, message = "events.name.max_length")
    String name,
    @NotNull(message = "events.event_type.required")
    UUID eventTypeId,
    @NotNull(message = "events.entry_access.required")
    UUID entryAccessId,
    String ticketUrl,
    @Size(max = 30, message = "events.reservation_phone.max_length")
    String reservationPhone,
    @NotNull(message = "events.start_date.required")
    LocalDate startDate,
    @NotNull(message = "events.end_date.required")
    LocalDate endDate,
    @Size(max = 500, message = "events.dates_info.max_length")
    String datesInfo,
    @NotBlank(message = "events.location.required")
    @Size(max = 255, message = "events.location.max_length")
    String location,
    String imageUrl,
    String description
) {
    @AssertTrue(message = "events.date_range.invalid")
    public boolean isDateRangeValid() {
        return startDate == null || endDate == null || !endDate.isBefore(startDate);
    }
}
