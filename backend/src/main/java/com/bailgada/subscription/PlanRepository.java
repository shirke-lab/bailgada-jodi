package com.bailgada.subscription;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PlanRepository extends JpaRepository<Plan, Long> {

    Optional<Plan> findByCode(String code);

    List<Plan> findByActiveTrueOrderByPricePaiseAsc();

    /** Admin व्यवस्थापनासाठी — सर्व प्लॅन (निष्क्रिय सह). */
    List<Plan> findAllByOrderByPricePaiseAsc();
}
