package com.exploreworld.trip;

import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.nio.charset.StandardCharsets;

/**
 * Herkese açık uç: yetki, URL'deki kısa ömürlü takvim token'ından gelir
 * (takvim uygulamaları Authorization başlığı gönderemez).
 */
@RestController
public class CalendarController {

    private static final MediaType TEXT_CALENDAR = new MediaType("text", "calendar", StandardCharsets.UTF_8);

    private final CalendarTokenService tokens;
    private final TripService trips;

    public CalendarController(CalendarTokenService tokens, TripService trips) {
        this.tokens = tokens;
        this.trips = trips;
    }

    @GetMapping("/api/calendar/{token}.ics")
    public ResponseEntity<String> download(@PathVariable String token) {
        CalendarTokenService.CalendarAccess access = tokens.verify(token)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Link geçersiz veya süresi dolmuş"));
        String ics = trips.calendar(access.userId(), access.tripId());
        return ResponseEntity.ok()
                .contentType(TEXT_CALENDAR)
                .header(HttpHeaders.CONTENT_DISPOSITION, ContentDisposition.attachment()
                        .filename("zaino-trip-" + access.tripId() + ".ics").build().toString())
                .header(HttpHeaders.CACHE_CONTROL, "no-store")
                .body(ics);
    }
}
