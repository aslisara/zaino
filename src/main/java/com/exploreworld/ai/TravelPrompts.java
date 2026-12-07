package com.exploreworld.ai;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;

/** Yapay zekâya gidebilecek tüm prompt'lar burada; istemci prompt metni gönderemez. */
@Component
public class TravelPrompts {

    public String build(AiRequest r) {
        return switch (r.task()) {
            case GUIDE -> guide(required(r.city(), "city"), required(r.country(), "country"), r.english());
            case PLAN -> plan(required(r.city(), "city"), required(r.country(), "country"),
                    requiredDays(r.days()), clean(r.interests()), r.english());
            case CITIES -> cities(required(r.country(), "country"), r.english());
            case CULTURE -> culture(required(r.country(), "country"), r.english());
        };
    }

    private String guide(String city, String country, boolean en) {
        return en
                ? "Write a short travel guide for \"" + city + "\", \"" + country + "\". "
                + "Write in English. Do not use markdown symbols (#, *, **), plain text only. "
                + "Use these headings, each on its own line: "
                + "Overview, Must-see (4-5 places, each on its own line, as \"Place name - one sentence\"), "
                + "What to eat (3-4 dishes, each on its own line, as \"Dish name - one sentence\"), "
                + "Tips (2-3 practical tips)."
                : "\"" + city + "\", \"" + country + "\" için kısa bir gezi rehberi hazırla. "
                + "Türkçe yaz. Markdown işaretleri (#, *, **) kullanma, düz metin yaz. "
                + "Şu başlıkları kullan, her başlık kendi satırında olsun: "
                + "Kısaca, Mutlaka gör (4-5 yer, her biri ayrı satırda, \"Yer adı - tek cümle\" biçiminde), "
                + "Ne yenir (3-4 yemek, her biri ayrı satırda, \"Yemek adı - tek cümle\" biçiminde), "
                + "İpucu (2-3 pratik öneri).";
    }

    private String plan(String city, String country, int days, String interests, boolean en) {
        String lang = en ? "English" : "Turkish";
        return "Plan a " + days + "-day trip to \"" + city + "\", \"" + country + "\". "
                + (interests.isEmpty() ? "" : "Interests: \"" + interests + "\". ")
                + "Answer ONLY with valid JSON, no markdown, no explanation. Format: "
                + "{\"title\":\"short trip title\",\"days\":[{\"day\":1,\"stops\":[{\"name\":\"place name\","
                + "\"lat\":41.8902,\"lon\":12.4922,\"note\":\"max 12 words\"}]}]}. "
                + "Use exactly " + days + " days, 3 or 4 stops per day, in visiting order, "
                + "put geographically close places on the same day. "
                + "lat and lon are approximate decimal degrees. Write title, names and notes in " + lang + ".";
    }

    private String cities(String country, boolean en) {
        return en
                ? "List the 15 most popular cities or regions to visit in \"" + country + "\". "
                + "Write only the names in English, comma-separated, on a single line. "
                + "No numbering, descriptions or anything else."
                : "\"" + country + "\" ülkesinde gezilecek en popüler 15 şehir veya bölgeyi yaz. "
                + "Sadece adları Türkçe yaz, virgülle ayır, tek satırda ver. "
                + "Numara, açıklama ya da başka hiçbir şey yazma.";
    }

    private String culture(String country, boolean en) {
        String lang = en ? "English" : "Turkish";
        return "Recommend one well-known REAL book (novel or non-fiction) and one "
                + "well-known REAL song that represent or relate to \"" + country + "\". "
                + "Answer ONLY with valid JSON, no markdown: "
                + "{\"book\":{\"title\":\"\",\"author\":\"\",\"why\":\"max 12 words\"},"
                + "\"song\":{\"title\":\"\",\"artist\":\"\",\"why\":\"max 12 words\"}}. "
                + "Keep original titles. Write \"why\" in " + lang + ".";
    }

    /**
     * Kullanıcıdan gelen her metin buradan geçer: önce kişisel veriler maskelenir (PiiMasker),
     * sonra tırnak ve satır sonları temizlenir; prompt'un dışına taşamasın.
     */
    static String clean(String s) {
        return s == null ? "" : PiiMasker.mask(s).replaceAll("[\"\\r\\n\\\\]", " ").trim();
    }

    private static String required(String value, String field) {
        String v = clean(value);
        if (v.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, field + " gerekli");
        }
        return v;
    }

    private static int requiredDays(Integer days) {
        if (days == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "days gerekli");
        }
        return days;
    }
}
