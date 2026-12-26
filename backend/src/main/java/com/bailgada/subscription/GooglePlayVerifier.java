package com.bailgada.subscription;

import com.bailgada.common.BusinessException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.google.auth.oauth2.GoogleCredentials;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.FileInputStream;
import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.List;

/**
 * Google Play Developer API द्वारे सर्व्हर-साइड खरेदी पडताळणी.
 * <p>
 * सेवा खाते JSON फाइल कॉन्फिगमधून (env) दिली जाते; कोडमध्ये गुप्त माहिती ठेवू नका.
 */
@Service
public class GooglePlayVerifier {

    private static final Logger log = LoggerFactory.getLogger(GooglePlayVerifier.class);
    private static final String SCOPE = "https://www.googleapis.com/auth/androidpublisher";

    private final ObjectMapper mapper = new ObjectMapper();
    private final HttpClient httpClient = HttpClient.newHttpClient();

    @Value("${app.billing.package-name}")
    private String packageName;

    @Value("${app.billing.service-account-json:}")
    private String serviceAccountJson;

    /**
     * सदस्यता खरेदी पडताळणी.
     *
     * @param subscriptionId Play Console मधील सदस्यता उत्पादन आयडी
     * @param purchaseToken  क्लायंटकडून मिळालेला टोकन
     */
    public PlayPurchase verifySubscription(String subscriptionId, String purchaseToken) {
        try {
            String token = accessToken();
            String url = String.format(
                    "https://androidpublisher.googleapis.com/androidpublisher/v3/applications/%s/purchases/subscriptions/%s/tokens/%s",
                    packageName, subscriptionId, purchaseToken);
            HttpRequest request = HttpRequest.newBuilder(URI.create(url))
                    .header("Authorization", "Bearer " + token)
                    .GET()
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) {
                log.warn("Play पडताळणी अयशस्वी: {}", response.statusCode());
                return new PlayPurchase(false, null, 0, -1, response.body());
            }
            JsonNode node = mapper.readTree(response.body());
            String orderId = node.path("orderId").asText(null);
            long expiry = node.path("expiryTimeMillis").asLong(0);
            int paymentState = node.path("paymentState").asInt(-1);
            // paymentState: 0=प्रलंबित, 1=प्राप्त, 2=मोफत चाचणी
            boolean valid = paymentState == 1 || paymentState == 2;
            return new PlayPurchase(valid, orderId, expiry, paymentState, response.body());
        } catch (Exception e) {
            log.error("Play पडताळणी त्रुटी", e);
            throw new BusinessException("Google Play खरेदी पडताळता आली नाही");
        }
    }

    private String accessToken() throws Exception {
        if (serviceAccountJson == null || serviceAccountJson.isBlank()) {
            throw new BusinessException("Play सेवा खाते कॉन्फिगर केलेले नाही");
        }
        try (InputStream in = new FileInputStream(serviceAccountJson)) {
            GoogleCredentials credentials = GoogleCredentials.fromStream(in).createScoped(List.of(SCOPE));
            credentials.refreshIfExpired();
            return credentials.getAccessToken().getTokenValue();
        }
    }
}
