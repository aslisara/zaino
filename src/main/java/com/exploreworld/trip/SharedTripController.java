package com.exploreworld.trip;

import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

/** Herkese açık uç: paylaşma linkini açan kişi üye olmadan geziyi okur (docs/gezi sayfası). */
@RestController
public class SharedTripController {

    private final TripShareService shares;

    public SharedTripController(TripShareService shares) {
        this.shares = shares;
    }

    @GetMapping("/api/shared/{code}")
    public ResponseEntity<SharedTripResponse> read(@PathVariable String code) {
        // Kapatılan link hemen kapansın diye saklanmaz.
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(shares.read(code));
    }
}
