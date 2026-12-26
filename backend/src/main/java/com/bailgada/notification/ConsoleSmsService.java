package com.bailgada.notification;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

/**
 * विकासासाठी OTP फक्त लॉगवर छापतो. उत्पादनात हे बंद करा (app.otp.dev-mode=false).
 */
@Service
@ConditionalOnProperty(name = "app.otp.dev-mode", havingValue = "true", matchIfMissing = true)
public class ConsoleSmsService implements SmsService {

    private static final Logger log = LoggerFactory.getLogger(ConsoleSmsService.class);

    @Override
    public void sendOtp(String mobile, String otp) {
        log.info("[DEV OTP] {} -> {}", mobile, otp);
    }
}
