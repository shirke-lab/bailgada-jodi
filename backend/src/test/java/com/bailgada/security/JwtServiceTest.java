package com.bailgada.security;

import io.jsonwebtoken.Claims;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

/**
 * JwtService ची एकक चाचणी — टोकन तयार करणे व पडताळणे.
 */
class JwtServiceTest {

    // किमान 32 बाइट सीक्रेट (HMAC-SHA256 आवश्यकता).
    private final JwtService jwt =
            new JwtService("test-secret-key-that-is-at-least-32-bytes-long!!", 60, 30);

    @Test
    void accessTokenRoundTrip() {
        String token = jwt.generateAccessToken(42L, "OWNER");
        assertNotNull(token);
        Claims claims = jwt.parse(token);
        assertEquals("42", claims.getSubject());
        assertEquals("OWNER", claims.get("role", String.class));
        assertEquals("access", claims.get("type", String.class));
    }

    @Test
    void refreshTokenHasRefreshType() {
        String token = jwt.generateRefreshToken(7L, "DOCTOR");
        Claims claims = jwt.parse(token);
        assertEquals("7", claims.getSubject());
        assertEquals("refresh", claims.get("type", String.class));
    }
}
