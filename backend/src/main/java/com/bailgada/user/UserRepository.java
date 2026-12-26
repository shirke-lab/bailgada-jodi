package com.bailgada.user;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByMobile(String mobile);

    boolean existsByMobile(String mobile);

    List<User> findByRole(Role role);

    long countByRole(Role role);

    long countByCreatedAtAfter(Instant after);

    List<User> findByRoleAndBlockedFalse(Role role);

    /** Admin मंजुरीच्या प्रतीक्षेत असलेली खाती. */
    List<User> findByApprovedFalseOrderByCreatedAtAsc();

    /** Admin व्यवस्थापनासाठी — सर्व वापरकर्ते (नवीनतम आधी). */
    List<User> findAllByOrderByCreatedAtDesc();
}
