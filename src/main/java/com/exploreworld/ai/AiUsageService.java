package com.exploreworld.ai;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.function.Supplier;

@Service
public class AiUsageService {

    private static final Logger log = LoggerFactory.getLogger(AiUsageService.class);
    private static final ZoneId ZONE = ZoneId.of("Europe/Istanbul");

    private final AiUsageRepository repository;
    private final int dailyLimit;
    private final int totalDailyLimit;

    public AiUsageService(AiUsageRepository repository,
                          @Value("${app.ai.daily-limit:30}") int dailyLimit,
                          @Value("${app.ai.total-daily-limit:200}") int totalDailyLimit) {
        this.repository = repository;
        this.dailyLimit = dailyLimit;
        this.totalDailyLimit = totalDailyLimit;
    }

    /**
     * Kullanıcının günlük hakkından bir düşer ve isteği çalıştırır. Hak ya da bütün hesapların
     * günlük toplamı dolduysa 429 fırlatır. İstek başarısız olursa kullanıcının hakkı geri verilir;
     * toplam geri alınmaz, çünkü yarıda kalan istek de ücretlenmiş olabilir.
     */
    public <T> T spend(Long userId, Supplier<T> request) {
        LocalDate day = LocalDate.now(ZONE);
        consume(userId, day);
        try {
            if (repository.incrementTotal(day) > totalDailyLimit) {
                log.warn("Yapay zekânın günlük toplam sınırı doldu: {}", totalDailyLimit);
                throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,
                        "Bugünlük yapay zekâ hakkı doldu");
            }
            return request.get();
        } catch (RuntimeException e) {
            repository.giveBack(userId, day);
            throw e;
        }
    }

    private void consume(Long userId, LocalDate day) {
        int used = repository.increment(userId, day);
        if (used > dailyLimit) {
            throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,
                    "Günlük yapay zekâ hakkın doldu");
        }
    }
}
