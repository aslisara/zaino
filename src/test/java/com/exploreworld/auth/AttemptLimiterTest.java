package com.exploreworld.auth;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class AttemptLimiterTest {

    private static final Duration WINDOW = Duration.ofMinutes(15);

    private Instant now = Instant.parse("2026-01-01T00:00:00Z");
    private final AttemptLimiter limiter = new AttemptLimiter(new Clock() {
        @Override public ZoneOffset getZone() { return ZoneOffset.UTC; }
        @Override public Clock withZone(java.time.ZoneId zone) { return this; }
        @Override public Instant instant() { return now; }
    });

    private void start() {
        limiter.start("a", 2, WINDOW);
    }

    @Test
    @DisplayName("sınır dolunca durur, süre geçince yeniden açılır")
    void blocksUntilWindowEnds() {
        start();
        start();
        assertThatThrownBy(this::start).isInstanceOf(ResponseStatusException.class);
        assertThatCode(() -> limiter.start("b", 2, WINDOW)).doesNotThrowAnyException();

        now = now.plus(WINDOW);
        assertThatCode(this::start).doesNotThrowAnyException();
    }

    @Test
    @DisplayName("başarılı deneme sayılmaz")
    void takeBack() {
        start();
        start();
        limiter.takeBack("a");
        assertThatCode(this::start).doesNotThrowAnyException();
        assertThatThrownBy(this::start).isInstanceOf(ResponseStatusException.class);
    }
}
