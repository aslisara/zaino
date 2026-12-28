package com.exploreworld.trip;

import java.time.LocalDate;
import java.util.List;

/**
 * Linki açan herkesin gördüğü gezi. Bilerek dar tutulur: kimlik numaraları, e-posta ve
 * paylaşma kodu burada yer almaz. Tarihi olmayan gezide tarih alanları null döner.
 */
public record SharedTripResponse(String title, String city, String country, String sharedBy,
                                 LocalDate startDate, LocalDate endDate, List<Day> days) {

    public record Day(int dayNumber, LocalDate date, List<Stop> stops) {}

    public record Stop(String name, Double latitude, Double longitude, String note) {}

    public static SharedTripResponse from(Trip t, String sharedBy) {
        List<Day> days = t.getDays().stream()
                .map(d -> new Day(d.getDayNumber(), t.dateOfDay(d.getDayNumber()), d.getStops().stream()
                        .map(s -> new Stop(s.getName(), s.getLatitude(), s.getLongitude(), s.getNote()))
                        .toList()))
                .toList();
        return new SharedTripResponse(t.getTitle(), t.getCity(), t.getCountry(), sharedBy,
                t.getStartDate(), t.getEndDate(), days);
    }
}
