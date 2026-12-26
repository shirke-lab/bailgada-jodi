package com.bailgada.admin;

/**
 * Admin क्रियांसाठी DTO.
 */
public final class AdminDtos {

    private AdminDtos() {
    }

    public record PremiumGrantRequest(Long userId, Long planId, int days) {
    }

    public record BlockRequest(boolean blocked) {
    }

    public record AnnouncementRequest(String title, String body, boolean notifyAllUsers) {
    }

    public record CompetitionRequest(String title, String description,
                                     String eventDate, String venue, String district) {
    }

    /** व्यवस्थापन अहवाल. */
    public record ReportResponse(
            long totalUsers,
            long newUsersToday,
            long newUsers30d,
            long premiumUsers,
            long likes,
            long dislikes,
            long contacts,
            long pageViews,
            double avgPageSeconds,
            long paymentsSuccessToday,
            long paymentsFailedToday) {
    }

    /** कोणी कोणाशी संपर्क केला (Admin अहवाल). */
    public record ContactLogView(
            Long id, Long userId, String mobile, Long targetBullId, String createdAt) {
    }

    /** Admin व्यवस्थापनासाठी वापरकर्ता दृश्य. */
    public record AdminUserView(
            Long id, String mobile, String role, String fullName,
            boolean blocked, boolean approved, String createdAt) {
    }

    public record ApprovalRequest(boolean approved) {
    }

    /** Admin मंजुरीच्या प्रतीक्षेतील खाते. */
    public record PendingApprovalView(
            Long id, String mobile, String role, String fullName, String createdAt) {
    }
}
