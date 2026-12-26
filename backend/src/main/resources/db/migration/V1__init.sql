-- ==========================================================================
-- बैलगाडा जोडी : प्रारंभिक स्कीमा (V1)
-- ==========================================================================

-- वापरकर्ते (Admin / मालक / डॉक्टर) --------------------------------
CREATE TABLE users (
    id                BIGSERIAL PRIMARY KEY,
    mobile            VARCHAR(15)  NOT NULL UNIQUE,
    password_hash     VARCHAR(100) NOT NULL,
    role              VARCHAR(20)  NOT NULL CHECK (role IN ('ADMIN','OWNER','DOCTOR')),
    preferred_language VARCHAR(10) NOT NULL DEFAULT 'mr',
    full_name         VARCHAR(120),
    active            BOOLEAN      NOT NULL DEFAULT TRUE,
    blocked           BOOLEAN      NOT NULL DEFAULT FALSE,
    mobile_verified   BOOLEAN      NOT NULL DEFAULT FALSE,
    fcm_token         VARCHAR(255),
    created_at        TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- OTP पडताळणीच्या विनंत्या -------------------------------------------
CREATE TABLE otp_requests (
    id          BIGSERIAL PRIMARY KEY,
    mobile      VARCHAR(15)  NOT NULL,
    otp_hash    VARCHAR(100) NOT NULL,
    purpose     VARCHAR(20)  NOT NULL CHECK (purpose IN ('REGISTER','RESET','LOGIN')),
    expires_at  TIMESTAMPTZ  NOT NULL,
    consumed    BOOLEAN      NOT NULL DEFAULT FALSE,
    attempts    INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX idx_otp_mobile ON otp_requests (mobile, purpose, consumed);

-- मालक प्रोफाइल (आधार नको) ----------------------------------------
CREATE TABLE owner_profiles (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT       NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    name        VARCHAR(120) NOT NULL,
    village     VARCHAR(120),
    address     VARCHAR(255),
    pincode     VARCHAR(10),
    district    VARCHAR(120),
    taluka      VARCHAR(120),
    approx_lat  DOUBLE PRECISION,
    approx_lng  DOUBLE PRECISION,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- बैल (वजन व जात नको) ----------------------------------------------
CREATE TABLE bulls (
    id             BIGSERIAL PRIMARY KEY,
    owner_user_id  BIGINT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name           VARCHAR(120) NOT NULL,
    age            INT          NOT NULL CHECK (age >= 0 AND age <= 40),
    color          VARCHAR(60),
    side           VARCHAR(10)  NOT NULL CHECK (side IN ('LEFT','RIGHT')),
    type           VARCHAR(20)  NOT NULL CHECK (type IN ('AADAT','DUSA','KHOND')),
    district       VARCHAR(120),
    taluka         VARCHAR(120),
    village        VARCHAR(120),
    approx_lat     DOUBLE PRECISION,
    approx_lng     DOUBLE PRECISION,
    show_number    BOOLEAN      NOT NULL DEFAULT FALSE,  -- नंबर दाखवण्यास संमती
    active         BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX idx_bull_owner ON bulls (owner_user_id);
CREATE INDEX idx_bull_search ON bulls (side, type, district, active);

-- बैलाचे फोटो (१ ते ३), फाइल स्टोरेज, DB मध्ये लिंक ---------------
CREATE TABLE bull_photos (
    id          BIGSERIAL PRIMARY KEY,
    bull_id     BIGINT       NOT NULL REFERENCES bulls(id) ON DELETE CASCADE,
    file_path   VARCHAR(400) NOT NULL,
    sort_order  INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX idx_photo_bull ON bull_photos (bull_id, sort_order);

-- मालकाच्या जोडीदार-शोध अटी ----------------------------------------
CREATE TABLE match_preferences (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT      NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    side            VARCHAR(10) CHECK (side IN ('LEFT','RIGHT')),
    min_age         INT,
    max_age         INT,
    type            VARCHAR(20) CHECK (type IN ('AADAT','DUSA','KHOND')),
    district        VARCHAR(120),
    max_distance_km INT,
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- पसंत / नापसंत स्वाइप ----------------------------------------------
CREATE TABLE swipes (
    id            BIGSERIAL PRIMARY KEY,
    from_bull_id  BIGINT      NOT NULL REFERENCES bulls(id) ON DELETE CASCADE,
    to_bull_id    BIGINT      NOT NULL REFERENCES bulls(id) ON DELETE CASCADE,
    liked         BOOLEAN     NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (from_bull_id, to_bull_id)
);
CREATE INDEX idx_swipe_to ON swipes (to_bull_id, liked);

-- जोडी जमली (दोघांची पसंती) ----------------------------------------
CREATE TABLE matches (
    id          BIGSERIAL PRIMARY KEY,
    bull_a_id   BIGINT      NOT NULL REFERENCES bulls(id) ON DELETE CASCADE,
    bull_b_id   BIGINT      NOT NULL REFERENCES bulls(id) ON DELETE CASCADE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (bull_a_id, bull_b_id)
);

-- सदस्यता प्लॅन (किंमत व मुदत Admin ठरवतो) -------------------------
CREATE TABLE plans (
    id            BIGSERIAL PRIMARY KEY,
    code          VARCHAR(40) NOT NULL UNIQUE,
    title         VARCHAR(120) NOT NULL,
    price_paise   BIGINT      NOT NULL,           -- पैसे (₹ * 100)
    duration_days INT         NOT NULL,
    active        BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- सदस्यता ------------------------------------------------------------
CREATE TABLE subscriptions (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT      NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    plan_id     BIGINT      REFERENCES plans(id),
    start_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    end_at      TIMESTAMPTZ NOT NULL,
    active      BOOLEAN     NOT NULL DEFAULT TRUE,
    source      VARCHAR(20) NOT NULL CHECK (source IN ('ADMIN','PLAY')),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_sub_user ON subscriptions (user_id, active, end_at);

-- पेमेंट नोंदी (Google Play पडताळणी) -------------------------------
CREATE TABLE payments (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT      NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    plan_id         BIGINT      REFERENCES plans(id),
    play_product_id VARCHAR(120),
    purchase_token  VARCHAR(512),
    order_id        VARCHAR(200),
    amount_paise    BIGINT,
    status          VARCHAR(20) NOT NULL CHECK (status IN ('PENDING','SUCCESS','FAILED')),
    raw_response    TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_payment_user ON payments (user_id, status);

-- घोषणा ---------------------------------------------------------------
CREATE TABLE announcements (
    id          BIGSERIAL PRIMARY KEY,
    title       VARCHAR(200) NOT NULL,
    body        TEXT         NOT NULL,
    created_by  BIGINT       REFERENCES users(id),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- स्पर्धा -------------------------------------------------------------
CREATE TABLE competitions (
    id          BIGSERIAL PRIMARY KEY,
    title       VARCHAR(200) NOT NULL,
    description TEXT,
    event_date  DATE,
    venue       VARCHAR(200),
    district    VARCHAR(120),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- वापर विश्लेषण घटना (पेजवरील वेळ, पसंत/नापसंत, संपर्क) -----------
CREATE TABLE analytics_events (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT       REFERENCES users(id) ON DELETE SET NULL,
    event_type  VARCHAR(40)  NOT NULL,   -- PAGE_VIEW, LIKE, DISLIKE, CONTACT
    target_id   BIGINT,
    duration_ms BIGINT,
    meta        VARCHAR(255),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX idx_event_type ON analytics_events (event_type, created_at);

-- गोपनीयता संमती ----------------------------------------------------
CREATE TABLE privacy_consents (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT      NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    analytics_consent  BOOLEAN     NOT NULL DEFAULT FALSE,
    accepted_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);
