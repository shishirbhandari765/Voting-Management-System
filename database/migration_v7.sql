-- ============================================
-- MIGRATION v7
-- Run this ONLY if you already have the database
-- imported and have real data in it that you don't
-- want to lose. If you're setting up a fresh database,
-- just import database/schema.sql instead - it already
-- includes this table.
--
-- What this does:
--  Adds an approval workflow for citizen data corrections
--  made by a Ward Officer:
--    - Ward Officer edits a citizen -> saved here as a
--      'Pending' request, NOT applied to `users` yet.
--    - District Officer reviews it and Approves (the change
--      is copied into `users`) or Rejects it (discarded).
--    - District Officer and System Admin edits are NOT
--      affected - they still write straight to `users`,
--      since neither of them needs anyone else's approval.
-- ============================================

USE voting_management_system;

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
