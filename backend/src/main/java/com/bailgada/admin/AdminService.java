package com.bailgada.admin;

import com.bailgada.analytics.AnalyticsEventRepository;
import com.bailgada.common.BusinessException;
import com.bailgada.notification.FcmService;
import com.bailgada.subscription.PaymentRepository;
import com.bailgada.subscription.SubscriptionRepository;
import com.bailgada.subscription.SubscriptionService;
import com.bailgada.user.Role;
import com.bailgada.user.User;
import com.bailgada.user.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.List;

/**
 * Admin क्रिया: प्रीमियम, ब्लॉक, घोषणा, स्पर्धा व अहवाल.
 */
@Service
public class AdminService {

    private final UserRepository userRepository;
    private final SubscriptionService subscriptionService;
    private final SubscriptionRepository subscriptionRepository;
    private final AnalyticsEventRepository analyticsRepository;
    private final PaymentRepository paymentRepository;
    private final AnnouncementRepository announcementRepository;
    private final CompetitionRepository competitionRepository;
    private final FcmService fcmService;

    public AdminService(UserRepository userRepository,
                        SubscriptionService subscriptionService,
                        SubscriptionRepository subscriptionRepository,
                        AnalyticsEventRepository analyticsRepository,
                        PaymentRepository paymentRepository,
                        AnnouncementRepository announcementRepository,
                        CompetitionRepository competitionRepository,
                        FcmService fcmService) {
        this.userRepository = userRepository;
        this.subscriptionService = subscriptionService;
        this.subscriptionRepository = subscriptionRepository;
        this.analyticsRepository = analyticsRepository;
        this.paymentRepository = paymentRepository;
        this.announcementRepository = announcementRepository;
        this.competitionRepository = competitionRepository;
        this.fcmService = fcmService;
    }

    /** प्रीमियम देणे — दिवस निवडून. */
    @Transactional
    public void grantPremium(AdminDtos.PremiumGrantRequest req) {
        userRepository.findById(req.userId())
                .orElseThrow(() -> new BusinessException("वापरकर्ता सापडला नाही"));
        subscriptionService.grant(req.userId(), req.planId(), req.days(), "ADMIN");
        userRepository.findById(req.userId()).ifPresent(u ->
                fcmService.sendToToken(u.getFcmToken(), "प्रीमियम सुरू",
                        "तुमचे " + req.days() + " दिवसांचे प्रीमियम सुरू झाले आहे"));
    }

    /** प्रीमियम काढणे. */
    @Transactional
    public void revokePremium(Long userId) {
        subscriptionService.revoke(userId);
    }

    /** युजर ब्लॉक/अनब्लॉक. */
    @Transactional
    public void setBlocked(Long userId, boolean blocked) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("वापरकर्ता सापडला नाही"));
        if (user.getRole() == Role.ADMIN) {
            throw new BusinessException("Admin खाते ब्लॉक करता येत नाही");
        }
        user.setBlocked(blocked);
        userRepository.save(user);
    }

    /** Admin मंजुरीच्या प्रतीक्षेतील खाती (डॉक्टर इ.). */
    @Transactional(readOnly = true)
    public List<AdminDtos.PendingApprovalView> pendingApprovals() {
        return userRepository.findByApprovedFalseOrderByCreatedAtAsc().stream()
                .map(u -> new AdminDtos.PendingApprovalView(
                        u.getId(), u.getMobile(), u.getRole().name(), u.getFullName(),
                        u.getCreatedAt() == null ? null : u.getCreatedAt().toString()))
                .toList();
    }

    /** खाते मंजूर करणे किंवा मंजुरी रद्द करणे. */
    @Transactional
    public void setApproved(Long userId, boolean approved) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("वापरकर्ता सापडला नाही"));
        user.setApproved(approved);
        userRepository.save(user);
        if (approved) {
            fcmService.sendToToken(user.getFcmToken(), "खाते मंजूर",
                    "तुमचे खाते मंजूर झाले आहे. आता लॉगिन करू शकता.");
        }
    }

    /** घोषणा तयार करणे; हवे असल्यास सर्वांना नोटिफिकेशन. */
    @Transactional
    public void publishAnnouncement(Long adminId, AdminDtos.AnnouncementRequest req) {
        Announcement a = new Announcement();
        a.setTitle(req.title());
        a.setBody(req.body());
        a.setCreatedBy(adminId);
        announcementRepository.save(a);
        if (req.notifyAllUsers()) {
            List<String> tokens = userRepository.findByRoleAndBlockedFalse(Role.OWNER).stream()
                    .map(User::getFcmToken).filter(t -> t != null && !t.isBlank()).toList();
            fcmService.broadcast(tokens, req.title(), req.body());
        }
    }

    @Transactional
    public Competition createCompetition(AdminDtos.CompetitionRequest req) {
        Competition c = new Competition();
        c.setTitle(req.title());
        c.setDescription(req.description());
        c.setEventDate(req.eventDate() == null || req.eventDate().isBlank() ? null : LocalDate.parse(req.eventDate()));
        c.setVenue(req.venue());
        c.setDistrict(req.district());
        return competitionRepository.save(c);
    }

    /** एकत्रित अहवाल. */
    @Transactional(readOnly = true)
    public AdminDtos.ReportResponse report() {
        Instant now = Instant.now();
        Instant startOfToday = LocalDate.now(ZoneId.of("Asia/Kolkata"))
                .atStartOfDay(ZoneId.of("Asia/Kolkata")).toInstant();
        long newUsersToday = userRepository.countByCreatedAtAfter(startOfToday);
        long newUsers30 = userRepository.countByCreatedAtAfter(now.minus(30, ChronoUnit.DAYS));
        long premium = subscriptionRepository.countByActiveTrueAndEndAtAfter(now);
        return new AdminDtos.ReportResponse(
                userRepository.count(),
                newUsersToday,
                newUsers30,
                premium,
                analyticsRepository.countByEventType("LIKE"),
                analyticsRepository.countByEventType("DISLIKE"),
                analyticsRepository.countByEventType("CONTACT"),
                analyticsRepository.countByEventType("PAGE_VIEW"),
                avgPageSeconds(),
                paymentRepository.countByStatusAndCreatedAtAfter("SUCCESS", startOfToday),
                paymentRepository.countByStatusAndCreatedAtAfter("FAILED", startOfToday));
    }

    /** पेजवरील सरासरी वेळ (सेकंद). */
    private double avgPageSeconds() {
        List<com.bailgada.analytics.AnalyticsEvent> views =
                analyticsRepository.findByEventTypeOrderByCreatedAtDesc("PAGE_VIEW");
        long totalMs = 0;
        long count = 0;
        for (var v : views) {
            if (v.getDurationMs() != null) {
                totalMs += v.getDurationMs();
                count++;
            }
        }
        return count == 0 ? 0 : Math.round((totalMs / (double) count) / 100.0) / 10.0;
    }

    /** कोणी कोणाशी संपर्क केला (नवीनतम आधी). */
    @Transactional(readOnly = true)
    public List<AdminDtos.ContactLogView> contactLogs() {
        return analyticsRepository.findByEventTypeOrderByCreatedAtDesc("CONTACT").stream()
                .map(e -> new AdminDtos.ContactLogView(
                        e.getId(), e.getUserId(),
                        e.getUserId() == null ? null
                                : userRepository.findById(e.getUserId()).map(User::getMobile).orElse(null),
                        e.getTargetId(),
                        e.getCreatedAt() == null ? null : e.getCreatedAt().toString()))
                .toList();
    }

    /** सर्व वापरकर्ते (ब्लॉक/मंजुरीसाठी). */
    @Transactional(readOnly = true)
    public List<AdminDtos.AdminUserView> listUsers() {
        return userRepository.findAllByOrderByCreatedAtDesc().stream()
                .map(u -> new AdminDtos.AdminUserView(
                        u.getId(), u.getMobile(), u.getRole().name(), u.getFullName(),
                        u.isBlocked(), u.isApproved(),
                        u.getCreatedAt() == null ? null : u.getCreatedAt().toString()))
                .toList();
    }
}
