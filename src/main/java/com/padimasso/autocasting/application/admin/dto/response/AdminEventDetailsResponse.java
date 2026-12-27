package com.padimasso.autocasting.application.admin.dto.response;

import com.fasterxml.jackson.annotation.JsonUnwrapped;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;

import java.util.UUID;

/** The public event details plus the owner, whose folder receives a photo uploaded by an admin. Serialized flat. */
public record AdminEventDetailsResponse(
    @JsonUnwrapped EventDetailsResponse event,
    UUID ownerId
) {
}
