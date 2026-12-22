package com.exploreworld.daily;

import com.exploreworld.daily.DailyPlaceRepository.PlaceRow;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;

/**
 * Günün yeri. Gün Türkiye saatine göre değişir ve herkes aynı gün aynı yeri görür.
 * Sıra: sabit bir başlangıç gününden bu yana geçen gün sayısının, yayındaki yer sayısına
 * bölümünden kalan. Liste bitince baştan başlar; araya yer eklenirse sonraki günler kayar.
 * AI kullanılmaz, veritabanından okunur.
 */
@Service
public class DailyPlaceService {

    static final ZoneId TURKEY = ZoneId.of("Europe/Istanbul");
    static final LocalDate EPOCH = LocalDate.of(2026, 1, 1);
    static final String KIND = "PLACE";

    private final DailyPlaceRepository repository;
    private final boolean includeUnreviewed;
    private final Clock clock;

    @Autowired
    public DailyPlaceService(DailyPlaceRepository repository,
                             @Value("${app.content.include-unreviewed:false}") boolean includeUnreviewed) {
        this(repository, includeUnreviewed, Clock.system(TURKEY));
    }

    DailyPlaceService(DailyPlaceRepository repository, boolean includeUnreviewed, Clock clock) {
        this.repository = repository;
        this.includeUnreviewed = includeUnreviewed;
        this.clock = clock;
    }

    public DailyPlace today() {
        List<PlaceRow> published = repository.findWithPhotos(KIND).stream().filter(this::visible).toList();
        if (published.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Yayında günün yeri yok");
        }
        long day = ChronoUnit.DAYS.between(EPOCH, LocalDate.now(clock.withZone(TURKEY)));
        int index = (int) Math.floorMod(day, (long) published.size());
        return build(published.get(index));
    }

    public DailyPlace get(long id) {
        return repository.findById(id).filter(this::visible).map(this::build)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Yer bulunamadı"));
    }

    private boolean visible(PlaceRow p) {
        return p.reviewed() || includeUnreviewed;
    }

    private DailyPlace build(PlaceRow p) {
        // Yalnızca yayındaki yerlere bağlantı verilir.
        List<DailyPlace.Link> links = new ArrayList<>();
        for (DailyPlaceRepository.LinkRow l : repository.findLinks(p.id())) {
            repository.findById(l.targetId()).filter(this::visible).ifPresent(t -> {
                List<DailyPlace.Photo> photos = repository.findPhotos(t.id());
                links.add(new DailyPlace.Link(t.id(), t.name(), t.country(), l.reason(),
                        photos.isEmpty() ? null : photos.get(0).url()));
            });
        }
        return new DailyPlace(p.id(), p.kind(), p.name(), p.country(), p.latitude(), p.longitude(), p.summary(),
                blankToNull(p.warning()), p.sourceUrl(), repository.findPhotos(p.id()), p.story(), links);
    }

    private static String blankToNull(String s) {
        return s == null || s.isBlank() ? null : s;
    }
}
