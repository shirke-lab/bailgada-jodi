package com.bailgada.sale;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Admin खरेदी-विक्री मंजुरी (फक्त ADMIN भूमिका).
 */
@RestController
@RequestMapping("/api/admin/sales")
public class SaleAdminController {

    private final SaleService saleService;

    public SaleAdminController(SaleService saleService) {
        this.saleService = saleService;
    }

    /** विक्री-जाहिरातींची यादी (status=PENDING/APPROVED/REJECTED). */
    @GetMapping
    public ApiResponse<List<SaleDtos.SaleItemDto>> list(
            @RequestParam(name = "status", required = false) SaleStatus status) {
        return ApiResponse.ok(saleService.adminList(status));
    }

    /** जाहिरात मंजूर/नाकारणे. */
    @PostMapping("/{id}/approval")
    public ApiResponse<Void> review(@PathVariable Long id,
                                    @Valid @RequestBody SaleDtos.SaleApprovalRequest req) {
        saleService.review(SecurityUtils.currentUserId(), id, req.approved());
        return ApiResponse.ok(req.approved() ? "जाहिरात मंजूर केली" : "जाहिरात नाकारली", null);
    }
}
