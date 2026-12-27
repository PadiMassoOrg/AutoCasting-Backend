package com.padimasso.autocasting.application.events.util;

import com.padimasso.autocasting.application.shared.storage.SupabasePublicUrls;

import java.util.UUID;
import java.util.regex.Pattern;

/**
 * Event images are never sent to the Backend as files: clients upload them straight to Supabase Storage and send
 * the resulting public URL, which must live in the configured media bucket under the owner's own
 * {@code events/<userId>/<timestamp>.<ext>} path.
 */
public final class EventImageUrlPolicy {

    private static final Pattern FILE_NAME = Pattern.compile("\\d+\\.[A-Za-z0-9]+");

    private EventImageUrlPolicy() {
    }

    public static boolean isOwnUpload(String url, String supabaseUrl, String mediaBucket, UUID userId) {
        String bucketPrefix = SupabasePublicUrls.bucketPrefix(supabaseUrl, mediaBucket);
        if (url == null || bucketPrefix == null || userId == null) return false;

        String prefix = bucketPrefix + "events/" + userId + "/";
        return url.startsWith(prefix) && FILE_NAME.matcher(url.substring(prefix.length())).matches();
    }
}
