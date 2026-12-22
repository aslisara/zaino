package com.exploreworld.country;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/** Ülkenin Ruhu içeriği. Veritabanından okunur, AI kullanmaz ve günlük AI hakkından düşmez. */
@RestController
@RequestMapping("/api/countries")
public class CountryController {

    private final CountryService service;

    public CountryController(CountryService service) {
        this.service = service;
    }

    @GetMapping
    public List<CountrySummary> list() {
        return service.list();
    }

    @GetMapping("/{code}")
    public CountryContent get(@PathVariable String code, @RequestParam(defaultValue = "tr") String lang) {
        return service.get(code, lang);
    }
}
