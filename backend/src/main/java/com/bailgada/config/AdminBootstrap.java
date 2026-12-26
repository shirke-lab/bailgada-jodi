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
 * पहिले Admin खाते सुरक्षितपणे तयार करणे.
 * पासवर्ड कोडमध्ये ठेवू नये — env वरून घ्या: APP_ADMIN_MOBILE, APP_ADMIN_PASSWORD.
 */
@Component
public class AdminBootstrap implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminBootstrap.class);

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${APP_ADMIN_MOBILE:}")
    private String adminMobile;

    @Value("${APP_ADMIN_PASSWORD:}")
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
        if (userRepository.findByMobile(adminMobile).isPresent()) {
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
