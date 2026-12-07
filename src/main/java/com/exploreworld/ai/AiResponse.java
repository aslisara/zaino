package com.exploreworld.ai;

/** source, cevap bir kaynağa (Wikivoyage) dayanarak üretildiyse doludur; yoksa null. */
public record AiResponse(String text, Source source) {

    public AiResponse(String text) {
        this(text, null);
    }

    public record Source(String name, String url, String license) {

        static Source wikivoyage(CityReference ref) {
            return new Source("Wikivoyage", ref.url(), "CC BY-SA 4.0");
        }
    }
}
