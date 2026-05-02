CREATE DATABASE IF NOT EXISTS synccare_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE synccare_db;

DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS ai_chat_messages;
DROP TABLE IF EXISTS ai_document_chunks;
DROP TABLE IF EXISTS ai_documents;
DROP TABLE IF EXISTS telemedicine_signals;
DROP TABLE IF EXISTS telemedicine_sessions;
DROP TABLE IF EXISTS alerts;
DROP TABLE IF EXISTS vital_signs;
DROP TABLE IF EXISTS device_assignments;
DROP TABLE IF EXISTS devices;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS staff_profiles;
DROP TABLE IF EXISTS user_profiles;
DROP TABLE IF EXISTS settings;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(150) NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin','doctor','nurse','patient') NOT NULL,
  phone VARCHAR(30),
  status ENUM('active','inactive') DEFAULT 'active',
  last_login_at DATETIME NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_users_role (role),
  INDEX idx_users_status (status)
) ENGINE=InnoDB;

CREATE TABLE user_profiles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  title VARCHAR(30) NULL,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  gender ENUM('male','female','other') NULL,
  birth_date DATE NULL,
  phone VARCHAR(30) NULL,
  address TEXT NULL,
  district VARCHAR(100) NULL,
  province VARCHAR(100) NULL,
  postal_code VARCHAR(20) NULL,
  profile_image VARCHAR(255) NULL,
  emergency_contact_name VARCHAR(150) NULL,
  emergency_contact_relation VARCHAR(100) NULL,
  emergency_contact_phone VARCHAR(30) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_user_profiles_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_user_profiles_name (first_name, last_name)
) ENGINE=InnoDB;

CREATE TABLE patients (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  patient_code VARCHAR(50) UNIQUE,
  hospital_number VARCHAR(50) NULL,
  blood_type VARCHAR(10) NULL,
  weight_kg DECIMAL(5,2) NULL,
  height_cm DECIMAL(5,2) NULL,
  chronic_diseases TEXT NULL,
  drug_allergies TEXT NULL,
  current_medications TEXT NULL,
  full_name VARCHAR(150) NOT NULL,
  gender ENUM('male','female','other') NOT NULL,
  birth_date DATE,
  age INT,
  address TEXT,
  caregiver_name VARCHAR(150),
  caregiver_relation VARCHAR(100) NULL,
  caregiver_phone VARCHAR(30),
  doctor_id INT NULL,
  nurse_id INT NULL,
  risk_level ENUM('green','yellow','red') DEFAULT 'green',
  status ENUM('active','inactive') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_patients_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_patients_doctor FOREIGN KEY (doctor_id) REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_patients_nurse FOREIGN KEY (nurse_id) REFERENCES users(id) ON DELETE SET NULL
  ,INDEX idx_patients_code (patient_code),
  INDEX idx_patients_doctor (doctor_id),
  INDEX idx_patients_nurse (nurse_id),
  INDEX idx_patients_risk (risk_level)
) ENGINE=InnoDB;

CREATE TABLE staff_profiles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  staff_code VARCHAR(50) UNIQUE NOT NULL,
  staff_type ENUM('doctor','nurse') NOT NULL,
  license_number VARCHAR(100) NULL UNIQUE,
  specialty VARCHAR(150) NULL,
  department VARCHAR(150) NULL,
  ward VARCHAR(150) NULL,
  position VARCHAR(150) NULL,
  hospital_name VARCHAR(150) NULL,
  internal_phone VARCHAR(30) NULL,
  work_shift VARCHAR(100) NULL,
  telemedicine_room_url VARCHAR(255) NULL,
  status ENUM('active','inactive') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_staff_profiles_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_staff_type (staff_type),
  INDEX idx_staff_department (department),
  INDEX idx_staff_status (status)
) ENGINE=InnoDB;

CREATE TABLE devices (
  id INT AUTO_INCREMENT PRIMARY KEY,
  mac_address VARCHAR(50) UNIQUE,
  device_name VARCHAR(100),
  firmware_version VARCHAR(50),
  connection_type ENUM('wifi','bluetooth') DEFAULT 'wifi',
  status ENUM('unassigned','assigned','inactive') DEFAULT 'unassigned',
  battery_level INT DEFAULT 0,
  last_seen DATETIME NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_devices_mac (mac_address)
) ENGINE=InnoDB;

CREATE TABLE device_assignments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  device_id INT NOT NULL,
  patient_id INT NOT NULL,
  assigned_by INT NOT NULL,
  assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  status ENUM('active','inactive') DEFAULT 'active',
  unassigned_at DATETIME NULL,
  CONSTRAINT fk_da_device FOREIGN KEY (device_id) REFERENCES devices(id) ON DELETE CASCADE,
  CONSTRAINT fk_da_patient FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  CONSTRAINT fk_da_user FOREIGN KEY (assigned_by) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_da_device_patient_status (device_id, patient_id, status)
) ENGINE=InnoDB;

CREATE TABLE vital_signs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  device_id INT NOT NULL,
  patient_id INT NULL,
  heart_rate INT,
  spo2 INT,
  temperature DECIMAL(4,1),
  battery_level INT,
  fall_detected TINYINT(1) DEFAULT 0,
  motion_level ENUM('none','low','medium','high') DEFAULT 'low',
  connection_status ENUM('connected','disconnected') DEFAULT 'connected',
  is_valid TINYINT(1) DEFAULT 1,
  invalid_reason TEXT NULL,
  marked_invalid_by INT NULL,
  marked_invalid_at DATETIME NULL,
  recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_vitals_device FOREIGN KEY (device_id) REFERENCES devices(id) ON DELETE CASCADE,
  CONSTRAINT fk_vitals_patient FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE SET NULL,
  CONSTRAINT fk_vitals_invalid_user FOREIGN KEY (marked_invalid_by) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_vitals_patient_recorded (patient_id, recorded_at),
  INDEX idx_vitals_device_recorded (device_id, recorded_at)
) ENGINE=InnoDB;

CREATE TABLE alerts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NULL,
  device_id INT NULL,
  alert_type ENUM('heart_rate','spo2','temperature','fall','battery','connection','system') NOT NULL,
  severity ENUM('green','yellow','red') NOT NULL,
  message TEXT,
  status ENUM('open','acknowledged','escalated','resolved') DEFAULT 'open',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  acknowledged_by INT NULL,
  acknowledged_at DATETIME NULL,
  escalated_by INT NULL,
  escalated_at DATETIME NULL,
  resolved_at DATETIME NULL,
  resolved_by INT NULL,
  CONSTRAINT fk_alert_patient FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE SET NULL,
  CONSTRAINT fk_alert_device FOREIGN KEY (device_id) REFERENCES devices(id) ON DELETE SET NULL,
  CONSTRAINT fk_alert_ack_user FOREIGN KEY (acknowledged_by) REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_alert_esc_user FOREIGN KEY (escalated_by) REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_alert_resolver FOREIGN KEY (resolved_by) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_alerts_patient_status (patient_id, status)
) ENGINE=InnoDB;

CREATE TABLE telemedicine_sessions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  session_title VARCHAR(150),
  session_status ENUM('scheduled','active','completed','cancelled') DEFAULT 'scheduled',
  session_url VARCHAR(255) NULL,
  scheduled_at DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_session_patient FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_doctor FOREIGN KEY (doctor_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE telemedicine_signals (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NOT NULL,
  sender_user_id INT NOT NULL,
  signal_type ENUM('offer','answer','candidate','leave') NOT NULL,
  payload LONGTEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_signal_session FOREIGN KEY (session_id) REFERENCES telemedicine_sessions(id) ON DELETE CASCADE,
  CONSTRAINT fk_signal_sender FOREIGN KEY (sender_user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_signal_session_id (session_id, id),
  INDEX idx_signal_sender (sender_user_id)
) ENGINE=InnoDB;

CREATE TABLE audit_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  action VARCHAR(100),
  description TEXT,
  ip_address VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE patient_notes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  user_id INT NOT NULL,
  note_type ENUM('monitoring','clinical','system') NOT NULL,
  note_text TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notes_patient FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  CONSTRAINT fk_notes_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_patient_notes_patient (patient_id),
  INDEX idx_patient_notes_user (user_id)
) ENGINE=InnoDB;

CREATE TABLE settings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  setting_key VARCHAR(100) UNIQUE,
  setting_value TEXT,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE ai_documents (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  original_filename VARCHAR(255) NOT NULL,
  stored_filename VARCHAR(255) NULL,
  mime_type VARCHAR(120) NULL,
  file_size INT DEFAULT 0,
  status ENUM('indexed','failed') DEFAULT 'indexed',
  uploaded_by INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_ai_documents_user FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_ai_documents_status (status),
  INDEX idx_ai_documents_uploaded_by (uploaded_by)
) ENGINE=InnoDB;

CREATE TABLE ai_document_chunks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  document_id INT NOT NULL,
  chunk_index INT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_ai_chunks_document FOREIGN KEY (document_id) REFERENCES ai_documents(id) ON DELETE CASCADE,
  FULLTEXT INDEX ft_ai_chunk_content (content),
  INDEX idx_ai_chunks_document (document_id, chunk_index)
) ENGINE=InnoDB;

CREATE TABLE ai_chat_messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  user_role ENUM('admin','doctor','nurse','patient') NOT NULL,
  question TEXT NOT NULL,
  answer MEDIUMTEXT NOT NULL,
  source_type ENUM('local','huggingface','hybrid','system') DEFAULT 'local',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_ai_chat_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_ai_chat_user (user_id, created_at)
) ENGINE=InnoDB;
