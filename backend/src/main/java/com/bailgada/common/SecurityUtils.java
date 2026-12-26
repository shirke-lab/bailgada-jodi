package com.bailgada.common;

import com.bailgada.security.AppUserPrincipal;
import com.bailgada.user.Role;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

/**
 * सध्याच्या लॉगिन वापरकर्त्याची माहिती मिळवण्याचे साधन.
 */
public final class SecurityUtils {

    private SecurityUtils() {
    }

    public static AppUserPrincipal principal() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !(auth.getPrincipal() instanceof AppUserPrincipal p)) {
            throw new BusinessException(org.springframework.http.HttpStatus.UNAUTHORIZED, "लॉगिन आवश्यक आहे");
        }
        return p;
    }

    public static Long currentUserId() {
        return principal().getId();
    }

    public static Role currentRole() {
        return principal().getRole();
    }
}
