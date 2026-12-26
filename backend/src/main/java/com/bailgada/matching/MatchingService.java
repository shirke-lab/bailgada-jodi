package com.bailgada.matching;

import com.bailgada.analytics.AnalyticsService;
import com.bailgada.bull.*;
import com.bailgada.common.BusinessException;
import com.bailgada.owner.OwnerProfile;
import com.bailgada.owner.OwnerProfileRepository;
import com.bailgada.subscription.SubscriptionService;
import com.bailgada.user.User;
import com.bailgada.user.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * जोडीदार-शोध: पसंत/नापसंत, जोडी जुळणी व गोपनीयता-नियंत्रित माहिती.
 */
@Service
public class MatchingService {

    private final BullRepository bullRepository;
    private final BullPhotoRepository photoRepository;
    private final BullMapper mapper;
    private final BullService bullService;
    private final SwipeRepository swipeRepository;
    private final MatchRepository matchRepository;
    private final MatchPreferenceRepository preferenceRepository;
    private final SubscriptionService subscriptionService;
    private final OwnerProfileRepository ownerProfileRepository;
    private final UserRepository userRepository;
    private final AnalyticsService analyticsService;

    public MatchingService(BullRepository bullRepository,
                           BullPhotoRepository photoRepository,
                           BullMapper mapper,
                           BullService bullService,
                           SwipeRepository swipeRepository,
                           MatchRepository matchRepository,
                           MatchPreferenceRepository preferenceRepository,
                           SubscriptionService subscriptionService,
                           OwnerProfileRepository ownerProfileRepository,
                           UserRepository userRepository,
                           AnalyticsService analyticsService) {
        this.bullRepository = bullRepository;
        this.photoRepository = photoRepository;
        this.mapper = mapper;
        this.bullService = bullService;
        this.swipeRepository = swipeRepository;
        this.matchRepository = matchRepository;
        this.preferenceRepository = preferenceRepository;
        this.subscriptionService = subscriptionService;
        this.ownerProfileRepository = ownerProfileRepository;
        this.userRepository = userRepository;
        this.analyticsService = analyticsService;
    }

    /** वापरकर्त्याची शोध अटी जतन करणे. */
    @Transactional
    public void savePreference(Long userId, MatchingDtos.PreferenceDto dto) {
        MatchPreference pref = preferenceRepository.findByUserId(userId).orElseGet(() -> {
            MatchPreference p = new MatchPreference();
            p.setUserId(userId);
            return p;
        });
        pref.setSide(dto.side() == null ? null : dto.side().name());
        pref.setMinAge(dto.minAge());
        pref.setMaxAge(dto.maxAge());
        pref.setType(dto.type() == null ? null : dto.type().name());
        pref.setDistrict(dto.district());
        pref.setMaxDistanceKm(dto.maxDistanceKm());
        preferenceRepository.save(pref);
    }

    @Transactional(readOnly = true)
    public MatchingDtos.PreferenceDto getPreference(Long userId) {
        return preferenceRepository.findByUserId(userId)
                .map(p -> new MatchingDtos.PreferenceDto(
                        p.getSide() == null ? null : Side.valueOf(p.getSide()),
                        p.getMinAge(), p.getMaxAge(),
                        p.getType() == null ? null : BullType.valueOf(p.getType()),
                        p.getDistrict(), p.getMaxDistanceKm()))
                .orElse(new MatchingDtos.PreferenceDto(null, null, null, null, null, null));
    }

    /**
     * स्वाइप डेक — फक्त फोटो, वय, रंग, बाजू, प्रकार, अंदाजे अंतर (मास्क केलेले कार्ड).
     */
    @Transactional(readOnly = true)
    public MatchingDtos.DeckResponse deck(Long userId, Long viewerBullId) {
        Bull viewer = bullService.ownedBull(viewerBullId, userId);
        MatchPreference pref = preferenceRepository.findByUserId(userId).orElse(null);

        Side wantedSide = pref != null && pref.getSide() != null
                ? Side.valueOf(pref.getSide())
                : opposite(viewer.getSide());

        Set<Long> alreadySwiped = swipeRepository.findByFromBullId(viewerBullId).stream()
                .map(Swipe::getToBullId).collect(Collectors.toSet());

        List<BullDtos.BullCardDto> cards = new ArrayList<>();
        for (Bull c : bullRepository.findByActiveTrue()) {
            if (c.getId().equals(viewerBullId)) continue;
            if (c.getOwnerUserId().equals(userId)) continue;      // स्वतःचे बैल वगळा
            if (c.getSide() != wantedSide) continue;              // विरुद्ध बाजू
            if (alreadySwiped.contains(c.getId())) continue;
            if (pref != null) {
                if (pref.getMinAge() != null && c.getAge() < pref.getMinAge()) continue;
                if (pref.getMaxAge() != null && c.getAge() > pref.getMaxAge()) continue;
                if (pref.getType() != null && !pref.getType().equals(c.getType().name())) continue;
                if (pref.getDistrict() != null && !pref.getDistrict().isBlank()
                        && !pref.getDistrict().equalsIgnoreCase(c.getDistrict())) continue;
            }
            Double km = BullMapper.haversineKm(viewer.getApproxLat(), viewer.getApproxLng(),
                    c.getApproxLat(), c.getApproxLng());
            if (pref != null && pref.getMaxDistanceKm() != null && km != null && km > pref.getMaxDistanceKm()) {
                continue;
            }
            cards.add(mapper.toCard(c, photoRepository.findByBullIdOrderBySortOrderAsc(c.getId()), userId, km));
        }
        return new MatchingDtos.DeckResponse(viewerBullId, cards);
    }

    /** पसंत/नापसंत स्वाइप; दोघांची पसंती असल्यास जोडी जमते. */
    @Transactional
    public MatchingDtos.SwipeResult swipe(Long userId, MatchingDtos.SwipeRequest req) {
        bullService.ownedBull(req.fromBullId(), userId);          // मालकी तपासणी
        Bull target = bullRepository.findById(req.toBullId())
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "बैल सापडला नाही"));
        if (swipeRepository.existsByFromBullIdAndToBullId(req.fromBullId(), req.toBullId())) {
            throw new BusinessException("आधीच स्वाइप केले आहे");
        }
        Swipe swipe = new Swipe();
        swipe.setFromBullId(req.fromBullId());
        swipe.setToBullId(req.toBullId());
        swipe.setLiked(req.liked());
        swipeRepository.save(swipe);
        analyticsService.record(userId, req.liked() ? "LIKE" : "DISLIKE", req.toBullId(), null, null);

        if (!req.liked()) {
            return new MatchingDtos.SwipeResult(false, null, "नापसंत", null, null);
        }

        boolean mutual = swipeRepository
                .findByFromBullIdAndToBullIdAndLikedTrue(req.toBullId(), req.fromBullId())
                .isPresent();
        if (!mutual) {
            return new MatchingDtos.SwipeResult(false, null, "पसंत नोंदवली", null, null);
        }

        Match match = matchRepository.findBetween(req.fromBullId(), req.toBullId()).orElseGet(() -> {
            Match m = new Match();
            m.setBullAId(req.fromBullId());
            m.setBullBId(req.toBullId());
            return matchRepository.save(m);
        });

        boolean premium = subscriptionService.isPremium(userId);
        Bull viewer = bullService.ownedBull(req.fromBullId(), userId);
        Double km = BullMapper.haversineKm(viewer.getApproxLat(), viewer.getApproxLng(),
                target.getApproxLat(), target.getApproxLng());
        BullDtos.BullCardDto card = mapper.toCard(target,
                photoRepository.findByBullIdOrderBySortOrderAsc(target.getId()), userId, km);
        BullDtos.BullDetailDto detail = premium ? buildDetail(target, km) : null;
        return new MatchingDtos.SwipeResult(true, match.getId(), "जोडी जमली!", card, detail);
    }

    /** वापरकर्त्याच्या बैलांच्या जोड्या. */
    @Transactional(readOnly = true)
    public List<MatchingDtos.MatchView> myMatches(Long userId) {
        List<Bull> myBulls = bullRepository.findByOwnerUserIdAndActiveTrueOrderByCreatedAtDesc(userId);
        Set<Long> myIds = myBulls.stream().map(Bull::getId).collect(Collectors.toSet());
        boolean premium = subscriptionService.isPremium(userId);
        List<MatchingDtos.MatchView> views = new ArrayList<>();
        for (Bull mine : myBulls) {
            for (Match m : matchRepository.findByBullAIdOrBullBId(mine.getId(), mine.getId())) {
                Long otherId = m.getBullAId().equals(mine.getId()) ? m.getBullBId() : m.getBullAId();
                if (myIds.contains(otherId)) continue;
                Bull other = bullRepository.findById(otherId).orElse(null);
                if (other == null) continue;
                Double km = BullMapper.haversineKm(mine.getApproxLat(), mine.getApproxLng(),
                        other.getApproxLat(), other.getApproxLng());
                var card = mapper.toCard(other, photoRepository.findByBullIdOrderBySortOrderAsc(other.getId()), userId, km);
                var detail = premium ? buildDetail(other, km) : null;
                views.add(new MatchingDtos.MatchView(otherId, card, detail, m.getCreatedAt().toString()));
            }
        }
        return views;
    }

    /** संपर्क — फक्त सदस्यता-नंतर; नंबर देण्यास मालकाने संमती द्यावी. */
    @Transactional
    public BullDtos.BullDetailDto contact(Long userId, Long targetBullId) {
        if (!subscriptionService.isPremium(userId)) {
            throw new BusinessException(HttpStatus.PAYMENT_REQUIRED, "संपर्कासाठी सदस्यता आवश्यक");
        }
        Bull target = bullRepository.findById(targetBullId)
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "बैल सापडला नाही"));
        analyticsService.record(userId, "CONTACT", targetBullId, null, null);
        return buildDetail(target, null);
    }

    /** संपूर्ण तपशील तयार करणे (सदस्यता-नंतर). नंबर फक्त संमती असल्यास. */
    private BullDtos.BullDetailDto buildDetail(Bull target, Double km) {
        OwnerProfile owner = ownerProfileRepository.findByUserId(target.getOwnerUserId()).orElse(null);
        String ownerName = owner != null ? owner.getName() : null;
        String address = owner != null ? owner.getAddress() : null;
        String mobile = null;
        if (target.isShowNumber()) {
            mobile = userRepository.findById(target.getOwnerUserId()).map(User::getMobile).orElse(null);
        }
        Integer distance = km == null ? null : (int) Math.round(km);
        return mapper.toDetail(target, photoRepository.findByBullIdOrderBySortOrderAsc(target.getId()),
                ownerName, mobile, address, distance);
    }

    private Side opposite(Side side) {
        return side == Side.LEFT ? Side.RIGHT : Side.LEFT;
    }
}
