-- Original Hostel schema (aligned to your Activity 1 structure)
-- App extension: users.password_hash for login security in the mini web app.

CREATE DATABASE IF NOT EXISTS hostel_management;
USE hostel_management;

-- --------------------
-- Roles
-- --------------------
CREATE TABLE IF NOT EXISTS Roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL
);

-- --------------------
-- Users
-- --------------------
CREATE TABLE IF NOT EXISTS Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(10),
    phone VARCHAR(20) UNIQUE,
    role_id INT,
    password_hash VARCHAR(64) NOT NULL,
    FOREIGN KEY (role_id) REFERENCES Roles(role_id)
);

-- --------------------
-- Students
-- --------------------
CREATE TABLE IF NOT EXISTS Students (
    reg_no VARCHAR(20) PRIMARY KEY,
    user_id INT UNIQUE,
    course VARCHAR(100),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- --------------------
-- Staff
-- --------------------
CREATE TABLE IF NOT EXISTS Staff (
    emp_id INT PRIMARY KEY,
    user_id INT UNIQUE,
    position VARCHAR(100),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- --------------------
-- Hostels (Halls)
-- --------------------
CREATE TABLE IF NOT EXISTS Hostels (
    hostel_id INT AUTO_INCREMENT PRIMARY KEY,
    hall_name VARCHAR(100) NOT NULL,
    gender VARCHAR(10)
);

-- --------------------
-- Blocks
-- --------------------
CREATE TABLE IF NOT EXISTS Blocks (
    block_id INT AUTO_INCREMENT PRIMARY KEY,
    hostel_id INT,
    block_name VARCHAR(50),
    FOREIGN KEY (hostel_id) REFERENCES Hostels(hostel_id)
);

-- --------------------
-- Rooms
-- --------------------
CREATE TABLE IF NOT EXISTS Rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    block_id INT,
    room_number VARCHAR(10),
    price DECIMAL(10,2),
    capacity INT,
    UNIQUE (block_id, room_number),
    FOREIGN KEY (block_id) REFERENCES Blocks(block_id)
);

-- --------------------
-- Beds
-- --------------------
CREATE TABLE IF NOT EXISTS Beds (
    bed_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT,
    bed_number INT,
    status VARCHAR(50),
    UNIQUE (room_id, bed_number),
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

-- --------------------
-- Bookings
-- --------------------
CREATE TABLE IF NOT EXISTS Bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    reg_no VARCHAR(20),
    bed_id INT,
    booking_date DATE,
    semester VARCHAR(20),
    academic_year VARCHAR(10),
    check_in_date DATE,
    check_out_date DATE,
    status VARCHAR(50),
    FOREIGN KEY (reg_no) REFERENCES Students(reg_no),
    FOREIGN KEY (bed_id) REFERENCES Beds(bed_id)
);

-- --------------------
-- Payments
-- --------------------
CREATE TABLE IF NOT EXISTS Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    payment_method VARCHAR(50),
    payment_status VARCHAR(50),
    FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id)
);

