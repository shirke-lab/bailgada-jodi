package com.bailgada.report;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

/**
 * तक्रारीसंबंधी DTO.
 */
public final class ReportDtos {

    private ReportDtos() {
    }

    /** नवीन तक्रार नोंदवणे. */
    public record CreateReportRequest(
            @NotNull ReportTargetType targetType,
            @NotNull Long targetId,
            @NotBlank String reason,
            String details) {
    }

    /** तक्रारीचे दृश्य (Admin साठी). */
    public record ReportView(
            Long id,
            Long reporterUserId,
            ReportTargetType targetType,
            Long targetId,
            String reason,
            String details,
            ReportStatus status,
            String createdAt) {
    }

    /** तक्रार हाताळणे — RESOLVED किंवा DISMISSED. */
    public record ResolveRequest(@NotNull ReportStatus status) {
    }
}
