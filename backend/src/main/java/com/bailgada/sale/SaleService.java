package com.bailgada.sale;

import com.bailgada.bull.Bull;
import com.bailgada.bull.BullDtos;
import com.bailgada.bull.BullMapper;
import com.bailgada.bull.BullPhoto;
import com.bailgada.bull.BullPhotoRepository;
import com.bailgada.bull.BullRepository;
import com.bailgada.bull.BullService;
import com.bailgada.bull.StorageService;
import com.bailgada.common.BusinessException;
import com.bailgada.owner.OwnerProfile;
import com.bailgada.owner.OwnerProfileRepository;
import com.bailgada.subscription.SubscriptionService;
import com.bailgada.user.User;
import com.bailgada.user.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

/**
 * खरेदी-विक्री तर्क: जाहिरात तयार करणे, मंजुरी, ब्राउझ व संपर्क (सदस्यता-नियंत्रित).
 * ॲपमधून कोणतेही पैसे घेतले जात नाहीत.
 */
@Service
public class SaleService {

    private final SaleListingRepository saleRepository;
    private final BullRepository bullRepository;
    private final BullPhotoRepository photoRepository;
    private final BullService bullService;
    private final StorageService storageService;
    private final SubscriptionService subscriptionService;
    private final OwnerProfileRepository ownerProfileRepository;
    private final UserRepository userRepository;

    public SaleService(SaleListingRepository saleRepository,
                       BullRepository bullRepository,
                       BullPhotoRepository photoRepository,
                       BullService bullService,
                       StorageService storageService,
                       SubscriptionService subscriptionService,
                       OwnerProfileRepository ownerProfileRepository,
                       UserRepository userRepository) {
        this.saleRepository = saleRepository;
        this.bullRepository = bullRepository;
        this.photoRepository = photoRepository;
        this.bullService = bullService;
        this.storageService = storageService;
        this.subscriptionService = subscriptionService;
        this.ownerProfileRepository = ownerProfileRepository;
        this.userRepository = userRepository;
    }

    /** मालक नवीन विक्री-जाहिरात तयार करतो (Admin मंजुरीनंतरच सार्वजनिक). */
    @Transactional
    public SaleDtos.SaleItemDto create(Long userId, SaleDtos.SaleCreateRequest req) {
        Bull bull = bullService.ownedBull(req.bullId(), userId);   // मालकी तपासणी
        if (saleRepository.existsByBullIdAndSoldFalse(bull.getId())) {
            throw new BusinessException("या बैलाची आधीच सक्रिय विक्री-जाहिरात आहे");
        }
        SaleListing listing = new SaleListing();
        listing.setBullId(bull.getId());
        listing.setOwnerUserId(userId);
        listing.setPricePaise(req.pricePaise());
        listing.setRoad(req.road());
        listing.setNote(req.note());
        listing.setStatus(SaleStatus.PENDING);
        listing.setSold(false);
        saleRepository.save(listing);
        return toItem(listing, userId, true);
    }

    /** मालकाच्या स्वतःच्या जाहिराती (संपूर्ण तपशीलसह). */
    @Transactional(readOnly = true)
    public List<SaleDtos.SaleItemDto> listMine(Long userId) {
        return saleRepository.findByOwnerUserIdOrderByCreatedAtDesc(userId).stream()
                .map(l -> toItem(l, userId, true))
                .toList();
    }

    /** सार्वजनिक ब्राउझ — मंजूर व न विकलेल्या; सब्सक्राइबरला पूर्ण तपशील. */
    @Transactional(readOnly = true)
    public List<SaleDtos.SaleItemDto> browse(Long userId) {
        boolean premium = subscriptionService.isPremium(userId);
        return saleRepository.findByStatusAndSoldFalseOrderByCreatedAtDesc(SaleStatus.APPROVED).stream()
                .map(l -> toItem(l, userId, premium))
                .toList();
    }

    /** एका जाहिरातीचा तपशील (सब्सक्राइबरला पूर्ण, इतरांना मास्क केलेला). */
    @Transactional(readOnly = true)
    public SaleDtos.SaleItemDto get(Long userId, Long listingId) {
        SaleListing listing = saleRepository.findById(listingId)
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "जाहिरात सापडली नाही"));
        boolean isOwner = listing.getOwnerUserId().equals(userId);
        boolean premium = subscriptionService.isPremium(userId);
        if (!isOwner && listing.getStatus() != SaleStatus.APPROVED) {
            throw new BusinessException(HttpStatus.NOT_FOUND, "जाहिरात सापडली नाही");
        }
        return toItem(listing, userId, isOwner || premium);
    }

    /** मालक जाहिरात काढतो. */
    @Transactional
    public void delete(Long userId, Long listingId) {
        SaleListing listing = owned(listingId, userId);
        saleRepository.delete(listing);
    }

    /** मालकाने "विकला गेला" नोंदवणे. */
    @Transactional
    public void markSold(Long userId, Long listingId, boolean sold) {
        SaleListing listing = owned(listingId, userId);
        listing.setSold(sold);
        saleRepository.save(listing);
    }

    // -------------------- Admin --------------------

    /** Admin साठी सर्व जाहिराती (हवे असल्यास स्थितीनुसार). */
    @Transactional(readOnly = true)
    public List<SaleDtos.SaleItemDto> adminList(SaleStatus status) {
        List<SaleListing> rows = status == null
                ? saleRepository.findAllByOrderByCreatedAtDesc()
                : saleRepository.findByStatusOrderByCreatedAtDesc(status);
        return rows.stream().map(l -> toItem(l, l.getOwnerUserId(), true)).toList();
    }

    /** Admin विक्री-जाहिरात मंजूर/नाकारतो. */
    @Transactional
    public void review(Long adminId, Long listingId, boolean approved) {
        SaleListing listing = saleRepository.findById(listingId)
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "जाहिरात सापडली नाही"));
        listing.setStatus(approved ? SaleStatus.APPROVED : SaleStatus.REJECTED);
        listing.setReviewedBy(adminId);
        listing.setReviewedAt(Instant.now());
        saleRepository.save(listing);
    }

    // -------------------- सहाय्य --------------------

    private SaleListing owned(Long listingId, Long userId) {
        SaleListing listing = saleRepository.findById(listingId)
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "जाहिरात सापडली नाही"));
        if (!listing.getOwnerUserId().equals(userId)) {
            throw new BusinessException(HttpStatus.FORBIDDEN, "ही जाहिरात तुमची नाही");
        }
        return listing;
    }

    private SaleDtos.SaleItemDto toItem(SaleListing listing, Long viewerUserId, boolean withDetail) {
        Bull bull = bullRepository.findById(listing.getBullId()).orElse(null);
        if (bull == null) {
            return new SaleDtos.SaleItemDto(listing.getId(), listing.getStatus(), null, null);
        }
        List<BullPhoto> photos = photoRepository.findByBullIdOrderBySortOrderAsc(bull.getId());
        Double km = distanceFrom(viewerUserId, bull);
        Double approx = km == null ? null : (double) (Math.round(km / 5.0) * 5);

        var card = new SaleDtos.SaleCardDto(
                listing.getId(), bull.getAge(), bull.getColor(), bull.getSide(), bull.getType(),
                listing.getPricePaise(), listing.isSold(), approx, photoDtos(photos));

        SaleDtos.SaleDetailDto detail = withDetail ? buildDetail(listing, bull, photos, km) : null;
        return new SaleDtos.SaleItemDto(listing.getId(), listing.getStatus(), card, detail);
    }

    private SaleDtos.SaleDetailDto buildDetail(SaleListing listing, Bull bull,
                                               List<BullPhoto> photos, Double km) {
        OwnerProfile owner = ownerProfileRepository.findByUserId(bull.getOwnerUserId()).orElse(null);
        String ownerName = owner != null ? owner.getName() : null;
        String address = owner != null ? owner.getAddress() : null;
        String mobile = null;
        if (bull.isShowNumber()) {
            mobile = userRepository.findById(bull.getOwnerUserId()).map(User::getMobile).orElse(null);
        }
        Integer distance = km == null ? null : (int) Math.round(km);
        return new SaleDtos.SaleDetailDto(
                listing.getId(), bull.getAge(), bull.getColor(), bull.getSide(), bull.getType(),
                listing.getPricePaise(), listing.isSold(),
                bull.getName(), ownerName, mobile, address, listing.getRoad(),
                bull.getDistrict(), bull.getTaluka(), bull.getVillage(),
                bull.getApproxLat(), bull.getApproxLng(), distance, photoDtos(photos));
    }

    /** दर्शकाच्या अंदाजे ठिकाणापासून अंतर (किमी). नसेल तर null. */
    private Double distanceFrom(Long viewerUserId, Bull target) {
        if (viewerUserId == null) return null;
        OwnerProfile me = ownerProfileRepository.findByUserId(viewerUserId).orElse(null);
        if (me == null) return null;
        return BullMapper.haversineKm(me.getApproxLat(), me.getApproxLng(),
                target.getApproxLat(), target.getApproxLng());
    }

    private List<BullDtos.PhotoDto> photoDtos(List<BullPhoto> photos) {
        List<BullDtos.PhotoDto> out = new ArrayList<>();
        for (BullPhoto p : photos) {
            out.add(new BullDtos.PhotoDto(p.getId(), storageService.publicUrl(p.getFilePath()), p.getSortOrder()));
        }
        return out;
    }
}
