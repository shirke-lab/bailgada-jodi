package com.bailgada.otp;

import com.bailgada.common.BusinessException;
import com.bailgada.notification.SmsService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.Instant;
import java.time.temporal.ChronoUnit;

/**
 * OTP तयार करणे व पडताळणे. OTP हॅश स्वरूपात साठवला जातो.
 */
@Service
public class OtpService {

    private static final SecureRandom RANDOM = new SecureRandom();

    private final OtpRepository repository;
    private final PasswordEncoder passwordEncoder;
    private final SmsService smsService;

    @Value("${app.otp.length:6}")
    private int otpLength;
    @Value("${app.otp.ttl-minutes:5}")
    private int ttlMinutes;
    @Value("${app.otp.max-attempts:5}")
    private int maxAttempts;
    @Value("${app.otp.max-per-window:5}")
    private int maxPerWindow;
    @Value("${app.otp.window-minutes:15}")
    private int windowMinutes;

    public OtpService(OtpRepository repository, PasswordEncoder passwordEncoder, SmsService smsService) {
        this.repository = repository;
        this.passwordEncoder = passwordEncoder;
        this.smsService = smsService;
    }

    /**
     * OTP तयार करून जतन करणे व SMS पाठवणे.
     *
     * इथे जाणीवपूर्वक @Transactional वापरलेले नाही — OTP आधी स्वतंत्र व्यवहारात
     * (repository.save ने) जतन व्हावा, आणि SMS पाठवताना त्रुटी आली तरी OTP कायम
     * राहावा. अन्यथा SMS अयशस्वी झाल्यास संपूर्ण व्यवहार फिरल्या जाऊन OTP
     * "तयारच होत नाही" असे होते.
     */
    public void issue(String mobile, OtpPurpose purpose) {
        // दर-मर्यादा: ठराविक कालावधीत जास्त विनंत्या रोखा (SMS खर्च व गैरवापर टाळण्यासाठी).
        long recent = repository.countByMobileAndCreatedAtAfter(
                mobile, Instant.now().minus(windowMinutes, ChronoUnit.MINUTES));
        if (recent >= maxPerWindow) {
            throw new BusinessException(HttpStatus.TOO_MANY_REQUESTS,
                    "खूप OTP विनंत्या झाल्या. काही वेळाने पुन्हा प्रयत्न करा.");
        }
        String otp = generate();
        OtpRequest req = new OtpRequest();
        req.setMobile(mobile);
        req.setPurpose(purpose);
        req.setOtpHash(passwordEncoder.encode(otp));
        req.setExpiresAt(Instant.now().plus(ttlMinutes, ChronoUnit.MINUTES));
        repository.save(req);   // स्वतंत्र व्यवहारात लगेच जतन होतो
        smsService.sendOtp(mobile, otp);
    }

    @Transactional
    public void verify(String mobile, OtpPurpose purpose, String otp) {
        OtpRequest req = repository.findTopByMobileAndPurposeAndConsumedFalseOrderByCreatedAtDesc(mobile, purpose)
                .orElseThrow(() -> new BusinessException("OTP विनंती सापडली नाही"));

        if (req.getExpiresAt().isBefore(Instant.now())) {
            throw new BusinessException("OTP कालबाह्य झाला. पुन्हा पाठवा.");
        }
        if (req.getAttempts() >= maxAttempts) {
            throw new BusinessException(HttpStatus.TOO_MANY_REQUESTS, "खूप प्रयत्न झाले. पुन्हा OTP मागवा.");
        }
        req.setAttempts(req.getAttempts() + 1);
        if (!passwordEncoder.matches(otp, req.getOtpHash())) {
            repository.save(req);
            throw new BusinessException("चुकीचा OTP");
        }
        req.setConsumed(true);
        repository.save(req);
    }

    private String generate() {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < otpLength; i++) {
            sb.append(RANDOM.nextInt(10));
        }
        return sb.toString();
    }
}
