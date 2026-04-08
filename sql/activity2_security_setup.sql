-- Activity 2 security + app setup script (MySQL-compatible)
-- Run this in MySQL Workbench after creating your hostel_management schema and tables.

USE hostel_management;

-- 1) Strengthen role consistency (portable check: create index only if missing).
SET @idx_exists := (
    SELECT COUNT(*)
    FROM information_schema.statistics
    WHERE table_schema = DATABASE()
      AND table_name = 'roles'
      AND index_name = 'uq_roles_role_name'
);
SET @sql := IF(
    @idx_exists = 0,
    'CREATE UNIQUE INDEX uq_roles_role_name ON roles(role_name)',
    'SELECT ''Index uq_roles_role_name already exists'' AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2) Add hashed password storage used by the login servlet (portable check).
SET @col_exists := (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'users'
      AND column_name = 'password_hash'
);
SET @sql := IF(
    @col_exists = 0,
    'ALTER TABLE users ADD COLUMN password_hash VARCHAR(64) NULL',
    'SELECT ''Column users.password_hash already exists'' AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Backfill existing rows, then enforce NOT NULL.
UPDATE users
SET password_hash = SHA2(CONCAT(user_id, ''), 256)
WHERE user_id IS NOT NULL
  AND (password_hash IS NULL OR password_hash = '');

ALTER TABLE users
MODIFY COLUMN password_hash VARCHAR(64) NOT NULL;

-- 3) Seed roles for app-level access control.
INSERT INTO roles(role_id, role_name) VALUES
(1, 'ADMIN'),
(2, 'CUSTODIAN'),
(3, 'STUDENT')
ON DUPLICATE KEY UPDATE role_name = VALUES(role_name);

-- 4) Seed one admin and one custodian account.
-- Passwords are hashed via SHA2(plaintext, 256).
INSERT INTO users(user_id, name, date_of_birth, gender, phone, role_id, password_hash) VALUES
('ADM001', 'Hostel Admin', '1990-01-01', 'M', '0700000000', 1, SHA2('admin123', 256)),
('CUS001', 'Hostel Custodian', '1991-01-01', 'F', '0711111111', 2, SHA2('cust123', 256))
ON DUPLICATE KEY UPDATE
name = VALUES(name),
role_id = VALUES(role_id),
password_hash = VALUES(password_hash);

-- 5) Database users and permissions (security evidence for Activity 2).
CREATE USER IF NOT EXISTS 'hostel_admin_app'@'localhost' IDENTIFIED BY 'Admin#123';
CREATE USER IF NOT EXISTS 'hostel_readonly_app'@'localhost' IDENTIFIED BY 'Read#123';

GRANT SELECT, INSERT, UPDATE, DELETE ON hostel_management.* TO 'hostel_admin_app'@'localhost';
GRANT SELECT ON hostel_management.* TO 'hostel_readonly_app'@'localhost';

FLUSH PRIVILEGES;
