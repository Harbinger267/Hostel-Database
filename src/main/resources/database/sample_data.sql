-- Sample data for testing the mini web app
-- Run this after schema.sql

USE hostel_management;

-- Seed roles
INSERT INTO Roles (role_id, role_name) VALUES
(1, 'ADMIN'),
(2, 'CUSTODIAN'),
(3, 'STUDENT')
ON DUPLICATE KEY UPDATE role_name = VALUES(role_name);

-- Seed admin + custodian users for login
-- Login credentials:
-- user_id=1 password=admin123
-- user_id=2 password=cust123
INSERT INTO Users (user_id, name, date_of_birth, gender, phone, role_id, password_hash) VALUES
(1, 'Hostel Admin', '1990-01-01', 'M', '0700000000', 1, SHA2('admin123', 256)),
(2, 'Hostel Custodian', '1991-01-01', 'F', '0711111111', 2, SHA2('cust123', 256))
ON DUPLICATE KEY UPDATE
name = VALUES(name),
role_id = VALUES(role_id),
password_hash = VALUES(password_hash);

-- Seed one student record
INSERT INTO Users (user_id, name, date_of_birth, gender, phone, role_id, password_hash) VALUES
(3, 'Test Student', '2004-05-12', 'M', '0722222222', 3, SHA2('student123', 256))
ON DUPLICATE KEY UPDATE
name = VALUES(name),
role_id = VALUES(role_id),
password_hash = VALUES(password_hash);

INSERT INTO Students (reg_no, user_id, course) VALUES
('S13/00001/26', 3, 'BSc Computer Science')
ON DUPLICATE KEY UPDATE
user_id = VALUES(user_id),
course = VALUES(course);

-- Seed hostel hierarchy
INSERT INTO Hostels (hostel_id, hall_name, gender) VALUES
(1, 'Main Hostel', 'M')
ON DUPLICATE KEY UPDATE
hall_name = VALUES(hall_name),
gender = VALUES(gender);

INSERT INTO Blocks (block_id, hostel_id, block_name) VALUES
(1, 1, 'A')
ON DUPLICATE KEY UPDATE
hostel_id = VALUES(hostel_id),
block_name = VALUES(block_name);

INSERT INTO Rooms (room_id, block_id, room_number, price, capacity) VALUES
(1, 1, '101', 4500.00, 2)
ON DUPLICATE KEY UPDATE
block_id = VALUES(block_id),
room_number = VALUES(room_number),
price = VALUES(price),
capacity = VALUES(capacity);

INSERT INTO Beds (bed_id, room_id, bed_number, status) VALUES
(1, 1, 1, 'AVAILABLE')
ON DUPLICATE KEY UPDATE
room_id = VALUES(room_id),
bed_number = VALUES(bed_number),
status = VALUES(status);

-- Optional sample booking + payment
INSERT INTO Bookings (booking_id, reg_no, bed_id, booking_date, semester, academic_year, check_in_date, check_out_date, status) VALUES
(1, 'S13/00001/26', 1, CURDATE(), 'Semester 1', '2026/2027', CURDATE(), DATE_ADD(CURDATE(), INTERVAL 120 DAY), 'PENDING')
ON DUPLICATE KEY UPDATE
status = VALUES(status),
check_out_date = VALUES(check_out_date);

INSERT INTO Payments (payment_id, booking_id, amount, payment_date, payment_method, payment_status) VALUES
(1, 1, 1000.00, CURDATE(), 'MOBILE_MONEY', 'PARTIAL')
ON DUPLICATE KEY UPDATE
amount = VALUES(amount),
payment_date = VALUES(payment_date),
payment_method = VALUES(payment_method),
payment_status = VALUES(payment_status);

