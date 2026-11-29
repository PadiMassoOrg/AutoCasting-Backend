package com.padimasso.autocasting.application.events.dto;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public record EventFilter(
    LocalDate dateFrom,
    LocalDate dateTo,
    List<UUID> eventTypeIds
) {
}
