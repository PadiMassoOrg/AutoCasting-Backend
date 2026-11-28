package com.padimasso.autocasting.application.events.service.impl;

import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.shared.storage.SupabaseStorageClient;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class EventExpirationServiceImplTest {

    private static final String BUCKET = "profile-media-develop";
    private static final String BASE = "https://x.supabase.co/storage/v1/object/public/" + BUCKET + "/";
    private static final String USER_KEY = "events/3f2b8c1e-1d2a-4c5b-9e8f-0a1b2c3d4e5f/1730000000000.webp";
    private static final String PLACEHOLDER_URL = BASE + "autocasting/events/workshop.webp";
    private static final LocalDate TODAY = LocalDate.of(2026, 11, 28);

    @Mock
    private EventRepository eventRepository;

    @Mock
    private SupabaseStorageClient storageClient;

    private EventExpirationServiceImpl service;

    @BeforeEach
    void setUp() {
        service = new EventExpirationServiceImpl(eventRepository, storageClient);
        lenient().when(storageClient.mediaBucket()).thenReturn(BUCKET);
        lenient().when(storageClient.isConfigured()).thenReturn(true);
    }

    private static EventEntity event(String imageUrl) {
        EventEntity event = new EventEntity();
        event.setImageUrl(imageUrl);
        return event;
    }

    @Test
    void deleteExpiredEvents_softDeletesTheEventsAndRemovesTheUploadedImageAndThumbnail() {
        EventEntity uploaded = event(BASE + USER_KEY);
        EventEntity placeholder = event(PLACEHOLDER_URL);
        when(eventRepository.findExpired(TODAY)).thenReturn(List.of(uploaded, placeholder));

        int deleted = service.deleteExpiredEvents(TODAY);

        ArgumentCaptor<List<String>> keys = ArgumentCaptor.forClass(List.class);
        verify(storageClient).deleteObjects(keys.capture());
        assertEquals(List.of(USER_KEY, USER_KEY + ".thumb.webp"), keys.getValue());
        assertEquals(2, deleted);
        assertTrue(uploaded.isDeleted());
        assertTrue(placeholder.isDeleted());
        verify(eventRepository).saveAll(List.of(uploaded, placeholder));
    }

    @Test
    void deleteExpiredEvents_withOnlyPlaceholdersDoesNotCallStorage() {
        EventEntity placeholder = event(PLACEHOLDER_URL);
        when(eventRepository.findExpired(TODAY)).thenReturn(List.of(placeholder));

        int deleted = service.deleteExpiredEvents(TODAY);

        verify(storageClient, never()).deleteObjects(anyList());
        assertEquals(1, deleted);
        assertTrue(placeholder.isDeleted());
    }

    @Test
    void deleteExpiredEvents_withNothingExpiredDoesNothing() {
        when(eventRepository.findExpired(TODAY)).thenReturn(List.of());

        int deleted = service.deleteExpiredEvents(TODAY);

        assertEquals(0, deleted);
        verifyNoInteractions(storageClient);
        verify(eventRepository, never()).saveAll(anyList());
    }

    @Test
    void deleteExpiredEvents_keepsTheEventsWhenStorageFails() {
        EventEntity uploaded = event(BASE + USER_KEY);
        when(eventRepository.findExpired(TODAY)).thenReturn(List.of(uploaded));
        doThrow(new IllegalStateException("boom")).when(storageClient).deleteObjects(anyList());

        assertThrows(IllegalStateException.class, () -> service.deleteExpiredEvents(TODAY));

        assertFalse(uploaded.isDeleted());
        verify(eventRepository, never()).saveAll(anyList());
    }

    @Test
    void deleteExpiredEvents_keepsTheEventsWhenStorageIsNotConfigured() {
        EventEntity uploaded = event(BASE + USER_KEY);
        when(eventRepository.findExpired(TODAY)).thenReturn(List.of(uploaded));
        when(storageClient.isConfigured()).thenReturn(false);

        assertThrows(IllegalStateException.class, () -> service.deleteExpiredEvents(TODAY));

        verify(storageClient, never()).deleteObjects(anyList());
        assertFalse(uploaded.isDeleted());
        verify(eventRepository, never()).saveAll(anyList());
    }
}
