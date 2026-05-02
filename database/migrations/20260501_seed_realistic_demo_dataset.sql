USE synccare_db;

START TRANSACTION;

SET @admin_hash = '$2y$10$IyoLmNu5Tm5jrX//OeOKLO4tzWUQbFmbk1aQtF6/dJQb/E8W.wmh2';
SET @doctor_hash = '$2y$10$3b82.gfUtmt.OI4J8l1u1e13kLGgwbA.omY5XEQWRC0J0bjqJlzDm';
SET @nurse_hash = '$2y$10$Tjg8kGK5SE4Lbn92xt7HGeb3AzfWAP3oc4TNqhR7uFk5G1l5flL0.';
SET @patient_hash = '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm';

CREATE TEMPORARY TABLE tmp_seed_users (
  email VARCHAR(150) PRIMARY KEY,
  full_name VARCHAR(150) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin','doctor','nurse','patient') NOT NULL,
  phone VARCHAR(30),
  title VARCHAR(30),
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  gender ENUM('male','female','other') NULL,
  birth_date DATE NULL,
  address VARCHAR(255),
  district VARCHAR(100),
  province VARCHAR(100),
  postal_code VARCHAR(20),
  emergency_contact_name VARCHAR(150),
  emergency_contact_relation VARCHAR(100),
  emergency_contact_phone VARCHAR(30)
) ENGINE=MEMORY;

INSERT INTO tmp_seed_users VALUES
('admin@synccare.local','System Administrator',@admin_hash,'admin','080-100-0001','Admin','System','Administrator','other',NULL,'SyncCare Command Center, Bangkok','Pathum Wan','Bangkok','10330',NULL,NULL,NULL),
('admin.ops@synccare.local','Niran Chaiyaporn',@admin_hash,'admin','080-100-0002','Mr.','Niran','Chaiyaporn','male','1984-03-15','88 Rama I Road','Pathum Wan','Bangkok','10330','Kanya Chaiyaporn','Spouse','080-900-0002'),
('admin.security@synccare.local','Mira Sutham',@admin_hash,'admin','080-100-0003','Ms.','Mira','Sutham','female','1988-09-22','120 Sathorn Road','Sathorn','Bangkok','10120','Arun Sutham','Brother','080-900-0003'),
('doctor@synccare.local','Dr. Sarah Johnson',@doctor_hash,'doctor','080-200-0001','Dr.','Sarah','Johnson','female','1979-07-11','45 Sukhumvit Road','Watthana','Bangkok','10110',NULL,NULL,NULL),
('doctor.cardiology@synccare.local','Dr. Ananda Ratanakul',@doctor_hash,'doctor','080-200-0002','Dr.','Ananda','Ratanakul','male','1975-02-03','91 Phetchaburi Road','Ratchathewi','Bangkok','10400',NULL,NULL,NULL),
('doctor.pulmonary@synccare.local','Dr. Lila Morgan',@doctor_hash,'doctor','080-200-0003','Dr.','Lila','Morgan','female','1982-11-18','17 Rama IX Road','Huai Khwang','Bangkok','10310',NULL,NULL,NULL),
('doctor.endocrine@synccare.local','Dr. Victor Chen',@doctor_hash,'doctor','080-200-0004','Dr.','Victor','Chen','male','1980-05-26','52 Silom Road','Bang Rak','Bangkok','10500',NULL,NULL,NULL),
('doctor.emergency@synccare.local','Dr. Priya Nair',@doctor_hash,'doctor','080-200-0005','Dr.','Priya','Nair','female','1977-12-09','66 Ratchadaphisek Road','Din Daeng','Bangkok','10400',NULL,NULL,NULL),
('nurse@synccare.local','Nurse Emily Carter',@nurse_hash,'nurse','080-300-0001','Nurse','Emily','Carter','female','1987-04-04','24 Phaya Thai Road','Ratchathewi','Bangkok','10400',NULL,NULL,NULL),
('nurse.remote@synccare.local','Nurse Natcha Wong',@nurse_hash,'nurse','080-300-0002','Nurse','Natcha','Wong','female','1990-08-16','36 Lat Phrao Road','Chatuchak','Bangkok','10900',NULL,NULL,NULL),
('nurse.triage@synccare.local','Nurse Daniel Lee',@nurse_hash,'nurse','080-300-0003','Nurse','Daniel','Lee','male','1986-01-29','11 Vibhavadi Rangsit Road','Chatuchak','Bangkok','10900',NULL,NULL,NULL),
('nurse.cardiology@synccare.local','Nurse Sofia Rivera',@nurse_hash,'nurse','080-300-0004','Nurse','Sofia','Rivera','female','1989-10-10','78 Charoen Krung Road','Bang Rak','Bangkok','10500',NULL,NULL,NULL),
('nurse.night@synccare.local','Nurse Kanya Boonmee',@nurse_hash,'nurse','080-300-0005','Nurse','Kanya','Boonmee','female','1992-06-21','39 Rama IV Road','Khlong Toei','Bangkok','10110',NULL,NULL,NULL),
('patient@synccare.local','John Smith',@patient_hash,'patient','080-400-0001','Mr.','John','Smith','male','1968-04-28','21 Sukhumvit Soi 24','Khlong Toei','Bangkok','10110','Emily Johnson','Daughter','080-910-0001'),
('patient02@synccare.local','Somchai Prasert',@patient_hash,'patient','080-400-0002','Mr.','Somchai','Prasert','male','1959-01-13','14 On Nut Road','Suan Luang','Bangkok','10250','Malee Prasert','Spouse','080-910-0002'),
('patient03@synccare.local','Malee Wongsa',@patient_hash,'patient','080-400-0003','Mrs.','Malee','Wongsa','female','1971-06-30','55 Ladprao Soi 15','Chatuchak','Bangkok','10900','Narin Wongsa','Son','080-910-0003'),
('patient04@synccare.local','Robert Tan',@patient_hash,'patient','080-400-0004','Mr.','Robert','Tan','male','1948-12-04','18 Sathorn Soi 7','Sathorn','Bangkok','10120','Grace Tan','Daughter','080-910-0004'),
('patient05@synccare.local','Suda Kittipong',@patient_hash,'patient','080-400-0005','Ms.','Suda','Kittipong','female','1965-08-19','73 Phahon Yothin Road','Phaya Thai','Bangkok','10400','Pim Kittipong','Sister','080-910-0005'),
('patient06@synccare.local','Arun Mehta',@patient_hash,'patient','080-400-0006','Mr.','Arun','Mehta','male','1980-02-07','29 Rama IX Soi 41','Suan Luang','Bangkok','10250','Nisha Mehta','Spouse','080-910-0006'),
('patient07@synccare.local','Linda Brooks',@patient_hash,'patient','080-400-0007','Mrs.','Linda','Brooks','female','1952-09-02','9 Wireless Road','Pathum Wan','Bangkok','10330','Paul Brooks','Spouse','080-910-0007'),
('patient08@synccare.local','Krit Srisai',@patient_hash,'patient','080-400-0008','Mr.','Krit','Srisai','male','1991-05-17','31 Bangna-Trad Road','Bang Na','Bangkok','10260','Nok Srisai','Mother','080-910-0008'),
('patient09@synccare.local','Maria Garcia',@patient_hash,'patient','080-400-0009','Mrs.','Maria','Garcia','female','1960-11-23','6 Ari Samphan Road','Phaya Thai','Bangkok','10400','Elena Garcia','Daughter','080-910-0009'),
('patient10@synccare.local','Narin Boonsri',@patient_hash,'patient','080-400-0010','Mr.','Narin','Boonsri','male','1976-07-05','100 Ramintra Road','Bang Khen','Bangkok','10220','Dao Boonsri','Spouse','080-910-0010'),
('patient11@synccare.local','Peter Wilson',@patient_hash,'patient','080-400-0011','Mr.','Peter','Wilson','male','1956-03-26','44 Sukhumvit Soi 49','Watthana','Bangkok','10110','Amy Wilson','Daughter','080-910-0011'),
('patient12@synccare.local','Pimchanok Saneh',@patient_hash,'patient','080-400-0012','Ms.','Pimchanok','Saneh','female','1988-10-08','32 Charan Sanit Wong Road','Bang Phlat','Bangkok','10700','Mali Saneh','Mother','080-910-0012'),
('patient13@synccare.local','Hiro Nakamura',@patient_hash,'patient','080-400-0013','Mr.','Hiro','Nakamura','male','1970-04-12','8 Thonglor Soi 10','Watthana','Bangkok','10110','Yumi Nakamura','Spouse','080-910-0013'),
('patient14@synccare.local','Anong Charoen',@patient_hash,'patient','080-400-0014','Mrs.','Anong','Charoen','female','1949-01-30','72 Pattanakarn Road','Suan Luang','Bangkok','10250','Nok Charoen','Daughter','080-910-0014'),
('patient15@synccare.local','David Miller',@patient_hash,'patient','080-400-0015','Mr.','David','Miller','male','1983-12-22','25 Silom Soi 9','Bang Rak','Bangkok','10500','Anna Miller','Spouse','080-910-0015'),
('patient16@synccare.local','Ladda Maneewan',@patient_hash,'patient','080-400-0016','Mrs.','Ladda','Maneewan','female','1954-06-15','19 Rama II Road','Bang Khun Thian','Bangkok','10150','Korn Maneewan','Son','080-910-0016'),
('patient17@synccare.local','Omar Hassan',@patient_hash,'patient','080-400-0017','Mr.','Omar','Hassan','male','1969-09-09','61 Naradhiwas Road','Yan Nawa','Bangkok','10120','Sara Hassan','Spouse','080-910-0017'),
('patient18@synccare.local','Patchara Phong',@patient_hash,'patient','080-400-0018','Ms.','Patchara','Phong','female','1978-02-24','53 Srinakarin Road','Prawet','Bangkok','10250','Wit Phong','Brother','080-910-0018'),
('patient19@synccare.local','James Anderson',@patient_hash,'patient','080-400-0019','Mr.','James','Anderson','male','1962-05-03','84 Rama III Road','Yan Nawa','Bangkok','10120','Olivia Anderson','Daughter','080-910-0019'),
('patient20@synccare.local','Benjawan Rojana',@patient_hash,'patient','080-400-0020','Mrs.','Benjawan','Rojana','female','1957-11-14','20 Kaset-Nawamin Road','Lat Phrao','Bangkok','10230','Krit Rojana','Son','080-910-0020');

INSERT INTO users (full_name, email, password_hash, role, phone, status)
SELECT full_name, email, password_hash, role, phone, 'active'
FROM tmp_seed_users
ON DUPLICATE KEY UPDATE
  full_name = VALUES(full_name),
  role = VALUES(role),
  phone = VALUES(phone),
  status = 'active',
  updated_at = CURRENT_TIMESTAMP;

INSERT INTO user_profiles (
  user_id, title, first_name, last_name, gender, birth_date, phone, address,
  district, province, postal_code, emergency_contact_name,
  emergency_contact_relation, emergency_contact_phone
)
SELECT u.id, t.title, t.first_name, t.last_name, t.gender, t.birth_date, t.phone, t.address,
       t.district, t.province, t.postal_code, t.emergency_contact_name,
       t.emergency_contact_relation, t.emergency_contact_phone
FROM tmp_seed_users t
JOIN users u ON u.email = t.email
ON DUPLICATE KEY UPDATE
  title = VALUES(title),
  first_name = VALUES(first_name),
  last_name = VALUES(last_name),
  gender = VALUES(gender),
  birth_date = VALUES(birth_date),
  phone = VALUES(phone),
  address = VALUES(address),
  district = VALUES(district),
  province = VALUES(province),
  postal_code = VALUES(postal_code),
  emergency_contact_name = VALUES(emergency_contact_name),
  emergency_contact_relation = VALUES(emergency_contact_relation),
  emergency_contact_phone = VALUES(emergency_contact_phone),
  updated_at = CURRENT_TIMESTAMP;

CREATE TEMPORARY TABLE tmp_seed_staff (
  email VARCHAR(150) PRIMARY KEY,
  staff_code VARCHAR(50) NOT NULL,
  staff_type ENUM('doctor','nurse') NOT NULL,
  license_number VARCHAR(100),
  specialty VARCHAR(150),
  department VARCHAR(150),
  ward VARCHAR(150),
  position VARCHAR(150),
  hospital_name VARCHAR(150),
  internal_phone VARCHAR(30),
  work_shift VARCHAR(100),
  telemedicine_room_url VARCHAR(255)
) ENGINE=MEMORY;

INSERT INTO tmp_seed_staff VALUES
('doctor@synccare.local','DOC-001','doctor','MD-2026-001','Cardiology','Telemedicine Care',NULL,'Attending Physician','SyncCare Hospital','2201',NULL,'telemedicine-room.php?doctor=DOC-001'),
('doctor.cardiology@synccare.local','DOC-002','doctor','MD-2026-002','Cardiology','Remote Cardiac Care',NULL,'Senior Cardiologist','SyncCare Hospital','2202',NULL,'telemedicine-room.php?doctor=DOC-002'),
('doctor.pulmonary@synccare.local','DOC-003','doctor','MD-2026-003','Pulmonology','Respiratory Monitoring',NULL,'Pulmonologist','SyncCare Hospital','2203',NULL,'telemedicine-room.php?doctor=DOC-003'),
('doctor.endocrine@synccare.local','DOC-004','doctor','MD-2026-004','Endocrinology','Metabolic Care',NULL,'Endocrinologist','SyncCare Hospital','2204',NULL,'telemedicine-room.php?doctor=DOC-004'),
('doctor.emergency@synccare.local','DOC-005','doctor','MD-2026-005','Emergency Medicine','Virtual Rapid Response',NULL,'Emergency Physician','SyncCare Hospital','2205',NULL,'telemedicine-room.php?doctor=DOC-005'),
('nurse@synccare.local','NUR-001','nurse','RN-2026-001',NULL,'Remote Monitoring','Telemedicine Unit','Remote Monitoring Nurse','SyncCare Hospital','3301','Morning','telemedicine-room.php?nurse=NUR-001'),
('nurse.remote@synccare.local','NUR-002','nurse','RN-2026-002',NULL,'Remote Monitoring','Telemedicine Unit','RPM Nurse','SyncCare Hospital','3302','Morning','telemedicine-room.php?nurse=NUR-002'),
('nurse.triage@synccare.local','NUR-003','nurse','RN-2026-003',NULL,'Clinical Triage','Telemedicine Unit','Triage Nurse','SyncCare Hospital','3303','Afternoon','telemedicine-room.php?nurse=NUR-003'),
('nurse.cardiology@synccare.local','NUR-004','nurse','RN-2026-004',NULL,'Remote Cardiac Care','Cardiology Unit','Cardiac RPM Nurse','SyncCare Hospital','3304','Evening','telemedicine-room.php?nurse=NUR-004'),
('nurse.night@synccare.local','NUR-005','nurse','RN-2026-005',NULL,'Virtual Rapid Response','Night Monitoring','Night Shift Nurse','SyncCare Hospital','3305','Night','telemedicine-room.php?nurse=NUR-005');

INSERT INTO staff_profiles (
  user_id, staff_code, staff_type, license_number, specialty, department,
  ward, position, hospital_name, internal_phone, work_shift,
  telemedicine_room_url, status
)
SELECT u.id, s.staff_code, s.staff_type, s.license_number, s.specialty, s.department,
       s.ward, s.position, s.hospital_name, s.internal_phone, s.work_shift,
       s.telemedicine_room_url, 'active'
FROM tmp_seed_staff s
JOIN users u ON u.email = s.email
ON DUPLICATE KEY UPDATE
  staff_code = VALUES(staff_code),
  staff_type = VALUES(staff_type),
  license_number = VALUES(license_number),
  specialty = VALUES(specialty),
  department = VALUES(department),
  ward = VALUES(ward),
  position = VALUES(position),
  hospital_name = VALUES(hospital_name),
  internal_phone = VALUES(internal_phone),
  work_shift = VALUES(work_shift),
  telemedicine_room_url = VALUES(telemedicine_room_url),
  status = 'active',
  updated_at = CURRENT_TIMESTAMP;

CREATE TEMPORARY TABLE tmp_seed_patients (
  patient_email VARCHAR(150) PRIMARY KEY,
  patient_code VARCHAR(50) NOT NULL,
  hospital_number VARCHAR(50),
  blood_type VARCHAR(10),
  weight_kg DECIMAL(5,2),
  height_cm DECIMAL(5,2),
  chronic_diseases VARCHAR(255),
  drug_allergies VARCHAR(255),
  current_medications VARCHAR(255),
  caregiver_name VARCHAR(150),
  caregiver_relation VARCHAR(100),
  caregiver_phone VARCHAR(30),
  doctor_email VARCHAR(150),
  nurse_email VARCHAR(150),
  risk_level ENUM('green','yellow','red'),
  mac_address VARCHAR(50),
  device_name VARCHAR(100),
  battery_level INT,
  heart_rate INT,
  spo2 INT,
  temperature DECIMAL(4,1),
  fall_detected TINYINT(1),
  motion_level ENUM('none','low','medium','high')
) ENGINE=MEMORY;

INSERT INTO tmp_seed_patients VALUES
('patient@synccare.local','PT-2026-00125','HN-2026-00125','O+',78.50,172.00,'Hypertension','None','Amlodipine 5 mg daily','Emily Johnson','Daughter','080-910-0001','doctor.cardiology@synccare.local','nurse.cardiology@synccare.local','red','A4:B1:C2:D3:E4:F5','SyncCare Watch 001',87,125,88,37.2,0,'medium'),
('patient02@synccare.local','PT-2026-00126','HN-2026-00126','A+',66.20,168.00,'Hypertension; dyslipidemia','Penicillin','Losartan 50 mg daily; Atorvastatin 20 mg nightly','Malee Prasert','Spouse','080-910-0002','doctor@synccare.local','nurse@synccare.local','yellow','A4:B1:C2:D3:E4:02','SyncCare Watch 002',61,108,93,37.7,0,'low'),
('patient03@synccare.local','PT-2026-00127','HN-2026-00127','B+',58.40,158.00,'Type 2 diabetes','None','Metformin 500 mg twice daily','Narin Wongsa','Son','080-910-0003','doctor.endocrine@synccare.local','nurse.remote@synccare.local','green','A4:B1:C2:D3:E4:03','SyncCare Watch 003',76,74,98,36.6,0,'low'),
('patient04@synccare.local','PT-2026-00128','HN-2026-00128','AB+',72.30,170.00,'History of stroke; gait instability','Sulfa','Aspirin 81 mg daily','Grace Tan','Daughter','080-910-0004','doctor.emergency@synccare.local','nurse.night@synccare.local','red','A4:B1:C2:D3:E4:04','SyncCare Watch 004',54,91,95,36.8,1,'high'),
('patient05@synccare.local','PT-2026-00129','HN-2026-00129','O-',64.10,160.00,'Chronic kidney disease stage 2','NSAIDs','Enalapril 5 mg daily','Pim Kittipong','Sister','080-910-0005','doctor@synccare.local','nurse.triage@synccare.local','yellow','A4:B1:C2:D3:E4:05','SyncCare Watch 005',70,86,95,37.9,0,'medium'),
('patient06@synccare.local','PT-2026-00130','HN-2026-00130','A-',83.90,176.00,'Obesity','None','Lifestyle modification plan','Nisha Mehta','Spouse','080-910-0006','doctor.endocrine@synccare.local','nurse.remote@synccare.local','green','A4:B1:C2:D3:E4:06','SyncCare Watch 006',92,68,98,36.5,0,'medium'),
('patient07@synccare.local','PT-2026-00131','HN-2026-00131','B-',59.30,156.00,'COPD; hypertension','None','Tiotropium inhaler daily; Losartan 50 mg daily','Paul Brooks','Spouse','080-910-0007','doctor.pulmonary@synccare.local','nurse.triage@synccare.local','red','A4:B1:C2:D3:E4:07','SyncCare Watch 007',43,118,86,38.4,0,'low'),
('patient08@synccare.local','PT-2026-00132','HN-2026-00132','O+',72.00,178.00,'None','None','None','Nok Srisai','Mother','080-910-0008','doctor.emergency@synccare.local','nurse.night@synccare.local','green','A4:B1:C2:D3:E4:08','SyncCare Watch 008',80,77,99,36.7,0,'high'),
('patient09@synccare.local','PT-2026-00133','HN-2026-00133','A+',62.80,162.00,'Coronary artery disease','Codeine','Bisoprolol 2.5 mg daily; Aspirin 81 mg daily','Elena Garcia','Daughter','080-910-0009','doctor.cardiology@synccare.local','nurse.cardiology@synccare.local','yellow','A4:B1:C2:D3:E4:09','SyncCare Watch 009',68,55,95,36.9,0,'low'),
('patient10@synccare.local','PT-2026-00134','HN-2026-00134','AB-','88.70',180.00,'Hypertension','None','Amlodipine 5 mg daily','Dao Boonsri','Spouse','080-910-0010','doctor@synccare.local','nurse@synccare.local','green','A4:B1:C2:D3:E4:10','SyncCare Watch 010',72,82,97,36.6,0,'medium'),
('patient11@synccare.local','PT-2026-00135','HN-2026-00135','O+',75.10,174.00,'Atrial fibrillation','None','Apixaban 5 mg twice daily','Amy Wilson','Daughter','080-910-0011','doctor.cardiology@synccare.local','nurse.cardiology@synccare.local','red','A4:B1:C2:D3:E4:11','SyncCare Watch 011',52,132,92,37.3,0,'medium'),
('patient12@synccare.local','PT-2026-00136','HN-2026-00136','B+',49.50,155.00,'Iron deficiency anemia','None','Ferrous fumarate 200 mg daily','Mali Saneh','Mother','080-910-0012','doctor@synccare.local','nurse.remote@synccare.local','yellow','A4:B1:C2:D3:E4:12','SyncCare Watch 012',18,88,96,36.8,0,'low'),
('patient13@synccare.local','PT-2026-00137','HN-2026-00137','A+','69.40',171.00,'Type 2 diabetes; hypertension','None','Metformin 500 mg twice daily; Losartan 50 mg daily','Yumi Nakamura','Spouse','080-910-0013','doctor.endocrine@synccare.local','nurse.remote@synccare.local','green','A4:B1:C2:D3:E4:13','SyncCare Watch 013',89,79,98,36.4,0,'low'),
('patient14@synccare.local','PT-2026-00138','HN-2026-00138','O-',55.70,151.00,'COPD','Penicillin','Salbutamol inhaler as needed','Nok Charoen','Daughter','080-910-0014','doctor.pulmonary@synccare.local','nurse.triage@synccare.local','yellow','A4:B1:C2:D3:E4:14','SyncCare Watch 014',65,92,92,37.1,0,'low'),
('patient15@synccare.local','PT-2026-00139','HN-2026-00139','B-','91.20',182.00,'Sleep apnea','None','CPAP therapy','Anna Miller','Spouse','080-910-0015','doctor.pulmonary@synccare.local','nurse.night@synccare.local','green','A4:B1:C2:D3:E4:15','SyncCare Watch 015',83,84,96,36.5,0,'none'),
('patient16@synccare.local','PT-2026-00140','HN-2026-00140','A-','57.90',154.00,'Recurrent urinary tract infection','Ciprofloxacin','Paracetamol as needed','Korn Maneewan','Son','080-910-0016','doctor.emergency@synccare.local','nurse.triage@synccare.local','red','A4:B1:C2:D3:E4:16','SyncCare Watch 016',47,105,94,39.0,0,'low'),
('patient17@synccare.local','PT-2026-00141','HN-2026-00141','AB+','80.00',175.00,'Hypertension; gout','Allopurinol','Amlodipine 5 mg daily','Sara Hassan','Spouse','080-910-0017','doctor@synccare.local','nurse@synccare.local','green','A4:B1:C2:D3:E4:17','SyncCare Watch 017',94,73,98,36.6,0,'medium'),
('patient18@synccare.local','PT-2026-00142','HN-2026-00142','O+','63.40',159.00,'Thyroid disorder','None','Levothyroxine 50 mcg daily','Wit Phong','Brother','080-910-0018','doctor.endocrine@synccare.local','nurse.remote@synccare.local','yellow','A4:B1:C2:D3:E4:18','SyncCare Watch 018',73,103,95,37.8,0,'medium'),
('patient19@synccare.local','PT-2026-00143','HN-2026-00143','A+','77.60',177.00,'Post myocardial infarction follow-up','None','Aspirin 81 mg daily; Atorvastatin 40 mg nightly','Olivia Anderson','Daughter','080-910-0019','doctor.cardiology@synccare.local','nurse.cardiology@synccare.local','green','A4:B1:C2:D3:E4:19','SyncCare Watch 019',78,76,97,36.7,0,'low'),
('patient20@synccare.local','PT-2026-00144','HN-2026-00144','B+','60.20',157.00,'COPD; frailty','None','Budesonide inhaler twice daily','Krit Rojana','Son','080-910-0020','doctor.pulmonary@synccare.local','nurse.night@synccare.local','red','A4:B1:C2:D3:E4:20','SyncCare Watch 020',56,96,89,37.4,0,'low');

INSERT INTO patients (
  user_id, patient_code, hospital_number, blood_type, weight_kg, height_cm,
  chronic_diseases, drug_allergies, current_medications, full_name, gender,
  birth_date, age, address, caregiver_name, caregiver_relation, caregiver_phone,
  doctor_id, nurse_id, risk_level, status
)
SELECT pu.id, p.patient_code, p.hospital_number, p.blood_type, p.weight_kg, p.height_cm,
       p.chronic_diseases, p.drug_allergies, p.current_medications,
       tu.full_name, tu.gender, tu.birth_date, TIMESTAMPDIFF(YEAR, tu.birth_date, DATE('2026-05-01')),
       tu.address, p.caregiver_name, p.caregiver_relation, p.caregiver_phone,
       du.id, nu.id, p.risk_level, 'active'
FROM tmp_seed_patients p
JOIN users pu ON pu.email = p.patient_email
JOIN tmp_seed_users tu ON tu.email = p.patient_email
JOIN users du ON du.email = p.doctor_email
JOIN users nu ON nu.email = p.nurse_email
ON DUPLICATE KEY UPDATE
  user_id = VALUES(user_id),
  hospital_number = VALUES(hospital_number),
  blood_type = VALUES(blood_type),
  weight_kg = VALUES(weight_kg),
  height_cm = VALUES(height_cm),
  chronic_diseases = VALUES(chronic_diseases),
  drug_allergies = VALUES(drug_allergies),
  current_medications = VALUES(current_medications),
  full_name = VALUES(full_name),
  gender = VALUES(gender),
  birth_date = VALUES(birth_date),
  age = VALUES(age),
  address = VALUES(address),
  caregiver_name = VALUES(caregiver_name),
  caregiver_relation = VALUES(caregiver_relation),
  caregiver_phone = VALUES(caregiver_phone),
  doctor_id = VALUES(doctor_id),
  nurse_id = VALUES(nurse_id),
  risk_level = VALUES(risk_level),
  status = 'active',
  updated_at = CURRENT_TIMESTAMP;

INSERT INTO devices (mac_address, device_name, firmware_version, connection_type, status, battery_level, last_seen)
SELECT mac_address, device_name, '1.2.0', 'wifi', 'assigned', battery_level, '2026-05-01 09:00:00'
FROM tmp_seed_patients
ON DUPLICATE KEY UPDATE
  device_name = VALUES(device_name),
  firmware_version = VALUES(firmware_version),
  connection_type = VALUES(connection_type),
  status = 'assigned',
  battery_level = VALUES(battery_level),
  last_seen = VALUES(last_seen),
  updated_at = CURRENT_TIMESTAMP;

UPDATE device_assignments da
JOIN patients p ON p.id = da.patient_id
JOIN tmp_seed_patients tp ON tp.patient_code = p.patient_code
JOIN devices d ON d.id = da.device_id
SET da.status = 'inactive', da.unassigned_at = '2026-05-01 09:00:00'
WHERE da.status = 'active' AND d.mac_address <> tp.mac_address;

INSERT INTO device_assignments (device_id, patient_id, assigned_by, assigned_at, status)
SELECT d.id, p.id, admin_user.id, '2026-05-01 07:00:00', 'active'
FROM tmp_seed_patients tp
JOIN devices d ON d.mac_address = tp.mac_address
JOIN patients p ON p.patient_code = tp.patient_code
JOIN users admin_user ON admin_user.email = 'admin@synccare.local'
WHERE NOT EXISTS (
  SELECT 1 FROM device_assignments da
  WHERE da.device_id = d.id AND da.patient_id = p.id AND da.status = 'active'
);

CREATE TEMPORARY TABLE tmp_seed_offsets (
  offset_min INT PRIMARY KEY,
  hr_delta INT,
  spo2_delta INT,
  temp_delta DECIMAL(3,1),
  battery_delta INT
) ENGINE=MEMORY;

INSERT INTO tmp_seed_offsets VALUES
(0,-3,1,-0.2,0),
(10,-1,0,-0.1,0),
(20,0,0,0.0,-1),
(30,1,-1,0.0,-1),
(40,2,-1,0.1,-2),
(50,0,0,0.0,-2);

INSERT INTO vital_signs (
  device_id, patient_id, heart_rate, spo2, temperature, battery_level,
  fall_detected, motion_level, connection_status, is_valid, recorded_at
)
SELECT d.id, p.id,
       GREATEST(30, LEAST(220, tp.heart_rate + o.hr_delta)),
       GREATEST(0, LEAST(100, tp.spo2 + o.spo2_delta)),
       GREATEST(30.0, LEAST(45.0, tp.temperature + o.temp_delta)),
       GREATEST(0, LEAST(100, tp.battery_level + o.battery_delta)),
       tp.fall_detected,
       tp.motion_level,
       'connected',
       1,
       TIMESTAMPADD(MINUTE, o.offset_min, '2026-05-01 08:00:00')
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN devices d ON d.mac_address = tp.mac_address
JOIN tmp_seed_offsets o
WHERE NOT EXISTS (
  SELECT 1 FROM vital_signs v
  WHERE v.patient_id = p.id
    AND v.device_id = d.id
    AND v.recorded_at = TIMESTAMPADD(MINUTE, o.offset_min, '2026-05-01 08:00:00')
);

INSERT INTO alerts (patient_id, device_id, alert_type, severity, message, status, created_at)
SELECT p.id, d.id, 'system', 'green',
       CONCAT('Demo baseline check complete for ', tp.patient_code, '. Device connected and monitored.'),
       'resolved', '2026-05-01 07:05:00'
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN devices d ON d.mac_address = tp.mac_address
WHERE NOT EXISTS (
  SELECT 1 FROM alerts a
  WHERE a.patient_id = p.id AND a.alert_type = 'system' AND a.created_at = '2026-05-01 07:05:00'
);

INSERT INTO alerts (patient_id, device_id, alert_type, severity, message, status, created_at)
SELECT p.id, d.id, 'heart_rate',
       CASE WHEN tp.heart_rate > 120 OR tp.heart_rate < 50 THEN 'red' ELSE 'yellow' END,
       CONCAT('Heart rate requires review: ', tp.heart_rate, ' bpm for ', tp.patient_code),
       CASE WHEN tp.heart_rate > 120 OR tp.heart_rate < 50 THEN 'open' ELSE 'acknowledged' END,
       '2026-05-01 08:55:00'
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN devices d ON d.mac_address = tp.mac_address
WHERE (tp.heart_rate > 100 OR tp.heart_rate < 60)
  AND NOT EXISTS (
    SELECT 1 FROM alerts a
    WHERE a.patient_id = p.id AND a.alert_type = 'heart_rate' AND a.created_at = '2026-05-01 08:55:00'
  );

INSERT INTO alerts (patient_id, device_id, alert_type, severity, message, status, created_at)
SELECT p.id, d.id, 'spo2',
       CASE WHEN tp.spo2 < 90 THEN 'red' ELSE 'yellow' END,
       CONCAT('SpO2 requires review: ', tp.spo2, '% for ', tp.patient_code),
       CASE WHEN tp.spo2 < 90 THEN 'open' ELSE 'acknowledged' END,
       '2026-05-01 08:56:00'
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN devices d ON d.mac_address = tp.mac_address
WHERE tp.spo2 <= 94
  AND NOT EXISTS (
    SELECT 1 FROM alerts a
    WHERE a.patient_id = p.id AND a.alert_type = 'spo2' AND a.created_at = '2026-05-01 08:56:00'
  );

INSERT INTO alerts (patient_id, device_id, alert_type, severity, message, status, created_at)
SELECT p.id, d.id, 'temperature',
       CASE WHEN tp.temperature > 38.0 THEN 'red' ELSE 'yellow' END,
       CONCAT('Temperature requires review: ', tp.temperature, ' C for ', tp.patient_code),
       CASE WHEN tp.temperature > 38.0 THEN 'open' ELSE 'acknowledged' END,
       '2026-05-01 08:57:00'
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN devices d ON d.mac_address = tp.mac_address
WHERE tp.temperature >= 37.6
  AND NOT EXISTS (
    SELECT 1 FROM alerts a
    WHERE a.patient_id = p.id AND a.alert_type = 'temperature' AND a.created_at = '2026-05-01 08:57:00'
  );

INSERT INTO alerts (patient_id, device_id, alert_type, severity, message, status, created_at)
SELECT p.id, d.id, 'fall', 'red',
       CONCAT('Fall detected by SyncCare Watch for ', tp.patient_code),
       'open', '2026-05-01 08:58:00'
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN devices d ON d.mac_address = tp.mac_address
WHERE tp.fall_detected = 1
  AND NOT EXISTS (
    SELECT 1 FROM alerts a
    WHERE a.patient_id = p.id AND a.alert_type = 'fall' AND a.created_at = '2026-05-01 08:58:00'
  );

INSERT INTO alerts (patient_id, device_id, alert_type, severity, message, status, created_at)
SELECT p.id, d.id, 'battery',
       CASE WHEN tp.battery_level < 10 THEN 'red' ELSE 'yellow' END,
       CONCAT('Device battery low: ', tp.battery_level, '% for ', tp.patient_code),
       'open', '2026-05-01 08:59:00'
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN devices d ON d.mac_address = tp.mac_address
WHERE tp.battery_level < 20
  AND NOT EXISTS (
    SELECT 1 FROM alerts a
    WHERE a.patient_id = p.id AND a.alert_type = 'battery' AND a.created_at = '2026-05-01 08:59:00'
  );

INSERT INTO patient_notes (patient_id, user_id, note_type, note_text, created_at)
SELECT p.id, nurse_user.id,
       CASE WHEN tp.risk_level = 'red' THEN 'clinical' ELSE 'monitoring' END,
       CONCAT('Demo care note for ', tp.patient_code, ': risk=', tp.risk_level,
              ', latest HR=', tp.heart_rate, ', SpO2=', tp.spo2,
              ', Temp=', tp.temperature, '. Review according to SyncCare CDSS evidence.'),
       '2026-05-01 09:05:00'
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN users nurse_user ON nurse_user.email = tp.nurse_email
WHERE NOT EXISTS (
  SELECT 1 FROM patient_notes n
  WHERE n.patient_id = p.id
    AND n.created_at = '2026-05-01 09:05:00'
    AND n.note_text LIKE 'Demo care note for%'
);

INSERT INTO telemedicine_sessions (patient_id, doctor_id, session_title, session_status, session_url, scheduled_at)
SELECT p.id, doctor_user.id,
       CONCAT('RPM follow-up for ', tp.patient_code),
       CASE WHEN tp.risk_level = 'red' THEN 'scheduled' ELSE 'completed' END,
       CONCAT('telemedicine-room.php?patient_code=', tp.patient_code),
       CASE WHEN tp.risk_level = 'red' THEN '2026-05-02 10:00:00' ELSE '2026-04-30 14:00:00' END
FROM tmp_seed_patients tp
JOIN patients p ON p.patient_code = tp.patient_code
JOIN users doctor_user ON doctor_user.email = tp.doctor_email
WHERE tp.risk_level IN ('red','yellow')
  AND NOT EXISTS (
    SELECT 1 FROM telemedicine_sessions ts
    WHERE ts.patient_id = p.id
      AND ts.session_title = CONCAT('RPM follow-up for ', tp.patient_code)
  );

INSERT INTO settings (setting_key, setting_value) VALUES
('SYSTEM_NAME', 'SyncCare Watch'),
('POLLING_INTERVAL_SECONDS', '5'),
('GRAPHRAG_API_URL', 'http://localhost:8001')
ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

UPDATE users
SET status = 'inactive', updated_at = CURRENT_TIMESTAMP
WHERE email IN ('doctor175023@synccare.local','nurse175023@synccare.local','patient175023@synccare.local');

UPDATE staff_profiles sp
JOIN users u ON u.id = sp.user_id
SET sp.status = 'inactive', sp.updated_at = CURRENT_TIMESTAMP
WHERE u.email IN ('doctor175023@synccare.local','nurse175023@synccare.local');

UPDATE patients p
JOIN users u ON u.id = p.user_id
SET p.status = 'inactive', p.updated_at = CURRENT_TIMESTAMP
WHERE u.email = 'patient175023@synccare.local';

UPDATE device_assignments da
JOIN patients p ON p.id = da.patient_id
JOIN users u ON u.id = p.user_id
SET da.status = 'inactive', da.unassigned_at = COALESCE(da.unassigned_at, '2026-05-01 09:10:00')
WHERE u.email = 'patient175023@synccare.local' AND da.status = 'active';

UPDATE telemedicine_sessions
SET session_url = CONCAT('telemedicine-room.php?session_id=', id)
WHERE session_url IS NULL OR session_url NOT LIKE 'telemedicine-room.php?session_id=%';

INSERT INTO audit_logs (user_id, action, description, ip_address)
SELECT u.id, 'seed realistic demo dataset',
       'Seeded 3 admins, 5 doctors, 5 nurses, 20 patients, devices, vitals, alerts, notes, and telemedicine sessions.',
       '127.0.0.1'
FROM users u
WHERE u.email = 'admin@synccare.local';

COMMIT;
