package com.bailgada.subscription;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;

public interface PaymentRepository extends JpaRepository<Payment, Long> {

    List<Payment> findByUserIdOrderByCreatedAtDesc(Long userId);

    long countByStatus(String status);

    long countByStatusAndCreatedAtAfter(String status, Instant after);

    boolean existsByPurchaseToken(String purchaseToken);
}
