package com.exploreworld.auth;

import com.exploreworld.user.User;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;

@Service
public class JwtService {

    /** Hesabın oturum sürümü; şifre değişince artar ve eski oturumlar düşer (bkz. SecurityConfig). */
    public static final String SESSION_VERSION = "ver";

    private final JwtEncoder encoder;
    private final Duration ttl;

    /** ttl: oturumun ne kadar geçerli kalacağı (varsayılan 30 gün), böylece her açılışta şifre sorulmaz. */
    public JwtService(JwtEncoder encoder, @Value("${app.jwt.ttl:P30D}") Duration ttl) {
        this.encoder = encoder;
        this.ttl = ttl;
    }

    public String generateToken(User user) {
        Instant now = Instant.now();
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .subject(String.valueOf(user.getId()))
                .claim("email", user.getEmail())
                .claim(SESSION_VERSION, user.getSessionVersion())
                .issuedAt(now)
                .expiresAt(now.plus(ttl))
                .build();
        JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();
        return encoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue();
    }
}