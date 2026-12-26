package com.bailgada.config;

import com.bailgada.user.Role;
import com.bailgada.user.User;
import com.bailgada.user.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * पहिले Admin खाते तयार करणे.
 *
 * डिफॉल्ट Admin खाते हार्डकोड केलेले आहे: मोबाईल 7774998824 / पासवर्ड Shirke@96.
 * (env वरून APP_ADMIN_MOBILE, APP_ADMIN_PASSWORD दिल्यास ती मूल्ये वापरली जातात.)
 * हा क्रमांक ॲपमधील हार्डकोडेड Admin लॉगिनशी जुळतो.
 */
@Component
public class AdminBootstrap implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminBootstrap.class);

    private static final String DEFAULT_ADMIN_MOBILE = "7774998824";
    private static final String DEFAULT_ADMIN_PASSWORD = "Shirke@96";

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${APP_ADMIN_MOBILE:" + DEFAULT_ADMIN_MOBILE + "}")
    private String adminMobile;

    @Value("${APP_ADMIN_PASSWORD:" + DEFAULT_ADMIN_PASSWORD + "}")
    private String adminPassword;

    public AdminBootstrap(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public void run(String... args) {
        if (adminMobile == null || adminMobile.isBlank() || adminPassword == null || adminPassword.isBlank()) {
            if (userRepository.countByRole(Role.ADMIN) == 0) {
                log.warn("Admin अस्तित्वात नाही. APP_ADMIN_MOBILE व APP_ADMIN_PASSWORD सेट करा.");
            }
            return;
        }
        // आधीपासून खाते असल्यास ते Admin म्हणून निश्चित करा.
        User existing = userRepository.findByMobile(adminMobile).orElse(null);
        if (existing != null) {
            if (existing.getRole() != Role.ADMIN) {
                existing.setRole(Role.ADMIN);
                existing.setApproved(true);
                existing.setBlocked(false);
                userRepository.save(existing);
                log.info("विद्यमान खात्याला Admin केले: {}", adminMobile);
            }
            return;
        }
        User admin = new User();
        admin.setMobile(adminMobile);
        admin.setPasswordHash(passwordEncoder.encode(adminPassword));
        admin.setRole(Role.ADMIN);
        admin.setFullName("Admin");
        admin.setMobileVerified(true);
        userRepository.save(admin);
        log.info("प्रारंभिक Admin खाते तयार केले: {}", adminMobile);
    }
}
