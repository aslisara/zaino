package com.exploreworld.ai;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

class PiiMaskerTest {

    @ParameterizedTest
    @CsvSource(delimiter = '|', value = {
            "mail me at ayse.yilmaz@example.com please | mail me at [EMAIL] please",
            "iletişim: ayşe_99@örnek.com.tr            | iletişim: [EMAIL]",
            "call +90 532 123 45 67                    | call [PHONE]",
            "tel 0532 123 4567                          | tel [PHONE]",
            "ofis (0212) 555-12-34                      | ofis [PHONE]",
            "TC 10000000146                             | TC [TCKN]",
            "IBAN TR33 0006 1005 1978 6457 8413 26 ok   | IBAN [IBAN] ok",
            "iban tr330006100519786457841326            | iban [IBAN]",
            "card 4111 1111 1111 1111                   | card [CARD]",
            "card 4111-1111-1111-1111                   | card [CARD]",
    })
    void masksPersonalData(String input, String expected) {
        assertEquals(expected, PiiMasker.mask(input));
    }

    @ParameterizedTest
    @ValueSource(strings = {
            "museums, food and 2-3 hours of walking",
            "Rome, Italy",
            "İzmir, Türkiye",
            "trip in 2026 for 7 days",
            "between 10:00-12:00 near the Colosseum",
            "Route 66 and Highway 101",
    })
    void leavesOrdinaryTextAlone(String input) {
        assertEquals(input, PiiMasker.mask(input));
    }

    @Test
    void numbersThatFailChecksums_areNotMaskedAsThoseTypes() {
        // Luhn'dan geçmeyen 16 hane kart değildir; IBAN da kontrol hanesi tutmazsa IBAN sayılmaz.
        assertEquals("ref 1234 5678 9012 3456", PiiMasker.mask("ref 1234 5678 9012 3456"));
        assertEquals("code TR00 0000 0000 0000 0000 0000 00",
                PiiMasker.mask("code TR00 0000 0000 0000 0000 0000 00"));
    }

    @Test
    void invalidTckn_isTreatedAsPhoneNotTckn() {
        assertEquals("no [PHONE]", PiiMasker.mask("no 12345678901"));
    }

    @Test
    void masksSeveralItemsInOneText() {
        assertEquals("[EMAIL] or [PHONE], pay to [IBAN]",
                PiiMasker.mask("a@b.co or +44 20 7946 0958, pay to TR33 0006 1005 1978 6457 8413 26"));
    }

    @Test
    void nullAndBlank_areReturnedAsIs() {
        assertNull(PiiMasker.mask(null));
        assertEquals("  ", PiiMasker.mask("  "));
    }
}
