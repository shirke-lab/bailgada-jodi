package com.bailgada.notification;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.stereotype.Service;

/**
 * विकासासाठी OTP फक्त लॉगवर छापतो. उत्पादनात हे बंद करा (app.otp.dev-mode=false).
 *
 * app.otp.dev-mode="true" (किंवा अनुपस्थित) असल्यास सक्रिय.
 */
@Service
@ConditionalOnExpression("'${app.otp.dev-mode:true}'.trim().equalsIgnoreCase('true')")
public class ConsoleSmsService implements SmsService {

    private static final Logger log = LoggerFactory.getLogger(ConsoleSmsService.class);

    @Override
    public void sendOtp(String mobile, String otp) {
        log.info("[DEV OTP] {} -> {}", mobile, otp);
    }
}
