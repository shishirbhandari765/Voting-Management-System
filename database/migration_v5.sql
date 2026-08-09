-- ============================================
-- MIGRATION v5
-- Run this ONLY if you already have the database
-- imported and have real data in it that you don't
-- want to lose. If you're setting up a fresh database,
-- just import database/schema.sql instead - it already
-- includes these columns.
--
-- What this does:
--  Ward/District Officers can now cast a Samanupatik vote
--  (see migration_v4.sql), so - same as citizens - the admin
--  must record their citizenship number, NID number, and
--  voter ID when adding them. These columns are encrypted
--  the same way as the matching citizen fields.
--  Existing "System Admin" rows are unaffected - these
--  columns are optional (NULL) for that role.
-- ============================================

USE voting_management_system;

ALTER TABLE admins
    ADD COLUMN citizenship_number VARCHAR(255) DEFAULT NULL AFTER role,
    ADD COLUMN citizenship_number_hash VARCHAR(64) DEFAULT NULL UNIQUE AFTER citizenship_number,
    ADD COLUMN nid_number VARCHAR(255) DEFAULT NULL AFTER citizenship_number_hash,
    ADD COLUMN nid_number_hash VARCHAR(64) DEFAULT NULL UNIQUE AFTER nid_number,
    ADD COLUMN voter_id VARCHAR(50) DEFAULT NULL UNIQUE AFTER nid_number_hash;
