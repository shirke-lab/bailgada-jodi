-- ==========================================================================
-- बैलगाडा जोडी : खरेदी-विक्री (sale) + डॉक्टर सल्ला (V5)
-- ==========================================================================

-- खरेदी-विक्री नोंदी ----------------------------------------------------
-- ॲपमधून पैसे घेतले जात नाहीत; फक्त बैल विक्रीसाठी जाहिरात.
-- सर्वांना: फोटो, किंमत, वय, प्रकार. सब्सक्राइबरला: नाव, नंबर, पत्ता, रस्ता.
CREATE TABLE sale_listings (
    id            BIGSERIAL    PRIMARY KEY,
    bull_id       BIGINT       NOT NULL REFERENCES bulls(id) ON DELETE CASCADE,
    owner_user_id BIGINT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    price_paise   BIGINT       NOT NULL,            -- किंमत (₹ * 100)
    road          VARCHAR(200),                     -- रस्ता (सब्सक्राइबरसाठी)
    note          VARCHAR(500),
    status        VARCHAR(20)  NOT NULL DEFAULT 'PENDING'
                  CHECK (status IN ('PENDING','APPROVED','REJECTED')),
    sold          BOOLEAN      NOT NULL DEFAULT FALSE,   -- विकला गेला
    reviewed_by   BIGINT       REFERENCES users(id) ON DELETE SET NULL,
    reviewed_at   TIMESTAMPTZ,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX idx_sale_status ON sale_listings (status, sold, created_at);
CREATE INDEX idx_sale_owner ON sale_listings (owner_user_id, created_at);

-- डॉक्टर (पशुवैद्य) सल्ले / आरोग्य टिप्स -------------------------------
CREATE TABLE doctor_advice (
    id              BIGSERIAL    PRIMARY KEY,
    doctor_user_id  BIGINT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title           VARCHAR(200) NOT NULL,
    body            TEXT         NOT NULL,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX idx_advice_created ON doctor_advice (created_at);
