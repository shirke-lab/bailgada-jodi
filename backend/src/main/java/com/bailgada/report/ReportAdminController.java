package com.bailgada.report;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Admin कडून तक्रारी पाहाणे व हाताळणे.
 */
@RestController
@RequestMapping("/api/admin/user-reports")
public class ReportAdminController {

    private final ReportService reportService;

    public ReportAdminController(ReportService reportService) {
        this.reportService = reportService;
    }

    /** तक्रारी यादी (status=OPEN सारखे गाळणी). */
    @GetMapping
    public ApiResponse<List<ReportDtos.ReportView>> list(
            @RequestParam(name = "status", required = false) ReportStatus status) {
        return ApiResponse.ok(reportService.list(status));
    }

    /** तक्रार हाताळली/फेटाळली म्हणून चिन्हांकित करणे. */
    @PostMapping("/{id}/resolve")
    public ApiResponse<Void> resolve(@PathVariable Long id,
                                     @Valid @RequestBody ReportDtos.ResolveRequest req) {
        reportService.resolve(SecurityUtils.currentUserId(), id, req.status());
        return ApiResponse.ok("तक्रार अद्ययावत केली", null);
    }
}
