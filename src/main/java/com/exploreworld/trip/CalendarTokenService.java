package com.exploreworld.trip;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.stereotype.Service;

import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;

/**
 * Takvim linki token'ları: 10 dakika geçerli, purpose=calendar claim'li ve tek bir
 * geziye bağlı JWT. Oturum token'ı olarak kullanılamaz (bkz. SecurityConfig), oturum
 * token'ı da burada kabul edilmez.
 */
@Service
public class CalendarTokenService {

    static final String PURPOSE = "calendar";
    static final Duration TTL = Duration.ofMinutes(10);

    private final JwtEncoder encoder;
    private final NimbusJwtDecoder decoder;

    public CalendarTokenService(JwtEncoder encoder, @Value("${app.jwt.secret}") String secret) {
        this.encoder = encoder;
        this.decoder = NimbusJwtDecoder
                .withSecretKey(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"))
                .macAlgorithm(MacAlgorithm.HS256)
                .build();
        OAuth2TokenValidator<Jwt> calendarOnly = jwt -> PURPOSE.equals(jwt.getClaimAsString("purpose"))
                && jwt.hasClaim("trip")
                ? OAuth2TokenValidatorResult.success()
                : OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token", "Takvim token'ı değil", null));
        this.decoder.setJwtValidator(new DelegatingOAuth2TokenValidator<>(JwtValidators.createDefault(), calendarOnly));
    }

    public record IssuedToken(String value, Instant expiresAt) {}

    public record CalendarAccess(Long userId, Long tripId) {}

    public IssuedToken issue(Long userId, Long tripId) {
        Instant now = Instant.now();
        Instant expiresAt = now.plus(TTL);
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .subject(String.valueOf(userId))
                .claim("purpose", PURPOSE)
                .claim("trip", tripId)
                .issuedAt(now)
                .expiresAt(expiresAt)
                .build();
        JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();
        return new IssuedToken(encoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue(), expiresAt);
    }

    /** Geçersiz, süresi dolmuş veya amaca uymayan token için boş döner. */
    public Optional<CalendarAccess> verify(String token) {
        try {
            Jwt jwt = decoder.decode(token);
            Object trip = jwt.getClaims().get("trip");
            return Optional.of(new CalendarAccess(Long.valueOf(jwt.getSubject()), ((Number) trip).longValue()));
        } catch (JwtException | IllegalArgumentException | ClassCastException e) {
            return Optional.empty();
        }
    }
}
