package com.exploreworld.country;

import java.util.List;

/** Ülkenin Ruhu sayfasının tüm içeriği, tek dilde. Boş bölüm istemci tarafında gösterilmez. */
public record CountryContent(
        String code,
        String lang,
        String name,
        String speechLang,
        String tagline,
        Concept concept,
        History history,
        Rules rules,
        List<RhythmItem> rhythm,
        Food food,
        List<Word> words,
        Turkey turkey,
        Recommendation book,
        Recommendation song
) {
    /** "Tek cümlede ülke": ülkeyi anlamanın anahtarı olan kavram. */
    public record Concept(String word, String pronunciation, String text) {}

    public record History(String title, String intro, List<Moment> moments) {}

    public record Moment(String year, String title, String text) {}

    public record Rules(String title, List<Rule> items) {}

    public record Rule(String title, String text) {}

    public record RhythmItem(String time, String text) {}

    public record Food(String title, String text) {}

    /** Çevrilemeyen kelime; okunuş, ülke dilinde sesli okutmak için de kullanılabilir. */
    public record Word(String word, String pronunciation, String meaning) {}

    public record Turkey(String title, String wordsTitle, List<WordPair> words, List<Story> stories) {}

    public record WordPair(String foreign, String turkish) {}

    public record Story(String title, String text) {}

    public record Recommendation(String title, String by) {}
}
