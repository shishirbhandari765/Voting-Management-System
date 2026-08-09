-- ============================================
-- MIGRATION v8
-- Run this ONLY if you already have the database
-- imported and have real data in it that you don't
-- want to lose. If you're setting up a fresh database,
-- just import database/schema.sql instead - it already
-- includes these changes.
--
-- What this does (2 new features):
--
--  1. SYSTEM ADMIN OVERRIDE
--     A System Admin can now flip a citizen's status
--     between Approved/Rejected directly from
--     admin/view_users.php, even if a Ward/District
--     Officer already made a decision. To tell an
--     admin override apart from a normal officer
--     decision in the journey/history log, we add
--     'System Admin' as a valid office value on
--     verification_history.
--
--  2. CITIZEN RE-CORRECT & RESUBMIT
--     A citizen whose application was Rejected can now
--     visit resubmit.php, prove their identity, fix
--     their details and resubmit - without needing to
--     log in (rejected accounts can't log in). This
--     writes a 'Resubmitted' row to verification_history,
--     so we:
--       - add 'Resubmitted' to the allowed actions
--       - add 'Citizen' as a valid office value (the
--         citizen themselves took this action, not an
--         officer)
--       - allow officer_id to be NULL for that row,
--         since no officer was involved
-- ============================================

USE voting_management_system;

ALTER TABLE verification_history
    MODIFY COLUMN officer_id INT NULL,
    MODIFY COLUMN office ENUM('Ward','District','System Admin','Citizen') NOT NULL,
    MODIFY COLUMN action ENUM('Forwarded','Approved','Rejected','Resubmitted') NOT NULL;
