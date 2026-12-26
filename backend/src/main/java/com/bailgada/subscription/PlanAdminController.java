package com.bailgada.subscription;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.BusinessException;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Admin सदस्यता-प्लॅन व्यवस्थापन — किंमत व मुदत Admin ठरवतो.
 */
@RestController
@RequestMapping("/api/admin/plans")
public class PlanAdminController {

    private final PlanRepository planRepository;

    public PlanAdminController(PlanRepository planRepository) {
        this.planRepository = planRepository;
    }

    public record PlanAdminView(Long id, String code, String title, long pricePaise,
                                int durationDays, boolean active) {
        static PlanAdminView of(Plan p) {
            return new PlanAdminView(p.getId(), p.getCode(), p.getTitle(),
                    p.getPricePaise(), p.getDurationDays(), p.isActive());
        }
    }

    public record PlanUpsertRequest(
            @NotBlank String code,
            @NotBlank String title,
            @Min(0) long pricePaise,
            @Min(1) int durationDays,
            boolean active) {
    }

    /** सर्व प्लॅन (निष्क्रिय सह). */
    @GetMapping
    public ApiResponse<List<PlanAdminView>> list() {
        return ApiResponse.ok(planRepository.findAllByOrderByPricePaiseAsc().stream()
                .map(PlanAdminView::of).toList());
    }

    /** नवीन प्लॅन तयार करणे. */
    @PostMapping
    public ApiResponse<PlanAdminView> create(@Valid @RequestBody PlanUpsertRequest req) {
        planRepository.findByCode(req.code()).ifPresent(p -> {
            throw new BusinessException("हा कोड आधीच वापरात आहे");
        });
        Plan plan = new Plan();
        apply(plan, req);
        planRepository.save(plan);
        return ApiResponse.ok("प्लॅन तयार केला", PlanAdminView.of(plan));
    }

    /** प्लॅनची किंमत/मुदत बदलणे. */
    @PutMapping("/{id}")
    public ApiResponse<PlanAdminView> update(@PathVariable Long id,
                                             @Valid @RequestBody PlanUpsertRequest req) {
        Plan plan = planRepository.findById(id)
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "प्लॅन सापडला नाही"));
        apply(plan, req);
        planRepository.save(plan);
        return ApiResponse.ok("प्लॅन अद्ययावत केला", PlanAdminView.of(plan));
    }

    private void apply(Plan plan, PlanUpsertRequest req) {
        plan.setCode(req.code());
        plan.setTitle(req.title());
        plan.setPricePaise(req.pricePaise());
        plan.setDurationDays(req.durationDays());
        plan.setActive(req.active());
    }
}
