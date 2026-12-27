package com.padimasso.autocasting.application.events.util;

import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class EventImageUrlPolicyTest {

    private static final String SUPABASE_URL = "https://x.supabase.co";
    private static final String BUCKET = "profile-media-develop";
    private static final UUID USER_ID = UUID.fromString("3f2b8c1e-1d2a-4c5b-9e8f-0a1b2c3d4e5f");
    private static final String OWN_FOLDER = SUPABASE_URL + "/storage/v1/object/public/" + BUCKET + "/events/" + USER_ID + "/";

    @Test
    void isOwnUpload_acceptsAFileDirectlyInsideTheUsersEventFolder() {
        assertTrue(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "1730000000000.webp", SUPABASE_URL, BUCKET, USER_ID));
        assertTrue(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "1730000000000.webp", SUPABASE_URL + "/", BUCKET, USER_ID));
    }

    @Test
    void isOwnUpload_rejectsAnotherUsersFolder() {
        String otherUser = SUPABASE_URL + "/storage/v1/object/public/" + BUCKET + "/events/" + UUID.randomUUID() + "/1730000000000.webp";
        assertFalse(EventImageUrlPolicy.isOwnUpload(otherUser, SUPABASE_URL, BUCKET, USER_ID));
    }

    @Test
    void isOwnUpload_rejectsPlaceholdersOtherBucketsAndHosts() {
        assertFalse(EventImageUrlPolicy.isOwnUpload(
            SUPABASE_URL + "/storage/v1/object/public/profile-media-public/autocasting/events/theatre.webp", SUPABASE_URL, BUCKET, USER_ID));
        assertFalse(EventImageUrlPolicy.isOwnUpload(
            SUPABASE_URL + "/storage/v1/object/public/other-bucket/events/" + USER_ID + "/1730000000000.webp", SUPABASE_URL, BUCKET, USER_ID));
        assertFalse(EventImageUrlPolicy.isOwnUpload(
            "https://evil.example.com/storage/v1/object/public/" + BUCKET + "/events/" + USER_ID + "/1730000000000.webp", SUPABASE_URL, BUCKET, USER_ID));
    }

    @Test
    void isOwnUpload_rejectsNestedPathsThumbnailsAndUnexpectedFileNames() {
        assertFalse(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "nested/1730000000000.webp", SUPABASE_URL, BUCKET, USER_ID));
        assertFalse(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "1730000000000.webp.thumb.webp", SUPABASE_URL, BUCKET, USER_ID));
        assertFalse(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "photo.webp", SUPABASE_URL, BUCKET, USER_ID));
        assertFalse(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "1730000000000.webp?x=1", SUPABASE_URL, BUCKET, USER_ID));
    }

    @Test
    void isOwnUpload_rejectsMissingValues() {
        assertFalse(EventImageUrlPolicy.isOwnUpload(null, SUPABASE_URL, BUCKET, USER_ID));
        assertFalse(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "1730000000000.webp", null, BUCKET, USER_ID));
        assertFalse(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "1730000000000.webp", SUPABASE_URL, " ", USER_ID));
        assertFalse(EventImageUrlPolicy.isOwnUpload(OWN_FOLDER + "1730000000000.webp", SUPABASE_URL, BUCKET, null));
    }
}
