package com.bailgada.subscription;

import com.bailgada.common.BusinessException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;

/**
 * सदस्यत्व तपासणे व देणे/काढणे.
 */
@Service
public class SubscriptionService {

    private final SubscriptionRepository subscriptionRepository;
    private final PlanRepository planRepository;

    public SubscriptionService(SubscriptionRepository subscriptionRepository, PlanRepository planRepository) {
        this.subscriptionRepository = subscriptionRepository;
        this.planRepository = planRepository;
    }

    /** वापरकर्ता सध्या प्रीमियम आहे का? */
    @Transactional(readOnly = true)
    public boolean isPremium(Long userId) {
        return subscriptionRepository
                .findFirstByUserIdAndActiveTrueAndEndAtAfterOrderByEndAtDesc(userId, Instant.now())
                .isPresent();
    }

    @Transactional(readOnly = true)
    public Instant premiumEndAt(Long userId) {
        return subscriptionRepository
                .findFirstByUserIdAndActiveTrueAndEndAtAfterOrderByEndAtDesc(userId, Instant.now())
                .map(Subscription::getEndAt)
                .orElse(null);
    }

    /** Admin किंवा Play कडून सदस्यत्व देणे (दिवस दिल्यास त्यानुसार). */
    @Transactional
    public Subscription grant(Long userId, Long planId, int days, String source) {
        if (days <= 0) {
            throw new BusinessException("दिवस 0 पेक्षा मोठे असावेत");
        }
        Subscription sub = new Subscription();
        sub.setUserId(userId);
        sub.setPlanId(planId);
        sub.setStartAt(Instant.now());
        sub.setEndAt(Instant.now().plus(days, ChronoUnit.DAYS));
        sub.setActive(true);
        sub.setSource(source);
        return subscriptionRepository.save(sub);
    }

    /** Admin प्रीमियम काढणे — चालू सदस्यता निष्क्रिय. */
    @Transactional
    public void revoke(Long userId) {
        List<Subscription> active = subscriptionRepository.findByUserIdOrderByEndAtDesc(userId);
        active.stream().filter(Subscription::isActive).forEach(s -> {
            s.setActive(false);
            subscriptionRepository.save(s);
        });
    }

    @Transactional(readOnly = true)
    public List<Plan> activePlans() {
        return planRepository.findByActiveTrueOrderByPricePaiseAsc();
    }
}
