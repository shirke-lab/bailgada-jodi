package com.bailgada.report;

import com.bailgada.common.BusinessException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

/**
 * तक्रार नोंदवणे व Admin कडून हाताळणे.
 */
@Service
public class ReportService {

    private final ReportRepository reportRepository;

    public ReportService(ReportRepository reportRepository) {
        this.reportRepository = reportRepository;
    }

    /** वापरकर्त्याची नवीन तक्रार नोंदवणे. */
    @Transactional
    public void create(Long reporterUserId, ReportDtos.CreateReportRequest req) {
        Report report = new Report();
        report.setReporterUserId(reporterUserId);
        report.setTargetType(req.targetType());
        report.setTargetId(req.targetId());
        report.setReason(req.reason());
        report.setDetails(req.details());
        report.setStatus(ReportStatus.OPEN);
        reportRepository.save(report);
    }

    /** सर्व तक्रारी (हवे असल्यास स्थितीनुसार गाळून). */
    @Transactional(readOnly = true)
    public List<ReportDtos.ReportView> list(ReportStatus status) {
        List<Report> rows = status == null
                ? reportRepository.findAllByOrderByCreatedAtDesc()
                : reportRepository.findByStatusOrderByCreatedAtDesc(status);
        return rows.stream().map(this::toView).toList();
    }

    /** तक्रार हाताळली/फेटाळली म्हणून नोंदवणे. */
    @Transactional
    public void resolve(Long adminId, Long reportId, ReportStatus status) {
        if (status != ReportStatus.RESOLVED && status != ReportStatus.DISMISSED) {
            throw new BusinessException("स्थिती RESOLVED किंवा DISMISSED असावी");
        }
        Report report = reportRepository.findById(reportId)
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "तक्रार सापडली नाही"));
        report.setStatus(status);
        report.setResolvedBy(adminId);
        report.setResolvedAt(Instant.now());
        reportRepository.save(report);
    }

    @Transactional(readOnly = true)
    public long openCount() {
        return reportRepository.countByStatus(ReportStatus.OPEN);
    }

    private ReportDtos.ReportView toView(Report r) {
        return new ReportDtos.ReportView(
                r.getId(), r.getReporterUserId(), r.getTargetType(), r.getTargetId(),
                r.getReason(), r.getDetails(), r.getStatus(),
                r.getCreatedAt() == null ? null : r.getCreatedAt().toString());
    }
}
