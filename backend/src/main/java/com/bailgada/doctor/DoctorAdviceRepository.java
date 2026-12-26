package com.bailgada.doctor;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface DoctorAdviceRepository extends JpaRepository<DoctorAdvice, Long> {

    List<DoctorAdvice> findAllByOrderByCreatedAtDesc();
}
