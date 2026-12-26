package com.bailgada.subscription;

/**
 * Google Play खरेदी पडताळणीचा निकाल.
 */
public record PlayPurchase(
        boolean valid,
        String orderId,
        long expiryTimeMillis,
        int paymentState,
        String rawResponse
) {
}
