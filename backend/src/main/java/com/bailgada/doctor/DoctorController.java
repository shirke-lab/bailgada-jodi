package com.bailgada.doctor;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * डॉक्टर API (फक्त DOCTOR / ADMIN भूमिका).
 */
@RestController
@RequestMapping("/api/doctor")
public class DoctorController {

    private final DoctorService doctorService;

    public DoctorController(DoctorService doctorService) {
        this.doctorService = doctorService;
    }

    /** डॉक्टरने प्रकाशित केलेले सल्ले. */
    @GetMapping("/advice")
    public ApiResponse<List<DoctorDtos.AdviceView>> list() {
        return ApiResponse.ok(doctorService.list());
    }

    /** नवीन सल्ला प्रकाशित करणे. */
    @PostMapping("/advice")
    public ApiResponse<DoctorDtos.AdviceView> create(@Valid @RequestBody DoctorDtos.AdviceRequest req) {
        return ApiResponse.ok("सल्ला प्रकाशित केला",
                doctorService.create(SecurityUtils.currentUserId(), req));
    }
}
