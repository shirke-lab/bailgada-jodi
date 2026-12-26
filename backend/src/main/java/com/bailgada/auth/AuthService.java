package com.bailgada.auth;

import com.bailgada.common.BusinessException;
import com.bailgada.otp.OtpPurpose;
import com.bailgada.otp.OtpService;
import com.bailgada.owner.OwnerProfile;
import com.bailgada.owner.OwnerProfileRepository;
import com.bailgada.security.AppUserPrincipal;
import com.bailgada.security.JwtService;
import com.bailgada.subscription.SubscriptionService;
import com.bailgada.user.Role;
import com.bailgada.user.User;
import com.bailgada.user.UserRepository;
import io.jsonwebtoken.Claims;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * नोंदणी, लॉगिन, OTP व पासवर्ड रीसेट यांचे व्यवसाय-तर्क.
 */
@Service
public class AuthService {

    private final UserRepository userRepository;
    private final OwnerProfileRepository ownerProfileRepository;
    private final OtpService otpService;
    private final JwtService jwtService;
    private final PasswordEncoder passwordEncoder;
    private final SubscriptionService subscriptionService;

    public AuthService(UserRepository userRepository,
                       OwnerProfileRepository ownerProfileRepository,
                       OtpService otpService,
                       JwtService jwtService,
                       PasswordEncoder passwordEncoder,
                       SubscriptionService subscriptionService) {
        this.userRepository = userRepository;
        this.ownerProfileRepository = ownerProfileRepository;
        this.otpService = otpService;
        this.jwtService = jwtService;
        this.passwordEncoder = passwordEncoder;
        this.subscriptionService = subscriptionService;
    }

    /** नोंदणी/रीसेटसाठी OTP मागवणे. */
    public void requestOtp(String mobile, String purposeRaw) {
        OtpPurpose purpose = parsePurpose(purposeRaw);
        if (purpose == OtpPurpose.REGISTER && userRepository.existsByMobile(mobile)) {
            throw new BusinessException("हा मोबाईल आधीच नोंदणीकृत आहे");
        }
        if (purpose == OtpPurpose.RESET && !userRepository.existsByMobile(mobile)) {
            throw new BusinessException("हा मोबाईल नोंदणीकृत नाही");
        }
        otpService.issue(mobile, purpose);
    }

    /** OTP पडताळून नवीन खाते तयार करणे (Admin role निवडता येत नाही). */
    @Transactional
    public AuthDtos.AuthResponse register(AuthDtos.RegisterRequest req) {
        Role role = parseRegisterRole(req.role());
        if (userRepository.existsByMobile(req.mobile())) {
            throw new BusinessException("हा मोबाईल आधीच नोंदणीकृत आहे");
        }
        otpService.verify(req.mobile(), OtpPurpose.REGISTER, req.otp());

        User user = new User();
        user.setMobile(req.mobile());
        user.setPasswordHash(passwordEncoder.encode(req.password()));
        user.setRole(role);
        user.setFullName(req.fullName());
        user.setPreferredLanguage(req.preferredLanguage() == null ? "mr" : req.preferredLanguage());
        user.setMobileVerified(true);
        // डॉक्टर खाती Admin मंजुरीच्या प्रतीक्षेत; मालक लगेच मंजूर.
        user.setApproved(role != Role.DOCTOR);
        userRepository.save(user);

        if (role == Role.OWNER) {
            OwnerProfile profile = new OwnerProfile();
            profile.setUserId(user.getId());
            profile.setName(req.name() == null ? req.fullName() : req.name());
            profile.setVillage(req.village());
            profile.setAddress(req.address());
            profile.setPincode(req.pincode());
            profile.setDistrict(req.district());
            profile.setTaluka(req.taluka());
            ownerProfileRepository.save(profile);
        }
        return tokensFor(user);
    }

    /** मोबाईल + पासवर्ड लॉगिन. */
    public AuthDtos.AuthResponse login(AuthDtos.LoginRequest req) {
        User user = userRepository.findByMobile(req.mobile())
                .orElseThrow(() -> new BusinessException(HttpStatus.UNAUTHORIZED, "चुकीचा मोबाईल किंवा पासवर्ड"));
        if (user.isBlocked()) {
            throw new BusinessException(HttpStatus.FORBIDDEN, "तुमचे खाते ब्लॉक केले आहे");
        }
        if (!user.isApproved()) {
            throw new BusinessException(HttpStatus.FORBIDDEN,
                    "तुमचे खाते Admin मंजुरीच्या प्रतीक्षेत आहे");
        }
        if (!passwordEncoder.matches(req.password(), user.getPasswordHash())) {
            throw new BusinessException(HttpStatus.UNAUTHORIZED, "चुकीचा मोबाईल किंवा पासवर्ड");
        }
        return tokensFor(user);
    }

    /** पासवर्ड रीसेट (OTP पडताळून). */
    @Transactional
    public void resetPassword(AuthDtos.ResetPasswordRequest req) {
        User user = userRepository.findByMobile(req.mobile())
                .orElseThrow(() -> new BusinessException("हा मोबाईल नोंदणीकृत नाही"));
        otpService.verify(req.mobile(), OtpPurpose.RESET, req.otp());
        user.setPasswordHash(passwordEncoder.encode(req.newPassword()));
        userRepository.save(user);
    }

    /** रीफ्रेश टोकनने नवीन ॲक्सेस टोकन. */
    public AuthDtos.AuthResponse refresh(String refreshToken) {
        Claims claims = jwtService.parse(refreshToken);
        if (!"refresh".equals(claims.get("type", String.class))) {
            throw new BusinessException(HttpStatus.UNAUTHORIZED, "अवैध रीफ्रेश टोकन");
        }
        User user = userRepository.findById(Long.valueOf(claims.getSubject()))
                .orElseThrow(() -> new BusinessException(HttpStatus.UNAUTHORIZED, "वापरकर्ता सापडला नाही"));
        return tokensFor(user);
    }

    private AuthDtos.AuthResponse tokensFor(User user) {
        String access = jwtService.generateAccessToken(user.getId(), user.getRole().name());
        String refresh = jwtService.generateRefreshToken(user.getId(), user.getRole().name());
        boolean premium = subscriptionService.isPremium(user.getId());
        return new AuthDtos.AuthResponse(access, refresh, user.getId(), user.getRole(),
                user.getFullName(), user.getPreferredLanguage(), premium);
    }

    private Role parseRegisterRole(String raw) {
        Role role;
        try {
            role = Role.valueOf(raw.trim().toUpperCase());
        } catch (Exception e) {
            throw new BusinessException("अवैध role");
        }
        if (role == Role.ADMIN) {
            throw new BusinessException(HttpStatus.FORBIDDEN, "Admin खाते नोंदणीतून तयार होत नाही");
        }
        return role;
    }

    private OtpPurpose parsePurpose(String raw) {
        try {
            return OtpPurpose.valueOf(raw.trim().toUpperCase());
        } catch (Exception e) {
            throw new BusinessException("अवैध purpose");
        }
    }

    /** सध्याचा वापरकर्ता प्रोफाइल (डीबग/মी साठी). */
    public AppUserPrincipal current() {
        return com.bailgada.common.SecurityUtils.principal();
    }
}
