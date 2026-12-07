package com.exploreworld.ai;

import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/ai")
public class AiController {

    private final AiService aiService;
    private final AiUsageService usageService;
    private final TravelPrompts prompts;
    private final WikivoyageClient wikivoyage;

    public AiController(AiService aiService, AiUsageService usageService, TravelPrompts prompts,
                        WikivoyageClient wikivoyage) {
        this.aiService = aiService;
        this.usageService = usageService;
        this.prompts = prompts;
        this.wikivoyage = wikivoyage;
    }

    @PostMapping
    public AiResponse ask(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody AiRequest request) {
        CityReference reference = findReference(request);
        String prompt = prompts.build(request, reference);
        usageService.consume(Long.valueOf(jwt.getSubject()));
        String text = aiService.ask(prompt);
        return new AiResponse(text, reference == null ? null : AiResponse.Source.wikivoyage(reference));
    }

    /** RAG: rehber ve gezi planı için şehrin Wikivoyage sayfası kaynak olarak getirilir. */
    private CityReference findReference(AiRequest request) {
        boolean needed = request.task() == AiRequest.Task.GUIDE || request.task() == AiRequest.Task.PLAN;
        String city = TravelPrompts.clean(request.city());
        if (!needed || city.isEmpty()) {
            return null;
        }
        return wikivoyage.find(city, request.english()).orElse(null);
    }
}
