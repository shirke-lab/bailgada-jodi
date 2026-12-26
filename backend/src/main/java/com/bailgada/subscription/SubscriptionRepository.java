package com.bailgada.subscription;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface SubscriptionRepository extends JpaRepository<Subscription, Long> {

    List<Subscription> findByUserIdOrderByEndAtDesc(Long userId);

    Optional<Subscription> findFirstByUserIdAndActiveTrueAndEndAtAfterOrderByEndAtDesc(Long userId, Instant now);

    long countByActiveTrueAndEndAtAfter(Instant now);
}
