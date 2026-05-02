INSERT INTO settings (setting_key, setting_value) VALUES
('GRAPHRAG_API_URL', 'http://localhost:8001')
ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

