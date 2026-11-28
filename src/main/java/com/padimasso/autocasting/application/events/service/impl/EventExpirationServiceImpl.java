package com.padimasso.autocasting.application.events.service.impl;

import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.events.service.EventExpirationService;
import com.padimasso.autocasting.application.events.util.EventImageKeys;
import com.padimasso.autocasting.application.shared.storage.SupabaseStorageClient;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class EventExpirationServiceImpl implements EventExpirationService {

    private final EventRepository eventRepository;
    private final SupabaseStorageClient storageClient;

    // Images are removed first: if storage fails nothing is soft deleted and the next run retries, so a
    // deleted event never keeps its image in storage and a live event never points to a removed image.
    @Override
    @Transactional
    public int deleteExpiredEvents(LocalDate today) {
        List<EventEntity> expired = eventRepository.findExpired(today);
        if (expired.isEmpty()) return 0;

        List<String> imageKeys = expired.stream()
            .flatMap(event -> EventImageKeys.uploadedImageKeys(event.getImageUrl(), storageClient.mediaBucket()).stream())
            .toList();

        if (!imageKeys.isEmpty()) {
            if (!storageClient.isConfigured()) {
                throw new IllegalStateException("Supabase media storage is not configured; expired events were not deleted");
            }
            storageClient.deleteObjects(imageKeys);
        }

        expired.forEach(event -> event.setDeleted(true));
        eventRepository.saveAll(expired);
        return expired.size();
    }
}
