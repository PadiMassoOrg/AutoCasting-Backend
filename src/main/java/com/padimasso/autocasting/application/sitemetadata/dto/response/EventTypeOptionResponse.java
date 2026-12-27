package com.padimasso.autocasting.application.sitemetadata.dto.response;

import com.padimasso.autocasting.application.sitemetadata.model.EventTypeOptionEntity;

import java.util.UUID;

public record EventTypeOptionResponse(
    UUID id,
    String stringCode,
    String categoryStringCode,
    String placeholderImageUrl
) {
    public static EventTypeOptionResponse from(EventTypeOptionEntity entity) {
        return new EventTypeOptionResponse(
            entity.getId(),
            entity.getStringCode(),
            entity.getCategoryStringCode(),
            entity.getPlaceholderImageUrl()
        );
    }
}
