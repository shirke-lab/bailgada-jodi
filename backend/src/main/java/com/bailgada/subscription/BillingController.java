package com.bailgada.subscription;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * सदस्यता व Google Play बिलिंग API.
 */
@RestController
@RequestMapping("/api/billing")
public class BillingController {

    private final BillingService billingService;

    public BillingController(BillingService billingService) {
        this.billingService = billingService;
    }

    /** उपलब्ध प्लॅन (किंमत व मुदत Admin ठरवतो). */
    @GetMapping("/plans")
    public ApiResponse<List<BillingDtos.PlanDto>> plans() {
        return ApiResponse.ok(billingService.plans());
    }

    /** सध्याची सदस्यता स्थिती. */
    @GetMapping("/status")
    public ApiResponse<BillingDtos.SubscriptionStatusDto> status() {
        return ApiResponse.ok(billingService.status(SecurityUtils.currentUserId()));
    }

    /** क्लायंटने खरेदी केल्यावर सर्व्हर-साइड पडताळणी व प्रीमियम देणे. */
    @PostMapping("/verify")
    public ApiResponse<BillingDtos.SubscriptionStatusDto> verify(@Valid @RequestBody BillingDtos.VerifyPurchaseRequest req) {
        return ApiResponse.ok("खरेदी पडताळली", billingService.verifyAndGrant(SecurityUtils.currentUserId(), req));
    }
}
