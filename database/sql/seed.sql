USE synccare_db;

INSERT INTO users (id, full_name, email, password_hash, role, phone, status) VALUES
(1, 'System Administrator', 'admin@synccare.local', '$2y$10$IyoLmNu5Tm5jrX//OeOKLO4tzWUQbFmbk1aQtF6/dJQb/E8W.wmh2', 'admin', '080-000-0001', 'active'),
(2, 'Dr. Sarah Johnson', 'doctor@synccare.local', '$2y$10$3b82.gfUtmt.OI4J8l1u1e13kLGgwbA.omY5XEQWRC0J0bjqJlzDm', 'doctor', '080-000-0002', 'active'),
(3, 'Nurse Emily Carter', 'nurse@synccare.local', '$2y$10$Tjg8kGK5SE4Lbn92xt7HGeb3AzfWAP3oc4TNqhR7uFk5G1l5flL0.', 'nurse', '080-000-0003', 'active'),
(4, 'John Smith', 'patient@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-000-0004', 'active');

INSERT INTO user_profiles (user_id, title, first_name, last_name, gender, birth_date, phone, address, emergency_contact_name, emergency_contact_relation, emergency_contact_phone) VALUES
(1, 'Admin', 'System', 'Administrator', 'other', NULL, '080-000-0001', 'Bangkok, Thailand', NULL, NULL, NULL),
(2, 'Dr.', 'Sarah', 'Johnson', 'female', NULL, '080-000-0002', 'Bangkok, Thailand', NULL, NULL, NULL),
(3, 'Nurse', 'Emily', 'Carter', 'female', NULL, '080-000-0003', 'Bangkok, Thailand', NULL, NULL, NULL),
(4, 'Mr.', 'John', 'Smith', 'male', '1968-04-28', '080-000-0004', 'Bangkok, Thailand', 'Emily Johnson', 'Daughter', '0800000000');

INSERT INTO staff_profiles (user_id, staff_code, staff_type, license_number, specialty, department, ward, position, hospital_name, internal_phone, work_shift, telemedicine_room_url, status) VALUES
(2, 'DOC-001', 'doctor', 'MD-2026-001', 'Cardiology', 'Telemedicine Care', NULL, 'Attending Physician', 'SyncCare Hospital', '2201', NULL, 'https://meet.example.com/dr-sarah', 'active'),
(3, 'NUR-001', 'nurse', 'RN-2026-001', NULL, 'Remote Monitoring', 'Telemedicine Unit', 'Remote Monitoring Nurse', 'SyncCare Hospital', '3301', 'Morning', NULL, 'active');

INSERT INTO patients (id, user_id, patient_code, full_name, gender, birth_date, age, address, caregiver_name, caregiver_phone, doctor_id, nurse_id, risk_level) VALUES
(1, 4, 'PT-2026-00125', 'John Smith', 'male', '1968-04-28', 58, 'Bangkok, Thailand', 'Emily Johnson', '0800000000', 2, 3, 'green');

INSERT INTO devices (id, mac_address, device_name, firmware_version, connection_type, status, battery_level, last_seen) VALUES
(1, 'A4:B1:C2:D3:E4:F5', 'SyncCare Watch', '1.0.0', 'wifi', 'assigned', 87, NOW());

INSERT INTO device_assignments (device_id, patient_id, assigned_by, status) VALUES
(1, 1, 1, 'active');

INSERT INTO settings (setting_key, setting_value) VALUES
('DEVICE_API_KEY', 'synccare-device-key-2026'),
('SYSTEM_NAME', 'SyncCare Watch'),
('POLLING_INTERVAL_SECONDS', '5'),
('AI_HF_API_TOKEN', ''),
('AI_HF_MODEL', 'openai/gpt-oss-120b:fastest'),
('AI_LOCAL_THRESHOLD', '1'),
('GRAPHRAG_API_URL', 'http://localhost:8001');

INSERT INTO telemedicine_sessions (id, patient_id, doctor_id, session_title, session_status, session_url, scheduled_at) VALUES
(1, 1, 2, 'Remote consultation follow-up', 'scheduled', 'telemedicine-room.php?session_id=1', DATE_ADD(NOW(), INTERVAL 1 DAY));

INSERT INTO alerts (patient_id, device_id, alert_type, severity, message, status, created_at) VALUES
(1, 1, 'system', 'green', 'Vitals stable and device connected', 'resolved', DATE_SUB(NOW(), INTERVAL 25 MINUTE)),
(1, 1, 'battery', 'yellow', 'Battery reminder: charge device after monitoring session', 'open', DATE_SUB(NOW(), INTERVAL 12 MINUTE));

INSERT INTO vital_signs (device_id, patient_id, heart_rate, spo2, temperature, battery_level, fall_detected, motion_level, connection_status, recorded_at) VALUES
(1,1,70,98,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 58 MINUTE)),
(1,1,71,98,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 56 MINUTE)),
(1,1,69,99,36.4,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 54 MINUTE)),
(1,1,72,98,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 52 MINUTE)),
(1,1,73,97,36.6,87,0,'medium','connected',DATE_SUB(NOW(), INTERVAL 50 MINUTE)),
(1,1,71,98,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 48 MINUTE)),
(1,1,70,99,36.4,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 46 MINUTE)),
(1,1,74,98,36.7,87,0,'medium','connected',DATE_SUB(NOW(), INTERVAL 44 MINUTE)),
(1,1,72,98,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 42 MINUTE)),
(1,1,71,97,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 40 MINUTE)),
(1,1,70,98,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 38 MINUTE)),
(1,1,69,99,36.4,87,0,'none','connected',DATE_SUB(NOW(), INTERVAL 36 MINUTE)),
(1,1,72,98,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 34 MINUTE)),
(1,1,73,98,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 32 MINUTE)),
(1,1,74,97,36.7,87,0,'medium','connected',DATE_SUB(NOW(), INTERVAL 30 MINUTE)),
(1,1,75,98,36.8,87,0,'medium','connected',DATE_SUB(NOW(), INTERVAL 28 MINUTE)),
(1,1,73,98,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 26 MINUTE)),
(1,1,72,99,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 24 MINUTE)),
(1,1,71,98,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 22 MINUTE)),
(1,1,70,98,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 20 MINUTE)),
(1,1,69,99,36.4,87,0,'none','connected',DATE_SUB(NOW(), INTERVAL 18 MINUTE)),
(1,1,70,98,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 16 MINUTE)),
(1,1,71,98,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 14 MINUTE)),
(1,1,72,97,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 12 MINUTE)),
(1,1,73,98,36.6,87,0,'medium','connected',DATE_SUB(NOW(), INTERVAL 10 MINUTE)),
(1,1,72,98,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 8 MINUTE)),
(1,1,71,99,36.5,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 6 MINUTE)),
(1,1,72,98,36.6,87,0,'low','connected',DATE_SUB(NOW(), INTERVAL 4 MINUTE)),
(1,1,73,98,36.7,87,0,'medium','connected',DATE_SUB(NOW(), INTERVAL 2 MINUTE)),
(1,1,72,98,36.6,87,0,'low','connected',NOW());
