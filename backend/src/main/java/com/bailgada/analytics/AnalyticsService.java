package com.bailgada.analytics;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * विश्लेषण घटना नोंदवणे. संमती नसल्यास काहीच नोंदवले जात नाही.
 */
@Service
public class AnalyticsService {

    private final AnalyticsEventRepository repository;

    public AnalyticsService(AnalyticsEventRepository repository) {
        this.repository = repository;
    }

    @Transactional
    public void record(Long userId, String eventType, Long targetId, Long durationMs, String meta) {
        AnalyticsEvent e = new AnalyticsEvent();
        e.setUserId(userId);
        e.setEventType(eventType);
        e.setTargetId(targetId);
        e.setDurationMs(durationMs);
        e.setMeta(meta == null ? null : meta.substring(0, Math.min(meta.length(), 255)));
        repository.save(e);
    }
}
