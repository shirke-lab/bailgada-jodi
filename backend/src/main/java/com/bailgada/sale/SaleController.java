package com.bailgada.sale;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * खरेदी-विक्री API — ब्राउझ, जाहिरात तयार करणे, "विकला गेला".
 * ॲपमधून पैसे घेतले जात नाहीत.
 */
@RestController
@RequestMapping("/api/sales")
public class SaleController {

    private final SaleService saleService;

    public SaleController(SaleService saleService) {
        this.saleService = saleService;
    }

    /** सर्वांना उपलब्ध विक्री-यादी (मंजूर). */
    @GetMapping
    public ApiResponse<List<SaleDtos.SaleItemDto>> browse() {
        return ApiResponse.ok(saleService.browse(SecurityUtils.currentUserId()));
    }

    /** माझ्या जाहिराती. */
    @GetMapping("/mine")
    public ApiResponse<List<SaleDtos.SaleItemDto>> mine() {
        return ApiResponse.ok(saleService.listMine(SecurityUtils.currentUserId()));
    }

    /** एका जाहिरातीचा तपशील. */
    @GetMapping("/{id}")
    public ApiResponse<SaleDtos.SaleItemDto> get(@PathVariable Long id) {
        return ApiResponse.ok(saleService.get(SecurityUtils.currentUserId(), id));
    }

    /** नवीन जाहिरात (Admin मंजुरीनंतर प्रकाशित). */
    @PostMapping
    public ApiResponse<SaleDtos.SaleItemDto> create(@Valid @RequestBody SaleDtos.SaleCreateRequest req) {
        return ApiResponse.ok("जाहिरात Admin मंजुरीसाठी पाठवली",
                saleService.create(SecurityUtils.currentUserId(), req));
    }

    /** जाहिरात काढणे. */
    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(@PathVariable Long id) {
        saleService.delete(SecurityUtils.currentUserId(), id);
        return ApiResponse.ok("जाहिरात काढली", null);
    }

    /** "विकला गेला" नोंदवणे / पुन्हा उपलब्ध करणे. */
    @PostMapping("/{id}/sold")
    public ApiResponse<Void> sold(@PathVariable Long id, @RequestParam(defaultValue = "true") boolean sold) {
        saleService.markSold(SecurityUtils.currentUserId(), id, sold);
        return ApiResponse.ok(sold ? "बैल विकला गेला म्हणून नोंदवले" : "पुन्हा उपलब्ध केले", null);
    }
}
