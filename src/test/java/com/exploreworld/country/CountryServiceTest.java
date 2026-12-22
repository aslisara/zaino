package com.exploreworld.country;

import com.exploreworld.country.CountryRepository.CountryRow;
import com.exploreworld.country.CountryRepository.ItemRow;
import com.exploreworld.country.CountryRepository.ProfileRow;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class CountryServiceTest {

    private final CountryRepository repository = mock(CountryRepository.class);

    private static final CountryRow ITALY = new CountryRow("IT", "İtalya", "Italy", "it-IT", true);

    private static ProfileRow profile(String name) {
        return new ProfileRow(name, "tagline", "Campanilismo", "kampanilizmo", "concept", "h", "intro", "r",
                "t", "tw", "Carbonara", "food", "Kitap", "Yazar", "Şarkı", "Sanatçı");
    }

    private CountryService service(boolean includeUnreviewed) {
        return new CountryService(repository, includeUnreviewed);
    }

    @Test
    @DisplayName("listeler türe göre ayrılır ve sırası korunur")
    void groupsItemsByKind() {
        when(repository.findByCode("IT")).thenReturn(Optional.of(ITALY));
        when(repository.findProfile("IT", "tr")).thenReturn(Optional.of(profile("İtalya")));
        when(repository.findItems("IT", "tr")).thenReturn(List.of(
                new ItemRow("HISTORY", "1861", "Birleşme", "metin", null),
                new ItemRow("HISTORY", "1946", "Cumhuriyet", "metin", null),
                new ItemRow("RHYTHM", "08.00", null, "espresso", null),
                new ItemRow("RULE", null, "Cappuccino", "sabah", null),
                new ItemRow("TURKEY_STORY", null, "Galata", "1348", null),
                new ItemRow("TURKEY_WORD", "piazza", "piyasa", null, null),
                new ItemRow("WORD", "Abbiocco", null, "uyku", "abbyokko")));

        CountryContent c = service(false).get("it", "tr");

        assertThat(c.code()).isEqualTo("IT");
        assertThat(c.speechLang()).isEqualTo("it-IT");
        assertThat(c.history().moments()).extracting(CountryContent.Moment::year).containsExactly("1861", "1946");
        assertThat(c.rhythm()).containsExactly(new CountryContent.RhythmItem("08.00", "espresso"));
        assertThat(c.rules().items()).containsExactly(new CountryContent.Rule("Cappuccino", "sabah"));
        assertThat(c.words()).containsExactly(new CountryContent.Word("Abbiocco", "abbyokko", "uyku"));
        assertThat(c.turkey().words()).containsExactly(new CountryContent.WordPair("piazza", "piyasa"));
        assertThat(c.turkey().stories()).containsExactly(new CountryContent.Story("Galata", "1348"));
        assertThat(c.book()).isEqualTo(new CountryContent.Recommendation("Kitap", "Yazar"));
    }

    @Test
    @DisplayName("İngilizce metin yoksa Türkçesi döner")
    void fallsBackToTurkish() {
        when(repository.findByCode("IT")).thenReturn(Optional.of(ITALY));
        when(repository.findProfile("IT", "en")).thenReturn(Optional.empty());
        when(repository.findProfile("IT", "tr")).thenReturn(Optional.of(profile("İtalya")));
        when(repository.findItems("IT", "tr")).thenReturn(List.of());

        CountryContent c = service(false).get("IT", "en");

        assertThat(c.lang()).isEqualTo("tr");
        assertThat(c.name()).isEqualTo("İtalya");
    }

    @Test
    @DisplayName("tanınmayan dil Türkçe sayılır")
    void unknownLangIsTurkish() {
        when(repository.findByCode("IT")).thenReturn(Optional.of(ITALY));
        when(repository.findProfile("IT", "tr")).thenReturn(Optional.of(profile("İtalya")));
        when(repository.findItems("IT", "tr")).thenReturn(List.of());

        assertThat(service(false).get("IT", "de").lang()).isEqualTo("tr");
    }

    @Test
    @DisplayName("kontrol edilmemiş içerik ayar açık değilse gizlenir")
    void unreviewedHidden() {
        CountryRow draft = new CountryRow("IT", "İtalya", "Italy", "it-IT", false);
        when(repository.findByCode("IT")).thenReturn(Optional.of(draft));
        when(repository.findAll()).thenReturn(List.of(draft));

        assertThat(service(false).list()).isEmpty();
        assertThatThrownBy(() -> service(false).get("IT", "tr"))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
        assertThat(service(true).list()).containsExactly(new CountrySummary("IT", "İtalya", "Italy"));
    }

    @Test
    @DisplayName("bilinmeyen ülke 404, geçersiz kod 400 ve veritabanına gidilmez")
    void unknownAndInvalidCodes() {
        when(repository.findByCode("FR")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service(true).get("FR", "tr"))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
        assertThatThrownBy(() -> service(true).get("ITA", "tr"))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.BAD_REQUEST));
        assertThatThrownBy(() -> service(true).get("1'", "tr")).isInstanceOf(ResponseStatusException.class);
        verify(repository, never()).findByCode("ITA");
    }
}
