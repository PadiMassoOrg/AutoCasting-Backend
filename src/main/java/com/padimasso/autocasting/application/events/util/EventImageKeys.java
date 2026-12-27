package com.padimasso.autocasting.application.events.util;

import com.padimasso.autocasting.application.shared.storage.SupabasePublicUrls;
import com.padimasso.autocasting.application.talent.util.MediaThumbnails;

import java.util.List;
import java.util.regex.Pattern;

/**
 * Storage keys of the images users upload for their events. Only files directly inside {@code events/<userId>/}
 * are user uploads (an allowlist), so placeholders and any other folder are never deleted by construction.
 */
public final class EventImageKeys {

    private static final Pattern USER_EVENT_IMAGE =
        Pattern.compile("^events/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/[^/]+$");

    private EventImageKeys() {
    }

    public static boolean isUserEventImageKey(String key) {
        return key != null && USER_EVENT_IMAGE.matcher(key).matches();
    }

    // The uploaded image of an event and its listing thumbnail; empty for placeholders and foreign URLs.
    public static List<String> uploadedImageKeys(String imageUrl, String bucket) {
        String key = SupabasePublicUrls.objectKey(imageUrl, bucket);
        return isUserEventImageKey(key) ? MediaThumbnails.withThumbnail(key) : List.of();
    }
}
