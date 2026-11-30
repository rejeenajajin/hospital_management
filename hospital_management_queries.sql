USE hospital_management;

create table patients (
      patient_id int auto_increment primary key,
      first_name varchar(50)not null,
      last_name varchar(50)not null,
      date_of_birth date,
      gender varchar(10),
      phone varchar(15),
      address varchar(255)
);

create table doctors (
    doctor_id int auto_increment primary key,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    specialization varchar(100),
    phone varchar(15)
);

create table appointments (
		appointment_id int auto_increment primary key,
        patient_id int not null,
        doctor_id int not null,
        appointment_date Date not null,
        appointment_time time not null,
        reason varchar(1000),
        status varchar(20) default 'Scheduled',
        
        foreign key(patient_id)
			references patients(patient_id),
		foreign key(doctor_id)
			references doctors(doctor_id)
);

show tables;

USE hospital_management;

SHOW CREATE TABLE appointments;

SELECT
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'hospital_management'
  AND TABLE_NAME = 'appointments'
  AND REFERENCED_TABLE_NAME IS NOT NULL;
  
  USE hospital_management;

SELECT * FROM patients;
SELECT * FROM doctors;
SELECT * FROM appointments;

USE hospital_management;

INSERT INTO patients
(first_name, last_name, date_of_birth, gender, phone, address)
VALUES
('Arun', 'Kumar', '1998-05-12', 'Male', '9876543210', 'Kochi'),
('Anjali', 'Menon', '2000-08-20', 'Female', '9876543211', 'Trivandrum'),
('Rahul', 'Das', '1995-02-15', 'Male', '9876543212', 'Kollam'),
('Meera', 'Nair', '2002-11-10', 'Female', '9876543213', 'Alappuzha'),
('Vishnu', 'Raj', '1990-07-25', 'Male', '9876543214', 'Kottayam');

INSERT INTO doctors
(first_name, last_name, specialization, phone)
VALUES
('Anand', 'Menon', 'Cardiology', '9123456780'),
('Priya', 'Nair', 'Dermatology', '9123456781'),
('Suresh', 'Kumar', 'Neurology', '9123456782'),
('Divya', 'Raj', 'Pediatrics', '9123456783'),
('Manoj', 'Das', 'Orthopedics', '9123456784');

INSERT INTO appointments
(patient_id, doctor_id, appointment_date, appointment_time, reason, status)
VALUES
(1, 1, '2026-11-22', '09:00:00', 'Regular health checkup', 'Scheduled'),
(2, 2, '2026-11-22', '10:00:00', 'Skin consultation', 'Scheduled'),
(3, 3, '2026-11-23', '11:00:00', 'Headache consultation', 'Scheduled'),
(4, 4, '2026-11-23', '12:00:00', 'Child health checkup', 'Scheduled'),
(5, 5, '2026-11-24', '14:00:00', 'Knee pain consultation', 'Scheduled');

SELECT
    appointments.appointment_id,
    patients.first_name AS patient_name,
    doctors.first_name AS doctor_name,
    doctors.specialization,
    appointments.appointment_date,
    appointments.appointment_time,
    appointments.status
FROM appointments
JOIN patients
    ON appointments.patient_id = patients.patient_id
JOIN doctors
    ON appointments.doctor_id = doctors.doctor_id;
    
SELECT
    appointments.appointment_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    doctors.specialization,
    appointments.appointment_date,
    appointments.appointment_time,
    appointments.status
FROM appointments
JOIN patients
    ON appointments.patient_id = patients.patient_id
JOIN doctors
    ON appointments.doctor_id = doctors.doctor_id;
    
SELECT *
FROM appointments
WHERE status = 'Scheduled';

SELECT *
FROM appointments
WHERE doctor_id = 1;

SELECT *
FROM appointments
WHERE appointment_date = '2026-11-22';

INSERT INTO patients
(first_name, last_name, date_of_birth, gender, phone, address)
VALUES
('Nikhil', 'Varma', '1997-03-18', 'Male', '9876543215', 'Thrissur'),
('Sneha', 'Thomas', '1999-06-25', 'Female', '9876543216', 'Kottayam'),
('Adithya', 'Krishnan', '1996-09-14', 'Male', '9876543217', 'Palakkad'),
('Lakshmi', 'Suresh', '2001-04-08', 'Female', '9876543218', 'Kannur'),
('Akhil', 'Mohan', '1994-12-30', 'Male', '9876543219', 'Kozhikode');

SELECT * FROM patients;

SELECT COUNT(*) AS total_patients
FROM patients;

INSERT INTO appointments
(patient_id, doctor_id, appointment_date, appointment_time, reason, status)
VALUES
(6, 1, '2026-11-25', '09:30:00', 'General consultation', 'Scheduled'),
(7, 2, '2026-11-25', '10:30:00', 'Skin checkup', 'Scheduled'),
(8, 3, '2026-11-26', '11:30:00', 'Neurology consultation', 'Scheduled'),
(9, 4, '2026-11-26', '12:30:00', 'Child health consultation', 'Scheduled'),
(10, 5, '2026-11-27', '14:30:00', 'Bone health consultation', 'Scheduled');

SELECT
    patients.patient_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    appointments.appointment_id,
    appointments.appointment_date,
    appointments.appointment_time,
    appointments.status
FROM patients
LEFT JOIN appointments
    ON patients.patient_id = appointments.patient_id
ORDER BY patients.patient_id;

SELECT
    patients.patient_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    doctors.specialization,
    appointments.appointment_date,
    appointments.appointment_time,
    appointments.status
FROM patients
LEFT JOIN appointments
    ON patients.patient_id = appointments.patient_id
LEFT JOIN doctors
    ON appointments.doctor_id = doctors.doctor_id
ORDER BY patients.patient_id;

SELECT
    gender,
    COUNT(*) AS total_patients
FROM patients
GROUP BY gender;

SELECT
    status,
    COUNT(*) AS total_appointments
FROM appointments
GROUP BY status;

SELECT
    doctors.doctor_id,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    COUNT(appointments.appointment_id) AS total_appointments
FROM doctors
LEFT JOIN appointments
    ON doctors.doctor_id = appointments.doctor_id
GROUP BY doctors.doctor_id, doctors.first_name, doctors.last_name;

SELECT
    address,
    COUNT(*) AS total_patients
FROM patients
GROUP BY address;

SELECT
    doctors.doctor_id,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    COUNT(appointments.appointment_id) AS total_appointments
FROM doctors
JOIN appointments
    ON doctors.doctor_id = appointments.doctor_id
GROUP BY doctors.doctor_id, doctors.first_name, doctors.last_name
HAVING COUNT(appointments.appointment_id) > 1;

SELECT *
FROM patients
WHERE patient_id > (
    SELECT AVG(patient_id)
    FROM patients
);

SELECT *
FROM appointments
WHERE MONTH(appointment_date) = 11
AND YEAR(appointment_date) = 2026;


USE hospital_management;

CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

INSERT INTO departments (department_name, description)
VALUES
('Cardiology', 'Heart and cardiovascular care'),
('Dermatology', 'Skin and hair treatment'),
('Neurology', 'Brain and nervous system care'),
('Pediatrics', 'Medical care for children'),
('Orthopedics', 'Bone and joint treatment'),
('General Medicine', 'General health and medical care');

SELECT * FROM departments;

ALTER TABLE doctors
ADD COLUMN department_id INT;

UPDATE doctors
SET department_id = (
    SELECT departments.department_id
    FROM departments
    WHERE departments.department_name = doctors.specialization
)
WHERE EXISTS (
    SELECT departments.department_id
    FROM departments
    WHERE departments.department_name = doctors.specialization
);

SELECT * FROM doctors;

ALTER TABLE doctors
ADD CONSTRAINT fk_doctors_departments
FOREIGN KEY (department_id)
REFERENCES departments(department_id);

SELECT
    CONSTRAINT_NAME,
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'hospital_management'
AND TABLE_NAME = 'doctors'
AND COLUMN_NAME = 'department_id';

SELECT
    doctors.doctor_id,
    doctors.first_name,
    doctors.last_name,
    doctors.specialization,
    departments.department_name
FROM doctors
JOIN departments
    ON doctors.department_id = departments.department_id;
    
USE hospital_management;

CREATE TABLE medical_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    diagnosis VARCHAR(255) NOT NULL,
    treatment TEXT,
    visit_date DATE NOT NULL,
    notes TEXT,

    FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id),

    FOREIGN KEY (doctor_id)
        REFERENCES doctors(doctor_id)
);

INSERT INTO medical_records
(patient_id, doctor_id, diagnosis, treatment, visit_date, notes)
VALUES
(1, 1, 'High Blood Pressure', 'Regular monitoring and medication', '2026-11-22', 'Follow-up recommended'),
(2, 2, 'Skin Allergy', 'Antihistamine medication', '2026-11-22', 'Avoid known allergens'),
(3, 3, 'Migraine', 'Medication and lifestyle changes', '2026-11-23', 'Review if symptoms continue'),
(4, 4, 'Common Cold', 'Rest and supportive treatment', '2026-11-23', 'Maintain hydration'),
(5, 5, 'Knee Pain', 'Physiotherapy and medication', '2026-11-24', 'Follow-up after one week'),
(6, 1, 'Chest Discomfort', 'Cardiac evaluation and monitoring', '2026-11-24', 'Further assessment recommended'),
(7, 2, 'Eczema', 'Skin care and prescribed cream', '2026-11-25', 'Monitor skin condition'),
(8, 3, 'Headache', 'Clinical evaluation and medication', '2026-11-25', 'Follow-up if persistent'),
(9, 4, 'Seasonal Allergy', 'Allergy management', '2026-11-26', 'Avoid identified triggers'),
(10, 5, 'Back Pain', 'Physiotherapy assessment', '2026-11-26', 'Review progress');

SELECT * FROM medical_records;

SELECT
    medical_records.record_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    medical_records.diagnosis,
    medical_records.treatment,
    medical_records.visit_date
FROM medical_records
JOIN patients
    ON medical_records.patient_id = patients.patient_id
JOIN doctors
    ON medical_records.doctor_id = doctors.doctor_id
ORDER BY medical_records.record_id;

SELECT DATABASE();

CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    record_id INT NOT NULL,
    medicine_name VARCHAR(100) NOT NULL,
    dosage VARCHAR(50),
    frequency VARCHAR(100),
    duration VARCHAR(50),
    instructions TEXT,

    FOREIGN KEY (record_id)
        REFERENCES medical_records(record_id)
);

INSERT INTO prescriptions
(record_id, medicine_name, dosage, frequency, duration, instructions)
VALUES
(1, 'Amlodipine', '5 mg', 'Once daily', '30 days', 'As prescribed by doctor'),
(2, 'Cetirizine', '10 mg', 'Once daily', '5 days', 'As prescribed by doctor'),
(3, 'Paracetamol', '500 mg', 'As prescribed', '3 days', 'Follow doctor instructions'),
(4, 'Cough Syrup', '5 ml', 'As prescribed', '5 days', 'Follow doctor instructions'),
(5, 'Pain Relief Gel', 'Apply as directed', 'As prescribed', '7 days', 'External use only'),
(6, 'Aspirin', 'As prescribed', 'As prescribed', 'As directed', 'Follow doctor instructions'),
(7, 'Moisturizing Cream', 'Apply as directed', 'Twice daily', '14 days', 'External use only'),
(8, 'Ibuprofen', 'As prescribed', 'As prescribed', '3 days', 'Follow doctor instructions'),
(9, 'Antihistamine', 'As prescribed', 'Once daily', '5 days', 'Follow doctor instructions'),
(10, 'Pain Relief Medicine', 'As prescribed', 'As prescribed', '5 days', 'Follow doctor instructions');

SELECT * FROM prescriptions;

SELECT
    prescriptions.prescription_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    prescriptions.medicine_name,
    prescriptions.dosage,
    prescriptions.frequency,
    prescriptions.duration,
    prescriptions.instructions
FROM prescriptions
JOIN medical_records
    ON prescriptions.record_id = medical_records.record_id
JOIN patients
    ON medical_records.patient_id = patients.patient_id
JOIN doctors
    ON medical_records.doctor_id = doctors.doctor_id
ORDER BY prescriptions.prescription_id;

USE hospital_management;

CREATE TABLE billing (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    appointment_id INT NOT NULL,
    bill_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(20) DEFAULT 'Pending',
    payment_method VARCHAR(50),

    FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id),

    FOREIGN KEY (appointment_id)
        REFERENCES appointments(appointment_id)
);
SHOW TABLES;

INSERT INTO billing
(patient_id, appointment_id, bill_date, total_amount, payment_status, payment_method)
VALUES
(1, 1, '2026-11-22', 1500.00, 'Paid', 'UPI'),
(2, 2, '2026-11-22', 800.00, 'Pending', NULL),
(3, 3, '2026-11-23', 1200.00, 'Paid', 'Cash'),
(4, 4, '2026-11-23', 600.00, 'Paid', 'Card'),
(5, 5, '2026-11-24', 1000.00, 'Pending', NULL),
(6, 6, '2026-11-24', 1800.00, 'Paid', 'UPI'),
(7, 7, '2026-11-25', 900.00, 'Pending', NULL),
(8, 8, '2026-11-25', 1100.00, 'Paid', 'Cash'),
(9, 9, '2026-11-26', 700.00, 'Paid', 'UPI'),
(10, 10, '2026-11-26', 1300.00, 'Pending', NULL);

SELECT * FROM billing;

SELECT
    billing.bill_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    billing.bill_date,
    billing.total_amount,
    billing.payment_status,
    billing.payment_method
FROM billing
JOIN patients
    ON billing.patient_id = patients.patient_id
JOIN appointments
    ON billing.appointment_id = appointments.appointment_id
JOIN doctors
    ON appointments.doctor_id = doctors.doctor_id
ORDER BY billing.bill_id;

USE hospital_management;

CREATE TABLE admissions (
    admission_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    room_number VARCHAR(20),
    admission_date DATE NOT NULL,
    discharge_date DATE,
    admission_reason VARCHAR(255),
    status VARCHAR(20) DEFAULT 'Admitted',

    FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id),

    FOREIGN KEY (doctor_id)
        REFERENCES doctors(doctor_id)
);

INSERT INTO admissions
(patient_id, doctor_id, room_number, admission_date,
 discharge_date, admission_reason, status)
VALUES
(1, 1, 'R101', '2026-11-10', '2026-11-13', 'Heart condition monitoring', 'Discharged'),
(2, 2, 'R102', '2026-11-12', '2026-11-14', 'Skin allergy observation', 'Discharged'),
(3, 3, 'R103', '2026-11-15', NULL, 'Severe migraine observation', 'Admitted'),
(4, 4, 'R104', '2026-11-16', '2026-11-18', 'Fever and infection monitoring', 'Discharged'),
(5, 5, 'R105', '2026-11-17', NULL, 'Knee treatment', 'Admitted'),
(6, 1, 'R106', '2026-11-18', NULL, 'Cardiac evaluation', 'Admitted'),
(7, 2, 'R107', '2026-11-19', NULL, 'Skin condition observation', 'Admitted'),
(8, 3, 'R108', '2026-11-10', '2026-11-12', 'Neurological evaluation', 'Discharged'),
(9, 4, 'R109', '2026-11-20', NULL, 'Allergy observation', 'Admitted'),
(10, 5, 'R110', '2026-11-11', '2026-11-15', 'Back pain treatment', 'Discharged');

SELECT * FROM admissions;

SELECT
    admissions.admission_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    admissions.room_number,
    admissions.admission_date,
    admissions.discharge_date,
    admissions.admission_reason,
    admissions.status
FROM admissions
JOIN patients
    ON admissions.patient_id = patients.patient_id
JOIN doctors
    ON admissions.doctor_id = doctors.doctor_id
ORDER BY admissions.admission_id;

USE hospital_management;

CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(20) NOT NULL UNIQUE,
    room_type VARCHAR(50),
    floor_number INT,
    room_status VARCHAR(20) DEFAULT 'Available'
);

INSERT INTO rooms
(room_number, room_type, floor_number, room_status)
VALUES
('R101', 'Private', 1, 'Occupied'),
('R102', 'General', 1, 'Occupied'),
('R103', 'ICU', 1, 'Occupied'),
('R104', 'General', 2, 'Occupied'),
('R105', 'Private', 2, 'Occupied'),
('R106', 'ICU', 2, 'Occupied'),
('R107', 'General', 3, 'Occupied'),
('R108', 'Private', 3, 'Occupied'),
('R109', 'General', 3, 'Occupied'),
('R110', 'Private', 4, 'Occupied'),
('R111', 'General', 4, 'Available'),
('R112', 'ICU', 4, 'Available'),
('R113', 'Private', 5, 'Available'),
('R114', 'General', 5, 'Available'),
('R115', 'Private', 5, 'Available');

SELECT * FROM rooms;

USE hospital_management;

ALTER TABLE admissions
ADD CONSTRAINT fk_admissions_rooms
FOREIGN KEY (room_number)
REFERENCES rooms(room_number);

SELECT
    admissions.admission_id,
    admissions.room_number,
    admissions.status AS admission_status,
    rooms.room_status
FROM admissions
JOIN rooms
    ON admissions.room_number = rooms.room_number
ORDER BY admissions.admission_id;

UPDATE rooms
JOIN admissions
    ON rooms.room_number = admissions.room_number
SET rooms.room_status =
    CASE
        WHEN admissions.status = 'Admitted' THEN 'Occupied'
        WHEN admissions.status = 'Discharged' THEN 'Available'
    END;
    
SELECT
    admissions.admission_id,
    admissions.room_number,
    admissions.status AS admission_status,
    rooms.room_status
FROM admissions
JOIN rooms
    ON admissions.room_number = rooms.room_number
ORDER BY admissions.admission_id;

USE hospital_management;

CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    role VARCHAR(100) NOT NULL,
    department_id INT,
    phone VARCHAR(15),
    email VARCHAR(100),
    FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
);

INSERT INTO staff
(first_name, last_name, role, department_id, phone, email)
VALUES
('Arun', 'Thomas', 'Nurse', 1, '9012345670', 'arun.thomas@hospital.com'),
('Meera', 'Joseph', 'Receptionist', 6, '9012345671', 'meera.joseph@hospital.com'),
('Rahul', 'Nair', 'Lab Technician', 3, '9012345672', 'rahul.nair@hospital.com'),
('Anjali', 'Das', 'Nurse', 2, '9012345673', 'anjali.das@hospital.com'),
('Vishnu', 'Kumar', 'Pharmacist', 6, '9012345674', 'vishnu.kumar@hospital.com'),
('Sneha', 'Raj', 'Nurse', 4, '9012345675', 'sneha.raj@hospital.com'),
('Nikhil', 'Menon', 'Lab Technician', 5, '9012345676', 'nikhil.menon@hospital.com'),
('Divya', 'Mohan', 'Receptionist', 6, '9012345677', 'divya.mohan@hospital.com'),
('Akhil', 'Varma', 'Nurse', 1, '9012345678', 'akhil.varma@hospital.com'),
('Lakshmi', 'Suresh', 'Pharmacist', 2, '9012345679', 'lakshmi.suresh@hospital.com');

SELECT * FROM staff;

SELECT
    staff.staff_id,
    CONCAT(staff.first_name, ' ', staff.last_name) AS staff_name,
    staff.role,
    departments.department_name,
    staff.phone,
    staff.email
FROM staff
LEFT JOIN departments
    ON staff.department_id = departments.department_id
ORDER BY staff.staff_id;

USE hospital_management;

SHOW TABLES;

SELECT 'Patients' AS table_name, COUNT(*) AS total_records FROM patients
UNION ALL
SELECT 'Doctors', COUNT(*) FROM doctors
UNION ALL
SELECT 'Departments', COUNT(*) FROM departments
UNION ALL
SELECT 'Appointments', COUNT(*) FROM appointments
UNION ALL
SELECT 'Medical Records', COUNT(*) FROM medical_records
UNION ALL
SELECT 'Prescriptions', COUNT(*) FROM prescriptions
UNION ALL
SELECT 'Billing', COUNT(*) FROM billing
UNION ALL
SELECT 'Admissions', COUNT(*) FROM admissions
UNION ALL
SELECT 'Rooms', COUNT(*) FROM rooms
UNION ALL
SELECT 'Staff', COUNT(*) FROM staff;

USE hospital_management;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'hospital_management'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;

SELECT
    appointments.appointment_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    doctors.specialization,
    departments.department_name,
    appointments.appointment_date,
    appointments.appointment_time,
    appointments.status
FROM appointments
JOIN patients
    ON appointments.patient_id = patients.patient_id
JOIN doctors
    ON appointments.doctor_id = doctors.doctor_id
JOIN departments
    ON doctors.department_id = departments.department_id
ORDER BY appointments.appointment_date;

SELECT
    medical_records.record_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    medical_records.diagnosis,
    medical_records.treatment,
    medical_records.visit_date,
    prescriptions.medicine_name,
    prescriptions.dosage,
    prescriptions.duration
FROM medical_records
JOIN patients
    ON medical_records.patient_id = patients.patient_id
JOIN doctors
    ON medical_records.doctor_id = doctors.doctor_id
LEFT JOIN prescriptions
    ON medical_records.record_id = prescriptions.record_id
ORDER BY medical_records.visit_date;

SELECT
    billing.bill_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    billing.bill_date,
    billing.total_amount,
    billing.payment_status,
    billing.payment_method,
    appointments.appointment_date
FROM billing
JOIN patients
    ON billing.patient_id = patients.patient_id
JOIN appointments
    ON billing.appointment_id = appointments.appointment_id
ORDER BY billing.bill_date;

SELECT
    admissions.admission_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    admissions.room_number,
    rooms.room_type,
    admissions.admission_date,
    admissions.discharge_date,
    admissions.admission_reason,
    admissions.status
FROM admissions
JOIN patients
    ON admissions.patient_id = patients.patient_id
JOIN doctors
    ON admissions.doctor_id = doctors.doctor_id
JOIN rooms
    ON admissions.room_number = rooms.room_number
ORDER BY admissions.admission_date;

SELECT
    departments.department_id,
    departments.department_name,
    COUNT(staff.staff_id) AS total_staff
FROM departments
LEFT JOIN staff
    ON departments.department_id = staff.department_id
GROUP BY
    departments.department_id,
    departments.department_name
ORDER BY total_staff DESC;

SELECT
    doctors.doctor_id,
    CONCAT(doctors.first_name, ' ', doctors.last_name) AS doctor_name,
    doctors.specialization,
    COUNT(appointments.appointment_id) AS total_appointments
FROM doctors
LEFT JOIN appointments
    ON doctors.doctor_id = appointments.doctor_id
GROUP BY
    doctors.doctor_id,
    doctors.first_name,
    doctors.last_name,
    doctors.specialization
ORDER BY total_appointments DESC;

SELECT
    patients.patient_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    COUNT(billing.bill_id) AS total_bills,
    SUM(billing.total_amount) AS total_billed_amount
FROM patients
LEFT JOIN billing
    ON patients.patient_id = billing.patient_id
GROUP BY
    patients.patient_id,
    patients.first_name,
    patients.last_name
ORDER BY total_billed_amount DESC;

SELECT
    patients.patient_id,
    CONCAT(patients.first_name, ' ', patients.last_name) AS patient_name,
    COUNT(billing.bill_id) AS total_bills,
    SUM(billing.total_amount) AS total_billed_amount
FROM patients
LEFT JOIN billing
    ON patients.patient_id = billing.patient_id
GROUP BY
    patients.patient_id,
    patients.first_name,
    patients.last_name
ORDER BY total_billed_amount DESC;

SELECT
    departments.department_name,
    COUNT(billing.bill_id) AS total_bills,
    SUM(billing.total_amount) AS total_revenue
FROM billing
JOIN appointments
    ON billing.appointment_id = appointments.appointment_id
JOIN doctors
    ON appointments.doctor_id = doctors.doctor_id
JOIN departments
    ON doctors.department_id = departments.department_id
GROUP BY departments.department_id, departments.department_name
ORDER BY total_revenue DESC;

SELECT
    prescriptions.medicine_name,
    COUNT(prescriptions.prescription_id) AS prescription_count
FROM prescriptions
GROUP BY prescriptions.medicine_name
ORDER BY prescription_count DESC;

SELECT
    rooms.room_status,
    COUNT(rooms.room_id) AS total_rooms
FROM rooms
GROUP BY rooms.room_status;

use hospital_management;

describe doctors;

USE hospital_management;

SELECT
    (SELECT COUNT(*)
     FROM appointments
     WHERE doctor_id = 1) AS appointments_count,

    (SELECT COUNT(*)
     FROM medical_records
     WHERE doctor_id = 1) AS medical_records_count;
     
SELECT
    doctor_id,
    first_name,
    last_name
FROM doctors;

SELECT
    (SELECT COUNT(*) FROM appointments
     WHERE doctor_id = 2) AS appointments_count,

    (SELECT COUNT(*) FROM medical_records
     WHERE doctor_id = 2) AS medical_records_count,

    (SELECT COUNT(*) FROM admissions
     WHERE doctor_id = 2) AS admissions_count;
     
DESCRIBE medical_records;
DESCRIBE prescriptions;

DESCRIBE billing;
DESCRIBE admissions;
DESCRIBE rooms;