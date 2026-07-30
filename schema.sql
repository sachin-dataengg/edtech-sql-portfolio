-- ================================================================
-- SCHEMA — Ed-Tech Platform SQL Portfolio Project
-- Database: project
-- Run this FIRST, before seed_data.sql
-- ================================================================

CREATE DATABASE IF NOT EXISTS project;
USE project;

-- ----------------------------------------------------------------
-- Table: students
-- ----------------------------------------------------------------
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50),
    gender ENUM('Male','Female'),
    date_of_birth DATE,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    city VARCHAR(50)
);

-- ----------------------------------------------------------------
-- Table: teachers
-- ----------------------------------------------------------------
CREATE TABLE teachers (
    teacher_id INT AUTO_INCREMENT PRIMARY KEY,
    teacher_name VARCHAR(100),
    department VARCHAR(50)
);

-- ----------------------------------------------------------------
-- Table: courses
-- ----------------------------------------------------------------
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100),
    duration_months INT,
    teacher_id INT,
    FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id)
);

-- ----------------------------------------------------------------
-- Table: enrollments
-- ----------------------------------------------------------------
CREATE TABLE enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enrollment_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- ----------------------------------------------------------------
-- Table: marks
-- ----------------------------------------------------------------
CREATE TABLE marks (
    mark_id INT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id INT,
    subject VARCHAR(100),
    marks INT,
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);

-- ----------------------------------------------------------------
-- Verify tables created
-- ----------------------------------------------------------------
SHOW TABLES;
