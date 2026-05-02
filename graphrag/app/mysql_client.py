from __future__ import annotations

from typing import Any

from .config import Settings, get_settings


class MySQLUnavailable(RuntimeError):
    pass


class MySQLClient:
    def __init__(self, settings: Settings | None = None) -> None:
        self.settings = settings or get_settings()

    def _connect(self):
        try:
            import pymysql
        except ImportError as exc:  # pragma: no cover - dependency is installed in Docker
            raise MySQLUnavailable("pymysql is not installed") from exc
        return pymysql.connect(
            host=self.settings.mysql_host,
            port=self.settings.mysql_port,
            user=self.settings.mysql_user,
            password=self.settings.mysql_password,
            database=self.settings.mysql_database,
            charset="utf8mb4",
            cursorclass=pymysql.cursors.DictCursor,
        )

    def fetch_all(self, sql: str, params: tuple[Any, ...] = ()) -> list[dict[str, Any]]:
        try:
            connection = self._connect()
        except Exception as exc:
            raise MySQLUnavailable(str(exc)) from exc
        try:
            with connection.cursor() as cursor:
                cursor.execute(sql, params)
                return list(cursor.fetchall())
        finally:
            connection.close()

    def fetch_operational_dataset(self) -> dict[str, list[dict[str, Any]]]:
        return {
            "patients": self.fetch_all(
                """
                SELECT id, user_id, patient_code, full_name, risk_level,
                       chronic_diseases, current_medications, doctor_id, nurse_id
                FROM patients
                WHERE status = 'active'
                """
            ),
            "devices": self.fetch_all(
                """
                SELECT d.id, d.mac_address, d.device_name, d.firmware_version,
                       d.connection_type, d.status, d.battery_level, d.last_seen,
                       da.patient_id
                FROM devices d
                LEFT JOIN device_assignments da
                  ON da.device_id = d.id AND da.status = 'active'
                """
            ),
            "vitals": self.fetch_all(
                """
                SELECT id, device_id, patient_id, heart_rate, spo2, temperature,
                       battery_level, fall_detected, motion_level, connection_status,
                       is_valid, invalid_reason, recorded_at
                FROM vital_signs
                ORDER BY recorded_at DESC
                LIMIT 2000
                """
            ),
            "alerts": self.fetch_all(
                """
                SELECT id, patient_id, device_id, alert_type, severity, message,
                       status, created_at
                FROM alerts
                ORDER BY created_at DESC
                LIMIT 1000
                """
            ),
            "staff": self.fetch_all(
                """
                SELECT id, full_name, role, email
                FROM users
                WHERE role IN ('doctor', 'nurse') AND status = 'active'
                """
            ),
            "chunks": self.fetch_all(
                """
                SELECT c.id, c.content, d.title
                FROM ai_document_chunks c
                JOIN ai_documents d ON d.id = c.document_id
                WHERE d.status = 'indexed'
                ORDER BY c.id DESC
                LIMIT 800
                """
            ),
        }

