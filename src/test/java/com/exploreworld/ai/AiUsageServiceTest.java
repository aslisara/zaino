package com.exploreworld.ai;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.fail;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class AiUsageServiceTest {

    private final AiUsageRepository repository = mock(AiUsageRepository.class);
    private final AiUsageService service = new AiUsageService(repository, 3, 100);

    private void used(int byUser, int total) {
        when(repository.increment(eq(1L), any())).thenReturn(byUser);
        when(repository.incrementTotal(any())).thenReturn(total);
    }

    private static void assertTooMany(Throwable e) {
        assertThat(((ResponseStatusException) e).getStatusCode()).isEqualTo(HttpStatus.TOO_MANY_REQUESTS);
    }

    @Test
    @DisplayName("sınırın tam üstünde istek hâlâ çalışır")
    void atLimit_runs() {
        used(3, 100);

        assertThat(service.spend(1L, () -> "cevap")).isEqualTo("cevap");
        verify(repository, never()).giveBack(any(), any());
    }

    @Test
    @DisplayName("kişinin hakkı dolduysa istek çalışmaz ve toplam artmaz")
    void userLimitExceeded() {
        used(4, 1);

        assertThatThrownBy(() -> service.spend(1L, () -> fail("çalışmamalı"))).satisfies(AiUsageServiceTest::assertTooMany);
        verify(repository, never()).incrementTotal(any());
    }

    @Test
    @DisplayName("bütün hesapların toplamı dolduysa istek çalışmaz, kişinin hakkı eksilmez")
    void totalLimitExceeded() {
        used(1, 101);

        assertThatThrownBy(() -> service.spend(1L, () -> fail("çalışmamalı"))).satisfies(AiUsageServiceTest::assertTooMany);
        verify(repository).giveBack(eq(1L), any());
    }

    @Test
    @DisplayName("istek başarısız olursa kişinin hakkı geri verilir")
    void failedRequest_givesBack() {
        used(1, 1);

        assertThatThrownBy(() -> service.spend(1L, () -> {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY);
        })).isInstanceOf(ResponseStatusException.class);
        verify(repository).giveBack(eq(1L), any());
    }
}
