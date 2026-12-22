package com.exploreworld.daily;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public class DailyPlaceRepository {

    public record PlaceRow(long id, int sortOrder, String kind, String name, String country, double latitude,
                           double longitude, String summary, String warning, String sourceUrl, boolean reviewed,
                           String story) {}

    public record LinkRow(long targetId, String reason) {}

    private static final String COLUMNS =
            "id, sort_order, kind, name, country, latitude, longitude, summary, warning, source_url, reviewed, story::text";

    private final JdbcTemplate jdbc;

    public DailyPlaceRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    private static PlaceRow map(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new PlaceRow(rs.getLong(1), rs.getInt(2), rs.getString(3), rs.getString(4), rs.getString(5),
                rs.getDouble(6), rs.getDouble(7), rs.getString(8), rs.getString(9), rs.getString(10),
                rs.getBoolean(11), rs.getString(12));
    }

    /** Fotoğrafı olan yerler, sıralarıyla. Fotoğrafsız yer yayınlanmaz. */
    public List<PlaceRow> findWithPhotos(String kind) {
        return jdbc.query("SELECT " + COLUMNS + " FROM daily_places p WHERE kind = ? "
                        + "AND EXISTS (SELECT 1 FROM daily_place_photos f WHERE f.place_id = p.id) ORDER BY sort_order",
                (rs, i) -> map(rs), kind);
    }

    public Optional<PlaceRow> findById(long id) {
        return jdbc.query("SELECT " + COLUMNS + " FROM daily_places p WHERE id = ? "
                        + "AND EXISTS (SELECT 1 FROM daily_place_photos f WHERE f.place_id = p.id)",
                (rs, i) -> map(rs), id).stream().findFirst();
    }

    public List<DailyPlace.Photo> findPhotos(long placeId) {
        return jdbc.query("""
                SELECT url, caption, photographer, license, license_url, page_url
                FROM daily_place_photos WHERE place_id = ? ORDER BY sort_order""",
                (rs, i) -> new DailyPlace.Photo(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4),
                        rs.getString(5), rs.getString(6)),
                placeId);
    }

    public List<LinkRow> findLinks(long placeId) {
        return jdbc.query("SELECT target_id, reason FROM daily_place_links WHERE place_id = ? ORDER BY sort_order",
                (rs, i) -> new LinkRow(rs.getLong(1), rs.getString(2)), placeId);
    }
}
