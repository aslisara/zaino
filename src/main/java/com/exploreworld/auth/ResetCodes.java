package com.exploreworld.auth;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.HexFormat;
import java.util.Locale;

/**
 * Şifre yenileme kodları. Yeni kod istemek eskisini bozmaz: geç gelen e-postadaki kod da süresi dolana
 * kadar geçer.
 */
@Repository
public class ResetCodes {

    static final Duration LIFETIME = Duration.ofMinutes(30);

    /** Birbirine benzeyen 0, O, 1, I ve L yok. */
    private static final String LETTERS = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
    private static final int LENGTH = 8;

    private final JdbcTemplate jdbc;
    private final SecureRandom random = new SecureRandom();

    public ResetCodes(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public String create(long userId) {
        Instant now = Instant.now();
        jdbc.update("DELETE FROM password_resets WHERE expires_at <= ?", Timestamp.from(now));
        StringBuilder code = new StringBuilder();
        for (int i = 0; i < LENGTH; i++) {
            code.append(LETTERS.charAt(random.nextInt(LETTERS.length())));
        }
        jdbc.update("INSERT INTO password_resets (user_id, code_hash, expires_at) VALUES (?, ?, ?)",
                userId, hash(code.toString()), Timestamp.from(now.plus(LIFETIME)));
        return code.toString();
    }

    /** Kod geçerliyse true döner ve hesabın bütün kodlarını siler; aynı kod ikinci kez geçmez. */
    public boolean use(long userId, String code) {
        int used = jdbc.update("DELETE FROM password_resets WHERE user_id = ? AND code_hash = ? AND expires_at > ?",
                userId, hash(normalize(code)), Timestamp.from(Instant.now()));
        if (used == 0) {
            return false;
        }
        jdbc.update("DELETE FROM password_resets WHERE user_id = ?", userId);
        return true;
    }

    /** Elle yazarken araya giren boşlukları, tireleri ve küçük harfleri düzeltir. */
    static String normalize(String code) {
        return code.replaceAll("[\\s-]", "").toUpperCase(Locale.ROOT);
    }

    private static String hash(String code) {
        try {
            return HexFormat.of().formatHex(
                    MessageDigest.getInstance("SHA-256").digest(code.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
