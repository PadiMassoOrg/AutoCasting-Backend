package com.padimasso.autocasting.application.events.util;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class EventImageKeysTest {

    private static final String BUCKET = "profile-media-develop";
    private static final String BASE = "https://x.supabase.co/storage/v1/object/public/" + BUCKET + "/";
    private static final String USER_KEY = "events/3f2b8c1e-1d2a-4c5b-9e8f-0a1b2c3d4e5f/1730000000000.webp";

    @Test
    void isUserEventImageKey_acceptsOnlyFilesDirectlyInsideAUserFolder() {
        assertTrue(EventImageKeys.isUserEventImageKey(USER_KEY));

        assertFalse(EventImageKeys.isUserEventImageKey(null));
        assertFalse(EventImageKeys.isUserEventImageKey("autocasting/events/workshop.webp"));
        assertFalse(EventImageKeys.isUserEventImageKey("events/not-a-uuid/a.webp"));
        assertFalse(EventImageKeys.isUserEventImageKey("events/3f2b8c1e-1d2a-4c5b-9e8f-0a1b2c3d4e5f/nested/a.webp"));
        assertFalse(EventImageKeys.isUserEventImageKey("events/3f2b8c1e-1d2a-4c5b-9e8f-0a1b2c3d4e5f/"));
        assertFalse(EventImageKeys.isUserEventImageKey("talent/3f2b8c1e-1d2a-4c5b-9e8f-0a1b2c3d4e5f/a.webp"));
    }

    @Test
    void uploadedImageKeys_returnsTheImageAndItsThumbnailForAUserUpload() {
        assertEquals(
            List.of(USER_KEY, USER_KEY + ".thumb.webp"),
            EventImageKeys.uploadedImageKeys(BASE + USER_KEY, BUCKET)
        );
    }

    @Test
    void uploadedImageKeys_isEmptyForPlaceholders() {
        assertEquals(List.of(), EventImageKeys.uploadedImageKeys(BASE + "autocasting/events/workshop.webp", BUCKET));
    }

    @Test
    void uploadedImageKeys_isEmptyForAnotherBucketOrHost() {
        String otherBucket = "https://x.supabase.co/storage/v1/object/public/profile-media-public/" + USER_KEY;

        assertEquals(List.of(), EventImageKeys.uploadedImageKeys(otherBucket, BUCKET));
        assertEquals(List.of(), EventImageKeys.uploadedImageKeys("https://example.com/a.webp", BUCKET));
        assertEquals(List.of(), EventImageKeys.uploadedImageKeys(null, BUCKET));
    }
}
