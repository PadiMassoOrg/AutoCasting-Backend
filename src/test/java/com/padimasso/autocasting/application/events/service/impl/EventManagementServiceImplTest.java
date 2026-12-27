package com.padimasso.autocasting.application.events.service.impl;

import com.padimasso.autocasting.application.auth.context.AuthContext;
import com.padimasso.autocasting.application.auth.model.UserEntity;
import com.padimasso.autocasting.application.castings.util.CastingDeadlines;
import com.padimasso.autocasting.application.events.dto.request.EventUpsertRequest;
import com.padimasso.autocasting.application.events.dto.response.EventDetailsResponse;
import com.padimasso.autocasting.application.events.mapper.EventMapper;
import com.padimasso.autocasting.application.events.model.EventEntity;
import com.padimasso.autocasting.application.events.repository.EventRepository;
import com.padimasso.autocasting.application.events.service.internal.EventDataApplier;
import com.padimasso.autocasting.application.events.service.internal.EventImageCleanup;
import com.padimasso.autocasting.application.shared.storage.SupabaseStorageClient;
import com.padimasso.autocasting.application.sitemetadata.model.EntryAccessOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.model.EventTypeOptionEntity;
import com.padimasso.autocasting.application.sitemetadata.model.SiteMetadataBase;
import com.padimasso.autocasting.application.sitemetadata.repository.EventTypeOptionRepository;
import com.padimasso.autocasting.application.sitemetadata.service.SiteMetadataResolver;
import com.padimasso.autocasting.config.AppProperties;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_END_DATE_PAST;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_IMAGE_URL_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_NOT_FOUND;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_CONTACT_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_CONTACT_REQUIRED;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_RESERVATION_PHONE_INVALID;
import static com.padimasso.autocasting.exception.ErrorMessageKeys.EVENTS_TICKET_URL_INVALID;
import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class EventManagementServiceImplTest {

    private static final String SUPABASE_URL = "https://x.supabase.co";
    private static final String BUCKET = "profile-media-develop";
    private static final String PLACEHOLDERS = SUPABASE_URL + "/storage/v1/object/public/profile-media-public/autocasting/events/";
    private static final String STAGE = PLACEHOLDERS + "stage.webp";
    private static final String GUITAR = PLACEHOLDERS + "guitar.webp";
    private static final UUID OWNER_ID = UUID.fromString("3f2b8c1e-1d2a-4c5b-9e8f-0a1b2c3d4e5f");
    private static final String OWNER_FOLDER = SUPABASE_URL + "/storage/v1/object/public/" + BUCKET + "/events/" + OWNER_ID + "/";
    private static final String OLD_IMAGE = OWNER_FOLDER + "1730000000000.webp";
    private static final String NEW_IMAGE = OWNER_FOLDER + "1740000000000.webp";
    private static final List<String> OLD_IMAGE_KEYS = List.of(
        "events/" + OWNER_ID + "/1730000000000.webp",
        "events/" + OWNER_ID + "/1730000000000.webp.thumb.webp"
    );

    @Mock
    private EventRepository eventRepository;

    @Mock
    private AuthContext authContext;

    @Mock
    private SiteMetadataResolver siteMetadataResolver;

    @Mock
    private EventTypeOptionRepository eventTypeOptionRepository;

    @Mock
    private SupabaseStorageClient storageClient;

    private EventManagementServiceImpl service;
    private UserEntity owner;
    private EventTypeOptionEntity theatre;
    private EventTypeOptionEntity music;
    private EntryAccessOptionEntity free;
    private EntryAccessOptionEntity freeWithReservation;
    private EntryAccessOptionEntity online;

    @BeforeEach
    void setUp() {
        TransactionSynchronizationManager.initSynchronization();

        AppProperties appProperties = new AppProperties();
        appProperties.getSupabase().setUrl(SUPABASE_URL);
        appProperties.getSupabase().setMediaBucket(BUCKET);
        service = new EventManagementServiceImpl(
            eventRepository,
            new EventMapper(),
            authContext,
            new EventDataApplier(siteMetadataResolver, eventTypeOptionRepository, appProperties),
            new EventImageCleanup(storageClient)
        );

        owner = UserEntity.builder().id(OWNER_ID).email("owner@example.com").build();
        theatre = option(new EventTypeOptionEntity(), "sitemetadata.event_type.theatre");
        theatre.setPlaceholderImageUrl(STAGE);
        music = option(new EventTypeOptionEntity(), "sitemetadata.event_type.music");
        music.setPlaceholderImageUrl(GUITAR);
        free = option(new EntryAccessOptionEntity(), "sitemetadata.entry_access.free");
        freeWithReservation = option(new EntryAccessOptionEntity(), "sitemetadata.entry_access.free_with_reservation");
        online = option(new EntryAccessOptionEntity(), "sitemetadata.entry_access.online");

        lenient().when(authContext.getCurrentUserOrThrow()).thenReturn(owner);
        lenient().when(siteMetadataResolver.resolveEventTypeOrThrow(theatre.getId())).thenReturn(theatre);
        lenient().when(siteMetadataResolver.resolveEventTypeOrThrow(music.getId())).thenReturn(music);
        lenient().when(siteMetadataResolver.resolveEntryAccessOrThrow(free.getId())).thenReturn(free);
        lenient().when(siteMetadataResolver.resolveEntryAccessOrThrow(freeWithReservation.getId())).thenReturn(freeWithReservation);
        lenient().when(siteMetadataResolver.resolveEntryAccessOrThrow(online.getId())).thenReturn(online);
        lenient().when(eventTypeOptionRepository.existsByPlaceholderImageUrl(anyString()))
            .thenAnswer(invocation -> List.of(STAGE, GUITAR).contains(invocation.<String>getArgument(0)));
        lenient().when(eventRepository.save(any(EventEntity.class))).thenAnswer(invocation -> invocation.getArgument(0));
        lenient().when(storageClient.mediaBucket()).thenReturn(BUCKET);
        lenient().when(storageClient.isConfigured()).thenReturn(true);
    }

    @AfterEach
    void tearDown() {
        TransactionSynchronizationManager.clearSynchronization();
    }

    private static <T extends SiteMetadataBase> T option(T option, String code) {
        option.setId(UUID.randomUUID());
        option.setStringCode(code);
        option.setCategoryStringCode(code.substring(0, code.lastIndexOf('.')));
        return option;
    }

    private static void commit() {
        TransactionSynchronizationManager.getSynchronizations().forEach(TransactionSynchronization::afterCommit);
    }

    private EventUpsertRequest request(EventTypeOptionEntity type, EntryAccessOptionEntity access, String ticketUrl, LocalDate end, String imageUrl) {
        return request(type, access, ticketUrl, null, end, imageUrl);
    }

    private EventUpsertRequest request(
        EventTypeOptionEntity type, EntryAccessOptionEntity access, String ticketUrl, String phone, LocalDate end, String imageUrl
    ) {
        LocalDate today = CastingDeadlines.today();
        return new EventUpsertRequest(
            "  Muestra de teatro  ",
            type.getId(),
            access.getId(),
            ticketUrl,
            phone,
            today,
            end == null ? today.plusDays(2) : end,
            " ",
            "Teatro San Martín",
            imageUrl,
            "Una muestra"
        );
    }

    private EventUpsertRequest request(EventTypeOptionEntity type, String imageUrl) {
        return request(type, free, null, null, imageUrl);
    }

    private EventEntity existingEvent(EventTypeOptionEntity type, String imageUrl) {
        return EventEntity.builder()
            .id(UUID.randomUUID())
            .user(owner)
            .slug("E-ABCD1234")
            .name("Viejo nombre")
            .eventType(type)
            .entryAccess(free)
            .startDate(CastingDeadlines.today())
            .endDate(CastingDeadlines.today().plusDays(1))
            .location("Otro lugar")
            .imageUrl(imageUrl)
            .build();
    }

    private EventEntity givenOwnedEvent(EventTypeOptionEntity type, String imageUrl) {
        EventEntity event = existingEvent(type, imageUrl);
        when(eventRepository.findOwnedActive(event.getId(), OWNER_ID, CastingDeadlines.today())).thenReturn(Optional.of(event));
        return event;
    }

    private EventEntity savedEvent() {
        ArgumentCaptor<EventEntity> captor = ArgumentCaptor.forClass(EventEntity.class);
        verify(eventRepository).save(captor.capture());
        return captor.getValue();
    }

    @Test
    void createEvent_savesTheEventForTheAuthenticatedUserWithNormalizedData() {
        EventDetailsResponse response = service.createEvent(request(theatre, free, "https://tickets.example.com", null, NEW_IMAGE));

        EventEntity saved = savedEvent();
        assertSame(owner, saved.getUser());
        assertEquals("Muestra de teatro", saved.getName());
        assertSame(theatre, saved.getEventType());
        assertSame(free, saved.getEntryAccess());
        assertNull(saved.getTicketUrl());
        assertNull(saved.getDatesInfo());
        assertEquals(NEW_IMAGE, saved.getImageUrl());
        assertEquals("Muestra de teatro", response.name());
        assertEquals("sitemetadata.event_type.theatre", response.eventType().stringCode());
    }

    @Test
    void createEvent_usesThePlaceholderOfTheTypeWhenThereIsNoImage() {
        service.createEvent(request(music, null));
        assertEquals(GUITAR, savedEvent().getImageUrl());
    }

    @Test
    void createEvent_usesThePlaceholderOfTheSelectedTypeWhenAnotherPlaceholderIsSent() {
        service.createEvent(request(music, STAGE));
        assertEquals(GUITAR, savedEvent().getImageUrl());
    }

    @Test
    void createEvent_keepsTheTicketUrlForOnlineAccess() {
        service.createEvent(request(theatre, online, " https://tickets.example.com ", null, null));

        EventEntity saved = savedEvent();
        assertEquals("https://tickets.example.com", saved.getTicketUrl());
        assertNull(saved.getReservationPhone());
    }

    @Test
    void createEvent_keepsTheReservationPhoneForFreeWithReservation() {
        service.createEvent(request(theatre, freeWithReservation, null, " +54 11 5555-0101 ", null, null));

        EventEntity saved = savedEvent();
        assertNull(saved.getTicketUrl());
        assertEquals("+54 11 5555-0101", saved.getReservationPhone());
    }

    @Test
    void createEvent_dropsTheContactForAccessWithoutReservation() {
        service.createEvent(request(theatre, free, "https://tickets.example.com", "+54 11 5555 0101", null, null));

        EventEntity saved = savedEvent();
        assertNull(saved.getTicketUrl());
        assertNull(saved.getReservationPhone());
    }

    @Test
    void createEvent_requiresExactlyOneValidContactForReservationAccess() {
        IllegalArgumentException missing = assertThrows(IllegalArgumentException.class,
            () -> service.createEvent(request(theatre, freeWithReservation, " ", " ", null, null)));
        assertEquals(EVENTS_RESERVATION_CONTACT_REQUIRED, missing.getMessage());

        IllegalArgumentException both = assertThrows(IllegalArgumentException.class,
            () -> service.createEvent(request(theatre, online, "https://tickets.example.com", "+54 11 5555 0101", null, null)));
        assertEquals(EVENTS_RESERVATION_CONTACT_INVALID, both.getMessage());

        IllegalArgumentException invalidUrl = assertThrows(IllegalArgumentException.class,
            () -> service.createEvent(request(theatre, online, "tickets.example.com", null, null)));
        assertEquals(EVENTS_TICKET_URL_INVALID, invalidUrl.getMessage());

        IllegalArgumentException invalidPhone = assertThrows(IllegalArgumentException.class,
            () -> service.createEvent(request(theatre, freeWithReservation, null, "llamar al teatro", null, null)));
        assertEquals(EVENTS_RESERVATION_PHONE_INVALID, invalidPhone.getMessage());

        verify(eventRepository, never()).save(any());
    }

    @Test
    void createEvent_rejectsAnEndDateBeforeToday() {
        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class,
            () -> service.createEvent(request(theatre, free, null, CastingDeadlines.today().minusDays(1), null)));

        assertEquals(EVENTS_END_DATE_PAST, ex.getMessage());
        verify(eventRepository, never()).save(any());
    }

    @Test
    void createEvent_rejectsAnImageOutsideTheOwnersEventFolder() {
        String otherUserImage = SUPABASE_URL + "/storage/v1/object/public/" + BUCKET + "/events/" + UUID.randomUUID() + "/1740000000000.webp";

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class,
            () -> service.createEvent(request(theatre, otherUserImage)));

        assertEquals(EVENTS_IMAGE_URL_INVALID, ex.getMessage());
        verify(eventRepository, never()).save(any());
    }

    @Test
    void updateEvent_keepsTheOwnImageWhenTheTypeChanges() {
        EventEntity event = givenOwnedEvent(theatre, OLD_IMAGE);

        service.updateEvent(event.getId(), request(music, OLD_IMAGE));
        commit();

        assertEquals("Muestra de teatro", event.getName());
        assertSame(music, event.getEventType());
        assertEquals(OLD_IMAGE, event.getImageUrl());
        verify(storageClient, never()).deleteObjects(anyList());
    }

    @Test
    void updateEvent_swapsThePlaceholderWhenTheTypeChanges() {
        EventEntity event = givenOwnedEvent(theatre, STAGE);

        service.updateEvent(event.getId(), request(music, STAGE));
        commit();

        assertEquals(GUITAR, event.getImageUrl());
        verify(storageClient, never()).deleteObjects(anyList());
    }

    @Test
    void updateEvent_keepsAnUnchangedImageThatIsNotAnUpload() {
        String seedImage = SUPABASE_URL + "/storage/v1/object/public/profile-media-public/autocasting/demo.jpeg";
        EventEntity event = givenOwnedEvent(theatre, seedImage);

        service.updateEvent(event.getId(), request(theatre, seedImage));
        commit();

        assertEquals(seedImage, event.getImageUrl());
        verify(storageClient, never()).deleteObjects(anyList());
    }

    @Test
    void updateEvent_deletesTheReplacedUploadOnlyAfterTheCommit() {
        EventEntity event = givenOwnedEvent(theatre, OLD_IMAGE);

        service.updateEvent(event.getId(), request(theatre, NEW_IMAGE));

        assertEquals(NEW_IMAGE, event.getImageUrl());
        verify(storageClient, never()).deleteObjects(anyList());

        commit();
        verify(storageClient).deleteObjects(OLD_IMAGE_KEYS);
    }

    @Test
    void updateEvent_removingTheOwnImageFallsBackToThePlaceholderAndDeletesTheUpload() {
        EventEntity event = givenOwnedEvent(theatre, OLD_IMAGE);

        service.updateEvent(event.getId(), request(theatre, null));
        commit();

        assertEquals(STAGE, event.getImageUrl());
        verify(storageClient).deleteObjects(OLD_IMAGE_KEYS);
    }

    @Test
    void updateEvent_rejectsANewImageOutsideTheOwnersEventFolder() {
        EventEntity event = givenOwnedEvent(theatre, OLD_IMAGE);

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class,
            () -> service.updateEvent(event.getId(), request(theatre, "https://example.com/image.webp")));
        commit();

        assertEquals(EVENTS_IMAGE_URL_INVALID, ex.getMessage());
        verify(eventRepository, never()).save(any());
        verify(storageClient, never()).deleteObjects(anyList());
    }

    @Test
    void updateEvent_failsWithNotFoundForEventsTheUserDoesNotOwnOrThatEnded() {
        UUID eventId = UUID.randomUUID();
        when(eventRepository.findOwnedActive(eventId, OWNER_ID, CastingDeadlines.today())).thenReturn(Optional.empty());

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class,
            () -> service.updateEvent(eventId, request(theatre, NEW_IMAGE)));

        assertEquals(EVENTS_NOT_FOUND, ex.getMessage());
        verify(eventRepository, never()).save(any());
    }

    @Test
    void deleteEvent_softDeletesAndRemovesTheUploadOnlyAfterTheCommit() {
        EventEntity event = givenOwnedEvent(theatre, OLD_IMAGE);

        service.deleteEvent(event.getId());

        verify(eventRepository).softDelete(event);
        verify(storageClient, never()).deleteObjects(anyList());

        commit();
        verify(storageClient).deleteObjects(OLD_IMAGE_KEYS);
    }

    @Test
    void deleteEvent_neverDeletesPlaceholders() {
        EventEntity event = givenOwnedEvent(theatre, STAGE);

        service.deleteEvent(event.getId());
        commit();

        verify(eventRepository).softDelete(event);
        verify(storageClient, never()).deleteObjects(anyList());
    }

    @Test
    void deleteEvent_keepsTheDeletionWhenStorageFailsAfterTheCommit() {
        EventEntity event = givenOwnedEvent(theatre, OLD_IMAGE);
        doThrow(new IllegalStateException("storage down")).when(storageClient).deleteObjects(anyList());

        service.deleteEvent(event.getId());

        assertDoesNotThrow(EventManagementServiceImplTest::commit);
        verify(eventRepository).softDelete(event);
    }

    @Test
    void deleteEvent_skipsStorageWhenItIsNotConfigured() {
        EventEntity event = givenOwnedEvent(theatre, OLD_IMAGE);
        when(storageClient.isConfigured()).thenReturn(false);

        service.deleteEvent(event.getId());
        commit();

        verify(eventRepository).softDelete(event);
        verify(storageClient, never()).deleteObjects(anyList());
    }

    @Test
    void deleteEvent_failsWithNotFoundForEventsTheUserDoesNotOwnOrThatEnded() {
        UUID eventId = UUID.randomUUID();
        when(eventRepository.findOwnedActive(eventId, OWNER_ID, CastingDeadlines.today())).thenReturn(Optional.empty());

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class, () -> service.deleteEvent(eventId));

        assertEquals(EVENTS_NOT_FOUND, ex.getMessage());
        verify(eventRepository, never()).softDelete(any());
    }
}
