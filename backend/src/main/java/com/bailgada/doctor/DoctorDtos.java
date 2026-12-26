package com.bailgada.doctor;

import jakarta.validation.constraints.NotBlank;

/**
 * डॉक्टर सल्ल्यासंबंधी DTO.
 */
public final class DoctorDtos {

    private DoctorDtos() {
    }

    public record AdviceRequest(@NotBlank String title, @NotBlank String body) {
    }

    public record AdviceView(Long id, String title, String body, String doctorName, String createdAt) {
    }
}
