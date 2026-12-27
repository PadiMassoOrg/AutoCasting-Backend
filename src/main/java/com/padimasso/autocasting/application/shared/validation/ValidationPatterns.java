package com.padimasso.autocasting.application.shared.validation;

public final class ValidationPatterns {

    private ValidationPatterns() {
    }

    public static final String HTTP_URL = "^(https?://).+";
    public static final String PHONE = "^\\+?[0-9 ()-]{6,30}$";
}
