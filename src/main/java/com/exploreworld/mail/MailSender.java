package com.exploreworld.mail;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.net.http.HttpClient;
import java.time.Duration;
import java.util.List;
import java.util.Map;

/**
 * E-postayı Brevo'nun HTTPS adresiyle gönderir. SMTP kullanılmıyor, çünkü Render'ın ücretsiz sunucusu
 * SMTP kapılarını (25, 465, 587) kapatıyor.
 */
@Component
public class MailSender {

    private final RestClient client;
    private final String key;
    private final String from;

    public MailSender(@Value("${app.mail.brevo-url}") String url,
                      @Value("${app.mail.brevo-key:}") String key,
                      @Value("${app.mail.from:}") String from) {
        this.key = key.strip();
        this.from = from.strip();
        JdkClientHttpRequestFactory requests = new JdkClientHttpRequestFactory(
                HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build());
        requests.setReadTimeout(Duration.ofSeconds(15));
        this.client = RestClient.builder().requestFactory(requests).baseUrl(url).build();
    }

    /** Anahtar ya da gönderen adresi verilmediyse e-posta gönderilemez. */
    public boolean isReady() {
        return !key.isEmpty() && !from.isEmpty();
    }

    /** Gönderilemezse RestClientException fırlatır. */
    public void send(String to, String subject, String text) {
        client.post().uri("/v3/smtp/email")
                .header("api-key", key)
                .contentType(MediaType.APPLICATION_JSON)
                .accept(MediaType.APPLICATION_JSON)
                .body(Map.of(
                        "sender", Map.of("name", "Zaino", "email", from),
                        "to", List.of(Map.of("email", to)),
                        "subject", subject,
                        "textContent", text))
                .retrieve()
                .toBodilessEntity();
    }
}
