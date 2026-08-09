-- ============================================
-- MIGRATION v6
-- Run this ONLY if you already have the database
-- imported and have real data in it that you don't
-- want to lose. If you're setting up a fresh database,
-- just import database/schema.sql instead - it already
-- includes this column.
--
-- What this does:
--  Ties every citizen to exactly ONE constituency, so the
--  Pratyaksh (candidate) ballot only ever shows candidates
--  from THEIR constituency - never any other one. This
--  closes the "voted in the wrong district by mistake"
--  problem at the source instead of after the fact.
--
-- IMPORTANT: since existing citizens don't have a
-- constituency on file yet, this adds the column as
-- NULLABLE first. You must manually set a constituency_id
-- for every existing citizen row before relying on this
-- feature (see the UPDATE example at the bottom) - until
-- then, those citizens simply won't see any Pratyaksh
-- candidates on their ballot.
-- ============================================

USE voting_management_system;

ALTER TABLE users
    ADD COLUMN constituency_id INT DEFAULT NULL AFTER email_hash,
    ADD FOREIGN KEY (constituency_id) REFERENCES constituencies(id);

-- Example: manually assign an existing citizen to a constituency.
-- Repeat for each existing citizen (look up the constituency id in
-- Manage Candidates first).
-- UPDATE users SET constituency_id = 1 WHERE id = 5;
