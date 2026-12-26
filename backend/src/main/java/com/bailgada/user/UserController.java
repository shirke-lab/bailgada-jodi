package com.bailgada.user;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import org.springframework.web.bind.annotation.*;

/**
 * वापरकर्ता प्रोफाइल, भाषा, FCM व अकाउंट हटवणे.
 */
@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping("/me")
    public ApiResponse<UserDtos.ProfileResponse> me() {
        return ApiResponse.ok(userService.profile(SecurityUtils.currentUserId()));
    }

    @PutMapping("/me")
    public ApiResponse<Void> update(@RequestBody UserDtos.UpdateProfileRequest req) {
        userService.updateProfile(SecurityUtils.currentUserId(), req);
        return ApiResponse.ok("प्रोफाइल जतन केले", null);
    }

    @PutMapping("/me/language")
    public ApiResponse<Void> setLanguage(@RequestBody UserDtos.LanguageRequest req) {
        userService.setLanguage(SecurityUtils.currentUserId(), req.language());
        return ApiResponse.ok("भाषा बदलली", null);
    }

    @PostMapping("/me/fcm-token")
    public ApiResponse<Void> registerToken(@RequestBody UserDtos.FcmTokenRequest req) {
        userService.registerFcmToken(SecurityUtils.currentUserId(), req.token());
        return ApiResponse.ok(null);
    }

    /** अकाउंट व सर्व डेटा हटवणे. */
    @DeleteMapping("/me")
    public ApiResponse<Void> deleteAccount() {
        userService.deleteAccount(SecurityUtils.currentUserId());
        return ApiResponse.ok("अकाउंट हटवले", null);
    }
}
