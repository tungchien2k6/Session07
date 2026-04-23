CREATE TABLE patients (
    patient_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    city VARCHAR(50),
    symptoms TEXT[]
);

CREATE TABLE doctors (
    doctor_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    department VARCHAR(50)
);

CREATE TABLE appointments (
    appointment_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    doctor_id INT REFERENCES doctors(doctor_id),
    appointment_date DATE,
    diagnosis VARCHAR(200),
    fee NUMERIC(10,2)
);

-- 2. DỮ LIỆU MẪU

-- Patients (5)
INSERT INTO patients (full_name, phone, city, symptoms) VALUES
('Nguyen Van A', '0901111111', 'Hanoi', ARRAY['fever','cough']),
('Tran Thi B', '0902222222', 'HCM', ARRAY['headache']),
('Le Van C', '0903333333', 'Danang', ARRAY['fever','fatigue']),
('Pham Thi D', '0904444444', 'Hanoi', ARRAY['cough']),
('Hoang Van E', '0905555555', 'Haiphong', ARRAY['stomachache']);

-- Doctors (5)
INSERT INTO doctors (full_name, department) VALUES
('Dr. An', 'General'),
('Dr. Binh', 'Cardiology'),
('Dr. Cuong', 'Neurology'),
('Dr. Dung', 'Pediatrics'),
('Dr. Em', 'Orthopedics');

-- Appointments (10)
INSERT INTO appointments (patient_id, doctor_id, appointment_date, diagnosis, fee) VALUES
(1,1,'2024-01-01','Flu',200),
(2,2,'2024-01-02','Migraine',300),
(3,3,'2024-01-03','Fatigue',150),
(4,1,'2024-01-04','Cold',100),
(5,4,'2024-01-05','Stomach pain',250),
(1,2,'2024-01-06','Checkup',400),
(2,3,'2024-01-07','Headache',200),
(3,4,'2024-01-08','Fever',180),
(4,5,'2024-01-09','Bone pain',350),
(5,1,'2024-01-10','General check',220);

-- 3. TRUY VẤN TRƯỚC INDEX

EXPLAIN ANALYZE
SELECT * FROM patients WHERE phone = '0901111111';

EXPLAIN ANALYZE
SELECT * FROM patients WHERE city = 'Hanoi';

EXPLAIN ANALYZE
SELECT * FROM patients WHERE 'fever' = ANY(symptoms);

EXPLAIN ANALYZE
SELECT * FROM appointments WHERE fee BETWEEN 150 AND 300;

-- 4. TẠO INDEX

-- B-tree (phone)
CREATE INDEX idx_patients_phone ON patients(phone);

-- Hash (city)
CREATE INDEX idx_patients_city_hash ON patients USING HASH(city);

-- GIN (symptoms array)
CREATE INDEX idx_patients_symptoms_gin ON patients USING GIN(symptoms);

-- GiST (fee)
CREATE INDEX idx_appointments_fee_gist ON appointments USING GiST(fee);

-- 5. TRUY VẤN SAU INDEX

EXPLAIN ANALYZE
SELECT * FROM patients WHERE phone = '0901111111';

EXPLAIN ANALYZE
SELECT * FROM patients WHERE city = 'Hanoi';

EXPLAIN ANALYZE
SELECT * FROM patients WHERE 'fever' = ANY(symptoms);

EXPLAIN ANALYZE
SELECT * FROM appointments WHERE fee BETWEEN 150 AND 300;

-- 6. CLUSTER INDEX

CREATE INDEX idx_appointments_date ON appointments(appointment_date);
CLUSTER appointments USING idx_appointments_date;

-- 7. VIEW PHÂN TÍCH

-- Top 3 bệnh nhân có tổng phí cao nhất
CREATE OR REPLACE VIEW top_patients_fee AS
SELECT p.patient_id, p.full_name,
       SUM(a.fee) AS total_fee
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.full_name
ORDER BY total_fee DESC
LIMIT 3;

-- Tổng số lượt khám theo bác sĩ
CREATE OR REPLACE VIEW doctor_appointments AS
SELECT d.doctor_id, d.full_name,
       COUNT(a.appointment_id) AS total_visits
FROM doctors d
JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.full_name;

-- 8. VIEW CÓ THỂ UPDATE

CREATE OR REPLACE VIEW v_patient_city AS
SELECT patient_id, full_name, city
FROM patients
WITH CHECK OPTION;

-- Update qua view
UPDATE v_patient_city
SET city = 'Hue'
WHERE patient_id = 1;

-- Kiểm tra lại bảng gốc
SELECT * FROM patients WHERE patient_id = 1;