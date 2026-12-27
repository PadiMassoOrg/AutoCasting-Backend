package com.padimasso.autocasting.exception;

public final class ErrorMessageKeys {

    public static final String AUTH_ACCESS_DENIED = "auth.access_denied";
    public static final String AUTH_CURRENT_PASSWORD_MISMATCH = "auth.current_password_mismatch";
    public static final String AUTH_INVALID_CREDENTIALS = "auth.invalid_credentials";
    public static final String AUTH_INVALID_PLAN = "auth.invalid_plan";
    public static final String AUTH_INVALID_PRINCIPAL = "auth.invalid_principal";
    public static final String AUTH_INVALID_ROLE = "auth.invalid_role";
    public static final String AUTH_INVALID_TOKEN = "auth.invalid_token";
    public static final String AUTH_NOT_AUTHENTICATED = "auth.not_authenticated";
    public static final String AUTH_PASSWORD_RESET_EXTERNAL = "auth.password_reset_external";
    public static final String AUTH_TOKEN_EXPIRED = "auth.token_expired";
    public static final String AUTH_USER_EXISTS = "auth.user_exists";
    public static final String AUTH_USER_NOT_FOUND = "auth.user_not_found";
    public static final String AUTH_GOOGLE_TOKEN_INVALID = "auth.google_token_invalid";
    public static final String AUTH_GOOGLE_EMAIL_EXISTS_DIFFERENT_PROVIDER = "auth.google_email_exists_different_provider";
    public static final String AUTH_GOOGLE_MOBILE_NOT_CONFIGURED = "auth.google_mobile_not_configured";
    public static final String AUTH_REFRESH_TOKEN_INVALID = "auth.refresh_token_invalid";
    public static final String AUTH_REFRESH_TOKEN_EXPIRED = "auth.refresh_token_expired";
    public static final String AUTH_REFRESH_TOKEN_REVOKED = "auth.refresh_token_revoked";

    public static final String PROFILE_NOT_FOUND = "profile.not_found";

    public static final String GENERAL_DATA_INTEGRITY_VIOLATION = "general.data_integrity_violation";
    public static final String GENERAL_ENDPOINT_NOT_FOUND = "general.endpoint_not_found";
    public static final String GENERAL_INVALID_PARAMETER = "general.invalid_parameter";
    public static final String GENERAL_INVALID_REQUEST_BODY = "general.invalid_request_body";
    public static final String GENERAL_METHOD_NOT_ALLOWED = "general.method_not_allowed";
    public static final String GENERAL_MISSING_PARAMETER = "general.missing_parameter";
    public static final String GENERAL_REQUIRED_ONE = "general.required_one";
    public static final String GENERAL_RESOURCE_NOT_FOUND = "general.resource_not_found";
    public static final String GENERAL_SLUG_REQUIRED = "general.slug_required";
    public static final String GENERAL_ROLE_ID_REQUIRED = "general.role_id_required";
    public static final String GENERAL_IDS_REQUIRED = "general.ids_required";
    public static final String GENERAL_UNEXPECTED = "general.unexpected";
    public static final String ADMIN_USER_UPDATE_NO_CHANGES = "users.detail.edit.no_changes";

    public static final String APPLICATIONS_ALREADY_APPLIED = "applications.already_applied";
    public static final String APPLICATIONS_NOT_FOUND_OR_FORBIDDEN = "applications.not_found_or_forbidden";

    public static final String CASTING_ID_REQUIRED = "casting.id_required";
    public static final String CASTING_AGE_RANGE_INVALID = "casting.age_range_invalid";
    public static final String CASTING_AMOUNT_REQUIRED = "casting.amount_required";
    public static final String CASTING_AMOUNT_NEGATIVE = "casting.amount_negative";
    public static final String CASTING_LOCATION_REQUIRED = "casting.location_required";
    public static final String CASTING_PAY_RATE_TYPE_REQUIRED = "casting.pay_rate_type_required";
    public static final String CASTING_WARDROBE_FITTING_TEXT_REQUIRED = "casting.wardrobe_fitting_text_required";
    public static final String CASTING_ROLE_REQUIRED = "casting.role.required";
    public static final String CASTING_ROLE_NOT_FOUND = "casting.role.not_found";
    public static final String CASTING_ROLE_REMUNERATION_REQUIRED = "casting.role.remuneration.required";
    public static final String CASTING_ROLE_REMUNERATION_NOT_FOUND = "casting.role.remuneration.not_found";
    public static final String CASTING_ROLE_REQUIREMENT_ALREADY_EXISTS = "casting.role.requirement.already_exists";

    public static final String CASTINGS_NOT_FOUND = "castings.not_found";
    public static final String CASTINGS_ONLY_DRAFT_EDITABLE = "castings.only_draft_editable";
    public static final String CASTINGS_ADMIN_NOT_EDITABLE = "castings.admin_not_editable";
    public static final String CASTINGS_ROLE_HAS_SELECTED_APPLICATIONS = "castings.role.has_selected_applications";
    public static final String CASTINGS_LAST_ROLE_REQUIRED = "castings.role.last_role_required";
    public static final String CASTINGS_NOT_PUBLISHABLE = "castings.not_publishable";
    public static final String CASTINGS_DEADLINE_REQUIRED = "castings.deadline_required";
    public static final String CASTINGS_DEADLINE_PASSED = "castings.deadline_passed";

    public static final String PROPOSALS_CASTING_INCOMPLETE = "proposals.casting.incomplete";
    public static final String PROPOSALS_CASTING_DEADLINE_PASSED = "proposals.casting.deadline_passed";
    public static final String PROPOSALS_TYPE_NOT_FOUND = "proposals.type.not_found";
    public static final String PROPOSALS_NOT_FOUND = "proposals.not_found";
    public static final String PROPOSALS_NOT_PENDING = "proposals.not_pending";
    public static final String PROPOSALS_LINK_INVALID = "proposals.link_invalid";
    public static final String PROPOSALS_REQUIREMENT_NOT_MET = "proposals.requirement_not_met";
    public static final String PROPOSALS_SYSTEM_OWNER_MISSING = "proposals.system_owner.missing";
    public static final String EMAIL_UNSUBSCRIBE_LINK_INVALID = "email.unsubscribe.link_invalid";
    public static final String EVENTS_NOT_FOUND = "events.not_found";
    public static final String EVENTS_END_DATE_PAST = "events.end_date.past";
    public static final String EVENTS_RESERVATION_CONTACT_REQUIRED = "events.reservation_contact.required";
    public static final String EVENTS_RESERVATION_CONTACT_INVALID = "events.reservation_contact.invalid";
    public static final String EVENTS_RESERVATION_PHONE_INVALID = "events.reservation_phone.invalid";
    public static final String EVENTS_TICKET_URL_INVALID = "events.ticket_url.invalid";
    public static final String EVENTS_IMAGE_URL_INVALID = "events.image_url.invalid";
    public static final String CASTINGS_INVALID_STATUS_TRANSITION = "castings.invalid_status_transition";
    public static final String CASTINGS_SECTION_NOT_FOUND = "castings.section.not_found";
    public static final String CASTINGS_SECTION_MISMATCH = "castings.section.mismatch";
    public static final String CASTINGS_ROLE_MISMATCH = "castings.role.mismatch";

    private ErrorMessageKeys() {
        throw new IllegalStateException("Utility class");
    }
}
