package com.exploreworld.country;

import com.exploreworld.country.CountryContent.*;
import com.exploreworld.country.CountryRepository.CountryRow;
import com.exploreworld.country.CountryRepository.ItemRow;
import com.exploreworld.country.CountryRepository.ProfileRow;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Locale;
import java.util.function.Function;

@Service
public class CountryService {

    static final String DEFAULT_LANG = "tr";

    private final CountryRepository repository;
    private final boolean includeUnreviewed;

    public CountryService(CountryRepository repository,
                          @Value("${app.content.include-unreviewed:false}") boolean includeUnreviewed) {
        this.repository = repository;
        this.includeUnreviewed = includeUnreviewed;
    }

    /** İçeriği hazır (ve kontrol edilmiş) ülkeler. */
    public List<CountrySummary> list() {
        return repository.findAll().stream()
                .filter(this::visible)
                .map(c -> new CountrySummary(c.code(), c.nameTr(), c.nameEn()))
                .toList();
    }

    /** İstenen dilde içerik; o dilde metin yoksa Türkçesi döner. */
    public CountryContent get(String rawCode, String rawLang) {
        String code = normalizeCode(rawCode);
        String lang = "en".equalsIgnoreCase(rawLang) ? "en" : DEFAULT_LANG;

        CountryRow country = repository.findByCode(code)
                .filter(this::visible)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Bu ülkenin içeriği henüz hazır değil"));

        ProfileRow profile = repository.findProfile(code, lang).orElse(null);
        if (profile == null && !lang.equals(DEFAULT_LANG)) {
            lang = DEFAULT_LANG;
            profile = repository.findProfile(code, lang).orElse(null);
        }
        if (profile == null) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Bu ülkenin içeriği henüz hazır değil");
        }
        List<ItemRow> items = repository.findItems(code, lang);

        return new CountryContent(
                code,
                lang,
                profile.name(),
                country.speechLang(),
                profile.tagline(),
                new Concept(profile.conceptWord(), profile.conceptPron(), profile.conceptText()),
                new History(profile.historyTitle(), profile.historyIntro(),
                        of(items, "HISTORY", i -> new Moment(i.label(), i.title(), i.body()))),
                new Rules(profile.rulesTitle(), of(items, "RULE", i -> new Rule(i.title(), i.body()))),
                of(items, "RHYTHM", i -> new RhythmItem(i.label(), i.body())),
                profile.foodTitle() == null ? null : new Food(profile.foodTitle(), profile.foodText()),
                of(items, "WORD", i -> new Word(i.label(), i.extra(), i.body())),
                new Turkey(profile.turkeyTitle(), profile.turkeyWordsTitle(),
                        of(items, "TURKEY_WORD", i -> new WordPair(i.label(), i.title())),
                        of(items, "TURKEY_STORY", i -> new Story(i.title(), i.body()))),
                profile.bookTitle() == null ? null : new Recommendation(profile.bookTitle(), profile.bookAuthor()),
                profile.songTitle() == null ? null : new Recommendation(profile.songTitle(), profile.songArtist()));
    }

    private boolean visible(CountryRow c) {
        return c.reviewed() || includeUnreviewed;
    }

    private static String normalizeCode(String raw) {
        if (raw == null || !raw.matches("[A-Za-z]{2}")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Ülke kodu iki harf olmalı (ISO 3166-1)");
        }
        return raw.toUpperCase(Locale.ROOT);
    }

    private static <T> List<T> of(List<ItemRow> items, String kind, Function<ItemRow, T> mapper) {
        return items.stream().filter(i -> kind.equals(i.kind())).map(mapper).toList();
    }
}
