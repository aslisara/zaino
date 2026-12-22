package com.exploreworld.user;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Yeni şifre kuralı kayıttakiyle aynı: 8-72 karakter (BCrypt 72 bayttan sonrasını yok sayar). */
public record PasswordChangeRequest(
        @NotBlank String currentPassword,
        @NotBlank @Size(min = 8, max = 72) String newPassword
) {}
