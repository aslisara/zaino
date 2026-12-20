package com.exploreworld.trip;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;

/** startDate isteğe bağlıdır; gönderilmezse gezi tarihsiz oluşturulur, sonradan eklenebilir. */
public record TripCreateRequest(
        @NotBlank @Size(max = 150) String title,
        @NotBlank @Size(max = 100) String city,
        @NotBlank @Size(max = 100) String country,
        @Min(1) @Max(30) int dayCount,
        LocalDate startDate
) {
    public TripCreateRequest(String title, String city, String country, int dayCount) {
        this(title, city, country, dayCount, null);
    }
}
