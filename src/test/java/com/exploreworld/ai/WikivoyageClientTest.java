package com.exploreworld.ai;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;

import java.time.Clock;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withServerError;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;
import static org.hamcrest.Matchers.allOf;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.startsWith;

class WikivoyageClientTest {

    private static final String BASE = "https://{site}.wikivoyage.org/w/api.php";

    private MockRestServiceServer server;
    private WikivoyageClient client;

    @BeforeEach
    void setUp() {
        RestClient.Builder builder = RestClient.builder();
        server = MockRestServiceServer.bindTo(builder).build();
        client = new WikivoyageClient(builder, BASE, Clock.systemUTC());
    }

    private static String page(String title, String extract) {
        return "{\"query\":{\"pages\":[{\"pageid\":1,\"title\":\"" + title + "\",\"extract\":\""
                + extract.replace("\n", "\\n") + "\"}]}}";
    }

    private static String longText(String word) {
        return (word + " ").repeat(WikivoyageClient.MIN_CHARS / word.length() + 10).strip();
    }

    private static String romeExtract() {
        return "Rome is the capital of Italy.\n\n"
                + "== Get in ==\nTake a train to Termini.\n"
                + "=== By plane ===\nFiumicino airport.\n"
                + "== See ==\n" + longText("Colosseum") + "\n"
                + "=== Museums ===\nVatican Museums.\n"
                + "== Sleep ==\nHotel Example.\n";
    }

    @Test
    void find_returnsUsefulSectionsAndPageUrl() {
        server.expect(requestTo(allOf(startsWith("https://en.wikivoyage.org/w/api.php"),
                        containsString("titles=Rome"))))
                .andRespond(withSuccess(page("Rome", romeExtract()), MediaType.APPLICATION_JSON));

        CityReference ref = client.find("Rome", true).orElseThrow();

        assertEquals("Rome", ref.title());
        assertEquals("https://en.wikivoyage.org/wiki/Rome", ref.url());
        assertTrue(ref.text().startsWith("Rome is the capital of Italy."));
        assertTrue(ref.text().contains("Colosseum"));
        assertTrue(ref.text().contains("Vatican Museums."));
        assertFalse(ref.text().contains("Termini"), "Get in bölümü atılmalı");
        assertFalse(ref.text().contains("Fiumicino"), "Get in'in alt bölümü de atılmalı");
        assertFalse(ref.text().contains("Hotel Example"), "Sleep bölümü atılmalı");
        server.verify();
    }

    @Test
    void find_missingPage_isEmpty() {
        server.expect(requestTo(containsString("en.wikivoyage.org")))
                .andRespond(withSuccess("{\"query\":{\"pages\":[{\"title\":\"Nowhere\",\"missing\":true}]}}",
                        MediaType.APPLICATION_JSON));

        assertEquals(Optional.empty(), client.find("Nowhere", true));
    }

    @Test
    void find_disambiguationPage_isEmpty() {
        server.expect(requestTo(containsString("en.wikivoyage.org")))
                .andRespond(withSuccess("{\"query\":{\"pages\":[{\"pageid\":2,\"title\":\"Valencia\","
                                + "\"pageprops\":{\"disambiguation\":\"\"},\"extract\":\"" + longText("Valencia") + "\"}]}}",
                        MediaType.APPLICATION_JSON));

        assertEquals(Optional.empty(), client.find("Valencia", true));
    }

    @Test
    void find_turkish_shortTurkishPageFallsBackToEnglish() {
        server.expect(requestTo(startsWith("https://tr.wikivoyage.org/")))
                .andRespond(withSuccess(page("Roma", "Roma, İtalya'nın başkentidir."), MediaType.APPLICATION_JSON));
        server.expect(requestTo(startsWith("https://en.wikivoyage.org/")))
                .andRespond(withSuccess(page("Rome", romeExtract()), MediaType.APPLICATION_JSON));

        CityReference ref = client.find("Roma", false).orElseThrow();

        assertEquals("https://en.wikivoyage.org/wiki/Rome", ref.url());
        server.verify();
    }

    @Test
    void find_cachesResult() {
        server.expect(requestTo(containsString("en.wikivoyage.org")))
                .andRespond(withSuccess(page("Rome", romeExtract()), MediaType.APPLICATION_JSON));

        client.find("Rome", true);
        Optional<CityReference> second = client.find("rome", true);

        assertTrue(second.isPresent());
        server.verify(); // ikinci çağrı ağa gitmedi
    }

    @Test
    void find_networkError_isEmptyAndNotCached() {
        server.expect(requestTo(containsString("en.wikivoyage.org"))).andRespond(withServerError());
        server.expect(requestTo(containsString("en.wikivoyage.org")))
                .andRespond(withSuccess(page("Rome", romeExtract()), MediaType.APPLICATION_JSON));

        assertEquals(Optional.empty(), client.find("Rome", true));
        assertTrue(client.find("Rome", true).isPresent());
        server.verify();
    }

    @Test
    void condense_cutsLongTextAtLineBoundary() {
        String line = "x".repeat(99) + "\n";
        String text = WikivoyageClient.condense(line.repeat(200));

        assertTrue(text.length() <= WikivoyageClient.MAX_CHARS);
        assertTrue(text.endsWith("x"));
    }
}
