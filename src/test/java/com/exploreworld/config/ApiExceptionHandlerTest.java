package com.exploreworld.config;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import static org.assertj.core.api.Assertions.assertThat;

class ApiExceptionHandlerTest {

    private final ApiExceptionHandler handler = new ApiExceptionHandler();

    @Test
    @DisplayName("kayıtlı e-posta 409 ve okunur mesajla döner")
    void keepsStatusAndReason() {
        var res = handler.status(new ResponseStatusException(HttpStatus.CONFLICT, "Bu e-posta zaten kayıtlı"));

        assertThat(res.getStatusCode()).isEqualTo(HttpStatus.CONFLICT);
        assertThat(res.getBody()).containsEntry("message", "Bu e-posta zaten kayıtlı");
    }

    @Test
    @DisplayName("alan hataları Türkçe mesaja çevrilir")
    void fieldMessages() {
        assertThat(ApiExceptionHandler.messageFor("password")).isEqualTo("Şifre 8 ile 72 karakter arasında olmalı");
        assertThat(ApiExceptionHandler.messageFor("email")).isEqualTo("Geçerli bir e-posta adresi gir");
        assertThat(ApiExceptionHandler.messageFor("other")).startsWith("Bilgiler geçersiz");
    }
}
