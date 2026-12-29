package com.exploreworld.auth;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.Duration;

/**
 * Girişsiz uçlar. Sınırlar hem kişiye (adres + e-posta) hem adrese bakar; adres sınırı aynı evden ya da
 * kafeden giren birkaç kişiyi engellemeyecek kadar geniş.
 */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private static final Duration WINDOW = Duration.ofMinutes(15);
    private static final Duration HOUR = Duration.ofHours(1);
    private static final int WRONG_PASSWORDS = 10;
    private static final int WRONG_PASSWORDS_PER_ADDRESS = 50;
    private static final int ACCOUNTS_PER_ADDRESS = 20;
    private static final int CODES_PER_EMAIL = 5;
    private static final int CODES_PER_ADDRESS = 20;

    private final AuthService authService;
    private final PasswordResetService resetService;
    private final AttemptLimiter limiter;
    private final VisitorAddress visitors;

    public AuthController(AuthService authService, PasswordResetService resetService,
                          AttemptLimiter limiter, VisitorAddress visitors) {
        this.authService = authService;
        this.resetService = resetService;
        this.limiter = limiter;
        this.visitors = visitors;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public UserResponse register(@Valid @RequestBody RegisterRequest request, HttpServletRequest http) {
        limiter.start("register " + visitors.of(http), ACCOUNTS_PER_ADDRESS, HOUR);
        return authService.register(request);
    }

    @PostMapping("/login")
    public TokenResponse login(@Valid @RequestBody LoginRequest request, HttpServletRequest http) {
        String address = "login " + visitors.of(http);
        String person = address + " " + AuthService.normalize(request.email());
        limiter.start(address, WRONG_PASSWORDS_PER_ADDRESS, WINDOW);
        limiter.start(person, WRONG_PASSWORDS, WINDOW);
        TokenResponse token = authService.login(request);
        limiter.takeBack(address);
        limiter.clear(person);
        return token;
    }

    @PostMapping("/forgot-password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void forgotPassword(@Valid @RequestBody ForgotPasswordRequest request, HttpServletRequest http) {
        limiter.start("code " + visitors.of(http), CODES_PER_ADDRESS, HOUR);
        limiter.start("code to " + AuthService.normalize(request.email()), CODES_PER_EMAIL, HOUR);
        resetService.sendCode(request);
    }

    @PostMapping("/reset-password")
    public TokenResponse resetPassword(@Valid @RequestBody ResetPasswordRequest request, HttpServletRequest http) {
        String email = AuthService.normalize(request.email());
        limiter.start("reset " + visitors.of(http), WRONG_PASSWORDS_PER_ADDRESS, WINDOW);
        // Kod hesaba bağlı olduğu için adres değiştirerek denemek de bu sınıra takılır.
        limiter.start("reset " + email, WRONG_PASSWORDS, WINDOW);
        TokenResponse token = resetService.reset(request);
        limiter.clear("reset " + email);
        return token;
    }
}
