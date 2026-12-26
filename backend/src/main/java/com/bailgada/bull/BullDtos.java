package com.bailgada.bull;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.util.List;

/**
 * बैलासंबंधी DTO — गोपनीयता लक्षात घेऊन वेगवेगळे स्वरूप.
 */
public final class BullDtos {

    private BullDtos() {
    }

    public record BullUpsertRequest(
            @NotBlank String name,
            @Min(0) @Max(40) int age,
            String color,
            @NotNull Side side,
            @NotNull BullType type,
            String district,
            String taluka,
            String village,
            Double approxLat,
            Double approxLng,
            boolean showNumber) {
    }

    public record PhotoDto(Long id, String url, int sortOrder) {
    }

    /** मालकाला स्वतःचा बैल दाखवताना — पूर्ण माहिती. */
    public record BullResponse(
            Long id, String name, int age, String color,
            Side side, BullType type,
            String district, String taluka, String village,
            Double approxLat, Double approxLng,
            boolean showNumber, boolean active,
            List<PhotoDto> photos) {
    }

    /**
     * शोध/स्वाइप कार्ड — सदस्यता-पूर्वी फक्त फोटो, वय, रंग, बाजू, प्रकार, अंदाजे अंतर.
     * नाव, नंबर, पत्ता, नेमके ठिकाण इथे समाविष्ट नाही.
     */
    public record BullCardDto(
            Long id, int age, String color, Side side, BullType type,
            Double approxDistanceKm, boolean isMine,
            List<PhotoDto> photos) {
    }

    /** सदस्यता-नंतर / जोडी जमल्यावर — संपूर्ण तपशील. */
    public record BullDetailDto(
            Long id, String name, int age, String color, Side side, BullType type,
            String ownerName, String mobile, String address,
            String district, String taluka, String village,
            Double exactLat, Double exactLng, Integer distanceKm,
            List<PhotoDto> photos) {
    }
}
