package com.exploreworld.auth;

import com.exploreworld.mail.MailSender;
import com.exploreworld.user.User;
import com.exploreworld.user.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestClientException;
import org.springframework.web.server.ResponseStatusException;

/** "Şifremi unuttum": e-postaya kod gönderir, kodla yeni şifre koyar. */
@Service
public class PasswordResetService {

    private static final Logger log = LoggerFactory.getLogger(PasswordResetService.class);

    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final ResetCodes codes;
    private final MailSender mail;

    public PasswordResetService(UserRepository users, PasswordEncoder passwordEncoder, JwtService jwtService,
                                ResetCodes codes, MailSender mail) {
        this.users = users;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.codes = codes;
        this.mail = mail;
    }

    /** Hesap yoksa da sessizce biter; cevap hesabın varlığını söylemez. */
    public void sendCode(ForgotPasswordRequest request) {
        if (!mail.isReady()) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "Şifre yenileme e-postası gönderilemiyor");
        }
        users.findByEmail(AuthService.normalize(request.email())).ifPresent(user -> {
            String code = codes.create(user.getId());
            long minutes = ResetCodes.LIFETIME.toMinutes();
            try {
                if (request.english()) {
                    mail.send(user.getEmail(), "Your Zaino password code", """
                            Hello,

                            Your code to set a new password: %s

                            Type it into the "Forgot password" screen in Zaino. It works for %d minutes.

                            If you did not ask for this, you can ignore this email; your password stays the same. Do not share the code with anyone.
                            """.formatted(code, minutes));
                } else {
                    mail.send(user.getEmail(), "Zaino şifre yenileme kodun", """
                            Merhaba,

                            Yeni şifre koymak için kodun: %s

                            Kodu Zaino'daki "Şifremi unuttum" ekranına yaz. %d dakika geçerli.

                            Bunu sen istemediysen bir şey yapmana gerek yok, şifren aynı kalır. Kodu kimseyle paylaşma.
                            """.formatted(code, minutes));
                }
            } catch (RestClientException e) {
                log.error("Şifre yenileme e-postası gönderilemedi: {}", e.getMessage());
                throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "E-posta şu an gönderilemedi");
            }
        });
    }

    /** Kod doğruysa şifreyi değiştirir, öteki cihazlardaki oturumları kapatır ve yeni oturum döner. */
    @Transactional
    public TokenResponse reset(ResetPasswordRequest request) {
        User user = users.findByEmail(AuthService.normalize(request.email()))
                .filter(u -> codes.use(u.getId(), request.code()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Kod yanlış ya da süresi dolmuş"));
        user.changePasswordHash(passwordEncoder.encode(request.newPassword()));
        return new TokenResponse(jwtService.generateToken(user));
    }
}
