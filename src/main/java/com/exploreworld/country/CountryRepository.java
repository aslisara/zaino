package com.exploreworld.country;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/** Salt okunur içerik; JPA varlığı gerektirmediği için doğrudan SQL ile okunur. */
@Repository
public class CountryRepository {

    public record CountryRow(String code, String nameTr, String nameEn, String speechLang, boolean reviewed) {}

    public record ProfileRow(String name, String tagline, String conceptWord, String conceptPron, String conceptText,
                             String historyTitle, String historyIntro, String rulesTitle, String turkeyTitle,
                             String turkeyWordsTitle, String foodTitle, String foodText, String bookTitle,
                             String bookAuthor, String songTitle, String songArtist) {}

    public record ItemRow(String kind, String label, String title, String body, String extra) {}

    private final JdbcTemplate jdbc;

    public CountryRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<CountryRow> findAll() {
        return jdbc.query("SELECT code, name_tr, name_en, speech_lang, reviewed FROM countries ORDER BY name_tr",
                (rs, i) -> new CountryRow(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getBoolean(5)));
    }

    public Optional<CountryRow> findByCode(String code) {
        return jdbc.query("SELECT code, name_tr, name_en, speech_lang, reviewed FROM countries WHERE code = ?",
                (rs, i) -> new CountryRow(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getBoolean(5)),
                code).stream().findFirst();
    }

    public Optional<ProfileRow> findProfile(String code, String lang) {
        return jdbc.query("""
                SELECT name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro,
                       rules_title, turkey_title, turkey_words_title, food_title, food_text,
                       book_title, book_author, song_title, song_artist
                FROM country_profiles WHERE country_code = ? AND lang = ?""",
                (rs, i) -> new ProfileRow(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4),
                        rs.getString(5), rs.getString(6), rs.getString(7), rs.getString(8), rs.getString(9),
                        rs.getString(10), rs.getString(11), rs.getString(12), rs.getString(13), rs.getString(14),
                        rs.getString(15), rs.getString(16)),
                code, lang).stream().findFirst();
    }

    public List<ItemRow> findItems(String code, String lang) {
        return jdbc.query("""
                SELECT kind, label, title, body, extra FROM country_items
                WHERE country_code = ? AND lang = ? ORDER BY kind, sort_order""",
                (rs, i) -> new ItemRow(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5)),
                code, lang);
    }
}
