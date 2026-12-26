package com.bailgada.matching;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface MatchPreferenceRepository extends JpaRepository<MatchPreference, Long> {

    Optional<MatchPreference> findByUserId(Long userId);
}
