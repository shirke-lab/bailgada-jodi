package com.bailgada.matching;

import com.bailgada.bull.BullDtos;
import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * जोडीदार-शोध API — डेक, स्वाइप, जोड्या, संपर्क, अटी.
 */
@RestController
@RequestMapping("/api/matching")
public class MatchingController {

    private final MatchingService matchingService;

    public MatchingController(MatchingService matchingService) {
        this.matchingService = matchingService;
    }

    @GetMapping("/deck")
    public ApiResponse<MatchingDtos.DeckResponse> deck(@RequestParam Long viewerBullId) {
        return ApiResponse.ok(matchingService.deck(SecurityUtils.currentUserId(), viewerBullId));
    }

    @PostMapping("/swipe")
    public ApiResponse<MatchingDtos.SwipeResult> swipe(@Valid @RequestBody MatchingDtos.SwipeRequest req) {
        return ApiResponse.ok(matchingService.swipe(SecurityUtils.currentUserId(), req));
    }

    @GetMapping("/matches")
    public ApiResponse<List<MatchingDtos.MatchView>> matches() {
        return ApiResponse.ok(matchingService.myMatches(SecurityUtils.currentUserId()));
    }

    @PostMapping("/contact/{bullId}")
    public ApiResponse<BullDtos.BullDetailDto> contact(@PathVariable Long bullId) {
        return ApiResponse.ok(matchingService.contact(SecurityUtils.currentUserId(), bullId));
    }

    @GetMapping("/preference")
    public ApiResponse<MatchingDtos.PreferenceDto> getPreference() {
        return ApiResponse.ok(matchingService.getPreference(SecurityUtils.currentUserId()));
    }

    @PutMapping("/preference")
    public ApiResponse<Void> savePreference(@RequestBody MatchingDtos.PreferenceDto req) {
        matchingService.savePreference(SecurityUtils.currentUserId(), req);
        return ApiResponse.ok("अटी जतन केल्या", null);
    }
}
