package com.bailgada.user;

import com.bailgada.common.BusinessException;
import com.bailgada.owner.OwnerProfile;
import com.bailgada.owner.OwnerProfileRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * वापरकर्ता प्रोफाइल, भाषा, FCM टोकन व गोपनीयता संमती.
 */
@Service
public class UserService {

    private final UserRepository userRepository;
    private final OwnerProfileRepository ownerProfileRepository;

    public UserService(UserRepository userRepository, OwnerProfileRepository ownerProfileRepository) {
        this.userRepository = userRepository;
        this.ownerProfileRepository = ownerProfileRepository;
    }

    @Transactional(readOnly = true)
    public UserDtos.ProfileResponse profile(Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("वापरकर्ता सापडला नाही"));
        OwnerProfile owner = ownerProfileRepository.findByUserId(userId).orElse(null);
        return new UserDtos.ProfileResponse(
                user.getId(), user.getMobile(), user.getRole(), user.getFullName(),
                user.getPreferredLanguage(), user.isApproved(),
                owner == null ? null : owner.getName(),
                owner == null ? null : owner.getVillage(),
                owner == null ? null : owner.getAddress(),
                owner == null ? null : owner.getPincode(),
                owner == null ? null : owner.getDistrict(),
                owner == null ? null : owner.getTaluka());
    }

    @Transactional
    public void updateProfile(Long userId, UserDtos.UpdateProfileRequest req) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("वापरकर्ता सापडला नाही"));
        if (req.fullName() != null) user.setFullName(req.fullName());
        if (req.preferredLanguage() != null) user.setPreferredLanguage(req.preferredLanguage());
        userRepository.save(user);

        if (req.name() != null || req.village() != null || req.address() != null
                || req.pincode() != null || req.district() != null || req.taluka() != null) {
            OwnerProfile owner = ownerProfileRepository.findByUserId(userId).orElseGet(() -> {
                OwnerProfile p = new OwnerProfile();
                p.setUserId(userId);
                p.setName(req.fullName() == null ? "" : req.fullName());
                return p;
            });
            if (req.name() != null) owner.setName(req.name());
            if (req.village() != null) owner.setVillage(req.village());
            if (req.address() != null) owner.setAddress(req.address());
            if (req.pincode() != null) owner.setPincode(req.pincode());
            if (req.district() != null) owner.setDistrict(req.district());
            if (req.taluka() != null) owner.setTaluka(req.taluka());
            ownerProfileRepository.save(owner);
        }
    }

    /** भाषा सेटिंग्जमधून बदलणे. */
    @Transactional
    public void setLanguage(Long userId, String language) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("वापरकर्ता सापडला नाही"));
        user.setPreferredLanguage(language);
        userRepository.save(user);
    }

    @Transactional
    public void registerFcmToken(Long userId, String token) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("वापरकर्ता सापडला नाही"));
        user.setFcmToken(token);
        userRepository.save(user);
    }

    /** अकाउंट डिलीट (डेटा काढून टाकणे). */
    @Transactional
    public void deleteAccount(Long userId) {
        ownerProfileRepository.findByUserId(userId).ifPresent(ownerProfileRepository::delete);
        userRepository.deleteById(userId);
    }
}
