USE synccare_db;

CREATE TABLE IF NOT EXISTS telemedicine_signals (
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

UPDATE telemedicine_sessions
SET session_url = CONCAT('telemedicine-room.php?session_id=', id)
WHERE session_url IS NULL OR session_url = '' OR session_url LIKE 'http%';
