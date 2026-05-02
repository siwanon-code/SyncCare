USE synccare_db;

CREATE TABLE IF NOT EXISTS ai_documents (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  original_filename VARCHAR(255) NOT NULL,
  stored_filename VARCHAR(255) NULL,
  mime_type VARCHAR(120) NULL,
  file_size INT DEFAULT 0,
  status ENUM('indexed','failed') DEFAULT 'indexed',
  uploaded_by INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_ai_documents_status (status),
  INDEX idx_ai_documents_uploaded_by (uploaded_by)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ai_document_chunks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  document_id INT NOT NULL,
  chunk_index INT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (document_id) REFERENCES ai_documents(id) ON DELETE CASCADE,
  FULLTEXT INDEX ft_ai_chunk_content (content),
  INDEX idx_ai_chunks_document (document_id, chunk_index)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ai_chat_messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  user_role ENUM('admin','doctor','nurse','patient') NOT NULL,
  question TEXT NOT NULL,
  answer MEDIUMTEXT NOT NULL,
  source_type ENUM('local','huggingface','hybrid','system') DEFAULT 'local',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_ai_chat_user (user_id, created_at)
) ENGINE=InnoDB;

INSERT INTO settings (setting_key, setting_value) VALUES
('AI_HF_API_TOKEN', ''),
('AI_HF_MODEL', 'openai/gpt-oss-120b:fastest'),
('AI_LOCAL_THRESHOLD', '1')
ON DUPLICATE KEY UPDATE setting_key = VALUES(setting_key);
