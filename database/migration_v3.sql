-- ============================================
-- MIGRATION v3
-- Run this ONLY if you already have the database
-- imported and have real data in it that you don't
-- want to lose (e.g. registered citizens).
--
-- If your database is empty / just for testing,
-- it is simpler to just re-import database/schema.sql
-- instead of running this file.
--
-- What this does:
--  1. Adds 'Both' to elections.election_type, so one
--     election can run Pratyaksh (direct) and
--     Samanupatik (proportional) voting together.
--  2. Adds parties.symbol_image, the uploaded image
--     citizens see on the ballot instead of the party
--     name.
-- ============================================

USE voting_management_system;

ALTER TABLE elections
    MODIFY COLUMN election_type ENUM('Pratyaksh','Samanupatik','Both') NOT NULL;

ALTER TABLE parties
    ADD COLUMN symbol_image VARCHAR(255) NOT NULL DEFAULT '' AFTER election_symbol;

-- NOTE: after running this, open Manage Parties as System Admin
-- and re-save each existing party with a symbol image uploaded,
-- since old rows will have an empty symbol_image.
