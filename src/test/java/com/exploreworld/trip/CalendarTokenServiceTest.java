package com.exploreworld.trip;

import com.exploreworld.config.SecurityConfig;
import com.nimbusds.jose.jwk.source.ImmutableSecret;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CalendarTokenServiceTest {

    private static final SecretKey KEY = key("test-secret-that-is-at-least-32-bytes-long!");

    private final JwtEncoder encoder =
            new NimbusJwtEncoder(new ImmutableSecret<>(KEY));
    private final CalendarTokenService tokens = new CalendarTokenService(encoder, KEY);
    private final JwtDecoder sessionDecoder = new SecurityConfig().jwtDecoder(KEY, userId -> Optional.of(0));

    private static SecretKey key(String secret) {
        return new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
    }

    private String sign(JwtClaimsSet claims) {
        return encoder.encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
                .getTokenValue();
    }

    @Test
    @DisplayName("üretilen token doğrulanır ve kullanıcı ile geziyi taşır")
    void issueAndVerify() {
        CalendarTokenService.IssuedToken token = tokens.issue(10L, 7L);

        assertThat(token.expiresAt()).isAfter(Instant.now()).isBefore(Instant.now().plus(CalendarTokenService.TTL).plusSeconds(5));
        assertThat(tokens.verify(token.value())).contains(new CalendarTokenService.CalendarAccess(10L, 7L));
    }

    @Test
    @DisplayName("takvim token'ı API'de oturum token'ı olarak kabul edilmez")
    void calendarTokenRejectedAsSessionToken() {
        String token = tokens.issue(10L, 7L).value();

        assertThatThrownBy(() -> sessionDecoder.decode(token)).isInstanceOf(JwtException.class);
    }

    @Test
    @DisplayName("normal oturum token'ı takvim linkinde kabul edilmez")
    void sessionTokenRejectedAsCalendarToken() {
        Instant now = Instant.now();
        String session = sign(JwtClaimsSet.builder().subject("10").claim("email", "a@b.c")
                .issuedAt(now).expiresAt(now.plusSeconds(3600)).build());

        assertThat(sessionDecoder.decode(session).getSubject()).isEqualTo("10");
        assertThat(tokens.verify(session)).isEmpty();
    }

    @Test
    @DisplayName("süresi dolmuş token reddedilir")
    void expiredTokenRejected() {
        Instant past = Instant.now().minusSeconds(3600);
        String expired = sign(JwtClaimsSet.builder().subject("10").claim("purpose", "calendar").claim("trip", 7L)
                .issuedAt(past).expiresAt(past.plusSeconds(600)).build());

        assertThat(tokens.verify(expired)).isEmpty();
    }

    @Test
    @DisplayName("değiştirilmiş veya başka anahtarla imzalanmış token reddedilir")
    void tamperedTokenRejected() {
        String token = tokens.issue(10L, 7L).value();
        String tampered = token.substring(0, token.length() - 2) + (token.endsWith("A") ? "BB" : "AA");
        SecretKey otherKey = key("another-secret-that-is-32-bytes-long!!");
        CalendarTokenService other =
                new CalendarTokenService(new NimbusJwtEncoder(new ImmutableSecret<>(otherKey)), otherKey);

        assertThat(tokens.verify(tampered)).isEmpty();
        assertThat(tokens.verify(other.issue(10L, 7L).value())).isEmpty();
        assertThat(tokens.verify("not-a-jwt")).isEmpty();
    }
}
