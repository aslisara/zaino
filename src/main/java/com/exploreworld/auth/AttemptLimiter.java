package com.exploreworld.auth;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Girişsiz uçlarda deneme sınırı: şifre ve kod denemeyi, art arda hesap açmayı yavaşlatır.
 * Sayaçlar bellekte durur; sunucu tek kopya çalıştığı için yeter, yeniden başlayınca sıfırlanır.
 */
@Component
public class AttemptLimiter {

    private static final int MAX_KEYS = 10_000;

    private record Attempts(int count, Instant until) {}

    private final Clock clock;

    /** Uydurma e-postalarla bellek dolmasın diye en eskiler atılır. */
    private final Map<String, Attempts> attempts = new LinkedHashMap<>() {
        @Override
        protected boolean removeEldestEntry(Map.Entry<String, Attempts> eldest) {
            return size() > MAX_KEYS;
        }
    };

    @Autowired
    public AttemptLimiter() {
        this(Clock.systemUTC());
    }

    AttemptLimiter(Clock clock) {
        this.clock = clock;
    }

    /**
     * Denemeyi sonucu bilinmeden önce sayar, böylece aynı anda gönderilen istekler de sınıra takılır.
     * Sınır dolduysa 429 fırlatır.
     */
    public synchronized void start(String key, int max, Duration window) {
        Instant now = clock.instant();
        Attempts current = attempts.get(key);
        if (current == null || !current.until().isAfter(now)) {
            attempts.remove(key);
            attempts.put(key, new Attempts(1, now.plus(window)));
            return;
        }
        if (current.count() >= max) {
            throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,
                    "Çok fazla deneme yapıldı. Biraz sonra tekrar dene.");
        }
        attempts.put(key, new Attempts(current.count() + 1, current.until()));
    }

    /** Yalnız son denemeyi siler; kendi hesabına giren biri öteki hesaplardaki yanlışlarını sıfırlayamaz. */
    public synchronized void takeBack(String key) {
        attempts.computeIfPresent(key, (k, a) -> new Attempts(Math.max(0, a.count() - 1), a.until()));
    }

    public synchronized void clear(String key) {
        attempts.remove(key);
    }
}
