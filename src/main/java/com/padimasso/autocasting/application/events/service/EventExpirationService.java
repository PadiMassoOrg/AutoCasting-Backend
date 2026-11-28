package com.padimasso.autocasting.application.events.service;

import java.time.LocalDate;

public interface EventExpirationService {
    // Soft deletes the events that ended before today and removes their uploaded images from storage.
    // Returns how many events were deleted.
    int deleteExpiredEvents(LocalDate today);
}
