package com.exploreworld.trip;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;
import org.hibernate.annotations.Generated;
import org.hibernate.generator.EventType;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "trips")
public class Trip {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(nullable = false, length = 150)
    private String title;

    @Column(nullable = false, length = 100)
    private String city;

    @Column(nullable = false, length = 100)
    private String country;

    /** İsteğe bağlı; boşsa gezinin henüz tarihi yok. */
    @Column(name = "start_date")
    private LocalDate startDate;

    /** Paylaşma linkinin tahmin edilemez kodu; boşsa gezi paylaşılmıyor. */
    @Column(name = "share_code", length = 32, unique = true)
    private String shareCode;

    @Generated(event = EventType.INSERT)
    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private OffsetDateTime createdAt;

    @OneToMany(mappedBy = "trip", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("dayNumber ASC")
    private List<TripDay> days = new ArrayList<>();

    protected Trip() {
        // JPA için gerekli
    }

    public Trip(Long userId, String title, String city, String country) {
        this.userId = userId;
        this.title = title;
        this.city = city;
        this.country = country;
    }

    public TripDay addDay(int dayNumber) {
        TripDay day = new TripDay(this, dayNumber);
        days.add(day);
        return day;
    }

    public Long getId() { return id; }
    public Long getUserId() { return userId; }
    public String getTitle() { return title; }
    public String getCity() { return city; }
    public String getCountry() { return country; }
    public OffsetDateTime getCreatedAt() { return createdAt; }
    public List<TripDay> getDays() { return days; }
    public LocalDate getStartDate() { return startDate; }

    public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

    public String getShareCode() { return shareCode; }

    public void setShareCode(String shareCode) { this.shareCode = shareCode; }

    /** Verilen günün takvim tarihi (1. gün = başlangıç tarihi); tarih yoksa null. */
    public LocalDate dateOfDay(int dayNumber) {
        return startDate == null ? null : startDate.plusDays(dayNumber - 1L);
    }

    /** Son günün tarihi; tarih yoksa null. */
    public LocalDate getEndDate() {
        return startDate == null || days.isEmpty() ? startDate : dateOfDay(days.size());
    }
}