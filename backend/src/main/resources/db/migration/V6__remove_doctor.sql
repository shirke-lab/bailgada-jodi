-- ==========================================================================
-- बैलगाडा जोडी : डॉक्टर भूमिका व खाते-मंजुरी काढणे (V6)
-- ==========================================================================

-- १) डॉक्टर खाती असल्यास त्यांना मालक करा -----------------------------
UPDATE users SET role = 'OWNER' WHERE role = 'DOCTOR';

-- २) users.role चा CHECK नियमातून DOCTOR काढा -------------------------
ALTER TABLE users DROP CONSTRAINT IF EXISTS users_role_check;
ALTER TABLE users ADD CONSTRAINT users_role_check CHECK (role IN ('ADMIN','OWNER'));

-- ३) खाते-मंजुरी स्तंभ व निर्देशांक काढा (यापुढे आवश्यक नाही) ---------
DROP INDEX IF EXISTS idx_user_approved;
ALTER TABLE users DROP COLUMN IF EXISTS approved;

-- ४) डॉक्टर सल्ला टेबल काढा -------------------------------------------
DROP TABLE IF EXISTS doctor_advice;
