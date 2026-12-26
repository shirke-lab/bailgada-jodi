package com.bailgada.common;

import java.time.Instant;

/**
 * सामायिक स्तंभ (id, तयार/अद्ययावत वेळ).
 */
public final class AuditingSupport {

    private AuditingSupport() {
    }

    public static Instant now() {
        return Instant.now();
    }
}
