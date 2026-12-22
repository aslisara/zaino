package com.exploreworld.trip;

import java.time.Instant;

public record CalendarLinkResponse(String url, Instant expiresAt) {}
