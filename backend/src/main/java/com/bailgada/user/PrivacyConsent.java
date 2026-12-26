package com.bailgada.user;

import jakarta.persistence.*;

import java.time.Instant;

/**
 * गोपनीयता/विश्लेषण संमती.
 */
@Entity
@Table(name = "privacy_consents")
public class PrivacyConsent {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false, unique = true)
    private Long userId;

    @Column(name = "analytics_consent", nullable = false)
    private boolean analyticsConsent = false;

    @Column(name = "accepted_at", nullable = false)
    private Instant acceptedAt = Instant.now();

    public Long getId() { return id; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public boolean isAnalyticsConsent() { return analyticsConsent; }
    public void setAnalyticsConsent(boolean analyticsConsent) { this.analyticsConsent = analyticsConsent; }
    public Instant getAcceptedAt() { return acceptedAt; }
    public void setAcceptedAt(Instant acceptedAt) { this.acceptedAt = acceptedAt; }
}
