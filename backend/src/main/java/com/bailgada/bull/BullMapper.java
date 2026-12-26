package com.bailgada.bull;

import org.springframework.stereotype.Component;

import java.util.List;

/**
 * बैल → DTO रूपांतरण, गोपनीयता नियमांसह.
 */
@Component
public class BullMapper {

    private final StorageService storageService;

    public BullMapper(StorageService storageService) {
        this.storageService = storageService;
    }

    public BullDtos.BullResponse toResponse(Bull b, List<BullPhoto> photos) {
        return new BullDtos.BullResponse(
                b.getId(), b.getName(), b.getAge(), b.getColor(), b.getSide(), b.getType(),
                b.getDistrict(), b.getTaluka(), b.getVillage(),
                b.getApproxLat(), b.getApproxLng(), b.isShowNumber(), b.isActive(),
                photoDtos(photos));
    }

    /**
     * शोध कार्ड — सदस्यता-पूर्वी फक्त फोटो, वय, रंग, बाजू, प्रकार, अंदाजे अंतर.
     * नाव, नंबर, पत्ता, नेमके ठिकाण वगळले जाते.
     */
    public BullDtos.BullCardDto toCard(Bull b, List<BullPhoto> photos, Long viewerUserId, Double distanceKm) {
        Double approx = distanceKm == null ? null : (double) (Math.round(distanceKm / 5.0) * 5); // जवळचे 5 किमी
        return new BullDtos.BullCardDto(
                b.getId(), b.getAge(), b.getColor(), b.getSide(), b.getType(),
                approx, b.getOwnerUserId().equals(viewerUserId), photoDtos(photos));
    }

    /** संपूर्ण तपशील — फक्त सदस्यता-नंतर किंवा जोडी जमल्यावर. */
    public BullDtos.BullDetailDto toDetail(Bull b, List<BullPhoto> photos,
                                           String ownerName, String mobile, String address,
                                           Integer distanceKm) {
        return new BullDtos.BullDetailDto(
                b.getId(), b.getName(), b.getAge(), b.getColor(), b.getSide(), b.getType(),
                ownerName, mobile, address,
                b.getDistrict(), b.getTaluka(), b.getVillage(),
                b.getApproxLat(), b.getApproxLng(), distanceKm,
                photoDtos(photos));
    }

    private List<BullDtos.PhotoDto> photoDtos(List<BullPhoto> photos) {
        return photos.stream()
                .map(p -> new BullDtos.PhotoDto(p.getId(), storageService.publicUrl(p.getFilePath()), p.getSortOrder()))
                .toList();
    }

    /** दोन गुणांमधील अंतर (किमी) — हॅव्हरसाइन. */
    public static Double haversineKm(Double lat1, Double lng1, Double lat2, Double lng2) {
        if (lat1 == null || lng1 == null || lat2 == null || lng2 == null) {
            return null;
        }
        double r = 6371.0;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLng = Math.toRadians(lng2 - lng1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLng / 2) * Math.sin(dLng / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return r * c;
    }
}
