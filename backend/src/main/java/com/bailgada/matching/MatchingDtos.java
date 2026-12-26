package com.bailgada.matching;

import com.bailgada.bull.BullDtos;
import com.bailgada.bull.BullType;
import com.bailgada.bull.Side;
import jakarta.validation.constraints.NotNull;

import java.util.List;

/**
 * जोडीदार-शोधासंबंधी DTO.
 */
public final class MatchingDtos {

    private MatchingDtos() {
    }

    public record PreferenceDto(Side side, Integer minAge, Integer maxAge,
                                BullType type, String district, Integer maxDistanceKm) {
    }

    public record SwipeRequest(@NotNull Long fromBullId, @NotNull Long toBullId, boolean liked) {
    }

    public record SwipeResult(boolean matched, Long matchId, String message,
                              BullDtos.BullCardDto card, BullDtos.BullDetailDto detail) {
    }

    public record MatchView(Long otherBullId, BullDtos.BullCardDto card,
                            BullDtos.BullDetailDto detail, String matchedAt) {
    }

    public record DeckResponse(Long viewerBullId, List<BullDtos.BullCardDto> cards) {
    }

    /** पेजवरील वेळ/घटना नोंदणी विनंती. */
    public record EventRequest(String eventType, Long targetId, Long durationMs) {
    }
}
