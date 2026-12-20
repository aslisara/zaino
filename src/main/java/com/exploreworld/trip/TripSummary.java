package com.exploreworld.trip;

import java.time.LocalDate;

public record TripSummary(Long id, String title, String city, String country, int dayCount,
                          LocalDate startDate, LocalDate endDate) {

    public static TripSummary from(Trip t) {
        return new TripSummary(t.getId(), t.getTitle(), t.getCity(), t.getCountry(), t.getDays().size(),
                t.getStartDate(), t.getEndDate());
    }
}
