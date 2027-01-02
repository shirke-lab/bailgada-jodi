package com.bailgada.notification;

import com.bailgada.common.BusinessException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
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
    private static final ObjectMapper MAPPER = new ObjectMapper();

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
            throw new BusinessException("OTP सेवा कॉन्फिगर केलेली नाही (APP_SMS_API_KEY सेट करा)");
        }
        String response;
        try {
            response = restClient.post()
                    .uri(url)
                    .contentType(MediaType.APPLICATION_JSON)
                    .header("authorization", apiKey)
                    .body(Map.of(
                            "route", route,
                            "variables_values", otp,
                            "numbers", mobile))
                    .retrieve()
                    .body(String.class);
        } catch (Exception e) {
            log.error("Fast2SMS कडे विनंती अयशस्वी: {}", mobile, e);
            throw new BusinessException("OTP पाठवता आला नाही. काही वेळाने पुन्हा प्रयत्न करा.");
        }
        // Fast2SMS चुकीच्या किल्लीवर/मंजुरीअभावीही HTTP 200 देतो पण {"return":false} पाठवतो —
        // त्यामुळे प्रत्युत्तर पडताळूनच यश मानले जाते.
        if (!isSuccess(response)) {
            String reason = extractMessage(response);
            log.error("Fast2SMS ने OTP नाकारला: {} -> {}", mobile, response);
            throw new BusinessException(reason.isBlank()
                    ? "OTP पाठवता आला नाही. पुन्हा प्रयत्न करा."
                    : "OTP पाठवता आला नाही: " + reason);
        }
        log.info("Fast2SMS OTP पाठवला: {}", mobile);
    }

    /** प्रत्युत्तरात "return":true असल्यासच यश. */
    private boolean isSuccess(String body) {
        try {
            return MAPPER.readTree(body).path("return").asBoolean(false);
        } catch (Exception e) {
            return false;
        }
    }

    /** प्रत्युत्तरातील "message" (स्ट्रिंग किंवा यादी) काढून एका ओळीत. */
    private String extractMessage(String body) {
        try {
            JsonNode msg = MAPPER.readTree(body).path("message");
            if (msg.isArray()) {
                StringBuilder sb = new StringBuilder();
                msg.forEach(n -> {
                    if (sb.length() > 0) sb.append(", ");
                    sb.append(n.asText());
                });
                return sb.toString();
            }
            return msg.asText("");
        } catch (Exception e) {
            return "";
        }
    }
}
