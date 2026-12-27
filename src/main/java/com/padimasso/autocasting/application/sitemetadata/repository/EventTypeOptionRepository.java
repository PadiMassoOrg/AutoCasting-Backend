package com.padimasso.autocasting.application.sitemetadata.repository;

import com.padimasso.autocasting.application.sitemetadata.model.EventTypeOptionEntity;
import com.padimasso.autocasting.config.jpa.SoftDeleteRepository;

import java.util.UUID;

public interface EventTypeOptionRepository extends SoftDeleteRepository<EventTypeOptionEntity, UUID> {

    boolean existsByPlaceholderImageUrl(String placeholderImageUrl);
}
