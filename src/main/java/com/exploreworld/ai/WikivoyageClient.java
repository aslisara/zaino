package com.exploreworld.ai;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.util.UriUtils;

import java.net.http.HttpClient;
import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * RAG'in "getirme" adımı: bir şehrin Wikivoyage sayfasını çeker, işe yarar bölümlerini kısaltıp döndürür.
 * Wikivoyage'a ulaşılamazsa ya da sayfa yoksa boş döner; rehber o zaman eskisi gibi kaynaksız üretilir.
 */
@Component
public class WikivoyageClient {

    private static final Logger log = LoggerFactory.getLogger(WikivoyageClient.class);

    /** Prompt'a eklenecek en fazla karakter; uzun sayfalar burada kesilir. */
    static final int MAX_CHARS = 6000;
    /** Bundan kısa sayfalar (çoğu küçük Türkçe taslak) yeterli sayılmaz, sıradaki siteye bakılır. */
    static final int MIN_CHARS = 1500;

    private static final Duration CACHE_TTL = Duration.ofHours(24);
    private static final int CACHE_SIZE = 500;

    /** Rehber için gereksiz İngilizce bölümler (ulaşım, konaklama, alışveriş...). */
    private static final Set<String> SKIP_SECTIONS = Set.of(
            "get in", "get around", "buy", "sleep", "learn", "work", "connect", "cope", "go next", "talk");

    private static final Pattern HEADING = Pattern.compile("^(={2,})\\s*(.+?)\\s*\\1\\s*$");

    private static final String QUERY = "?action=query&format=json&formatversion=2&redirects=1"
            + "&prop=extracts|pageprops&ppprop=disambiguation&explaintext=1&exsectionformat=wiki&titles={title}";

    private final RestClient client;
    private final String baseUrl;
    private final Clock clock;
    private final Map<String, Cached> cache = Collections.synchronizedMap(
            new LinkedHashMap<>(16, 0.75f, true) {
                @Override
                protected boolean removeEldestEntry(Map.Entry<String, Cached> eldest) {
                    return size() > CACHE_SIZE;
                }
            });

    @Autowired
    public WikivoyageClient(@Value("${app.wikivoyage.base-url}") String baseUrl,
                            @Value("${app.wikivoyage.user-agent}") String userAgent) {
        this(RestClient.builder()
                        .requestFactory(requestFactory())
                        .defaultHeader("User-Agent", userAgent),
                baseUrl, Clock.systemUTC());
    }

    WikivoyageClient(RestClient.Builder builder, String baseUrl, Clock clock) {
        this.client = builder.build();
        this.baseUrl = baseUrl;
        this.clock = clock;
    }

    private static JdkClientHttpRequestFactory requestFactory() {
        HttpClient http = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(3))
                .followRedirects(HttpClient.Redirect.NORMAL)
                .build();
        JdkClientHttpRequestFactory factory = new JdkClientHttpRequestFactory(http);
        factory.setReadTimeout(Duration.ofSeconds(5));
        return factory;
    }

    /** Türkçe istekte önce tr.wikivoyage'a, yetersizse en.wikivoyage'a bakar. */
    public Optional<CityReference> find(String city, boolean english) {
        if (city == null || city.isBlank()) {
            return Optional.empty();
        }
        String key = (english ? "en|" : "tr|") + city.toLowerCase(Locale.ROOT);
        Cached cached = cache.get(key);
        if (cached != null && cached.expires().isAfter(clock.instant())) {
            return cached.value();
        }

        List<String> sites = english ? List.of("en") : List.of("tr", "en");
        boolean failed = false;
        for (String site : sites) {
            try {
                Optional<CityReference> ref = fetch(site, city);
                if (ref.isPresent()) {
                    put(key, ref);
                    return ref;
                }
            } catch (RuntimeException e) {
                failed = true;
                log.warn("Wikivoyage ({}) çağrısı başarısız: {}", site, e.getMessage());
            }
        }
        // Ağ hatasında sonucu saklama; bir sonraki istekte yeniden denensin.
        if (!failed) {
            put(key, Optional.empty());
        }
        return Optional.empty();
    }

    private void put(String key, Optional<CityReference> value) {
        cache.put(key, new Cached(value, clock.instant().plus(CACHE_TTL)));
    }

    @SuppressWarnings("unchecked")
    private Optional<CityReference> fetch(String site, String city) {
        Map<String, Object> body = client.get()
                .uri(baseUrl.replace("{site}", site) + QUERY, city)
                .retrieve()
                .body(Map.class);
        if (body == null || !(body.get("query") instanceof Map<?, ?> query)
                || !(query.get("pages") instanceof List<?> pages) || pages.isEmpty()
                || !(pages.get(0) instanceof Map<?, ?> page)) {
            return Optional.empty();
        }
        if (Boolean.TRUE.equals(page.get("missing"))
                || (page.get("pageprops") instanceof Map<?, ?> props && props.containsKey("disambiguation"))
                || !(page.get("extract") instanceof String extract)
                || !(page.get("title") instanceof String title)) {
            return Optional.empty();
        }
        String text = condense(extract);
        if (text.length() < MIN_CHARS) {
            return Optional.empty();
        }
        String url = baseUrl.replace("{site}", site).replaceFirst("/w/api\\.php$", "")
                + "/wiki/" + UriUtils.encodePathSegment(title.replace(' ', '_'), StandardCharsets.UTF_8);
        return Optional.of(new CityReference(title, url, text));
    }

    /** Gereksiz bölümleri ve boş satırları atar, metni MAX_CHARS'a kadar kısaltır. */
    static String condense(String extract) {
        StringBuilder out = new StringBuilder();
        boolean skipping = false;
        for (String raw : extract.split("\\R")) {
            String line = raw.strip();
            if (line.isEmpty()) {
                continue;
            }
            Matcher m = HEADING.matcher(line);
            if (m.matches()) {
                String heading = m.group(2);
                if (m.group(1).length() == 2) {
                    skipping = SKIP_SECTIONS.contains(heading.toLowerCase(Locale.ROOT));
                }
                if (!skipping) {
                    out.append('\n').append(heading).append('\n');
                }
                continue;
            }
            if (!skipping) {
                out.append(line).append('\n');
            }
        }
        String text = out.toString().strip();
        if (text.length() <= MAX_CHARS) {
            return text;
        }
        int cut = text.lastIndexOf('\n', MAX_CHARS);
        return text.substring(0, cut > MAX_CHARS / 2 ? cut : MAX_CHARS).strip();
    }

    private record Cached(Optional<CityReference> value, Instant expires) {}
}
