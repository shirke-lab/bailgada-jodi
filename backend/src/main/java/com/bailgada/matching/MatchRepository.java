package com.bailgada.matching;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface MatchRepository extends JpaRepository<Match, Long> {

    @Query("select m from Match m where (m.bullAId = :a and m.bullBId = :b) or (m.bullAId = :b and m.bullBId = :a)")
    Optional<Match> findBetween(Long a, Long b);

    List<Match> findByBullAIdOrBullBId(Long bullAId, Long bullBId);
}
