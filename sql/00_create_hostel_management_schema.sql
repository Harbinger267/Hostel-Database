-- Fresh schema from Activity 1 ER model
-- Safe to re-run (uses IF NOT EXISTS and UPSERT patterns)

CREATE DATABASE IF NOT EXISTS hostel_management;
USE hostel_management;

CREATE TABLE IF NOT EXISTS roles (
    role_id INT PRIMARY KEY,
    role_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS users (
    user_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(10) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    role_id INT NOT NULL,
    password_hash VARCHAR(64) NOT NULL,
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

CREATE TABLE IF NOT EXISTS students (
    reg_no VARCHAR(20) PRIMARY KEY,
    user_id VARCHAR(20) NOT NULL UNIQUE,
    course VARCHAR(100) NOT NULL,
    CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS staff (
    emp_id VARCHAR(20) PRIMARY KEY,
    user_id VARCHAR(20) NOT NULL UNIQUE,
    position VARCHAR(100) NOT NULL,
    CONSTRAINT fk_staff_user FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS hostels (
    hostel_id INT AUTO_INCREMENT PRIMARY KEY,
    hall_name VARCHAR(100) NOT NULL,
    gender VARCHAR(10) NOT NULL
);

CREATE TABLE IF NOT EXISTS blocks (
    block_id INT AUTO_INCREMENT PRIMARY KEY,
    hostel_id INT NOT NULL,
    block_name VARCHAR(50) NOT NULL,
    CONSTRAINT uq_blocks UNIQUE (hostel_id, block_name),
    CONSTRAINT fk_blocks_hostel FOREIGN KEY (hostel_id) REFERENCES hostels(hostel_id)
);

CREATE TABLE IF NOT EXISTS rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    block_id INT NOT NULL,
    room_number VARCHAR(20) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    capacity INT NOT NULL,
    CONSTRAINT uq_rooms UNIQUE (block_id, room_number),
    CONSTRAINT fk_rooms_block FOREIGN KEY (block_id) REFERENCES blocks(block_id)
);

CREATE TABLE IF NOT EXISTS beds (
    bed_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    bed_number VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT uq_beds UNIQUE (room_id, bed_number),
    CONSTRAINT fk_beds_room FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

CREATE TABLE IF NOT EXISTS bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    reg_no VARCHAR(20) NOT NULL,
    bed_id INT NOT NULL,
    booking_date DATE NOT NULL,
    semester VARCHAR(20) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT fk_bookings_student FOREIGN KEY (reg_no) REFERENCES students(reg_no),
    CONSTRAINT fk_bookings_bed FOREIGN KEY (bed_id) REFERENCES beds(bed_id)
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

-- Seed roles and admin/custodian logins used by the app
INSERT INTO roles(role_id, role_name) VALUES
(1, 'ADMIN'),
(2, 'CUSTODIAN'),
(3, 'STUDENT')
ON DUPLICATE KEY UPDATE role_name = VALUES(role_name);

INSERT INTO users(user_id, name, date_of_birth, gender, phone, role_id, password_hash) VALUES
('ADM001', 'Hostel Admin', '1990-01-01', 'M', '0700000000', 1, SHA2('admin123', 256)),
('CUS001', 'Hostel Custodian', '1991-01-01', 'F', '0711111111', 2, SHA2('cust123', 256))
ON DUPLICATE KEY UPDATE
name = VALUES(name),
role_id = VALUES(role_id),
password_hash = VALUES(password_hash);

-- Minimal seed data so Add Booking can work immediately
INSERT INTO hostels(hostel_id, hall_name, gender) VALUES
(1, 'Main Hostel', 'M')
ON DUPLICATE KEY UPDATE hall_name = VALUES(hall_name), gender = VALUES(gender);

INSERT INTO blocks(block_id, hostel_id, block_name) VALUES
(1, 1, 'A')
ON DUPLICATE KEY UPDATE hostel_id = VALUES(hostel_id), block_name = VALUES(block_name);

INSERT INTO rooms(room_id, block_id, room_number, price, capacity) VALUES
(1, 1, '101', 4500.00, 2)
ON DUPLICATE KEY UPDATE block_id = VALUES(block_id), room_number = VALUES(room_number), price = VALUES(price), capacity = VALUES(capacity);

INSERT INTO beds(bed_id, room_id, bed_number, status) VALUES
(1, 1, 'B1', 'AVAILABLE')
ON DUPLICATE KEY UPDATE room_id = VALUES(room_id), bed_number = VALUES(bed_number), status = VALUES(status);

