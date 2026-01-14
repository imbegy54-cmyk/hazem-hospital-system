-- ============================================
-- Clinical Management System - Database
-- English Version (No Arabic encoding issues)
-- ============================================

-- Step 1: Create or drop existing database
DROP DATABASE IF EXISTS clinic_management;
CREATE DATABASE clinic_management;
USE clinic_management;

-- ============================================
-- 1. Users Table
-- ============================================
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    user_type ENUM('admin', 'doctor', 'receptionist', 'patient') NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender ENUM('male', 'female', 'other'),
    address TEXT,
    profile_image VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_type (user_type),
    INDEX idx_email (email)
);

-- ============================================
-- 2. Clinics Table
-- ============================================
CREATE TABLE clinics (
    clinic_id INT PRIMARY KEY AUTO_INCREMENT,
    clinic_name VARCHAR(100) NOT NULL,
    clinic_code VARCHAR(20) UNIQUE NOT NULL,
    address TEXT NOT NULL,
    city VARCHAR(50),
    phone VARCHAR(20),
    email VARCHAR(100),
    manager_id INT,
    opening_time TIME,
    closing_time TIME,
    consultation_fee DECIMAL(10, 2) DEFAULT 0.00,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (manager_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- ============================================
-- 3. Doctors Table
-- ============================================
CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE NOT NULL,
    clinic_id INT NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    license_number VARCHAR(50) UNIQUE NOT NULL,
    qualifications TEXT,
    experience_years INT,
    consultation_fee DECIMAL(10, 2),
    available_from TIME DEFAULT '09:00:00',
    available_to TIME DEFAULT '17:00:00',
    max_patients_per_day INT DEFAULT 20,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (clinic_id) REFERENCES clinics(clinic_id) ON DELETE CASCADE,
    INDEX idx_specialization (specialization)
);

-- ============================================
-- 4. Patients Table
-- ============================================
CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE NOT NULL,
    national_id VARCHAR(20) UNIQUE,
    emergency_contact VARCHAR(20),
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'),
    allergies TEXT,
    chronic_diseases TEXT,
    insurance_provider VARCHAR(100),
    insurance_number VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_national_id (national_id)
);

-- ============================================
-- 5. Appointments Table
-- ============================================
CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    clinic_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    end_time TIME,
    status ENUM('scheduled', 'confirmed', 'completed', 'cancelled', 'no_show') DEFAULT 'scheduled',
    appointment_type ENUM('consultation', 'follow_up', 'emergency', 'checkup') DEFAULT 'consultation',
    symptoms TEXT,
    diagnosis TEXT,
    prescription TEXT,
    notes TEXT,
    fee DECIMAL(10, 2),
    paid_amount DECIMAL(10, 2) DEFAULT 0.00,
    payment_status ENUM('pending', 'partial', 'paid', 'refunded') DEFAULT 'pending',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
    FOREIGN KEY (clinic_id) REFERENCES clinics(clinic_id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL,
    UNIQUE KEY unique_appointment (doctor_id, appointment_date, appointment_time),
    INDEX idx_appointment_date (appointment_date),
    INDEX idx_status (status)
);

-- ============================================
-- 6. Invoices Table
-- ============================================
CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    appointment_id INT UNIQUE NOT NULL,
    patient_id INT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    tax_amount DECIMAL(10, 2) DEFAULT 0.00,
    discount_amount DECIMAL(10, 2) DEFAULT 0.00,
    final_amount DECIMAL(10, 2) NOT NULL,
    payment_method ENUM('cash', 'credit_card', 'insurance', 'online') DEFAULT 'cash',
    payment_date TIMESTAMP NULL,
    status ENUM('pending', 'paid', 'cancelled') DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_payment_date (payment_date)
);

-- ============================================
-- 7. Inventory Table
-- ============================================
CREATE TABLE inventory (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    clinic_id INT NOT NULL,
    item_name VARCHAR(100) NOT NULL,
    item_type ENUM('medicine', 'supply', 'equipment') NOT NULL,
    category VARCHAR(50),
    description TEXT,
    unit_price DECIMAL(10, 2) NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    min_quantity INT DEFAULT 10,
    supplier VARCHAR(100),
    batch_number VARCHAR(50),
    expiry_date DATE,
    location VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (clinic_id) REFERENCES clinics(clinic_id) ON DELETE CASCADE,
    INDEX idx_item_type (item_type),
    INDEX idx_expiry_date (expiry_date)
);

-- ============================================
-- 8. Medical Records Table
-- ============================================
CREATE TABLE medical_records (
    record_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    doctor_id INT,
    clinic_id INT NOT NULL,
    record_date DATE NOT NULL,
    record_type ENUM('consultation', 'lab_test', 'xray', 'prescription', 'vaccination', 'other') DEFAULT 'consultation',
    diagnosis TEXT,
    treatment TEXT,
    prescription_details TEXT,
    vital_signs JSON,
    lab_results TEXT,
    notes TEXT,
    follow_up_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL,
    FOREIGN KEY (clinic_id) REFERENCES clinics(clinic_id) ON DELETE CASCADE,
    INDEX idx_patient_date (patient_id, record_date)
);

-- ============================================
-- 9. Lab Tests Table
-- ============================================
CREATE TABLE lab_tests (
    test_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    doctor_id INT,
    clinic_id INT NOT NULL,
    test_name VARCHAR(100) NOT NULL,
    test_type VARCHAR(50),
    sample_type VARCHAR(50),
    requested_date DATE NOT NULL,
    completed_date DATE,
    results TEXT,
    status ENUM('pending', 'in_progress', 'completed', 'cancelled') DEFAULT 'pending',
    technician_notes TEXT,
    doctor_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL,
    FOREIGN KEY (clinic_id) REFERENCES clinics(clinic_id) ON DELETE CASCADE
);

-- ============================================
-- 10. Sample Data (English)
-- ============================================

-- Insert default admin user
INSERT INTO users (username, password_hash, email, user_type, full_name, is_active) VALUES
('admin', '$2b$10$YourHashedPasswordHere', 'admin@clinic.com', 'admin', 'System Administrator', TRUE);

SET @admin_id = LAST_INSERT_ID();

-- Insert a clinic
INSERT INTO clinics (clinic_name, clinic_code, address, city, phone, email, manager_id) VALUES
('Main Medical Center', 'CLINIC001', '123 Medical Street, Downtown', 'Riyadh', '+966112345678', 'info@mainclinic.com', @admin_id);

SET @clinic_id = LAST_INSERT_ID();

-- Insert doctors
INSERT INTO users (username, password_hash, email, phone, user_type, full_name, gender) VALUES
('dr_smith', '$2b$10$hash1', 'dr.smith@clinic.com', '+966501234567', 'doctor', 'Dr. John Smith', 'male'),
('dr_jones', '$2b$10$hash2', 'dr.jones@clinic.com', '+966502345678', 'doctor', 'Dr. Sarah Jones', 'female'),
('dr_williams', '$2b$10$hash3', 'dr.williams@clinic.com', '+966503456789', 'doctor', 'Dr. David Williams', 'male');

INSERT INTO doctors (user_id, clinic_id, specialization, license_number, experience_years, consultation_fee) VALUES
(2, @clinic_id, 'Family Medicine', 'MED001234', 15, 150.00),
(3, @clinic_id, 'Pediatrics', 'MED001235', 10, 200.00),
(4, @clinic_id, 'Orthopedics', 'MED001236', 20, 300.00);

-- Insert patients
INSERT INTO users (username, password_hash, email, phone, user_type, full_name, gender) VALUES
('patient01', '$2b$10$hash4', 'patient01@email.com', '+966504567890', 'patient', 'Robert Johnson', 'male'),
('patient02', '$2b$10$hash5', 'patient02@email.com', '+966505678901', 'patient', 'Maria Garcia', 'female'),
('patient03', '$2b$10$hash6', 'patient03@email.com', '+966506789012', 'patient', 'James Wilson', 'male');

INSERT INTO patients (user_id, national_id, emergency_contact, blood_type, allergies) VALUES
(5, '1112223334', '+966511111111', 'A+', 'Penicillin'),
(6, '2223334445', '+966522222222', 'B-', 'None'),
(7, '3334445556', '+966533333333', 'O+', 'Peanuts');

-- Insert receptionist
INSERT INTO users (username, password_hash, email, phone, user_type, full_name) VALUES
('reception01', '$2b$10$hash7', 'reception@clinic.com', '+966507890123', 'receptionist', 'Emma Davis');

-- Insert sample appointments
INSERT INTO appointments (patient_id, doctor_id, clinic_id, appointment_date, appointment_time, status, symptoms, fee) VALUES
(1, 1, @clinic_id, CURDATE(), '10:00:00', 'scheduled', 'Headache and fever', 150.00),
(2, 2, @clinic_id, CURDATE(), '11:00:00', 'confirmed', 'Persistent cough', 200.00),
(3, 3, @clinic_id, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:30:00', 'scheduled', 'Back pain', 300.00);

-- Insert inventory items
INSERT INTO inventory (clinic_id, item_name, item_type, category, unit_price, quantity, min_quantity, expiry_date) VALUES
(@clinic_id, 'Paracetamol 500mg', 'medicine', 'Painkillers', 25.00, 100, 20, '2026-12-31'),
(@clinic_id, 'Amoxicillin 500mg', 'medicine', 'Antibiotics', 45.00, 50, 15, '2026-10-31'),
(@clinic_id, 'Medical Gloves', 'supply', 'Supplies', 5.00, 200, 50, '2027-05-31'),
(@clinic_id, 'Syringe 5ml', 'supply', 'Supplies', 3.00, 300, 100, '2027-06-30');

-- ============================================
-- 11. Verification Queries
-- ============================================

-- Show all tables
SHOW TABLES;

-- Count records
SELECT 
    'Users' AS table_name,
    COUNT(*) AS record_count
FROM users
UNION ALL
SELECT 'Doctors', COUNT(*) FROM doctors
UNION ALL
SELECT 'Patients', COUNT(*) FROM patients
UNION ALL
SELECT 'Appointments', COUNT(*) FROM appointments
UNION ALL
SELECT 'Clinics', COUNT(*) FROM clinics
UNION ALL
SELECT 'Inventory Items', COUNT(*) FROM inventory;

-- View sample data
SELECT 
    u.user_id,
    u.username,
    u.full_name,
    u.user_type,
    u.email,
    u.phone
FROM users u
ORDER BY u.user_type, u.full_name;

-- View doctors with details
SELECT 
    d.doctor_id,
    u.full_name AS doctor_name,
    d.specialization,
    d.license_number,
    d.consultation_fee,
    CASE d.is_available 
        WHEN 1 THEN 'Available'
        ELSE 'Not Available'
    END AS availability
FROM doctors d
JOIN users u ON d.user_id = u.user_id;

-- View today's appointments
SELECT 
    a.appointment_id,
    p.patient_id,
    pu.full_name AS patient_name,
    d.doctor_id,
    du.full_name AS doctor_name,
    a.appointment_date,
    a.appointment_time,
    a.status,
    a.symptoms,
    a.fee
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN users pu ON p.user_id = pu.user_id
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN users du ON d.user_id = du.user_id
WHERE a.appointment_date = CURDATE()
ORDER BY a.appointment_time;

-- Check low stock items
SELECT 
    item_name,
    quantity,
    min_quantity,
    unit_price,
    expiry_date,
    CASE 
        WHEN quantity <= min_quantity THEN 'LOW STOCK'
        ELSE 'OK'
    END AS stock_status
FROM inventory
WHERE is_active = TRUE
ORDER BY quantity ASC;