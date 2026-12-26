package com.bailgada.user;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import org.springframework.web.bind.annotation.*;

/**
 * वापर-विश्लेषण संमती व्यवस्थापन.
 */
@RestController
@RequestMapping("/api/users/me/consent")
public class ConsentController {

    private final PrivacyConsentRepository repository;

    public ConsentController(PrivacyConsentRepository repository) {
        this.repository = repository;
    }

    public record ConsentRequest(boolean analyticsConsent) {
    }

    @GetMapping
    public ApiResponse<ConsentRequest> get() {
        boolean consent = repository.findByUserId(SecurityUtils.currentUserId())
                .map(PrivacyConsent::isAnalyticsConsent).orElse(false);
        return ApiResponse.ok(new ConsentRequest(consent));
    }

    @PutMapping
    public ApiResponse<Void> set(@RequestBody ConsentRequest req) {
        Long userId = SecurityUtils.currentUserId();
        PrivacyConsent consent = repository.findByUserId(userId).orElseGet(() -> {
            PrivacyConsent c = new PrivacyConsent();
            c.setUserId(userId);
            return c;
        });
        consent.setAnalyticsConsent(req.analyticsConsent());
        repository.save(consent);
        return ApiResponse.ok("संमती जतन केली", null);
    }
}
