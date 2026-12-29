package com.exploreworld.ai;

import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class AiServiceTest {

    private HttpServer server;
    private AiService service;
    private volatile String answer;

    @BeforeEach
    void start() throws IOException {
        server = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        server.createContext("/v1/messages", exchange -> {
            exchange.getRequestBody().readAllBytes();
            byte[] body = answer.getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().add("Content-Type", "application/json");
            exchange.sendResponseHeaders(200, body.length);
            exchange.getResponseBody().write(body);
            exchange.close();
        });
        server.start();
        service = new AiService("key", "http://" + server.getAddress().getHostString() + ":" + server.getAddress().getPort(),
                "model", 100);
    }

    @AfterEach
    void stop() {
        server.stop(0);
    }

    private void assertUnusable() {
        assertThatThrownBy(() -> service.ask("soru")).isInstanceOfSatisfying(ResponseStatusException.class,
                e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.BAD_GATEWAY));
    }

    @Test
    @DisplayName("önce düşünme parçası gelse de metin okunur, metin parçaları birleşir")
    void readsTextAfterThinking() {
        answer = """
                {"stop_reason":"end_turn","content":[{"type":"thinking","thinking":"","signature":"x"},
                 {"type":"text","text":"Roma "},{"type":"text","text":"güzel"}]}""";

        assertThat(service.ask("soru")).isEqualTo("Roma güzel");
    }

    @Test
    @DisplayName("yarım kalan cevap gösterilmez")
    void truncatedAnswerIsAnError() {
        answer = """
                {"stop_reason":"max_tokens","content":[{"type":"text","text":"{\\"title\\":"}]}""";

        assertUnusable();
    }

    @Test
    @DisplayName("metinsiz cevap gösterilmez")
    void emptyAnswerIsAnError() {
        answer = """
                {"stop_reason":"refusal","content":[]}""";

        assertUnusable();
    }
}
