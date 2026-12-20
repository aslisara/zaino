package com.exploreworld.trip;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.List;

/**
 * Bir geziyi iCalendar (RFC 5545) formatına çevirir: her gün için tüm gün süren bir
 * etkinlik. Google Takvim, Apple Takvim ve Outlook bu dosyayı içe aktarabilir.
 */
public final class TripCalendar {

    private static final DateTimeFormatter DATE = DateTimeFormatter.BASIC_ISO_DATE;
    private static final DateTimeFormatter STAMP =
            DateTimeFormatter.ofPattern("yyyyMMdd'T'HHmmss'Z'").withZone(ZoneOffset.UTC);
    private static final String CRLF = "\r\n";

    private TripCalendar() {}

    public static String render(Trip trip, Instant now) {
        if (trip.getStartDate() == null) {
            throw new IllegalStateException("Gezinin başlangıç tarihi yok");
        }
        StringBuilder out = new StringBuilder();
        line(out, "BEGIN:VCALENDAR");
        line(out, "VERSION:2.0");
        line(out, "PRODID:-//Zaino//Trip Calendar//TR");
        line(out, "CALSCALE:GREGORIAN");
        line(out, "METHOD:PUBLISH");
        line(out, "X-WR-CALNAME:" + escape(trip.getTitle()));
        String location = escape(trip.getCity() + ", " + trip.getCountry());
        for (TripDay day : trip.getDays()) {
            LocalDate date = trip.dateOfDay(day.getDayNumber());
            line(out, "BEGIN:VEVENT");
            line(out, "UID:trip-" + trip.getId() + "-day-" + day.getDayNumber() + "@zaino");
            line(out, "DTSTAMP:" + STAMP.format(now));
            line(out, "DTSTART;VALUE=DATE:" + DATE.format(date));
            // Tüm gün etkinliklerde DTEND hariç tutulur: bir günlük etkinlik ertesi gün biter.
            line(out, "DTEND;VALUE=DATE:" + DATE.format(date.plusDays(1)));
            line(out, "SUMMARY:" + escape(trip.getTitle() + " · " + day.getDayNumber() + ". gün · " + trip.getCity()));
            line(out, "LOCATION:" + location);
            String description = describe(day.getStops());
            if (!description.isEmpty()) {
                line(out, "DESCRIPTION:" + escape(description));
            }
            line(out, "TRANSP:TRANSPARENT");
            line(out, "END:VEVENT");
        }
        line(out, "END:VCALENDAR");
        return out.toString();
    }

    private static String describe(List<TripStop> stops) {
        StringBuilder sb = new StringBuilder();
        for (TripStop stop : stops) {
            if (!sb.isEmpty()) sb.append('\n');
            sb.append(stop.getSortOrder()).append(". ").append(stop.getName());
            if (stop.getNote() != null && !stop.getNote().isBlank()) {
                sb.append(" — ").append(stop.getNote().strip());
            }
        }
        return sb.toString();
    }

    /** TEXT değerlerinde ters bölü, virgül, noktalı virgül ve satır sonu kaçışlanır. */
    static String escape(String value) {
        return value.replace("\\", "\\\\")
                .replace(";", "\\;")
                .replace(",", "\\,")
                .replace("\r\n", "\\n")
                .replace("\n", "\\n")
                .replace("\r", "\\n");
    }

    /**
     * Satırı en fazla 75 oktetlik parçalara böler (devam satırları bir boşlukla başlar).
     * UTF-8 çok baytlı karakterler ortadan bölünmez.
     */
    static void line(StringBuilder out, String content) {
        int limit = 75;
        int bytes = 0;
        int i = 0;
        while (i < content.length()) {
            int cp = content.codePointAt(i);
            int len = new String(Character.toChars(cp)).getBytes(StandardCharsets.UTF_8).length;
            if (bytes + len > limit) {
                out.append(CRLF).append(' ');
                bytes = 1;
                limit = 75;
            }
            out.appendCodePoint(cp);
            bytes += len;
            i += Character.charCount(cp);
        }
        out.append(CRLF);
    }
}
