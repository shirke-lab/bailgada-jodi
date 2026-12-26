package com.bailgada.sale;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SaleListingRepository extends JpaRepository<SaleListing, Long> {

    /** सार्वजनिक यादी — मंजूर व अजून न विकलेली. */
    List<SaleListing> findByStatusAndSoldFalseOrderByCreatedAtDesc(SaleStatus status);

    /** Admin अहवाल/मंजुरीसाठी — स्थितीनुसार. */
    List<SaleListing> findByStatusOrderByCreatedAtDesc(SaleStatus status);

    List<SaleListing> findAllByOrderByCreatedAtDesc();

    /** मालकाच्या स्वतःच्या जाहिराती. */
    List<SaleListing> findByOwnerUserIdOrderByCreatedAtDesc(Long ownerUserId);

    /** एका बैलाची आधीच सक्रिय (न विकलेली) जाहिरात आहे का? */
    boolean existsByBullIdAndSoldFalse(Long bullId);
}
