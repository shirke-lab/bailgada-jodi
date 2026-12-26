-- ==========================================================================
-- बैलगाडा जोडी : युजर रिपोर्ट (V3)
-- ==========================================================================

-- वापरकर्त्यांकडून नोंदवलेल्या तक्रारी (अनुचित फोटो, फसवणूक, त्रास इ.).
CREATE TABLE reports (
    id               BIGSERIAL    PRIMARY KEY,
    reporter_user_id BIGINT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    target_type      VARCHAR(20)  NOT NULL CHECK (target_type IN ('BULL','USER')),
    target_id        BIGINT       NOT NULL,
    reason           VARCHAR(60)  NOT NULL,
    details          VARCHAR(1000),
    status           VARCHAR(20)  NOT NULL DEFAULT 'OPEN'
                     CHECK (status IN ('OPEN','RESOLVED','DISMISSED')),
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    resolved_at      TIMESTAMPTZ,
    resolved_by      BIGINT       REFERENCES users(id) ON DELETE SET NULL
);
CREATE INDEX idx_report_status ON reports (status, created_at);
CREATE INDEX idx_report_reporter ON reports (reporter_user_id, created_at);
