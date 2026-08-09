-- ============================================
-- MIGRATION v4
-- Run this ONLY if you already have the database
-- imported and have real data in it that you don't
-- want to lose (e.g. registered citizens, past votes).
--
-- If your database is empty / just for testing,
-- it is simpler to just re-import database/schema.sql
-- instead of running this file.
--
-- What this does:
--  Lets Ward Officers and District Officers cast a
--  Samanupatik (party) vote, same as citizens - but they
--  never see the Pratyaksh/candidate ballot.
--
--  1. votes.user_id becomes NULLABLE, since officer votes
--     won't have a citizen user_id.
--  2. Adds votes.admin_id (nullable, FK -> admins.id) to
--     hold the officer's id when THEY are the voter.
--  3. Adds votes.voter_type so it's easy to tell a Citizen
--     vote from a Ward Officer / District Officer vote at
--     a glance, without joining anything.
--     Existing rows are backfilled as 'Citizen' since every
--     vote cast so far was a citizen vote.
-- ============================================

USE voting_management_system;

ALTER TABLE votes
    MODIFY COLUMN user_id INT DEFAULT NULL;

ALTER TABLE votes
    ADD COLUMN admin_id INT DEFAULT NULL AFTER user_id,
    ADD COLUMN voter_type ENUM('Citizen','Ward Officer','District Officer') NOT NULL DEFAULT 'Citizen' AFTER admin_id;

ALTER TABLE votes
    ADD FOREIGN KEY (admin_id) REFERENCES admins(id);

-- Existing rows are all citizen votes already (column default
-- above handles this), nothing else to backfill.
