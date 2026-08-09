-- ============================================
-- MIGRATION v9
-- Adds admins.constituency_id so a Ward Officer can be
-- assigned to one constituency (e.g. "Kathmandu-02").
--
-- When a Ward Officer has a constituency assigned:
--   - They can ONLY approve/reject/forward citizen
--     applications from that constituency (enforced in
--     officer/verify.php and api/verify_voter.php).
--   - They can still VIEW every citizen in
--     officer/view_citizens.php - this restriction only
--     applies to the approve/reject action, not viewing.
-- District Officer and System Admin are not restricted;
-- their constituency_id stays NULL.
--
-- Run this ONCE against your existing database:
--   USE voting_management_system;
--   SOURCE migration_v9.sql;
-- (or import it through phpMyAdmin's "Import" tab)
-- ============================================

USE voting_management_system;

ALTER TABLE admins
    ADD COLUMN constituency_id INT DEFAULT NULL AFTER role,
    ADD FOREIGN KEY (constituency_id) REFERENCES constituencies(id);
