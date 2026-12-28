package com.exploreworld.trip;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.util.List;

@RestController
@RequestMapping("/api/trips")
public class TripController {

    private final TripService service;
    private final CalendarTokenService calendarTokens;
    private final TripShareService shares;

    public TripController(TripService service, CalendarTokenService calendarTokens,
                          TripShareService shares) {
        this.service = service;
        this.calendarTokens = calendarTokens;
        this.shares = shares;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public TripResponse create(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody TripCreateRequest request) {
        return service.create(userId(jwt), request);
    }

    @GetMapping
    public List<TripSummary> list(@AuthenticationPrincipal Jwt jwt) {
        return service.list(userId(jwt));
    }

    @GetMapping("/{id}")
    public TripResponse get(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
        return service.get(userId(jwt), id);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
        service.delete(userId(jwt), id);
    }

    @PutMapping("/{id}/start-date")
    public TripResponse setStartDate(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id,
                                     @RequestBody TripDateRequest request) {
        return service.setStartDate(userId(jwt), id, request);
    }

    /**
     * Telefon takvimine ekleme için kısa ömürlü, sadece bu gezinin .ics dosyasını
     * indirmeye yetkili bir link üretir. Takvim uygulamaları Authorization başlığı
     * gönderemediği için yetki linkin içindeki imzalı token ile taşınır.
     */
    @PostMapping("/{id}/calendar-link")
    public CalendarLinkResponse calendarLink(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
        Long userId = userId(jwt);
        service.requireCalendarReady(userId, id);
        CalendarTokenService.IssuedToken token = calendarTokens.issue(userId, id);
        String url = ServletUriComponentsBuilder.fromCurrentContextPath()
                .path("/api/calendar/{token}.ics")
                .buildAndExpand(token.value())
                .toUriString();
        return new CalendarLinkResponse(url, token.expiresAt());
    }

    /** Geziyi linkle paylaşıma açar; zaten açıksa aynı link kalır. */
    @PostMapping("/{id}/share")
    public TripResponse share(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
        return shares.open(userId(jwt), id);
    }

    /** Paylaşımı kapatır; gönderilmiş link bir daha açılmaz. */
    @DeleteMapping("/{id}/share")
    public TripResponse unshare(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
        return shares.close(userId(jwt), id);
    }

    @PostMapping("/{id}/stops")
    @ResponseStatus(HttpStatus.CREATED)
    public TripResponse addStop(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id,
                                @Valid @RequestBody StopRequest request) {
        return service.addStop(userId(jwt), id, request);
    }

    @PutMapping("/{id}/stops/{stopId}/move")
    public TripResponse moveStop(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id,
                                 @PathVariable Long stopId, @Valid @RequestBody MoveRequest request) {
        return service.moveStop(userId(jwt), id, stopId, request);
    }

    @DeleteMapping("/{id}/stops/{stopId}")
    public TripResponse deleteStop(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id,
                                   @PathVariable Long stopId) {
        return service.deleteStop(userId(jwt), id, stopId);
    }

    private Long userId(Jwt jwt) {
        return Long.valueOf(jwt.getSubject());
    }
}