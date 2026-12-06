package com.exploreworld.ai;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * İstemci artık serbest prompt göndermiyor; sadece ne istediğini (task) ve alanları gönderiyor.
 * Prompt'u backend kuruyor, böylece uç nokta genel amaçlı bir LLM proxy'si olarak kullanılamıyor.
 */
public record AiRequest(
        @NotNull Task task,
        @Size(max = 100) String city,
        @Size(max = 100) String country,
        @Min(1) @Max(7) Integer days,
        @Size(max = 200) String interests,
        @Pattern(regexp = "tr|en") String lang) {

    public enum Task { GUIDE, PLAN, CITIES, CULTURE }

    public boolean english() {
        return "en".equals(lang);
    }
}
