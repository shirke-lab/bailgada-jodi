package com.bailgada.user;

/**
 * प्रोफाइलसंबंधी DTO.
 */
public final class UserDtos {

    private UserDtos() {
    }

    public record ProfileResponse(
            Long id, String mobile, Role role, String fullName, String preferredLanguage,
            boolean approved,
            String name, String village, String address, String pincode,
            String district, String taluka) {
    }

    public record UpdateProfileRequest(
            String fullName, String preferredLanguage,
            String name, String village, String address, String pincode,
            String district, String taluka) {
    }

    public record LanguageRequest(String language) {
    }

    public record FcmTokenRequest(String token) {
    }
}
