package com.exploreworld.daily;

import com.fasterxml.jackson.annotation.JsonRawValue;

import java.util.List;

/**
 * Günün yeri. story, uzun sayfası olan yerlerde bölümleri taşıyan JSON'dur
 * (intro, storyTitle, story, timeline, hiddenTitle, hidden, question, guide, secret, films);
 * olduğu gibi aktarılır, kısa yerlerde null'dur.
 */
public record DailyPlace(
        long id,
        String kind,
        String name,
        String country,
        double latitude,
        double longitude,
        String summary,
        String warning,
        String sourceUrl,
        List<Photo> photos,
        @JsonRawValue String story,
        List<Link> links
) {
    /** Fotoğrafçı ve lisans CC lisanslarının şartıdır; eksikse fotoğraf yayınlanmaz. */
    public record Photo(String url, String caption, String photographer, String license, String licenseUrl, String pageUrl) {}

    /** "Kaybolmaya devam et": ortak bir fikirle bağlı başka bir yer. */
    public record Link(long id, String name, String country, String reason, String photoUrl) {}
}
