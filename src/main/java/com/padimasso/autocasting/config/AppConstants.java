package com.padimasso.autocasting.config;

import java.util.UUID;

public class AppConstants {

    public static final String BASE_API_URL = "/api/v1";

    // Internal Usage:
    public static final int MAX_PAGE_SIZE = 20;

    // Test
    public static final String TEST_API_URL = BASE_API_URL + "/test";
    public static final String TEST_ACTOR_API_URL = TEST_API_URL + "/actor";
    public static final String TEST_CASTINERA_API_URL = TEST_API_URL + "/castinera";
    // Authentication
    public static final String REGISTER_API_URL = BASE_API_URL + "/auth/register";
    public static final String LOGIN_API_URL = BASE_API_URL + "/auth/login";
    public static final String ADMIN_LOGIN_API_URL = BASE_API_URL + "/admin/auth/login";
    public static final String ME_API_URL = BASE_API_URL + "/auth/me";
    public static final String ONBOARDING_API_URL = BASE_API_URL + "/auth/onboarding";
    public static final String FORGOT_PASS_URL = BASE_API_URL + "/auth/forgot-password";
    public static final String RESET_PASS_URL = BASE_API_URL + "/auth/reset-password";
    public static final String CHANGE_PASS_URL = BASE_API_URL + "/auth/change-password";
    public static final String GOOGLE_MOBILE_LOGIN_API_URL = BASE_API_URL + "/auth/google/mobile";
    public static final String REFRESH_API_URL = BASE_API_URL + "/auth/refresh";
    public static final String LOGOUT_API_URL = BASE_API_URL + "/auth/logout";
    // Site Metadata
    public static final String SITE_METADATA_URL = BASE_API_URL + "/sitemetadata";
    public static final String SITE_METADATA_VERSION_URL = SITE_METADATA_URL + "/version";
    // Database
    public static final String TALENT_DATABASE_API_URL = BASE_API_URL + "/talent-database";
    public static final String CASTING_DATABASE_API_URL = BASE_API_URL + "/castings-database";
    // Events
    public static final String EVENTS_API_URL = BASE_API_URL + "/events";
    public static final String MY_EVENTS_API_URL = EVENTS_API_URL + "/mine";
    // Talent
    public static final String TALENT_PROFILE_API_URL = BASE_API_URL + "/talent";
    public static final String TALENT_CASTING_APPLICATIONS_URL = TALENT_PROFILE_API_URL + "/applications";
    public static final String CREDIT_API_URL = BASE_API_URL + "/credit";
    public static final String EDUCATION_API_URL = BASE_API_URL + "/education";
    public static final String TALENT_CASTING_APPLICATION_URL = BASE_API_URL + "/apply";
    // Employer
    public static final String EMPLOYER_PROFILE_API_URL = BASE_API_URL + "/employer";
    public static final String EMPLOYER_CASTINGS_URL = BASE_API_URL + "/employer/castings";
    public static final String EMPLOYER_CASTINGS_EMPTY_URL = EMPLOYER_CASTINGS_URL + "/empty";
    public static final String EMPLOYER_CASTING_URL = BASE_API_URL + "/employer/casting";
    public static final String EMPLOYER_CASTING_APPLICATIONS_URL = BASE_API_URL + "/employer/applications";
    // Admin
    public static final String ADMIN_API_URL = BASE_API_URL + "/admin";
    public static final String ADMIN_USERS_API_URL = ADMIN_API_URL + "/users";
    public static final String ADMIN_CASTINGS_API_URL = ADMIN_API_URL + "/castings";
    public static final String ADMIN_CASTING_API_URL = ADMIN_CASTINGS_API_URL + "/{castingId}";
    public static final String ADMIN_CASTING_HISTORY_API_URL = ADMIN_CASTING_API_URL + "/history";
    public static final String ADMIN_CASTING_STATUS_API_URL = ADMIN_CASTING_API_URL + "/status";
    public static final String ADMIN_CASTING_DETAILS_API_URL = ADMIN_CASTINGS_API_URL + "/{slug}/details";
    public static final String ADMIN_CASTING_ROLES_API_URL = ADMIN_CASTINGS_API_URL + "/roles";
    public static final String ADMIN_CASTING_ROLE_API_URL = ADMIN_CASTING_ROLES_API_URL + "/{roleId}";
    public static final String ADMIN_CASTING_ROLE_DUPLICATE_API_URL = ADMIN_CASTING_ROLE_API_URL + "/duplicate";
    public static final String ADMIN_EVENTS_API_URL = ADMIN_API_URL + "/events";
    public static final String ADMIN_EVENT_API_URL = ADMIN_EVENTS_API_URL + "/{eventId}";
    public static final String ADMIN_EVENT_DETAILS_API_URL = ADMIN_EVENTS_API_URL + "/{slug}/details";
    public static final String ADMIN_EVENTS_DELETE_EXPIRED_API_URL = ADMIN_EVENTS_API_URL + "/delete-expired";
    public static final String ADMIN_CASTINGS_CLOSE_EXPIRED_API_URL = ADMIN_CASTINGS_API_URL + "/close-expired";
    public static final String ADMIN_USER_TALENT_PROFILE_API_URL = ADMIN_USERS_API_URL + "/{userId}/profiles/talent";
    public static final String ADMIN_USER_TALENT_MEDIA_API_URL = ADMIN_USER_TALENT_PROFILE_API_URL + "/media/{slot}";
    public static final String ADMIN_USER_EMPLOYER_PROFILE_API_URL = ADMIN_USERS_API_URL + "/{userId}/profiles/employer";
    public static final String ADMIN_USER_SUSPENSION_API_URL = ADMIN_USERS_API_URL + "/{userId}/suspension";
    public static final String ADMIN_USERS_BULK_EMAILS_API_URL = ADMIN_USERS_API_URL + "/bulk/emails";
    public static final String ADMIN_EMAIL_TYPES_API_URL = ADMIN_API_URL + "/emails/types";
    public static final String ADMIN_HISTORY_API_URL = ADMIN_API_URL + "/history";
    public static final String ADMIN_HISTORY_ENTITY_API_URL = ADMIN_HISTORY_API_URL + "/{entityType}/{entityId}";
    public static final String ADMIN_PROPOSALS_API_URL = ADMIN_API_URL + "/proposals";
    public static final String ADMIN_PROPOSAL_API_URL = ADMIN_PROPOSALS_API_URL + "/{proposalId}";
    public static final String ADMIN_PROPOSAL_REGENERATE_LINK_API_URL = ADMIN_PROPOSAL_API_URL + "/regenerate-link";
    public static final String ADMIN_PROPOSALS_CASTINGS_API_URL = ADMIN_PROPOSALS_API_URL + "/castings";
    public static final String ADMIN_PROPOSAL_CASTING_API_URL = ADMIN_PROPOSALS_CASTINGS_API_URL + "/{proposalId}";
    // Casting - Public and Employer
    public static final String CASTING_DETAILS_URL = BASE_API_URL + "/casting";
    public static final String CASTING_ROLE_URL = CASTING_DETAILS_URL + "/role";
    public static final String CASTING_ROLE_ROLES_URL = CASTING_ROLE_URL + "/roles";
    // Proposals - Public
    public static final String PROPOSALS_API_URL = BASE_API_URL + "/proposals";
    public static final String PROPOSAL_API_URL = PROPOSALS_API_URL + "/{token}";
    public static final String PROPOSAL_ATTACH_API_URL = PROPOSAL_API_URL + "/attach";
    public static final String PROPOSAL_CLAIM_API_URL = PROPOSAL_API_URL + "/claim";
    public static final String PROPOSAL_CLAIM_RESULT_API_URL = PROPOSAL_API_URL + "/claim-result";
    // Email preferences - Public
    public static final String EMAIL_PREFERENCES_API_URL = BASE_API_URL + "/email-preferences";
    public static final String EMAIL_UNSUBSCRIBE_API_URL = EMAIL_PREFERENCES_API_URL + "/{token}/unsubscribe";
    public static final int EMAIL_RESEND_COOLDOWN_DAYS = 10;
    // Legal
    public static final String LEGAL_CURRENT_DOCUMENT_API_URL = BASE_API_URL + "/legal/current";
    public static final String LEGAL_REQUIREMENTS_API_URL = BASE_API_URL + "/legal/requirements";
    public static final String LEGAL_ACCEPT_DOCUMENT_API_URL = BASE_API_URL + "/legal/accept";
    public static final String LEGAL_ACCEPT_CURRENT_API_URL = BASE_API_URL + "/legal/accept-current";
    // Security
    public static final String ISSUER = "Auto-Casting";
    public static final String SECRET = "jxgEQeXHuPq8VdbyYFNkANdudQ53YUn4";
    public static final long EXPIRATION_TIME = 900; // 900 = 15min
    public static final long REFRESH_TOKEN_EXPIRATION_TIME = 2_592_000; // 30 days, in seconds
    public static final long RESET_PASSWORD_EXPIRATION_TIME = 900; // 15min
    public static final long RESET_PASSWORD_EXPIRATION_TIME_MIN = 15; // 15min
    // Company
    public static final String SUPPORT_EMAIL = "info@autocasting.app";
    // Gender
    public static final String GENDER_OPTION_INDISTINCT = "sitemetadata.gender.indistinct";
    // Casting
    public static final String CASTING_STATUS_DRAFT = "sitemetadata.casting_status.draft";
    public static final String CASTING_STATUS_PUBLISHED = "sitemetadata.casting_status.published";
    public static final String CASTING_STATUS_CLOSED = "sitemetadata.casting_status.closed";
    public static final String CASTING_STATUS_PAUSED = "sitemetadata.casting_status.paused";
    public static final String CASTING_STATUS_ARCHIVED = "sitemetadata.casting_status.archived";
    public static final String CASTING_MODALITY_ON_SITE = "sitemetadata.casting_modality.on_site";
    public static final String CASTING_MODALITY_AUTOCASTING = "sitemetadata.casting_modality.autocasting";
    public static final String PAY_RATE_TYPE_UNPAID = "sitemetadata.pay_rate_type.unpaid";
    public static final String PAY_RATE_TYPE_TO_BE_AGREED = "sitemetadata.pay_rate_type.to_be_agreed";
    public static final String CURRENCY_ARS = "sitemetadata.currency.ars";
    // Proposals
    public static final String PROPOSAL_TYPE_CASTING = "sitemetadata.proposal_type.casting";
    public static final UUID PROPOSALS_SYSTEM_USER_ID = UUID.fromString("00000000-0000-0000-0000-000000000a01");
    public static final UUID PROPOSALS_SYSTEM_EMPLOYER_PROFILE_ID = UUID.fromString("00000000-0000-0000-0000-000000000a02");
    // Events
    public static final String ENTRY_ACCESS_FREE_WITH_RESERVATION = "sitemetadata.entry_access.free_with_reservation";
    public static final String ENTRY_ACCESS_ONLINE = "sitemetadata.entry_access.online";
    // Application
    public static final String CASTING_APPLICATION_STATUS_BLANK = "sitemetadata.application_status.blank";
    public static final String CASTING_APPLICATION_STATUS_VIEWED = "sitemetadata.application_status.viewed";
    public static final String CASTING_APPLICATION_STATUS_PRESELECTED = "sitemetadata.application_status.preselected";
    public static final String CASTING_APPLICATION_STATUS_SELECTED = "sitemetadata.application_status.selected";
    public static final String CASTING_APPLICATION_STATUS_NOT_PROCEEDING = "sitemetadata.application_status.not_proceeding";

    private AppConstants() {
        throw new IllegalStateException("Utility class");
    }
}
