package com.bailgada.subscription;

import jakarta.validation.constraints.NotBlank;

/**
 * बिलिंगसंबंधी DTO.
 */
public final class BillingDtos {

    private BillingDtos() {
    }

    public record VerifyPurchaseRequest(
            @NotBlank String planCode,        // आमचा प्लॅन कोड (MONTHLY इ.)
            @NotBlank String productId,       // Play Console उत्पादन आयडी
            @NotBlank String purchaseToken) {
    }

    public record PlanDto(Long id, String code, String title, long pricePaise, int durationDays) {
        public static PlanDto of(Plan p) {
            return new PlanDto(p.getId(), p.getCode(), p.getTitle(), p.getPricePaise(), p.getDurationDays());
        }
    }

    public record SubscriptionStatusDto(boolean premium, String endAt, String planCode) {
    }
}
