package com.bailgada.bull;

import org.junit.jupiter.api.Test;

import java.lang.reflect.RecordComponent;
import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * BullMapper ची एकक चाचणी — अंतर गणना व गोपनीयता (कार्डमध्ये खाजगी माहिती नसावी).
 */
class BullMapperTest {

    @Test
    void haversineNullSafe() {
        assertNull(BullMapper.haversineKm(null, 73.0, 19.0, 73.0));
        assertNull(BullMapper.haversineKm(19.0, null, 19.0, 73.0));
    }

    @Test
    void haversineZeroForSamePoint() {
        assertEquals(0.0, BullMapper.haversineKm(19.0, 73.0, 19.0, 73.0), 0.0001);
    }

    @Test
    void haversinePuneToMumbai() {
        // पुणे (18.5204, 73.8567) → मुंबई (19.0760, 72.8777) ≈ 120-150 किमी
        double km = BullMapper.haversineKm(18.5204, 73.8567, 19.0760, 72.8777);
        assertTrue(km > 100 && km < 200, "अंतर अपेक्षित श्रेणीत असावे: " + km);
    }

    @Test
    void publicCardMustNotExposePrivateFields() {
        List<String> fields = Arrays.stream(BullDtos.BullCardDto.class.getRecordComponents())
                .map(RecordComponent::getName)
                .toList();
        for (String sensitive : List.of("name", "mobile", "address", "ownerName", "exactLat", "exactLng")) {
            assertFalse(fields.contains(sensitive),
                    "स्वाइप कार्डमध्ये खाजगी फील्ड '" + sensitive + "' नसावा");
        }
        // अपेक्षित सार्वजनिक फील्ड असावेत
        assertTrue(fields.containsAll(List.of("id", "age", "side", "type", "photos")));
    }
}
