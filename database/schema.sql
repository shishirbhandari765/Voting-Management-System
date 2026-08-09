-- ============================================
-- Voting Management System Database
-- VERSION 2 - adds:
--  - Ward Officer / District Officer hierarchy (Lab 6)
--  - verification_history table for journey tracking (Lab 6)
--  - encrypted-field hash columns for citizenship_number,
--    nid_number, email, phone (Lab 7)
--
-- If you already imported the old version, DROP the old
-- database first, then import this whole file fresh:
--   DROP DATABASE IF EXISTS voting_management_system;
-- (this file already has that line below)
-- ============================================

DROP DATABASE IF EXISTS voting_management_system;
CREATE DATABASE voting_management_system;
USE voting_management_system;

-- ============================================
-- 1. USERS TABLE (Citizens)
-- citizenship_number, nid_number, email, and phone are
-- stored ENCRYPTED (see config/crypto.php). Because encrypted
-- text can't be searched directly, we also store a
-- one-way HASH of each value in a separate column, and
-- search/check-duplicates using the hash instead.
-- ============================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,

    citizenship_number VARCHAR(255) NOT NULL,       -- encrypted
    citizenship_number_hash VARCHAR(64) NOT NULL UNIQUE,

    nid_number VARCHAR(255) NOT NULL,               -- encrypted (National ID card number)
    nid_number_hash VARCHAR(64) NOT NULL UNIQUE,

    voter_id VARCHAR(50) NOT NULL UNIQUE,            -- not encrypted (used as public ID)

    dob DATE NOT NULL,
    gender ENUM('Male','Female','Other') NOT NULL,

    phone VARCHAR(255) NOT NULL,                     -- encrypted
    phone_hash VARCHAR(64) NOT NULL,

    email VARCHAR(255) NOT NULL,                     -- encrypted
    email_hash VARCHAR(64) NOT NULL UNIQUE,

    -- Which constituency (chetra) this citizen belongs to, e.g. "Banke-03".
    -- Used so a citizen can ONLY see/vote for candidates in their own
    -- constituency on the Pratyaksh ballot - not any constituency.
    -- FK added further down (via ALTER TABLE) since the constituencies
    -- table is only created later in this file.
    constituency_id INT NOT NULL,

    password VARCHAR(255) NOT NULL,
    status ENUM('Pending','Approved','Rejected') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 2. ADMINS TABLE (staff accounts)
-- Two office levels for Lab 6, plus System Admin.
-- ============================================
-- citizenship_number, nid_number, and voter_id below are ONLY
-- required for Ward Officer / District Officer accounts, since
-- they are the ones allowed to cast a vote (see votes.admin_id).
-- System Admin accounts leave these NULL.
CREATE TABLE admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('System Admin','Ward Officer','District Officer') NOT NULL,

    citizenship_number VARCHAR(255) DEFAULT NULL,        -- encrypted
    citizenship_number_hash VARCHAR(64) DEFAULT NULL UNIQUE,

    nid_number VARCHAR(255) DEFAULT NULL,                 -- encrypted
    nid_number_hash VARCHAR(64) DEFAULT NULL UNIQUE,

    voter_id VARCHAR(50) DEFAULT NULL UNIQUE,              -- not encrypted (public ID)

    -- ONLY used for role = 'Ward Officer'. Restricts that officer to
    -- approving/rejecting/forwarding applications from citizens who
    -- registered under this same constituency. NULL for District
    -- Officer and System Admin (they are not constituency-restricted).
    -- FK added further down (via ALTER TABLE) since the constituencies
    -- table is only created later in this file.
    constituency_id INT DEFAULT NULL,

    -- ONLY used for role = 'District Officer'. Restricts that officer to
    -- applications/citizens/update-requests whose constituency falls
    -- under this district, e.g. "Banke" (matches every "Banke-xx"
    -- constituency). Plain text, not a foreign key - there is no
    -- separate districts table (see config/constituency_helper.php,
    -- which derives a district name from a constituency name like
    -- "Banke -02"). NULL for Ward Officer and System Admin.
    district VARCHAR(100) DEFAULT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 3. ELECTIONS TABLE
-- ============================================
CREATE TABLE elections (
    id INT AUTO_INCREMENT PRIMARY KEY,
    election_name VARCHAR(100) NOT NULL,
    -- 'Both' lets one election run Pratyaksh (direct/candidate) and
    -- Samanupatik (proportional/party) voting at the same time.
    election_type ENUM('Pratyaksh','Samanupatik','Both') NOT NULL,
    start_date DATETIME NOT NULL,
    end_date DATETIME NOT NULL,
    status ENUM('Upcoming','Running','Ended') DEFAULT 'Upcoming',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 4. PARTIES TABLE
-- ============================================
CREATE TABLE parties (
    id INT AUTO_INCREMENT PRIMARY KEY,
    party_name VARCHAR(100) NOT NULL,          -- for admin records only, NEVER shown to citizens while voting
    election_symbol VARCHAR(255) NOT NULL,      -- short text label for admin records (e.g. "Tree", "Sun")
    symbol_image VARCHAR(255) NOT NULL,         -- path to the uploaded symbol image; THIS is what citizens see on the ballot
    leader_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 5. CONSTITUENCIES TABLE
-- ============================================
CREATE TABLE constituencies (
    id INT AUTO_INCREMENT PRIMARY KEY,
    constituency_name VARCHAR(100) NOT NULL UNIQUE
);

-- users.constituency_id references this table - added here (not inline
-- on the users table above) since constituencies didn't exist yet at
-- that point in the script.
ALTER TABLE users
    ADD FOREIGN KEY (constituency_id) REFERENCES constituencies(id);

-- admins.constituency_id (Ward Officer's assigned area) references this
-- table too, added here for the same reason.
ALTER TABLE admins
    ADD FOREIGN KEY (constituency_id) REFERENCES constituencies(id);

-- ============================================
-- 6. CANDIDATES TABLE
-- ============================================
CREATE TABLE candidates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    party_id INT NOT NULL,
    constituency_id INT NOT NULL,
    candidate_name VARCHAR(100) NOT NULL,
    photo VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (party_id) REFERENCES parties(id),
    FOREIGN KEY (constituency_id) REFERENCES constituencies(id)
);

-- ============================================
-- 7. VOTES TABLE
-- ============================================
-- user_id is used for Citizen votes, admin_id is used for Ward/District
-- Officer votes - exactly one of the two is filled in per row, never both.
-- voter_type records which one so results/audits can tell them apart.
CREATE TABLE votes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    admin_id INT DEFAULT NULL,
    voter_type ENUM('Citizen','Ward Officer','District Officer') NOT NULL DEFAULT 'Citizen',
    election_id INT NOT NULL,
    vote_type ENUM('Pratyaksh','Samanupatik') NOT NULL,
    candidate_id INT DEFAULT NULL,
    party_id INT DEFAULT NULL,
    previous_hash VARCHAR(255),
    current_hash VARCHAR(255),
    voted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (admin_id) REFERENCES admins(id),
    FOREIGN KEY (election_id) REFERENCES elections(id),
    FOREIGN KEY (candidate_id) REFERENCES candidates(id),
    FOREIGN KEY (party_id) REFERENCES parties(id)
);

-- ============================================
-- 8. AUDIT LOGS TABLE
-- ============================================
CREATE TABLE audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_type ENUM('Citizen','Ward Officer','District Officer','System Admin'),
    user_id INT,
    action VARCHAR(255) NOT NULL,
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 9. LOGIN ATTEMPTS TABLE
-- ============================================
CREATE TABLE login_attempts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    attempts INT DEFAULT 0,
    last_attempt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 10. VOTER VERIFICATION TABLE
-- current_office tracks WHERE in the workflow the
-- application currently sits: it starts at the Ward
-- Office, and can be Forwarded to the District Office.
-- This table always reflects the CURRENT/latest state.
-- The full step-by-step journey is in
-- verification_history below.
-- ============================================
CREATE TABLE voter_verification (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    current_office ENUM('Ward','District') DEFAULT 'Ward',
    officer_id INT NULL,
    verification_status ENUM('Pending','Approved','Rejected') DEFAULT 'Pending',
    remarks VARCHAR(255),
    verified_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (officer_id) REFERENCES admins(id)
);

-- ============================================
-- 11. VERIFICATION HISTORY TABLE  (Lab 6)
-- One row per action taken on a citizen's application.
-- This is what lets us "visualize the application's
-- journey across offices" - just list all rows for a
-- given user_id, ordered by time.
-- ============================================
-- office/action include 'System Admin'/'Resubmitted'/'Citizen' (added in
-- migration_v8.sql) so this table can also record:
--   - a System Admin overriding an officer's Approve/Reject decision
--   - a citizen correcting and resubmitting a Rejected application
-- officer_id is nullable because a citizen resubmission has no officer.
CREATE TABLE verification_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    office ENUM('Ward','District','System Admin','Citizen') NOT NULL,
    officer_id INT NULL,
    action ENUM('Forwarded','Approved','Rejected','Resubmitted') NOT NULL,
    comments VARCHAR(255),
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (officer_id) REFERENCES admins(id)
);

-- ============================================
-- 12. CITIZEN UPDATE REQUESTS TABLE  (Lab 8)
-- Holds a citizen data correction PROPOSED by a Ward
-- Officer. It is not applied to the `users` table until
-- a District Officer approves it - this is the extra
-- approval step Ward Officer edits go through.
--
-- District Officer and System Admin edits do NOT use this
-- table at all - they write straight to `users` since they
-- don't need anyone else's approval.
-- ============================================
CREATE TABLE citizen_update_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    requested_by INT NOT NULL,          -- admins.id of the Ward Officer who proposed this change

    full_name VARCHAR(100) NOT NULL,
    dob DATE NOT NULL,
    gender ENUM('Male','Female','Other') NOT NULL,

    phone VARCHAR(255) NOT NULL,        -- encrypted (proposed new value)
    phone_hash VARCHAR(64) NOT NULL,

    email VARCHAR(255) NOT NULL,        -- encrypted (proposed new value)
    email_hash VARCHAR(64) NOT NULL,

    citizenship_number VARCHAR(255) NOT NULL,  -- encrypted (proposed new value)
    citizenship_number_hash VARCHAR(64) NOT NULL,

    nid_number VARCHAR(255) NOT NULL,   -- encrypted (proposed new value)
    nid_number_hash VARCHAR(64) NOT NULL,

    voter_id VARCHAR(50) NOT NULL,
    constituency_id INT NOT NULL,
    new_password VARCHAR(255) DEFAULT NULL,   -- already hashed; NULL means "don't change password"

    status ENUM('Pending','Approved','Rejected') DEFAULT 'Pending',
    reviewed_by INT DEFAULT NULL,       -- admins.id of the District Officer who reviewed it
    review_remarks VARCHAR(255),
    requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP NULL,

    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (requested_by) REFERENCES admins(id),
    FOREIGN KEY (reviewed_by) REFERENCES admins(id)
);

-- NOTE: No admin account is seeded here, because
-- a password hash must be generated by PHP's
-- password_hash() function, not typed by hand.
-- After importing this file, run
-- config/create_admin.php ONCE in your browser
-- to create the first System Admin account.
-- Then delete that file (see instructions inside it).
USE voting_management_system;

ALTER TABLE verification_history
    MODIFY COLUMN officer_id INT NULL,
    MODIFY COLUMN office ENUM('Ward','District','System Admin','Citizen') NOT NULL,
    MODIFY COLUMN action ENUM('Forwarded','Approved','Rejected','Resubmitted') NOT NULL;

