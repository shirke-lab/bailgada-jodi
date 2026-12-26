package com.bailgada.report;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * वापरकर्त्यासाठी तक्रार नोंदवण्याचा एंडपॉइंट.
 */
@RestController
@RequestMapping("/api/reports")
public class ReportController {

    private final ReportService reportService;

    public ReportController(ReportService reportService) {
        this.reportService = reportService;
    }

    /** अनुचित बैल/वापरकर्त्याची तक्रार नोंदवणे. */
    @PostMapping
    public ApiResponse<Void> create(@Valid @RequestBody ReportDtos.CreateReportRequest req) {
        reportService.create(SecurityUtils.currentUserId(), req);
        return ApiResponse.ok("तक्रार नोंदवली. आम्ही तपास करू.", null);
    }
}
