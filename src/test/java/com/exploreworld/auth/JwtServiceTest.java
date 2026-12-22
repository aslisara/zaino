package com.exploreworld.auth;

import com.exploreworld.user.User;
import com.nimbusds.jose.jwk.source.ImmutableSecret;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;
import static java.time.temporal.ChronoUnit.SECONDS;

class JwtServiceTest {

    private final SecretKey key = new SecretKeySpec(
            "test-secret-that-is-long-enough-32-bytes!".getBytes(StandardCharsets.UTF_8), "HmacSHA256");

    @Test
    @DisplayName("oturum ayarlanan süre kadar geçerli kalır")
    void tokenLivesForConfiguredTtl() {
        JwtService service = new JwtService(new NimbusJwtEncoder(new ImmutableSecret<>(key)), Duration.ofDays(30));

        Jwt jwt = NimbusJwtDecoder.withSecretKey(key).build()
                .decode(service.generateToken(new User("a@example.com", "HASH", "A")));

        assertThat(jwt.getExpiresAt()).isCloseTo(Instant.now().plus(Duration.ofDays(30)), within(60, SECONDS));
        assertThat(jwt.getClaimAsString("email")).isEqualTo("a@example.com");
    }
}
