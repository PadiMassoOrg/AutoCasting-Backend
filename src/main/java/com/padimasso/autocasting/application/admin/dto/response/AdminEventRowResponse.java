package com.padimasso.autocasting.application.admin.dto.response;

import com.padimasso.autocasting.application.sitemetadata.dto.response.SiteMetadataObject;

import java.time.LocalDate;
import java.util.UUID;

public record AdminEventRowResponse(
    UUID id,
    String slug,
    String name,
    SiteMetadataObject eventType,
    LocalDate startDate,
    LocalDate endDate,
    UUID ownerId,
    String ownerEmail
) {
}
