package com.bailgada.otp;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.Optional;

public interface OtpRepository extends JpaRepository<OtpRequest, Long> {

    Optional<OtpRequest> findTopByMobileAndPurposeAndConsumedFalseOrderByCreatedAtDesc(
            String mobile, OtpPurpose purpose);

    /** ठराविक कालावधीत दिलेल्या मोबाईलसाठी किती OTP विनंत्या झाल्या (दर-मर्यादा). */
    long countByMobileAndCreatedAtAfter(String mobile, Instant after);
}
