package com.padimasso.autocasting.application.events.service.internal;

import com.padimasso.autocasting.application.events.util.EventImageKeys;
import com.padimasso.autocasting.application.shared.storage.SupabaseStorageClient;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.List;

/** Removes an event's uploaded image from Storage. Placeholders and seed images are never removed. */
@Slf4j
@Component
@RequiredArgsConstructor
public class EventImageCleanup {

    private final SupabaseStorageClient storageClient;

    // After commit: a failed save never points to a removed file; a Storage failure only leaves an orphan.
    public void deleteUploadedImageAfterCommit(String imageUrl) {
        List<String> keys = EventImageKeys.uploadedImageKeys(imageUrl, storageClient.mediaBucket());
        if (keys.isEmpty()) return;

        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                deleteObjects(keys);
            }
        });
    }

    private void deleteObjects(List<String> keys) {
        if (!storageClient.isConfigured()) {
            log.warn("Supabase media storage is not configured; event image {} was not deleted", keys);
            return;
        }
        try {
            storageClient.deleteObjects(keys);
        } catch (Exception ex) {
            log.warn("Could not delete event image {} from Supabase", keys, ex);
        }
    }
}
