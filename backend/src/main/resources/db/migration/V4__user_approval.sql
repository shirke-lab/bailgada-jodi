-- ==========================================================================
-- बैलगाडा जोडी : खाते मंजुरी स्थिती (V4)
-- ==========================================================================

-- डॉक्टर खाती नोंदणीनंतर Admin मंजुरीच्या प्रतीक्षेत राहतात (कोडमध्ये approved=false सेट होते).
-- मालक व Admin खाती लगेच मंजूर.
ALTER TABLE users ADD COLUMN approved BOOLEAN NOT NULL DEFAULT TRUE;
CREATE INDEX idx_user_approved ON users (approved, role);
