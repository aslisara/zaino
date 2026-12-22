package com.exploreworld.daily;

import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class DailyPlaceController {

    private final DailyPlaceService service;

    public DailyPlaceController(DailyPlaceService service) {
        this.service = service;
    }

    @GetMapping("/api/daily-place")
    public ResponseEntity<DailyPlace> today() {
        return ResponseEntity.ok().cacheControl(CacheControl.noCache()).body(service.today());
    }

    @GetMapping("/api/daily-places/{id}")
    public DailyPlace get(@PathVariable long id) {
        return service.get(id);
    }
}
