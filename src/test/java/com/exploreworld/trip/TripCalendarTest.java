package com.exploreworld.trip;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Arrays;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class TripCalendarTest {

    private static final Instant NOW = Instant.parse("2027-01-02T03:04:05Z");

    private Trip trip(int days, LocalDate start) {
        Trip trip = new Trip(10L, "Roma Gezisi", "Roma", "İtalya");
        ReflectionTestUtils.setField(trip, "id", 7L);
        for (int i = 1; i <= days; i++) trip.addDay(i);
        trip.setStartDate(start);
        return trip;
    }

    /** Katlanmış satırları birleştirir (CRLF + boşluk). */
    private String unfold(String ics) {
        return ics.replace("\r\n ", "");
    }

    @Test
    @DisplayName("her gün için tüm gün süren bir etkinlik, ay sonunu doğru geçer")
    void rendersAllDayEventPerDay() {
        String ics = TripCalendar.render(trip(3, LocalDate.of(2027, 1, 30)), NOW);

        assertThat(ics).startsWith("BEGIN:VCALENDAR\r\nVERSION:2.0\r\n").endsWith("END:VCALENDAR\r\n");
        assertThat(ics.split("BEGIN:VEVENT", -1)).hasSize(4);
        assertThat(ics).contains(
                "UID:trip-7-day-1@zaino\r\n",
                "UID:trip-7-day-3@zaino\r\n",
                "DTSTAMP:20270102T030405Z\r\n",
                "DTSTART;VALUE=DATE:20270130\r\nDTEND;VALUE=DATE:20270131\r\n",
                "DTSTART;VALUE=DATE:20270201\r\nDTEND;VALUE=DATE:20270202\r\n",
                "LOCATION:Roma\\, İtalya\r\n");
    }

    @Test
    @DisplayName("tüm satırlar CRLF ile biter, çıplak LF yoktur")
    void usesCrlfOnly() {
        String ics = TripCalendar.render(trip(2, LocalDate.of(2027, 6, 1)), NOW);

        assertThat(ics.replace("\r\n", "")).doesNotContain("\n").doesNotContain("\r");
    }

    @Test
    @DisplayName("duraklar ve notlar açıklamaya numaralı ve kaçışlanmış olarak yazılır")
    void describesStopsEscaped() {
        Trip trip = trip(1, LocalDate.of(2027, 6, 1));
        TripDay day = trip.getDays().get(0);
        day.addStop("Kolezyum", 41.89, 12.49, "Bilet: online; sabah 9, erken git");
        day.addStop("Trevi Çeşmesi", null, null, null);

        String ics = unfold(TripCalendar.render(trip, NOW));

        assertThat(ics).contains(
                "DESCRIPTION:1. Kolezyum — Bilet: online\\; sabah 9\\, erken git\\n2. Trevi Çeşmesi\r\n");
    }

    @Test
    @DisplayName("özel karakterler RFC 5545'e göre kaçışlanır")
    void escapesText() {
        assertThat(TripCalendar.escape("a\\b;c,d\ne\r\nf")).isEqualTo("a\\\\b\\;c\\,d\\ne\\nf");
    }

    @Test
    @DisplayName("uzun satırlar 75 oktette katlanır, UTF-8 karakter bölünmez")
    void foldsLongLinesByOctets() {
        StringBuilder out = new StringBuilder();
        String value = "SUMMARY:" + "ğüşİöç".repeat(20);
        TripCalendar.line(out, value);

        String[] lines = out.toString().split("\r\n");
        assertThat(lines.length).isGreaterThan(1);
        Arrays.stream(lines).forEach(l ->
                assertThat(l.getBytes(StandardCharsets.UTF_8).length).isLessThanOrEqualTo(75));
        assertThat(unfold(out.toString())).isEqualTo(value + "\r\n");
    }

    @Test
    @DisplayName("tarihsiz gezi takvime çevrilemez")
    void requiresStartDate() {
        assertThatThrownBy(() -> TripCalendar.render(trip(1, null), NOW))
                .isInstanceOf(IllegalStateException.class);
    }
}
