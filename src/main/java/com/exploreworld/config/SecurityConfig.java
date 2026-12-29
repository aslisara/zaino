package com.exploreworld.config;

import com.exploreworld.auth.JwtService;
import com.exploreworld.auth.SessionVersions;
import com.nimbusds.jose.jwk.source.ImmutableSecret;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.security.web.SecurityFilterChain;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.List;

@Configuration
public class SecurityConfig {

    private static final Logger log = LoggerFactory.getLogger(SecurityConfig.class);

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
                .cors(Customizer.withDefaults())
                .csrf(csrf -> csrf.disable())
                .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        // /error açık olmalı: yoksa girişsiz uçlardaki her hata 401'e dönüşür.
                        .requestMatchers("/actuator/health/**", "/api/auth/**", "/api/calendar/**", "/error").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/shared/*").permitAll()
                        .anyRequest().authenticated())
                .oauth2ResourceServer(oauth -> oauth.jwt(Customizer.withDefaults()));
        return http.build();
    }

    /**
     * Oturumları imzalayan anahtar. JWT_SECRET verilmediyse koddaki sabit bir değere düşülmez: depo herkese
     * açık olduğu için o değerle herkes başkasının oturumunu üretebilirdi. Onun yerine her açılışta rastgele
     * anahtar üretilir; bedeli, sunucu yeniden başlayınca herkesin tekrar giriş yapması.
     */
    @Bean
    public SecretKey jwtKey(@Value("${app.jwt.secret:}") String secret) {
        byte[] bytes = secret.strip().getBytes(StandardCharsets.UTF_8);
        if (bytes.length == 0) {
            log.warn("JWT_SECRET tanımlı değil: oturumlar sunucu yeniden başlayınca kapanacak");
            bytes = new byte[32];
            new SecureRandom().nextBytes(bytes);
        }
        return new SecretKeySpec(bytes, "HmacSHA256");
    }

    @Bean
    public JwtEncoder jwtEncoder(SecretKey jwtKey) {
        return new NimbusJwtEncoder(new ImmutableSecret<>(jwtKey));
    }

    @Bean
    public JwtDecoder jwtDecoder(SecretKey jwtKey, SessionVersions versions) {
        NimbusJwtDecoder decoder = NimbusJwtDecoder.withSecretKey(jwtKey)
                .macAlgorithm(MacAlgorithm.HS256)
                .build();
        decoder.setJwtValidator(sessionTokenValidator(versions));
        return decoder;
    }

    /**
     * Oturum token'ı doğrulayıcısı: süre kontrolüne ek olarak "purpose" claim'i taşıyan
     * amaca özel token'ları (ör. takvim linki) reddeder; böylece bir takvim linki
     * sızsa bile API'ye Bearer token olarak kullanılamaz. Şifresi değişen ya da silinen
     * hesabın eski oturumlarını da reddeder; sürüm taşımayan eski token'lar 0 sayılır.
     */
    public static OAuth2TokenValidator<Jwt> sessionTokenValidator(SessionVersions versions) {
        OAuth2TokenValidator<Jwt> noPurpose = jwt -> jwt.hasClaim("purpose")
                ? OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token",
                        "Amaca özel token oturum için kullanılamaz", null))
                : OAuth2TokenValidatorResult.success();
        OAuth2TokenValidator<Jwt> currentVersion = jwt -> {
            long version = jwt.getClaim(JwtService.SESSION_VERSION) instanceof Number n ? n.longValue() : 0;
            return versions.current(Long.parseLong(jwt.getSubject())).filter(v -> v == version).isPresent()
                    ? OAuth2TokenValidatorResult.success()
                    : OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token", "Oturum kapatılmış", null));
        };
        // Sırayla: takvim token'ı için veritabanına hiç gidilmez.
        return jwt -> {
            OAuth2TokenValidatorResult basic =
                    new DelegatingOAuth2TokenValidator<>(JwtValidators.createDefault(), noPurpose).validate(jwt);
            return basic.hasErrors() ? basic : currentVersion.validate(jwt);
        };
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOriginPatterns(List.of("http://localhost:*", "https://aslisara.github.io"));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(List.of("*"));
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return source;
    }

}