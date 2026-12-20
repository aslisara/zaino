package com.exploreworld.trip;

import java.time.LocalDate;

/** Gezinin başlangıç tarihini ayarlar; null gönderilirse tarih kaldırılır. */
public record TripDateRequest(LocalDate startDate) {}
