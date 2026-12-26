package com.bailgada.bull;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface BullRepository extends JpaRepository<Bull, Long> {

    List<Bull> findByOwnerUserIdAndActiveTrueOrderByCreatedAtDesc(Long ownerUserId);

    List<Bull> findByActiveTrue();
}
