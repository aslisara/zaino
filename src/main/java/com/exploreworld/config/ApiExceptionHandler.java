package com.exploreworld.config;

import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

/**
 * Hataları gerçek durum koduyla ve uygulamanın gösterebileceği bir "message" alanıyla döner.
 * Bu olmadan, girişsiz uçlardaki (kayıt, giriş) hatalar Spring'in /error sayfasına gider ve
 * kullanıcı gerçek nedeni (kısa şifre, kayıtlı e-posta) değil anlamsız bir 401 görür.
 */
@RestControllerAdvice
public class ApiExceptionHandler {

    @ExceptionHandler(ResponseStatusException.class)
    public ResponseEntity<Map<String, Object>> status(ResponseStatusException e) {
        String message = e.getReason() != null ? e.getReason() : "İstek tamamlanamadı";
        return body(e.getStatusCode(), message);
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, Object>> invalid(MethodArgumentNotValidException e) {
        FieldError f = e.getBindingResult().getFieldError();
        return body(HttpStatusCode.valueOf(400), f == null ? "Bilgiler geçersiz" : messageFor(f.getField()));
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<Map<String, Object>> unreadable(HttpMessageNotReadableException e) {
        return body(HttpStatusCode.valueOf(400), "İstek okunamadı");
    }

    static String messageFor(String field) {
        return switch (field) {
            case "email" -> "Geçerli bir e-posta adresi gir";
            case "password", "newPassword" -> "Şifre 8 ile 72 karakter arasında olmalı";
            case "code" -> "E-postandaki kodu yaz";
            case "currentPassword" -> "Mevcut şifreni gir";
            case "displayName" -> "Ad en fazla 80 karakter olabilir";
            default -> "Bilgiler geçersiz: " + field;
        };
    }

    private static ResponseEntity<Map<String, Object>> body(HttpStatusCode status, String message) {
        return ResponseEntity.status(status).body(Map.of("status", status.value(), "message", message));
    }
}
