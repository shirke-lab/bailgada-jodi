package com.bailgada.admin;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Admin API (फक्त ADMIN भूमिका).
 */
@RestController
@RequestMapping("/api/admin")
public class AdminController {

    private final AdminService adminService;

    public AdminController(AdminService adminService) {
        this.adminService = adminService;
    }

    @PostMapping("/premium")
    public ApiResponse<Void> grantPremium(@RequestBody AdminDtos.PremiumGrantRequest req) {
        adminService.grantPremium(req);
        return ApiResponse.ok("प्रीमियम दिले", null);
    }

    @DeleteMapping("/premium/{userId}")
    public ApiResponse<Void> revokePremium(@PathVariable Long userId) {
        adminService.revokePremium(userId);
        return ApiResponse.ok("प्रीमियम काढले", null);
    }

    @PostMapping("/users/{userId}/block")
    public ApiResponse<Void> block(@PathVariable Long userId, @RequestBody AdminDtos.BlockRequest req) {
        adminService.setBlocked(userId, req.blocked());
        return ApiResponse.ok(req.blocked() ? "युजर ब्लॉक केले" : "युजर अनब्लॉक केले", null);
    }

    /** मंजुरीच्या प्रतीक्षेतील खाती. */
    @GetMapping("/approvals")
    public ApiResponse<List<AdminDtos.PendingApprovalView>> approvals() {
        return ApiResponse.ok(adminService.pendingApprovals());
    }

    /** खाते मंजूर करणे / मंजुरी रद्द करणे. */
    @PostMapping("/users/{userId}/approval")
    public ApiResponse<Void> approve(@PathVariable Long userId,
                                     @RequestBody AdminDtos.ApprovalRequest req) {
        adminService.setApproved(userId, req.approved());
        return ApiResponse.ok(req.approved() ? "खाते मंजूर केले" : "मंजुरी रद्द केली", null);
    }

    @PostMapping("/announcements")
    public ApiResponse<Void> announce(@RequestBody AdminDtos.AnnouncementRequest req) {
        adminService.publishAnnouncement(SecurityUtils.currentUserId(), req);
        return ApiResponse.ok("घोषणा प्रकाशित", null);
    }

    @PostMapping("/competitions")
    public ApiResponse<Competition> createCompetition(@RequestBody AdminDtos.CompetitionRequest req) {
        return ApiResponse.ok("स्पर्धा जोडली", adminService.createCompetition(req));
    }

    @GetMapping("/reports")
    public ApiResponse<AdminDtos.ReportResponse> reports() {
        return ApiResponse.ok(adminService.report());
    }

    /** सर्व वापरकर्ते (ब्लॉक/मंजुरीसाठी). */
    @GetMapping("/users")
    public ApiResponse<List<AdminDtos.AdminUserView>> users() {
        return ApiResponse.ok(adminService.listUsers());
    }

    /** कोणी कोणाशी संपर्क केला — अहवाल. */
    @GetMapping("/contact-logs")
    public ApiResponse<List<AdminDtos.ContactLogView>> contactLogs() {
        return ApiResponse.ok(adminService.contactLogs());
    }
}
