-- ============================================
-- MIGRATION v10
-- Run this ONLY if you already have the database
-- imported and have real data in it that you don't
-- want to lose. If you're setting up a fresh database,
-- just import database/schema.sql instead - it already
-- includes this column.
--
-- What this does:
--  Adds admins.district so a District Officer can be
--  assigned to one district (e.g. "Banke"), the same way
--  migration_v9.sql let a Ward Officer be assigned to one
--  constituency (e.g. "Banke -02").
--
--  There is still no separate districts table - a
--  District Officer's district is plain text, matched
--  against the district name auto-extracted from each
--  constituency's name (see config/constituency_helper.php,
--  extractDistrictName()). "Banke" matches "Banke -02",
--  "Banke -03", etc. but never "Bardiya -01".
--
--  When a District Officer has a district assigned:
--    - They can ONLY view/approve/reject citizen
--      applications forwarded from that district
--      (officer/verify.php, api/verify_voter.php).
--    - They can ONLY view citizens registered under that
--      district (officer/view_citizens.php) - System Admin
--      is still the only role that sees every citizen.
--    - They can ONLY review Ward Officer citizen-update
--      requests for citizens in that district
--      (officer/citizen_update_requests.php).
--  A District Officer with NO district assigned (NULL,
--  e.g. existing accounts before this migration) keeps the
--  old unrestricted behaviour, exactly like an unassigned
--  Ward Officer already does.
--
-- Run this ONCE against your existing database:
--   USE voting_management_system;
--   SOURCE migration_v10.sql;
-- (or import it through phpMyAdmin's "Import" tab)
-- ============================================

USE voting_management_system;

ALTER TABLE admins
    ADD COLUMN district VARCHAR(100) DEFAULT NULL AFTER constituency_id;
