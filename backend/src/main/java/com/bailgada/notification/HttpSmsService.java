package com.bailgada.notification;

import com.bailgada.common.BusinessException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

import java.util.HashMap;
import java.util.Map;

/**
 * खरा SMS गेटवे (HTTP API). app.otp.dev-mode=false आणि provider=fast2sms नसल्यास हा वापरला जातो.
 * गेटवेचा पत्ता, किल्ली व साहाय्यक मजकूर env वरून दिले जातात — कोडमध्ये गुप्त माहिती नको.
 *
 *   APP_SMS_URL, APP_SMS_API_KEY, APP_SMS_SENDER, APP_SMS_TEMPLATE
 * बॉडी स्वरूप: {"to":"<mobile>","sender":"<sender>","message":"<msg>"}
 * हेडर: Authorization: Bearer &lt;api-key&gt;
 */
@Service
@ConditionalOnExpression("!('${app.otp.dev-mode:true}'.trim().equalsIgnoreCase('true')) and !('${app.sms.provider:generic}'.trim().equalsIgnoreCase('fast2sms'))")
public class HttpSmsService implements SmsService {

    private static final Logger log = LoggerFactory.getLogger(HttpSmsService.class);

    private final RestClient restClient;
    private final String url;
    private final String apiKey;
    private final String sender;
    private final String template;

    public HttpSmsService(@Value("${app.sms.url:}") String url,
                          @Value("${app.sms.api-key:}") String apiKey,
                          @Value("${app.sms.sender:BAILGADA}") String sender,
                          @Value("${app.sms.template:तुमचा OTP: %s}") String template) {
        this.url = url;
        this.apiKey = apiKey;
        this.sender = sender;
        this.template = template;
        this.restClient = RestClient.builder().build();
        log.info("SMS provider = generic (URL {})", url == null || url.isBlank() ? "सेट केलेला नाही" : url);
    }

    @Override
    public void sendOtp(String mobile, String otp) {
        if (url == null || url.isBlank()) {
            throw new IllegalStateException("SMS गेटवे सेट केलेला नाही: APP_SMS_URL द्या (किंवा dev-mode चालू करा)");
        }
        String message = template.contains("%s") ? String.format(template, otp) : template + " " + otp;
        Map<String, Object> body = new HashMap<>();
        body.put("to", mobile);
        body.put("sender", sender);
        body.put("message", message);
        try {
            restClient.post()
                    .uri(url)
                    .contentType(MediaType.APPLICATION_JSON)
                    .header("Authorization", "Bearer " + apiKey)
                    .body(body)
                    .retrieve()
                    .toBodilessEntity();
            log.info("SMS पाठवला: {}", mobile);
        } catch (Exception e) {
            log.error("SMS पाठवता आला नाही: {}", mobile, e);
            throw new BusinessException("OTP पाठवता आला नाही. काही वेळाने पुन्हा प्रयत्न करा.");
        }
    }
}
