package com.bailgada.notification;

import com.bailgada.common.BusinessException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

import java.util.Map;

/**
 * Fast2SMS गेटवे (भारतातील स्वस्त OTP SMS).
 *
 * app.otp.dev-mode=false आणि app.sms.provider=fast2sms असल्यासच सक्रिय होतो.
 *
 *   APP_SMS_API_KEY  — Fast2SMS खात्यातील "Authorization Key"
 *   APP_SMS_ROUTE    — डिफॉल्ट "otp" (Fast2SMS चा तयार टेम्पलेट: "Your OTP: {#var#}")
 *
 * API: POST https://www.fast2sms.com/dev/bulkV2
 *      header: authorization: &lt;key&gt;
 *      body  : route=otp, variables_values=&lt;otp&gt;, numbers=&lt;mobile&gt;
 */
@Service
@ConditionalOnExpression("!('${app.otp.dev-mode:true}'.trim().equalsIgnoreCase('true')) and '${app.sms.provider:generic}'.trim().equalsIgnoreCase('fast2sms')")
public class Fast2SmsService implements SmsService {

    private static final Logger log = LoggerFactory.getLogger(Fast2SmsService.class);

    private final RestClient restClient;
    private final String url;
    private final String apiKey;
    private final String route;

    public Fast2SmsService(@Value("${app.sms.url:https://www.fast2sms.com/dev/bulkV2}") String url,
                           @Value("${app.sms.api-key:}") String apiKey,
                           @Value("${app.sms.route:otp}") String route) {
        this.url = url;
        this.apiKey = apiKey;
        this.route = route;
        this.restClient = RestClient.builder().build();
        log.info("SMS provider = fast2sms (route={})", route);
    }

    @Override
    public void sendOtp(String mobile, String otp) {
        if (apiKey == null || apiKey.isBlank()) {
            throw new IllegalStateException("APP_SMS_API_KEY सेट केलेली नाही");
        }
        try {
            restClient.post()
                    .uri(url)
                    .contentType(MediaType.APPLICATION_JSON)
                    .header("authorization", apiKey)
                    .body(Map.of(
                            "route", route,
                            "variables_values", otp,
                            "numbers", mobile))
                    .retrieve()
                    .toBodilessEntity();
            log.info("Fast2SMS OTP पाठवला: {}", mobile);
        } catch (Exception e) {
            log.error("Fast2SMS पाठवता आला नाही: {}", mobile, e);
            throw new BusinessException("OTP पाठवता आला नाही. काही वेळाने पुन्हा प्रयत्न करा.");
        }
    }
}
