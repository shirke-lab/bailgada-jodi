package com.bailgada.bull;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface BullPhotoRepository extends JpaRepository<BullPhoto, Long> {

    List<BullPhoto> findByBullIdOrderBySortOrderAsc(Long bullId);

    long countByBullId(Long bullId);

    void deleteByBullId(Long bullId);
}
