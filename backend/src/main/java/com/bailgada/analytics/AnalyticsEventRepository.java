package com.bailgada.analytics;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;

public interface AnalyticsEventRepository extends JpaRepository<AnalyticsEvent, Long> {

    long countByEventType(String eventType);

    long countByEventTypeAndCreatedAtAfter(String eventType, Instant after);

    List<AnalyticsEvent> findByEventTypeOrderByCreatedAtDesc(String eventType);
}
