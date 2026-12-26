package com.bailgada.subscription;

import jakarta.persistence.*;

import java.time.Instant;

/**
 * Google Play खरेदीची नोंद (सर्व्हर-साइड पडताळणी).
 */
@Entity
@Table(name = "payments")
public class Payment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(name = "plan_id")
    private Long planId;

    @Column(name = "play_product_id", length = 120)
    private String playProductId;

    @Column(name = "purchase_token", length = 512)
    private String purchaseToken;

    @Column(name = "order_id", length = 200)
    private String orderId;

    @Column(name = "amount_paise")
    private Long amountPaise;

    @Column(nullable = false, length = 20)
    private String status;   // PENDING, SUCCESS, FAILED

    @Column(name = "raw_response", columnDefinition = "text")
    private String rawResponse;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public Long getPlanId() { return planId; }
    public void setPlanId(Long planId) { this.planId = planId; }
    public String getPlayProductId() { return playProductId; }
    public void setPlayProductId(String playProductId) { this.playProductId = playProductId; }
    public String getPurchaseToken() { return purchaseToken; }
    public void setPurchaseToken(String purchaseToken) { this.purchaseToken = purchaseToken; }
    public String getOrderId() { return orderId; }
    public void setOrderId(String orderId) { this.orderId = orderId; }
    public Long getAmountPaise() { return amountPaise; }
    public void setAmountPaise(Long amountPaise) { this.amountPaise = amountPaise; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getRawResponse() { return rawResponse; }
    public void setRawResponse(String rawResponse) { this.rawResponse = rawResponse; }
    public Instant getCreatedAt() { return createdAt; }
}
