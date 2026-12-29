package com.exploreworld.auth;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ResetPasswordRequest(
        @NotBlank @Size(max = 255) String email,
        @NotBlank @Size(max = 40) String code,
        @NotBlank @Size(min = 8, max = 72) String newPassword) {}
