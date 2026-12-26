package com.bailgada.sale;

/**
 * खरेदी-विक्री जाहिरातीची स्थिती — Admin मंजुरीनंतरच सार्वजनिक दिसते.
 */
public enum SaleStatus {
    PENDING,   // Admin मंजुरीच्या प्रतीक्षेत
    APPROVED,  // मंजूर — सर्वांना दिसते
    REJECTED   // नाकारली
}
