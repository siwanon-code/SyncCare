# SyncCare Watch Monitoring Telemedicine

## MN637 FinalExam GraphRAG/CDSS Extension

SyncCare now includes a separate Clinical Decision Support System intelligence layer. The existing PHP/MySQL application remains the operational app, while `graphrag/` adds FastAPI, Neo4j Knowledge Graph construction, GraphRAG retrieval, Vanilla RAG baseline comparison, evaluation metrics, process-design documents, and an IEEE-style report scaffold.

### Architecture

```text
ESP32/Wearable Device
  -> PHP API
  -> MySQL Operational DB
  -> Python Graph Builder
  -> Neo4j Knowledge Graph
  -> FastAPI GraphRAG Service
  -> PHP GraphRAG CDSS Page
  -> Doctor/Nurse decision support
```

### What Was Added

- `graphrag/app/`: FastAPI API, Neo4j client, MySQL export, graph builder, Cypher retriever, Vanilla RAG baseline, GraphRAG engine, evaluator, schemas, and clinical safety guardrails.
- `graphrag/data/`: clinical rules, clinical triplets, evaluation questions, and ground-truth answers.
- `graphrag/scripts/`: MySQL export, triplet loading, demo graph seed, and evaluation runner.
- `graphrag/tests/`: validation, graph builder, retriever, and evaluator tests.
- `api/graphrag_query.php`: authenticated PHP adapter that calls FastAPI server-side.
- `public/pages/graphrag_demo.php`: doctor/nurse/admin CDSS demo UI with evidence rendering.
- `docs/final_exam/`: gap analysis, service blueprint, BPMN, wireframes, architecture, evaluation plan, and demo script.
- `docs/report/`: IEEE/Overleaf LaTeX report structure.

### Setup

1. Copy the environment template:

```bash
copy .env.example .env
```

2. Edit `.env` and change `NEO4J_PASSWORD`. Do not commit `.env`.

3. Start Neo4j and the GraphRAG API:

```bash
docker compose up -d --build
```

4. If running Python locally instead of Docker:

```bash
cd graphrag
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8001
```

### API Examples

Health:

```bash
curl http://localhost:8001/health
```

Build the graph:

```bash
curl -X POST http://localhost:8001/graph/build -H "Content-Type: application/json" -d "{\"include_mysql\":true,\"include_static_rules\":true}"
```

GraphRAG query:

```bash
curl -X POST http://localhost:8001/query -H "Content-Type: application/json" -d "{\"question\":\"Why is patient PT-2026-00125 high risk?\",\"patient_code\":\"PT-2026-00125\",\"mode\":\"graphrag\"}"
```

Vanilla RAG baseline:

```bash
curl -X POST http://localhost:8001/query/vanilla -H "Content-Type: application/json" -d "{\"question\":\"What should the system recommend when SpO2 is below 90?\",\"mode\":\"vanilla\"}"
```

Evaluation:

```bash
curl -X POST http://localhost:8001/evaluate
```

Evaluation output is saved to:

- `graphrag/evaluation_results.json`
- `graphrag/evaluation_results.csv`

### PHP Demo

1. Login as `doctor@synccare.local`, `nurse@synccare.local`, or `admin@synccare.local`.
2. Open `http://localhost/SyncCare/graphrag_demo.php`.
3. Ask: `Why is patient PT-2026-00125 high risk?`
4. Review the answer, clinical safety notice, confidence, and graph evidence path.

### Clinical Safety Notice

All GraphRAG/CDSS answers are for clinical decision support only. The system must not provide definitive diagnosis or treatment orders. If Neo4j evidence is missing or does not support the question, the response must say insufficient evidence.

### Secrets Notice

Do not commit real API keys, database passwords, Neo4j passwords, Hugging Face tokens, Gemini keys, OpenAI keys, or other credentials. Use `.env.example` as a placeholder template only.

SyncCare เป็นเว็บแอพสำหรับติดตามสุขภาพผู้ป่วยผ่าน Smart Watch โดยใช้ PHP 8, MySQL/MariaDB, Bootstrap 5, Chart.js และ ESP32 Arduino firmware ออกแบบให้รันบน XAMPP ได้ทันที

> หมายเหตุ: โปรเจกต์นี้เป็น MVP/prototype สำหรับการเรียนรู้และทดสอบระบบ ไม่ใช่อุปกรณ์แพทย์ production และยังไม่ผ่านการรับรองทางคลินิก

## วิธีติดตั้งบน XAMPP

1. ติดตั้ง XAMPP และเปิด Apache กับ MySQL
2. วางโฟลเดอร์โปรเจกต์ไว้ที่ `C:\xampp\htdocs\SyncCare`
3. เปิด phpMyAdmin ที่ `http://localhost/phpmyadmin`
4. Import ไฟล์ `database/sql/synccare_db.sql`
5. Import ไฟล์ `database/sql/seed.sql`
6. เปิดเว็บ `http://localhost/SyncCare`

ถ้าต้องการใช้ชื่อ path เป็นตัวพิมพ์เล็ก ให้เปลี่ยนชื่อโฟลเดอร์เป็น `synccare` แล้วเปิด `http://localhost/synccare`

## บัญชีทดสอบ

| Role | Email | Password |
|---|---|---|
| Admin | admin@synccare.local | admin123 |
| Doctor | doctor@synccare.local | doctor123 |
| Nurse | nurse@synccare.local | nurse123 |
| Patient | patient@synccare.local | patient123 |

## ความสามารถหลัก

- Login/logout ด้วย PHP session และ role-based access
- Dashboard แยกตาม role: `patient-dashboard.php`, `nurse-dashboard.php`, `doctor-dashboard.php`, `admin-dashboard.php`
- API dashboard แยกตาม role ใน `api/dashboards/` และตรวจสิทธิ์จาก PHP session เท่านั้น
- Admin Person Management สำหรับ Patient, Doctor, Nurse พร้อม create/edit/deactivate/reset password/assign care team
- Admin assign smart watch ให้ผู้ป่วย
- ESP32 ลงทะเบียนตัวเองด้วย MAC Address
- ESP32 ส่ง vital signs เข้า REST API ด้วย JSON
- JavaScript polling ทุก 5 วินาที
- Patient/Doctor/Nurse เห็นข้อมูลตามขอบเขตที่เกี่ยวข้อง
- Reports และ history chart

## ทดสอบ API ด้วย Postman

Device register:

```http
POST http://localhost/SyncCare/api/device_register.php
X-DEVICE-KEY: synccare-device-key-2026
Content-Type: application/json
```

```json
{
  "mac_address": "A4:B1:C2:D3:E4:F5",
  "device_name": "SyncCare Watch",
  "firmware_version": "1.0.0",
  "connection_type": "wifi"
}
```

Insert vitals:

```http
POST http://localhost/SyncCare/api/vitals_insert.php
X-DEVICE-KEY: synccare-device-key-2026
Content-Type: application/json
```

```json
{
  "mac_address": "A4:B1:C2:D3:E4:F5",
  "heart_rate": 72,
  "spo2": 98,
  "temperature": 36.6,
  "battery_level": 87,
  "fall_detected": 0,
  "motion_level": "low"
}
```

Login API:

```http
POST http://localhost/SyncCare/api/login.php
Content-Type: application/json
```

```json
{
  "email": "admin@synccare.local",
  "password": "admin123"
}
```

## ESP32 Firmware

เปิดไฟล์นี้ใน Arduino IDE:

```text
hardware/SyncCareWatchESP32/SyncCareWatchESP32.ino
```

แก้ค่าต่อไปนี้:

```cpp
const char* WIFI_SSID = "YOUR_WIFI_SSID";
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";
const char* SERVER_BASE_URL = "http://192.168.1.10/synccare";
```

ถ้าใช้ XAMPP ในเครื่องเดียวกับ IP `192.168.1.10` และโฟลเดอร์ชื่อ `SyncCare` ให้ตั้งเป็น:

```cpp
const char* SERVER_BASE_URL = "http://192.168.1.10/SyncCare";
```

Firmware จะ POST ไปที่:

- `/api/device_register.php` ตอน boot
- `/api/vitals_insert.php` ทุก 10 วินาที

ค่า sensor ใน MVP เป็นข้อมูลจำลอง ให้แทนที่ด้วย sensor จริง เช่น MAX30102, DS18B20/MLX90614 และ MPU6050 เมื่อทำ hardware จริง

## โครงสร้างสำคัญ

```text
app/Core/            MVC core: Database, Auth, Controller, View, Request, Response
app/Controllers/     Controller layer สำหรับ pages และ API business flow
app/Models/          Model layer สำหรับ database access
app/Views/           View templates
api/                 Native PHP REST API
app/Views/layout/   Layout, sidebar, navbar
public/assets/css/style.css Dashboard responsive styling
public/assets/js/           API helper, dashboard, patients, devices, alerts, reports
database/sql/                 Schema และ seed data
hardware/            ESP32 Arduino firmware
```

## MVC Architecture

โปรเจกต์ใช้ MVC แบบ lightweight สำหรับ XAMPP โดยไม่ใช้ Laravel หรือ framework ใหญ่:

- Model: `app/Models/*` รับผิดชอบ query/database access
- View: `app/Views/*` และ layout ใน `app/Views/layout/*` รับผิดชอบ HTML/UI
- Controller: `app/Controllers/*` รับ request, ตรวจสิทธิ์, เรียก model และส่ง response
- Entry points: ไฟล์ที่ root และ `api/*.php` เป็น route/adapter บาง ๆ เพื่อรักษา URL เดิม

ตัวอย่าง flow:

```text
api/login.php -> App\Controllers\AuthController::login() -> App\Models\User -> JSON response
patient-dashboard.php -> App\Controllers\PageController::roleDashboard() -> app/Views/pages/role-dashboard.php
api/dashboards/patient_dashboard.php -> App\Controllers\DashboardController::patient()
```

## Admin Person Management

Admin ใช้เมนูเหล่านี้เพื่อจัดการบุคคล:

- `users.php`: ดู users ทั้งหมด, filter role/status, reset password, deactivate
- `patients.php` และ `patient-form.php`: เพิ่ม/แก้ไข Patient และ assign doctor/nurse
- `doctors.php` และ `doctor-form.php`: เพิ่ม/แก้ไข Doctor
- `nurses.php` และ `nurse-form.php`: เพิ่ม/แก้ไข Nurse

API ที่เกี่ยวข้อง:

- `api/admin/patients.php`
- `api/admin/doctors.php`
- `api/admin/nurses.php`
- `api/admin/users.php`
- `api/admin/assign_care_team.php`
- `api/admin/reset_password.php`
- `api/admin/deactivate_user.php`

ข้อมูลถูกแยกเป็น `users`, `user_profiles`, `patients`, และ `staff_profiles` โดยยังคง compatibility กับหน้าจอเดิมของ MVP

## Security MVP

- ใช้ PDO prepared statements
- ใช้ `password_hash()` และ `password_verify()`
- API device ตรวจ `X-DEVICE-KEY`
- API ส่วนผู้ใช้ต้องมี session
- Escape output ผ่าน helper `e()`
- Enforce RBAC ฝั่ง backend ด้วย `requireRole()`, `canAccessPatient()`, `canManageDevice()` และ `canResolveAlert()`
- Sidebar/menu แยกตาม role เพื่อ UX แต่ backend ยังตรวจสิทธิ์ซ้ำทุกหน้าและทุก API
- `vital_signs` ไม่แก้ไข/ลบโดยตรง ถ้าข้อมูลผิดให้ mark invalid ผ่าน `api/mark_vital_invalid.php`
- Alerts รองรับ `open`, `acknowledged`, `escalated`, `resolved`
- บันทึก audit log สำหรับ login/logout, user changes, device actions, alert actions, notes, settings และ mark vital invalid

ควรเพิ่ม HTTPS, stronger API key rotation, audit policy, privacy consent และ clinical validation ก่อนใช้จริง

## Telemedicine WebRTC

SyncCare now includes real browser-based video calling with WebRTC.

- Page: `telemedicine.php`
- Room: `telemedicine-room.php?session_id=1`
- Session API: `api/telemedicine_sessions.php`
- Signaling API: `api/telemedicine_signal.php`
- Signaling table: `telemedicine_signals`

How to test on one machine:

1. Open one browser profile and login as `doctor@synccare.local`.
2. Open `http://localhost/SyncCare/telemedicine.php`.
3. Open the consultation room and press the call button.
4. Open another browser profile/incognito window and login as `patient@synccare.local`.
5. Open the same room URL and press the call button.
6. Allow camera and microphone permissions in both browsers.

Notes:

- `localhost` allows camera/microphone without HTTPS in modern browsers.
- For real internet usage, use HTTPS.
- STUN is configured in JavaScript for basic NAT traversal.
- For reliable calls across strict NAT/firewalls, deploy a TURN server such as Coturn and add it to `public/assets/js/telemedicine-room.js`.

## SyncCare AI Chat Widget

ระบบมี chat-widget สำหรับผู้ใช้ที่ login แล้วทุก role โดยตอบจากข้อมูล local ก่อนเสมอ และแยกข้อมูลตามสิทธิ์ของ user จาก PHP session

- Widget: แสดงมุมล่างขวาของทุกหน้าหลัง login
- Chat API: `api/ai_chat.php`
- History API: `api/ai_history.php`
- Admin Knowledge Page: `ai-knowledge.php`
- Admin Document API: `api/admin/ai_documents.php`
- Admin AI Settings API: `api/admin/ai_settings.php`

การทำงาน:

1. ค้นข้อมูล local จากฐานข้อมูล SyncCare ตาม role scope เช่น patient เห็นเฉพาะตัวเอง, doctor/nurse เห็นเฉพาะผู้ป่วยที่รับผิดชอบ
2. ค้นเอกสาร PDF/TXT ที่ Admin upload และ index ไว้ใน `ai_documents` / `ai_document_chunks`
3. ถ้าไม่พบข้อมูล local และมี `AI_HF_API_TOKEN` ระบบจะ fallback ไป Hugging Face Inference API
4. ประวัติคำถามถูกเก็บแยก user ใน `ai_chat_messages`

หมายเหตุ:

- PDF extraction ใน MVP รองรับ text-based PDF แบบ best-effort ถ้าเป็น scanned PDF ต้องใช้ OCR เพิ่ม
- ค่า Hugging Face token, model และ local threshold ตั้งค่าได้ที่หน้า `ai-knowledge.php`
- ไม่ควรใส่ข้อมูลลับทางการแพทย์ในคำถาม fallback หากยังไม่ได้ประเมิน privacy/compliance สำหรับ production
