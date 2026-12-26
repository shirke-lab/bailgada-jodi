package com.bailgada.matching;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface SwipeRepository extends JpaRepository<Swipe, Long> {

    Optional<Swipe> findByFromBullIdAndToBullId(Long fromBullId, Long toBullId);

    boolean existsByFromBullIdAndToBullId(Long fromBullId, Long toBullId);

    List<Swipe> findByFromBullId(Long fromBullId);

    Optional<Swipe> findByFromBullIdAndToBullIdAndLikedTrue(Long fromBullId, Long toBullId);

    List<Swipe> findByToBullIdAndLikedTrue(Long toBullId);
}
