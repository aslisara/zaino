package com.exploreworld.user;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class PasswordService {

    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;

    public PasswordService(UserRepository users, PasswordEncoder passwordEncoder) {
        this.users = users;
        this.passwordEncoder = passwordEncoder;
    }

    /**
     * Mevcut şifre doğruysa yenisini BCrypt ile kaydeder. Yanlış şifrede 400 döner
     * (401 değil: istemci 401'i oturum düştü diye yorumlayabilir).
     */
    @Transactional
    public void changePassword(Long userId, PasswordChangeRequest request) {
        User user = users.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Kullanıcı bulunamadı"));
        if (!passwordEncoder.matches(request.currentPassword(), user.getPasswordHash())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Mevcut şifre yanlış");
        }
        if (request.currentPassword().equals(request.newPassword())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Yeni şifre eskisiyle aynı olamaz");
        }
        user.changePasswordHash(passwordEncoder.encode(request.newPassword()));
    }
}
