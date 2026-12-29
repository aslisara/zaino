package com.exploreworld.user;

import com.exploreworld.auth.JwtService;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.server.ResponseStatusException;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class PasswordServiceTest {

    private final UserRepository users = mock(UserRepository.class);
    private final PasswordEncoder encoder = new BCryptPasswordEncoder(4);
    private final PasswordService service = new PasswordService(users, encoder, mock(JwtService.class));

    private User userWithPassword(String raw) {
        User user = new User("a@example.com", encoder.encode(raw), "A");
        when(users.findById(1L)).thenReturn(Optional.of(user));
        return user;
    }

    @Test
    @DisplayName("doğru mevcut şifreyle yeni şifre kaydedilir, eskisi artık geçmez")
    void changesPassword() {
        User user = userWithPassword("eski-sifre-1");

        service.changePassword(1L, new PasswordChangeRequest("eski-sifre-1", "yeni-sifre-2"));

        assertThat(encoder.matches("yeni-sifre-2", user.getPasswordHash())).isTrue();
        assertThat(encoder.matches("eski-sifre-1", user.getPasswordHash())).isFalse();
        assertThat(user.getSessionVersion()).isEqualTo(1);
    }

    @Test
    @DisplayName("yanlış mevcut şifre 400 döner ve şifre değişmez")
    void wrongCurrentPassword() {
        User user = userWithPassword("eski-sifre-1");
        String before = user.getPasswordHash();

        assertThatThrownBy(() -> service.changePassword(1L, new PasswordChangeRequest("yanlis", "yeni-sifre-2")))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.BAD_REQUEST));
        assertThat(user.getPasswordHash()).isEqualTo(before);
    }

    @Test
    @DisplayName("yeni şifre eskisiyle aynı olamaz")
    void sameAsOld() {
        userWithPassword("eski-sifre-1");

        assertThatThrownBy(() -> service.changePassword(1L, new PasswordChangeRequest("eski-sifre-1", "eski-sifre-1")))
                .isInstanceOf(ResponseStatusException.class);
    }

    @Test
    @DisplayName("bilinmeyen kullanıcı 404")
    void unknownUser() {
        when(users.findById(1L)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.changePassword(1L, new PasswordChangeRequest("a", "yeni-sifre-2")))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
    }
}
