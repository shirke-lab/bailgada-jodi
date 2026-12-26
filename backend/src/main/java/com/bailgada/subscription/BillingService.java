package com.bailgada.subscription;

import com.bailgada.common.BusinessException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

/**
 * खरेदी पडताळून सदस्यत्व देणे व पेमेंट नोंदवणे.
 */
@Service
public class BillingService {

    private final PaymentRepository paymentRepository;
    private final PlanRepository planRepository;
    private final SubscriptionService subscriptionService;
    private final GooglePlayVerifier verifier;

    public BillingService(PaymentRepository paymentRepository,
                          PlanRepository planRepository,
                          SubscriptionService subscriptionService,
                          GooglePlayVerifier verifier) {
        this.paymentRepository = paymentRepository;
        this.planRepository = planRepository;
        this.subscriptionService = subscriptionService;
        this.verifier = verifier;
    }

    @Transactional
    public BillingDtos.SubscriptionStatusDto verifyAndGrant(Long userId, BillingDtos.VerifyPurchaseRequest req) {
        if (paymentRepository.existsByPurchaseToken(req.purchaseToken())) {
            throw new BusinessException("ही खरेदी आधीच वापरली आहे");
        }
        Plan plan = planRepository.findByCode(req.planCode())
                .orElseThrow(() -> new BusinessException("प्लॅन सापडला नाही"));

        Payment payment = new Payment();
        payment.setUserId(userId);
        payment.setPlanId(plan.getId());
        payment.setPlayProductId(req.productId());
        payment.setPurchaseToken(req.purchaseToken());
        payment.setAmountPaise(plan.getPricePaise());
        payment.setStatus("PENDING");
        paymentRepository.save(payment);

        PlayPurchase purchase = verifier.verifySubscription(req.productId(), req.purchaseToken());
        payment.setRawResponse(purchase.rawResponse());
        payment.setOrderId(purchase.orderId());

        if (!purchase.valid()) {
            payment.setStatus("FAILED");
            paymentRepository.save(payment);
            throw new BusinessException("खरेदी पडताळणी अयशस्वी");
        }

        payment.setStatus("SUCCESS");
        paymentRepository.save(payment);
        subscriptionService.grant(userId, plan.getId(), plan.getDurationDays(), "PLAY");

        Instant end = subscriptionService.premiumEndAt(userId);
        return new BillingDtos.SubscriptionStatusDto(true,
                end == null ? null : end.toString(), plan.getCode());
    }

    @Transactional(readOnly = true)
    public List<BillingDtos.PlanDto> plans() {
        return subscriptionService.activePlans().stream().map(BillingDtos.PlanDto::of).toList();
    }

    @Transactional(readOnly = true)
    public BillingDtos.SubscriptionStatusDto status(Long userId) {
        boolean premium = subscriptionService.isPremium(userId);
        Instant end = subscriptionService.premiumEndAt(userId);
        return new BillingDtos.SubscriptionStatusDto(premium,
                end == null ? null : end.toString(), null);
    }
}
