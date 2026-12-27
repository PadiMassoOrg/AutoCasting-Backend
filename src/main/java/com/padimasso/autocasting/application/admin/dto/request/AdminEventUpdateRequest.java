package com.padimasso.autocasting.application.admin.dto.request;

import com.padimasso.autocasting.application.events.dto.request.EventUpsertRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

/** Replaces an event's data on behalf of an admin; the reason is stored in the history entry. */
public record AdminEventUpdateRequest(
    @NotBlank(message = "validation.required")
    String reason,
    @NotNull(message = "validation.required") @Valid EventUpsertRequest event
) {
}
