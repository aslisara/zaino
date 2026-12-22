package com.exploreworld.daily;

import com.exploreworld.daily.DailyPlaceRepository.LinkRow;
import com.exploreworld.daily.DailyPlaceRepository.PlaceRow;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class DailyPlaceServiceTest {

    private final DailyPlaceRepository repo = mock(DailyPlaceRepository.class);

    private static PlaceRow place(long id, boolean reviewed) {
        return new PlaceRow(id, (int) id, "PLACE", "Yer " + id, "Ülke", 0, 0, "bilgi", "", "https://x", reviewed, null);
    }

    private DailyPlaceService at(String instant, boolean includeUnreviewed) {
        return new DailyPlaceService(repo, includeUnreviewed, Clock.fixed(Instant.parse(instant), ZoneOffset.UTC));
    }

    private void published(PlaceRow... rows) {
        when(repo.findWithPhotos("PLACE")).thenReturn(List.of(rows));
        when(repo.findPhotos(anyLong())).thenReturn(List.of(new DailyPlace.Photo("u", null, "Foto", "CC BY-SA 4.0", "l", "p")));
        when(repo.findLinks(anyLong())).thenReturn(List.of());
    }

    @Test
    @DisplayName("başlangıç gününde ilk yer, ertesi gün ikincisi, liste bitince baştan")
    void rotatesByDay() {
        published(place(1, true), place(2, true), place(3, true));

        assertThat(at("2026-01-01T10:00:00Z", false).today().id()).isEqualTo(1);
        assertThat(at("2026-01-02T10:00:00Z", false).today().id()).isEqualTo(2);
        assertThat(at("2026-01-04T10:00:00Z", false).today().id()).isEqualTo(1);
    }

    @Test
    @DisplayName("gün Türkiye saatine göre değişir")
    void turkishMidnight() {
        published(place(1, true), place(2, true));

        // 1 Ocak 21:30 UTC = 2 Ocak 00:30 Türkiye saati
        assertThat(at("2026-01-01T21:30:00Z", false).today().id()).isEqualTo(2);
        assertThat(at("2026-01-01T20:30:00Z", false).today().id()).isEqualTo(1);
    }

    @Test
    @DisplayName("kontrol edilmemiş yerler ayar kapalıyken sıraya girmez")
    void skipsUnreviewed() {
        published(place(1, false), place(2, true));

        assertThat(at("2026-01-01T10:00:00Z", false).today().id()).isEqualTo(2);
        assertThat(at("2026-01-02T10:00:00Z", false).today().id()).isEqualTo(2);
        assertThat(at("2026-01-01T10:00:00Z", true).today().id()).isEqualTo(1);
    }

    @Test
    @DisplayName("yayında yer yoksa 404")
    void nothingPublished() {
        published(place(1, false));

        assertThatThrownBy(() -> at("2026-05-01T10:00:00Z", false).today())
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
    }

    @Test
    @DisplayName("devam bağlantıları yalnızca yayındaki yerlere verilir; boş uyarı null döner")
    void linksOnlyToPublished() {
        published(place(1, true));
        when(repo.findLinks(1L)).thenReturn(List.of(new LinkRow(2, "Aynı fikir"), new LinkRow(3, "Kayadan")));
        when(repo.findById(2L)).thenReturn(Optional.of(place(2, true)));
        when(repo.findById(3L)).thenReturn(Optional.of(place(3, false)));

        DailyPlace p = at("2026-01-01T10:00:00Z", false).today();

        assertThat(p.links()).extracting(DailyPlace.Link::id).containsExactly(2L);
        assertThat(p.links().get(0).reason()).isEqualTo("Aynı fikir");
        assertThat(p.links().get(0).photoUrl()).isEqualTo("u");
        assertThat(p.warning()).isNull();
    }
}
