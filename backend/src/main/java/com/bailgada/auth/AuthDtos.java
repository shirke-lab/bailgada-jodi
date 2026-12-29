package com.bailgada.auth;

import com.bailgada.user.Role;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * प्रमाणीकरणासंबंधी DTO.
 */
public final class AuthDtos {

    private AuthDtos() {
    }

    /** OTP मागवणे (नोंदणी किंवा पासवर्ड रीसेट). */
    public record OtpRequestDto(
            @NotBlank @Pattern(regexp = "^[6-9]\\d{9}$", message = "वैध 10-अंकी मोबाईल द्या") String mobile,
            @NotBlank String purpose) {
    }

    /** नोंदणी (OTP पडताळल्यानंतर). फक्त OWNER; Admin role परवानगी नाही. */
    public record RegisterRequest(
            @NotBlank @Pattern(regexp = "^[6-9]\\d{9}$", message = "वैध 10-अंकी मोबाईल द्या") String mobile,
            @NotBlank String otp,
            @NotBlank @Size(min = 8, message = "पासवर्ड किमान 8 अक्षरे") String password,
            @NotBlank String role,                 // फक्त OWNER
            String fullName,
            String preferredLanguage,
            // मालक प्रोफाइल (role=OWNER असल्यास)
            String name,
            String village,
            String address,
            String pincode,
            String district,
            String taluka) {
    }

    public record LoginRequest(
            @NotBlank String mobile,
            @NotBlank String password) {
    }

    public record ResetPasswordRequest(
            @NotBlank String mobile,
            @NotBlank String otp,
            @NotBlank @Size(min = 8) String newPassword) {
    }

    public record RefreshRequest(@NotBlank String refreshToken) {
    }

    public record AuthResponse(
            String accessToken,
            String refreshToken,
            Long userId,
            Role role,
            String fullName,
            String preferredLanguage,
            boolean premium) {
    }

    public record MessageResponse(String message) {
    }
}
