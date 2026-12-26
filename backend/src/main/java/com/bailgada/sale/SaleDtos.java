package com.bailgada.sale;

import com.bailgada.bull.BullDtos;
import com.bailgada.bull.BullType;
import com.bailgada.bull.Side;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

import java.util.List;

/**
 * खरेदी-विक्रीसंबंधी DTO — गोपनीयता नियमांनुसार दोन स्वरूपे.
 */
public final class SaleDtos {

    private SaleDtos() {
    }

    /** नवीन जाहिरात तयार करणे (मालक). */
    public record SaleCreateRequest(
            @NotNull Long bullId,
            @PositiveOrZero long pricePaise,
            String road,
            String note) {
    }

    /**
     * सर्वांना दिसणारे कार्ड — फक्त फोटो, किंमत, वय, प्रकार (नाव/नंबर/पत्ता नाही).
     */
    public record SaleCardDto(
            Long id, int age, String color, Side side, BullType type,
            long pricePaise, boolean sold, Double approxDistanceKm,
            List<BullDtos.PhotoDto> photos) {
    }

    /** सब्सक्राइबरला दिसणारा संपूर्ण तपशील — नाव, नंबर, पत्ता, रस्ता. */
    public record SaleDetailDto(
            Long id, int age, String color, Side side, BullType type,
            long pricePaise, boolean sold,
            String bullName, String ownerName, String mobile, String address, String road,
            String district, String taluka, String village,
            Double exactLat, Double exactLng, Integer distanceKm,
            List<BullDtos.PhotoDto> photos) {
    }

    /** जाहिरात दृश्य — card नेहमी; detail फक्त सब्सक्राइबर/मालकाला. */
    public record SaleItemDto(
            Long id, SaleStatus status, SaleCardDto card, SaleDetailDto detail) {
    }

    /** Admin मंजुरी विनंती. */
    public record SaleApprovalRequest(boolean approved) {
    }
}
