package com.exploreworld.auth;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record ForgotPasswordRequest(
        @NotBlank @Size(max = 255) String email,
        @Pattern(regexp = "tr|en") String lang) {

    boolean english() {
        return "en".equals(lang);
    }
}
