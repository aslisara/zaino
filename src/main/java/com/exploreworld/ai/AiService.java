package com.exploreworld.ai;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.server.ResponseStatusException;

import java.net.http.HttpClient;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class AiService {

    private static final Logger log = LoggerFactory.getLogger(AiService.class);

    private static final String SYSTEM_PROMPT =
            "You are an experienced travel guide. Be clear and concise, "
            + "and answer in the language the request asks for.";

    private final RestClient client;
    private final String apiKey;
    private final String model;
    private final int maxTokens;

    public AiService(@Value("${anthropic.api-key:}") String apiKey,
                     @Value("${anthropic.base-url}") String baseUrl,
                     @Value("${anthropic.model}") String model,
                     @Value("${anthropic.max-tokens}") int maxTokens) {
        this.apiKey = apiKey;
        this.model = model;
        this.maxTokens = maxTokens;
        JdkClientHttpRequestFactory requests = new JdkClientHttpRequestFactory(
                HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build());
        // Uygulama 90 saniye bekliyor; sunucu ondan önce vazgeçip anlaşılır bir hata dönsün.
        requests.setReadTimeout(Duration.ofSeconds(80));
        this.client = RestClient.builder().requestFactory(requests).baseUrl(baseUrl).build();
    }

    @SuppressWarnings("unchecked")
    public String ask(String prompt) {
        if (apiKey.isBlank()) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "Yapay zekâ yapılandırılmamış");
        }

        Map<String, Object> body = Map.of(
                "model", model,
                "max_tokens", maxTokens,
                "system", SYSTEM_PROMPT,
                // Rehber ve plan kısa işler: az düşünsün, cevap çabuk gelsin.
                "output_config", Map.of("effort", "low"),
                "messages", List.of(Map.of("role", "user", "content", prompt)));

        try {
            Map<String, Object> response = client.post()
                    .uri("/v1/messages")
                    .header("x-api-key", apiKey)
                    .header("anthropic-version", "2023-06-01")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(body)
                    .retrieve()
                    .body(Map.class);

            return text(response);
        } catch (RestClientException e) {
            log.warn("Anthropic çağrısı başarısız: {}", e.getMessage());
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "Yapay zekâ servisine ulaşılamadı");
        }
    }

    /**
     * Cevabın metin parçalarını birleştirir. Model önce düşündüyse ilk parça metin değil "thinking"
     * olur, bu yüzden türe bakılır. Yarım kalan ya da boş cevap kullanıcıya gösterilmez.
     */
    @SuppressWarnings("unchecked")
    private static String text(Map<String, Object> response) {
        Object stopReason = response == null ? null : response.get("stop_reason");
        List<Map<String, Object>> content = response != null && response.get("content") instanceof List<?> list
                ? (List<Map<String, Object>>) list : List.of();
        String text = content.stream()
                .filter(part -> "text".equals(part.get("type")))
                .map(part -> String.valueOf(part.get("text")))
                .collect(Collectors.joining())
                .strip();
        if (text.isEmpty() || !"end_turn".equals(stopReason)) {
            log.warn("Anthropic cevabı kullanılamadı: stop_reason={}, metin uzunluğu={}", stopReason, text.length());
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "Yapay zekâ cevabı tamamlanamadı");
        }
        return text;
    }
}
