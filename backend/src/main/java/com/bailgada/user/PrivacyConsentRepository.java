package com.bailgada.user;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface PrivacyConsentRepository extends JpaRepository<PrivacyConsent, Long> {

    Optional<PrivacyConsent> findByUserId(Long userId);
}
