package com.bailgada.admin;

import jakarta.persistence.*;

import java.time.Instant;
import java.time.LocalDate;

/**
 * स्पर्धा — तारीख, ठिकाण.
 */
@Entity
@Table(name = "competitions")
public class Competition {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(columnDefinition = "text")
    private String description;

    @Column(name = "event_date")
    private LocalDate eventDate;

    @Column(length = 200)
    private String venue;

    @Column(length = 120)
    private String district;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public LocalDate getEventDate() { return eventDate; }
    public void setEventDate(LocalDate eventDate) { this.eventDate = eventDate; }
    public String getVenue() { return venue; }
    public void setVenue(String venue) { this.venue = venue; }
    public String getDistrict() { return district; }
    public void setDistrict(String district) { this.district = district; }
    public Instant getCreatedAt() { return createdAt; }
}
