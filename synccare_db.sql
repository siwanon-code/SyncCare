-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: May 01, 2026 at 04:42 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `synccare_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `ai_chat_messages`
--

CREATE TABLE `ai_chat_messages` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `user_role` enum('admin','doctor','nurse','patient') NOT NULL,
  `question` text NOT NULL,
  `answer` mediumtext NOT NULL,
  `source_type` enum('local','huggingface','hybrid','system') DEFAULT 'local',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ai_chat_messages`
--

INSERT INTO `ai_chat_messages` (`id`, `user_id`, `user_role`, `question`, `answer`, `source_type`, `created_at`) VALUES
(1, 1, 'admin', 'สรุปจำนวนผู้ป่วยในระบบ', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1', 'system', '2026-04-29 00:12:48'),
(2, 2, 'doctor', 'ผู้ป่วยของฉันมีความเสี่ยงอะไรบ้าง', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Patient John Smith (PT-2026-00125), risk green, latest HR 72 bpm, SpO2 98%, Temp 36.6 C at 2026-04-28 15:49:16.\n- Patient Test Patient175023 (PT-175023), risk green, latest HR -- bpm, SpO2 --%, Temp -- C at --.', 'system', '2026-04-29 00:12:59'),
(3, 1, 'admin', 'DEVICE_API_KEY ใช้ทำอะไร', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1\n\nเอกสารที่เกี่ยวข้อง:\n- AI Upload Test: ﻿SyncCare AI test document: DEVICE_API_KEY is used by smart watches. Patients can only see their own health data.', 'system', '2026-04-29 00:14:06'),
(4, 1, 'admin', 'DEVICE_API_KEY ใช้ทำอะไร', 'ตอบจากข้อมูลในระบบ SyncCare เป็นหลัก:\n\nข้อมูลตามสิทธิ์ของคุณ:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1\n\nข้อมูลจากเอกสารที่เกี่ยวข้อง:\n\n- AI Upload Test: ﻿SyncCare AI test document: DEVICE_API_KEY is used by smart watches. Patients can only see their own health data.\n\nสรุป: ﻿SyncCare AI test document: DEVICE_API_KEY is used by smart watches. Patients can only see their own health data.', 'local', '2026-04-29 00:15:09'),
(5, 1, 'admin', 'สรุปจำนวนผู้ป่วยในระบบ', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1', 'system', '2026-04-29 00:16:24'),
(6, 1, 'admin', 'แนะนำร้านอาหารหน่อย', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1', 'system', '2026-04-29 00:28:10'),
(7, 1, 'admin', 'แนะนำร้านอาหารหน่อย', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare ครับ หากต้องการให้ตอบคำถามทั่วไป เช่น ร้านอาหาร ให้ตั้งค่า Hugging Face API Token ที่หน้า AI Knowledge ก่อน', 'local', '2026-04-29 00:29:18'),
(8, 1, 'admin', 'สรุปจำนวนผู้ป่วยในระบบ', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1', 'system', '2026-04-29 00:29:18'),
(9, 1, 'admin', 'แนะนำร้านอาหารหน่อย', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare ครับ หากต้องการให้ตอบคำถามทั่วไป เช่น ร้านอาหาร ให้ตั้งค่า Hugging Face API Token ที่หน้า AI Knowledge ก่อน', 'local', '2026-04-29 00:33:30'),
(10, 1, 'admin', 'แนะนำร้านอาหารหน่อย', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare ครับ หากต้องการให้ตอบคำถามทั่วไป เช่น ร้านอาหาร ให้ตั้งค่า Hugging Face API Token ที่หน้า AI Knowledge ก่อน', 'local', '2026-04-29 00:34:00'),
(11, 1, 'admin', 'แนะนำร้านอาหารหน่อย', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare ครับ หากต้องการให้ตอบคำถามทั่วไป เช่น ร้านอาหาร ให้ตั้งค่า Hugging Face API Token ที่หน้า AI Knowledge ก่อน', 'local', '2026-04-29 00:34:11'),
(12, 1, 'admin', 'มีผู้ป่วยกี่คน', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1', 'system', '2026-04-29 00:34:37'),
(13, 1, 'admin', 'มีผู้ป่วยกี่คน', 'มีผู้ป่วยทั้งหมด 2 คนในระบบครับ', 'system', '2026-04-29 00:37:28'),
(14, 2, 'doctor', 'มีผู้ป่วยกี่คน', 'คุณมีผู้ป่วยที่รับผิดชอบ 2 คนครับ', 'system', '2026-04-29 00:37:29'),
(15, 1, 'admin', 'มีอุปกรณ์ทั้งหมดกี่เครื่อง', 'มีอุปกรณ์ทั้งหมด 1 เครื่องในระบบครับ', 'system', '2026-04-29 00:37:29'),
(16, 1, 'admin', 'มีหมอกี่คน', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare ครับ หากต้องการให้ตอบคำถามทั่วไป เช่น ร้านอาหาร ให้ตั้งค่า Hugging Face API Token ที่หน้า AI Knowledge ก่อน', 'local', '2026-04-29 00:38:57'),
(17, 1, 'admin', 'มีหมอกี่คน', 'มีหมอทั้งหมด 2 คนในระบบครับ', 'system', '2026-04-29 00:39:49'),
(18, 1, 'admin', 'มีพยาบาลกี่คน', 'มีพยาบาลทั้งหมด 2 คนในระบบครับ', 'system', '2026-04-29 00:39:49'),
(19, 1, 'admin', 'แนะนำร้านอาหารหน่อย', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare ครับ หากต้องการให้ตอบคำถามทั่วไป เช่น ร้านอาหาร ให้ตั้งค่า Hugging Face API Token ที่หน้า AI Knowledge ก่อน', 'system', '2026-04-29 00:39:49'),
(20, 1, 'admin', 'แนะนำโรงพยาบาลให้หน่อย', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1', 'system', '2026-04-29 00:40:33'),
(21, 1, 'admin', 'แนะนำโรงพยาบาลให้หน่อย', 'จากข้อมูลในระบบที่คุณมีสิทธิ์เข้าถึง:\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1\n- Open alerts: 1', 'system', '2026-04-29 00:44:22'),
(22, 1, 'admin', 'แนะนำโรงพยาบาลให้หน่อย', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare ครับ หากต้องการให้ตอบคำถามทั่วไป เช่น ร้านอาหาร ให้ตั้งค่า Hugging Face API Token ที่หน้า AI Knowledge ก่อน', 'system', '2026-04-29 00:45:12'),
(23, 1, 'admin', 'มีพยาบาลกี่คน', 'มีพยาบาลทั้งหมด 2 คนในระบบครับ', 'system', '2026-04-29 00:45:12'),
(24, 1, 'admin', 'มีผู้ป่วยกี่คน', 'มีผู้ป่วยทั้งหมด 2 คนในระบบครับ', 'system', '2026-04-29 00:49:17'),
(25, 1, 'admin', 'มีหมอกี่คน', 'มีหมอทั้งหมด 2 คนในระบบครับ', 'system', '2026-04-29 00:49:18'),
(26, 1, 'admin', 'มีพยาบาลกี่คน', 'มีพยาบาลทั้งหมด 2 คนในระบบครับ', 'system', '2026-04-29 00:49:18'),
(27, 1, 'admin', 'มี alert เปิดกี่รายการ', 'พบข้อมูลที่เกี่ยวข้องตามสิทธิ์ของคุณครับ\n- Admin scope: can view system summary, users, devices, alerts, reports and audit logs.\n- System users: 7\n- Patients: 2\n- Devices: 1', 'system', '2026-04-29 00:49:18'),
(28, 1, 'admin', 'มีผู้ป่วยความเสี่ยงแดงกี่คน', 'มีผู้ป่วยความเสี่ยง red ทั้งหมด 0 คนในระบบครับ', 'system', '2026-04-29 00:49:18'),
(29, 1, 'admin', 'แนะนำโรงพยาบาลให้หน่อย', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare และยังไม่ได้ตั้งค่า Hugging Face API Token ครับ', 'system', '2026-04-29 00:49:18'),
(30, 1, 'admin', 'แนะนำร้านอาหารหน่อย', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare และยังไม่ได้ตั้งค่า Hugging Face API Token ครับ', 'system', '2026-04-29 00:49:18'),
(31, 1, 'admin', 'มีโรงพยาบาลกี่แห่ง', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare และยังไม่ได้ตั้งค่า Hugging Face API Token ครับ', 'system', '2026-04-29 00:49:18'),
(32, 2, 'doctor', 'มีผู้ป่วยกี่คน', 'คุณมีผู้ป่วยที่รับผิดชอบ 2 คนครับ', 'system', '2026-04-29 00:49:41'),
(33, 1, 'admin', 'มี alert เปิดกี่รายการ', 'มี alert ที่ยังเปิดอยู่ 1 รายการครับ', 'system', '2026-04-29 00:49:41'),
(34, 2, 'doctor', 'มีผู้ใช้กี่บัญชี', 'ข้อมูลจำนวนผู้ใช้ทั้งหมดดูได้เฉพาะผู้ดูแลระบบครับ', 'system', '2026-04-29 00:49:41'),
(35, 1, 'admin', 'มีอุปกรณ์กี่เครื่อง', 'มีอุปกรณ์ทั้งหมด 1 เครื่องในระบบครับ', 'system', '2026-04-29 00:49:41'),
(36, 2, 'doctor', 'มี alert เปิดกี่รายการ', 'มี alert ที่ยังเปิดอยู่ในขอบเขตสิทธิ์ของคุณ 1 รายการครับ', 'system', '2026-04-29 00:49:41'),
(37, 1, 'admin', 'มีผู้ใช้กี่บัญชี', 'มีผู้ใช้ทั้งหมด 7 บัญชีในระบบครับ', 'system', '2026-04-29 00:49:41'),
(38, 1, 'admin', 'มีโรงพยาบาลกี่แห่ง', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare และยังไม่ได้ตั้งค่า Hugging Face API Token ครับ', 'system', '2026-04-29 01:12:50'),
(39, 1, 'admin', 'มีโรงพยาบาลกี่แห่ง', '', 'huggingface', '2026-04-29 01:18:13'),
(40, 1, 'admin', 'Hugging Face คืออะไร', 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare และยังไม่ได้ตั้งค่า Hugging Face API Token ครับ', 'system', '2026-04-29 01:19:11'),
(41, 1, 'admin', 'Hugging Face คืออะไร', 'เชื่อมต่อ Hugging Face Router ไม่สำเร็จ: curl_error: Operation timed out after 25007 milliseconds with 0 bytes received', 'system', '2026-04-29 01:22:17'),
(42, 1, 'admin', 'Hugging Face คืออะไร', 'เชื่อมต่อ Hugging Face Router ไม่สำเร็จ: curl_error: Operation timed out after 25010 milliseconds with 0 bytes received', 'system', '2026-04-29 01:37:28'),
(43, 1, 'admin', 'Hugging Face คืออะไร', 'Hugging Face (ฮักกิ้ง เฟซ) คือบริษัทและแพลตฟอร์มออนไลน์ที่ให้บริการด้านปัญญาประดิษฐ์ (AI) โดยเฉพาะในเรื่องของโมเดลภาษา (language models) และการประมวลผลภาษาธรรมชาติ (NLP)  \n\n**จุดเด่นหลักของ Hugging Face**  \n1. **🤗 Transformers** – ไลบรารีโอเพ่นซอร์สที่รวบรวมโมเดล Transformer (เช่น BERT, GPT, T5 ฯลฯ) ให้คุณดาวน์โหลดและใช้งานได้ง่ายใน Python  \n2. **Model Hub** – คลังโมเดลออนไลน์ที่ผู้พัฒนาและนักวิจัยอัปโหลดโมเดลพร้อมเอกสารอธิบาย ทำให้คุณสามารถค้นหาและนำโมเดลที่ต้องการมาใช้โดยไม่ต้องฝึกจากศูนย์  \n3. **Datasets** – คลังข้อมูลชุดต่าง ๆ สำหรับการฝึกและทดสอบโมเดล NLP, CV, Audio ฯลฯ  \n4. **Spaces** – แพลตฟอร์มโฮสต์แอป AI (เช่น chatbot, แปลงข้อความเป็นภาพ) ที่คุณสร้างด้วย Streamlit, Gradio หรืออื่น ๆ แล้วแชร์ให้คนอื่นใช้ง', 'huggingface', '2026-04-29 01:53:03'),
(44, 1, 'admin', 'Hugging Face คืออะไร', 'Hugging Face คือบริษัทและแพลตฟอร์มออนไลน์ที่ให้บริการด้านปัญญาประดิษฐ์ (AI) โดยเฉพาะโมเดลภาษา (language models) และโมเดลอื่น ๆ สำหรับการประมวลผลภาษาธรรมชาติ (NLP) – เช่น การแปลภาษา, การสรุปข้อความ, การสร้างข้อความ, การวิเคราะห์อารมณ์ ฯลฯ  \n\nคุณลักษณะหลักของ Hugging Face ได้แก่  \n\n1. **🤗 Transformers** – ไลบรารีโอเพ่นซอร์สที่รวบรวมโมเดล Transformer (เช่น BERT, GPT, T5) จากหลายแหล่งและทำให้ใช้งานง่ายใน Python, PyTorch, TensorFlow ฯลฯ  \n2. **🤗 Hub** – ที่เก็บโมเดลและชุดข้อมูล (datasets) ที่ผู้ใช้สามารถดาวน์โหลดหรืออัปโหลดโมเดลของตนเองได้ฟรี  \n3. **🤗 Spaces** – แพลตฟอร์มโฮสต์แอปพลิเคชัน AI แบบง่าย (เช่น Gradio) เพื่อให้ผู้ใช้สามารถสร้างและแชร์ demo ของโมเดลได้โดยไม่ต้องตั้งเซิร์ฟเวอร์เอง  \n4. **🤗 Datasets** – ไลบรารีที่ให้', 'huggingface', '2026-04-29 01:57:17'),
(45, 1, 'admin', 'GPT ล่ะคืออะไร', 'GPT (Generative Pre‑trained Transformer) คือโมเดลปัญญาประดิษฐ์ที่ถูกฝึกด้วยข้อมูลข้อความจำนวนมากเพื่อให้สามารถสร้างและทำความเข้าใจภาษาได้อย่างเป็นธรรมชาติ  \n\n- **Generative**: สามารถสร้างข้อความใหม่ที่สอดคล้องกับบริบท  \n- **Pre‑trained**: ก่อนนำไปใช้จริง โมเดลจะได้รับการฝึกบนข้อมูลทั่วไปหลายประเภท ทำให้มีความรู้พื้นฐานกว้างขวาง  \n- **Transformer**: ใช้สถาปัตยกรรม “Transformer” ที่ทำงานด้วยกลไก attention เพื่อจับความสัมพันธ์ระหว่างคำในประโยคได้อย่างมีประสิทธิภาพ  \n\nด้วยคุณสมบัติเหล่านี้ GPT สามารถทำงานหลายอย่าง เช่น ตอบคำถาม สรุปข้อความ เขียนบทความ แปลภาษา หรือช่วยโค้ดโปรแกรม เป็นต้น.', 'huggingface', '2026-04-29 01:57:41'),
(46, 1, 'admin', 'มีผู้ใช้กี่บัญชี', 'มีผู้ใช้ทั้งหมด 7 บัญชีในระบบครับ', 'system', '2026-04-29 01:58:00'),
(47, 1, 'admin', 'มีใครบ้าง', 'ขออภัยครับ/ค่ะ คุณต้องการทราบข้อมูลเกี่ยวกับใครหรือเรื่องอะไรบ้าง? กรุณาให้รายละเอียดเพิ่มเติมเพื่อให้ฉันช่วยได้ตรงจุดมากขึ้นนะครับ/ค่ะ.', 'huggingface', '2026-04-29 01:58:09'),
(48, 2, 'doctor', 'มีผู้ป่วยกี่คน', 'คุณมีผู้ป่วยที่รับผิดชอบ 2 คนครับ', 'system', '2026-04-29 02:00:00'),
(49, 1, 'admin', 'มีผู้ใช้กี่บัญชี', 'มีผู้ใช้ทั้งหมด 7 บัญชีในระบบครับ', 'system', '2026-04-29 02:00:00'),
(50, 2, 'doctor', 'มีใครบ้าง', 'รายชื่อผู้ป่วยตามสิทธิ์ของคุณ\n- John Smith (PT-2026-00125, risk green)\n- Test Patient175023 (PT-175023, risk green)', 'system', '2026-04-29 02:00:00'),
(51, 1, 'admin', 'มีใครบ้าง', 'รายชื่อผู้ใช้ในระบบ\n- System Administrator (admin, admin@synccare.local, active)\n- Dr. Sarah Johnson (doctor, doctor@synccare.local, active)\n- Test Doctor175023 (doctor, doctor175023@synccare.local, active)\n- Nurse Emily Carter (nurse, nurse@synccare.local, active)\n- Test Nurse175023 (nurse, nurse175023@synccare.local, active)\n- John Smith (patient, patient@synccare.local, active)\n- Test Patient175023 (patient, patient175023@synccare.local, active)', 'system', '2026-04-29 02:00:00'),
(52, 1, 'admin', 'รายชื่อหมอมีใครบ้าง', 'รายชื่อหมอในระบบ\n- Dr. Sarah Johnson (doctor@synccare.local, active)\n- Test Doctor175023 (doctor175023@synccare.local, active)', 'system', '2026-04-29 02:00:00'),
(53, 1, 'admin', 'มีผู้ใช้กี่บัญชี', 'มีผู้ใช้ทั้งหมด 7 บัญชีในระบบครับ', 'system', '2026-04-29 02:01:42'),
(54, 1, 'admin', 'มีใครบ้าง', 'รายชื่อผู้ใช้ในระบบ\n- System Administrator (admin, admin@synccare.local, active)\n- Dr. Sarah Johnson (doctor, doctor@synccare.local, active)\n- Test Doctor175023 (doctor, doctor175023@synccare.local, active)\n- Nurse Emily Carter (nurse, nurse@synccare.local, active)\n- Test Nurse175023 (nurse, nurse175023@synccare.local, active)\n- John Smith (patient, patient@synccare.local, active)\n- Test Patient175023 (patient, patient175023@synccare.local, active)', 'system', '2026-04-29 02:01:50'),
(55, 1, 'admin', 'สภาพอากาศวันนี้เป็นอย่างไร', 'ขออภัยค่ะ ฉันไม่สามารถดึงข้อมูลสภาพอากาศแบบเรียลไทม์ได้ในขณะนี้ แนะนำให้ตรวจสอบผ่านแอปพิเซอร์สภาพอากาศหรือเว็บไซต์พยากรณ์อากาศที่คุณเชื่อถือได้ค่ะ.', 'huggingface', '2026-04-29 02:12:27'),
(56, 1, 'admin', 'GraphRAG CDSS ใช้ทำอะไร', 'GraphRAG CDSS (Clinical Decision Support System) เป็นระบบที่ใช้เทคนิค **Graph‑RAG** (Retrieval‑Augmented Generation บนกราฟ) เพื่อช่วยแพทย์และผู้ให้บริการสุขภาพในการตัดสินใจทางคลินิก โดยทำงานหลัก ๆ ดังนี้  \n\n1. **ดึงข้อมูลจากแหล่งความรู้หลายแหล่ง** – เช่น ฐานข้อมูลทางการแพทย์, งานวิจัย, แนวทางการรักษา (guidelines) และบันทึกผู้ป่วย  \n2. **สร้างกราฟความสัมพันธ์** – เชื่อมโยงข้อมูลเช่น โรค‑อาการ‑ยาต่าง ๆ, ผลข้างเคียง, ปัจจัยเสี่ยง ฯลฯ เพื่อให้เห็นความเชื่อมโยงเชิงโครงสร้าง  \n3. **สร้างคำตอบหรือข้อแนะนำ** – โมเดลภาษาจะใช้ข้อมูลที่ดึงมาและกราฟที่สร้างขึ้นมาผสมผสาน เพื่อให้คำแนะนำการ', 'huggingface', '2026-05-01 13:34:51'),
(57, 1, 'admin', 'มีหมอกี่คน', 'มีหมอทั้งหมด 6 คนในระบบครับ', 'system', '2026-05-01 14:15:04'),
(58, 1, 'admin', 'ผู้ป่วยเคสสีแดงมีกี่คน', 'มีผู้ป่วยความเสี่ยง red ทั้งหมด 6 คนในระบบครับ', 'system', '2026-05-01 14:15:30');

-- --------------------------------------------------------

--
-- Table structure for table `ai_documents`
--

CREATE TABLE `ai_documents` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `original_filename` varchar(255) NOT NULL,
  `stored_filename` varchar(255) DEFAULT NULL,
  `mime_type` varchar(120) DEFAULT NULL,
  `file_size` int(11) DEFAULT 0,
  `status` enum('indexed','failed') DEFAULT 'indexed',
  `uploaded_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `ai_document_chunks`
--

CREATE TABLE `ai_document_chunks` (
  `id` int(11) NOT NULL,
  `document_id` int(11) NOT NULL,
  `chunk_index` int(11) NOT NULL,
  `content` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `alerts`
--

CREATE TABLE `alerts` (
  `id` int(11) NOT NULL,
  `patient_id` int(11) DEFAULT NULL,
  `device_id` int(11) DEFAULT NULL,
  `alert_type` enum('heart_rate','spo2','temperature','fall','battery','connection','system') NOT NULL,
  `severity` enum('green','yellow','red') NOT NULL,
  `message` text DEFAULT NULL,
  `status` enum('open','acknowledged','escalated','resolved') DEFAULT 'open',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL,
  `resolved_by` int(11) DEFAULT NULL,
  `acknowledged_by` int(11) DEFAULT NULL,
  `acknowledged_at` datetime DEFAULT NULL,
  `escalated_by` int(11) DEFAULT NULL,
  `escalated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `alerts`
--

INSERT INTO `alerts` (`id`, `patient_id`, `device_id`, `alert_type`, `severity`, `message`, `status`, `created_at`, `resolved_at`, `resolved_by`, `acknowledged_by`, `acknowledged_at`, `escalated_by`, `escalated_at`) VALUES
(1, 1, 1, 'system', 'green', 'Vitals stable and device connected', 'resolved', '2026-04-28 08:24:16', NULL, NULL, NULL, NULL, NULL, NULL),
(2, 1, 1, 'battery', 'yellow', 'Battery reminder: charge device after monitoring session', 'open', '2026-04-28 08:37:16', NULL, NULL, NULL, NULL, NULL, NULL),
(3, 1, 1, 'system', 'green', 'Demo baseline check complete for PT-2026-00125. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(4, 3, 2, 'system', 'green', 'Demo baseline check complete for PT-2026-00126. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(5, 4, 3, 'system', 'green', 'Demo baseline check complete for PT-2026-00127. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(6, 5, 4, 'system', 'green', 'Demo baseline check complete for PT-2026-00128. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(7, 6, 5, 'system', 'green', 'Demo baseline check complete for PT-2026-00129. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(8, 7, 6, 'system', 'green', 'Demo baseline check complete for PT-2026-00130. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(9, 8, 7, 'system', 'green', 'Demo baseline check complete for PT-2026-00131. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(10, 9, 8, 'system', 'green', 'Demo baseline check complete for PT-2026-00132. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(11, 10, 9, 'system', 'green', 'Demo baseline check complete for PT-2026-00133. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(12, 11, 10, 'system', 'green', 'Demo baseline check complete for PT-2026-00134. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(13, 12, 11, 'system', 'green', 'Demo baseline check complete for PT-2026-00135. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(14, 13, 12, 'system', 'green', 'Demo baseline check complete for PT-2026-00136. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(15, 14, 13, 'system', 'green', 'Demo baseline check complete for PT-2026-00137. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(16, 15, 14, 'system', 'green', 'Demo baseline check complete for PT-2026-00138. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(17, 16, 15, 'system', 'green', 'Demo baseline check complete for PT-2026-00139. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(18, 17, 16, 'system', 'green', 'Demo baseline check complete for PT-2026-00140. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(19, 18, 17, 'system', 'green', 'Demo baseline check complete for PT-2026-00141. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(20, 19, 18, 'system', 'green', 'Demo baseline check complete for PT-2026-00142. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(21, 20, 19, 'system', 'green', 'Demo baseline check complete for PT-2026-00143. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(22, 21, 20, 'system', 'green', 'Demo baseline check complete for PT-2026-00144. Device connected and monitored.', 'resolved', '2026-05-01 00:05:00', NULL, NULL, NULL, NULL, NULL, NULL),
(34, 1, 1, 'heart_rate', 'red', 'Heart rate requires review: 125 bpm for PT-2026-00125', 'open', '2026-05-01 01:55:00', NULL, NULL, NULL, NULL, NULL, NULL),
(35, 3, 2, 'heart_rate', 'yellow', 'Heart rate requires review: 108 bpm for PT-2026-00126', 'acknowledged', '2026-05-01 01:55:00', NULL, NULL, NULL, NULL, NULL, NULL),
(36, 8, 7, 'heart_rate', 'yellow', 'Heart rate requires review: 118 bpm for PT-2026-00131', 'acknowledged', '2026-05-01 01:55:00', NULL, NULL, NULL, NULL, NULL, NULL),
(37, 10, 9, 'heart_rate', 'yellow', 'Heart rate requires review: 55 bpm for PT-2026-00133', 'acknowledged', '2026-05-01 01:55:00', NULL, NULL, NULL, NULL, NULL, NULL),
(38, 12, 11, 'heart_rate', 'red', 'Heart rate requires review: 132 bpm for PT-2026-00135', 'open', '2026-05-01 01:55:00', NULL, NULL, NULL, NULL, NULL, NULL),
(39, 17, 16, 'heart_rate', 'yellow', 'Heart rate requires review: 105 bpm for PT-2026-00140', 'acknowledged', '2026-05-01 01:55:00', NULL, NULL, NULL, NULL, NULL, NULL),
(40, 19, 18, 'heart_rate', 'yellow', 'Heart rate requires review: 103 bpm for PT-2026-00142', 'acknowledged', '2026-05-01 01:55:00', NULL, NULL, NULL, NULL, NULL, NULL),
(41, 1, 1, 'spo2', 'red', 'SpO2 requires review: 88% for PT-2026-00125', 'open', '2026-05-01 01:56:00', NULL, NULL, NULL, NULL, NULL, NULL),
(42, 3, 2, 'spo2', 'yellow', 'SpO2 requires review: 93% for PT-2026-00126', 'acknowledged', '2026-05-01 01:56:00', NULL, NULL, NULL, NULL, NULL, NULL),
(43, 8, 7, 'spo2', 'red', 'SpO2 requires review: 86% for PT-2026-00131', 'open', '2026-05-01 01:56:00', NULL, NULL, NULL, NULL, NULL, NULL),
(44, 12, 11, 'spo2', 'yellow', 'SpO2 requires review: 92% for PT-2026-00135', 'acknowledged', '2026-05-01 01:56:00', NULL, NULL, NULL, NULL, NULL, NULL),
(45, 15, 14, 'spo2', 'yellow', 'SpO2 requires review: 92% for PT-2026-00138', 'acknowledged', '2026-05-01 01:56:00', NULL, NULL, NULL, NULL, NULL, NULL),
(46, 17, 16, 'spo2', 'yellow', 'SpO2 requires review: 94% for PT-2026-00140', 'acknowledged', '2026-05-01 01:56:00', NULL, NULL, NULL, NULL, NULL, NULL),
(47, 21, 20, 'spo2', 'red', 'SpO2 requires review: 89% for PT-2026-00144', 'open', '2026-05-01 01:56:00', NULL, NULL, NULL, NULL, NULL, NULL),
(48, 3, 2, 'temperature', 'yellow', 'Temperature requires review: 37.7 C for PT-2026-00126', 'acknowledged', '2026-05-01 01:57:00', NULL, NULL, NULL, NULL, NULL, NULL),
(49, 6, 5, 'temperature', 'yellow', 'Temperature requires review: 37.9 C for PT-2026-00129', 'acknowledged', '2026-05-01 01:57:00', NULL, NULL, NULL, NULL, NULL, NULL),
(50, 8, 7, 'temperature', 'red', 'Temperature requires review: 38.4 C for PT-2026-00131', 'open', '2026-05-01 01:57:00', NULL, NULL, NULL, NULL, NULL, NULL),
(51, 17, 16, 'temperature', 'red', 'Temperature requires review: 39.0 C for PT-2026-00140', 'open', '2026-05-01 01:57:00', NULL, NULL, NULL, NULL, NULL, NULL),
(52, 19, 18, 'temperature', 'yellow', 'Temperature requires review: 37.8 C for PT-2026-00142', 'acknowledged', '2026-05-01 01:57:00', NULL, NULL, NULL, NULL, NULL, NULL),
(55, 5, 4, 'fall', 'red', 'Fall detected by SyncCare Watch for PT-2026-00128', 'open', '2026-05-01 01:58:00', NULL, NULL, NULL, NULL, NULL, NULL),
(56, 13, 12, 'battery', 'yellow', 'Device battery low: 18% for PT-2026-00136', 'open', '2026-05-01 01:59:00', NULL, NULL, NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `action` varchar(100) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `ip_address` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `user_id`, `action`, `description`, `ip_address`, `created_at`) VALUES
(1, 1, 'login', 'User logged in', '::1', '2026-04-28 08:49:33'),
(2, 1, 'assign_device', 'Assigned device 1 to patient 1', '::1', '2026-04-28 08:50:44'),
(3, 2, 'login', 'User logged in', '::1', '2026-04-28 08:52:37'),
(4, 3, 'login', 'User logged in', '::1', '2026-04-28 08:53:44'),
(5, 4, 'login', 'User logged in', '::1', '2026-04-28 08:54:13'),
(6, 4, 'login', 'User logged in', '::1', '2026-04-28 09:22:24'),
(7, 4, 'login', 'User logged in', '::1', '2026-04-28 09:22:34'),
(8, 4, 'login', 'User logged in', '::1', '2026-04-28 09:32:45'),
(9, 4, 'logout', 'User logged out', '::1', '2026-04-28 09:35:41'),
(10, 1, 'login', 'User logged in', '::1', '2026-04-28 09:35:44'),
(11, 1, 'logout', 'User logged out', '::1', '2026-04-28 09:36:49'),
(12, 2, 'login', 'User logged in', '::1', '2026-04-28 09:37:01'),
(13, 2, 'logout', 'User logged out', '::1', '2026-04-28 09:37:24'),
(14, 1, 'login', 'User logged in', '::1', '2026-04-28 09:51:28'),
(15, 2, 'login', 'User logged in', '::1', '2026-04-28 09:51:37'),
(16, 1, 'login', 'User logged in', '::1', '2026-04-28 10:00:02'),
(17, 1, 'login', 'User logged in', '::1', '2026-04-28 10:03:29'),
(18, 1, 'login', 'User logged in', '::1', '2026-04-28 10:04:17'),
(19, 4, 'login', 'User logged in', '::1', '2026-04-28 10:50:03'),
(20, 3, 'login', 'User logged in', '::1', '2026-04-28 10:50:03'),
(21, 2, 'login', 'User logged in', '::1', '2026-04-28 10:50:03'),
(22, 1, 'login', 'User logged in', '::1', '2026-04-28 10:50:23'),
(23, 1, 'create_doctor', 'Admin created doctor DOC-175023', '::1', '2026-04-28 10:50:23'),
(24, 1, 'create_nurse', 'Admin created nurse NUR-175023', '::1', '2026-04-28 10:50:23'),
(25, 1, 'create_patient', 'Admin created patient PT-175023', '::1', '2026-04-28 10:50:23'),
(26, 1, 'assign device', 'Assigned device 1 to patient 1', '::1', '2026-04-28 10:50:23'),
(27, 1, 'login', 'User logged in', '::1', '2026-04-28 10:59:04'),
(28, 1, 'login', 'User logged in', '::1', '2026-04-28 11:06:19'),
(29, 1, 'logout', 'User logged out', '::1', '2026-04-28 11:08:10'),
(30, 1, 'login', 'User logged in', '::1', '2026-04-28 11:08:13'),
(31, 1, 'login', 'User logged in', '::1', '2026-04-28 11:10:36'),
(32, 1, 'login', 'User logged in', '::1', '2026-04-28 11:14:08'),
(33, 1, 'login', 'User logged in', '::1', '2026-04-28 11:21:51'),
(34, 1, 'export audit logs', 'Exported audit logs PDF: All logs', '::1', '2026-04-28 11:21:51'),
(35, 1, 'login', 'User logged in', '::1', '2026-04-28 11:22:03'),
(36, 1, 'login', 'User logged in', '::1', '2026-04-28 11:22:03'),
(37, 1, 'export audit logs', 'Exported audit logs PDF: Date 2026-04-28', '::1', '2026-04-28 11:22:03'),
(38, 2, 'login', 'User logged in', '::1', '2026-04-28 11:22:08'),
(39, 1, 'login', 'User logged in', '::1', '2026-04-28 11:22:22'),
(40, 1, 'export audit logs', 'Exported audit logs PDF: All logs', '::1', '2026-04-28 12:01:52'),
(41, 1, 'logout', 'User logged out', '::1', '2026-04-28 12:20:19'),
(42, 2, 'login', 'User logged in', '::1', '2026-04-28 12:20:33'),
(43, 2, 'logout', 'User logged out', '::1', '2026-04-28 12:21:00'),
(44, 1, 'login', 'User logged in', '::1', '2026-04-28 12:22:03'),
(45, 4, 'login', 'User logged in', '::1', '2026-04-28 12:29:29'),
(46, 4, 'login', 'User logged in', '::1', '2026-04-28 12:29:29'),
(47, 1, 'logout', 'User logged out', '::1', '2026-04-28 12:30:45'),
(48, 4, 'login', 'User logged in', '::1', '2026-04-28 12:31:03'),
(49, 1, 'login', 'User logged in', '::1', '2026-04-28 12:35:14'),
(50, 4, 'login', 'User logged in', '::1', '2026-04-28 12:37:09'),
(51, 4, 'login', 'User logged in', '::1', '2026-04-28 12:44:52'),
(52, 2, 'login', 'User logged in', '::1', '2026-04-28 12:55:16'),
(53, 4, 'login', 'User logged in', '::1', '2026-04-28 12:55:16'),
(54, 4, 'login', 'User logged in', '::1', '2026-04-28 12:55:32'),
(55, 4, 'login', 'User logged in', '::1', '2026-04-28 12:55:32'),
(56, 2, 'login', 'User logged in', '::1', '2026-04-28 12:55:32'),
(57, 2, 'login', 'User logged in', '::1', '2026-04-28 12:55:42'),
(58, 4, 'login', 'User logged in', '::1', '2026-04-28 12:56:31'),
(59, 1, 'login', 'User logged in', '::1', '2026-04-28 12:56:31'),
(60, 2, 'login', 'User logged in', '::1', '2026-04-28 12:56:31'),
(61, 2, 'start telemedicine session', 'Updated telemedicine session 1 to active', '::1', '2026-04-28 12:56:31'),
(62, 4, 'login', 'User logged in', '::1', '2026-04-28 12:57:19'),
(63, 2, 'login', 'User logged in', '::1', '2026-04-28 12:57:19'),
(64, 4, 'login', 'User logged in', '::1', '2026-04-28 12:57:43'),
(65, 2, 'login', 'User logged in', '::1', '2026-04-28 12:59:52'),
(66, 2, 'start telemedicine session', 'Updated telemedicine session 1 to active', '::1', '2026-04-28 13:00:47'),
(67, 2, 'start telemedicine session', 'Updated telemedicine session 1 to active', '::1', '2026-04-28 13:00:50'),
(68, 2, 'logout', 'User logged out', '::1', '2026-04-28 13:04:40'),
(69, 2, 'login', 'User logged in', '::1', '2026-04-28 13:05:07'),
(70, 2, 'login', 'User logged in', '::1', '2026-04-28 13:05:07'),
(71, 4, 'login', 'User logged in', '::1', '2026-04-28 13:05:07'),
(72, 4, 'login', 'User logged in', '::1', '2026-04-28 13:05:07'),
(73, 2, 'start telemedicine session', 'Updated telemedicine session 1 to active', '::1', '2026-04-28 13:05:07'),
(74, 4, 'start telemedicine session', 'Updated telemedicine session 1 to active', '::1', '2026-04-28 13:05:07'),
(75, 2, 'login', 'User logged in', '::1', '2026-04-28 13:05:17'),
(76, 4, 'login', 'User logged in', '::1', '2026-04-28 13:05:29'),
(77, 2, 'login', 'User logged in', '::1', '2026-04-28 13:05:29'),
(78, 2, 'login', 'User logged in', '::1', '2026-04-28 13:07:43'),
(79, 2, 'start telemedicine session', 'Updated telemedicine session 1 to active', '::1', '2026-04-28 13:08:09'),
(80, 1, 'login', 'User logged in', '::1', '2026-04-28 13:20:45'),
(81, 4, 'login', 'User logged in', '::1', '2026-04-28 13:20:45'),
(82, 1, 'login', 'User logged in', '::1', '2026-04-28 13:34:16'),
(83, 2, 'login', 'User logged in', '::1', '2026-04-28 13:34:16'),
(84, 4, 'logout', 'User logged out', '::1', '2026-04-28 23:17:24'),
(85, 1, 'login', 'User logged in', '::1', '2026-04-28 23:17:32'),
(86, 1, 'login', 'User logged in', '::1', '2026-04-28 23:28:34'),
(87, 1, 'login', 'User logged in', '::1', '2026-04-28 23:28:34'),
(88, 1, 'login', 'User logged in', '::1', '2026-04-28 23:28:34'),
(89, 1, 'login', 'User logged in', '::1', '2026-04-28 23:33:14'),
(90, 1, 'login', 'User logged in', '::1', '2026-04-28 23:33:14'),
(91, 2, 'login', 'User logged in', '::1', '2026-04-28 23:40:44'),
(92, 1, 'login', 'User logged in', '::1', '2026-04-28 23:40:44'),
(93, 1, 'login', 'User logged in', '::1', '2026-04-28 23:40:44'),
(94, 1, 'update user', 'Admin updated user 1', '::1', '2026-04-28 23:40:44'),
(95, 1, 'login', 'User logged in', '::1', '2026-04-28 23:44:41'),
(96, 1, 'login', 'User logged in', '::1', '2026-04-28 23:44:41'),
(97, 1, 'login', 'User logged in', '::1', '2026-04-29 00:12:48'),
(98, 2, 'login', 'User logged in', '::1', '2026-04-29 00:12:59'),
(99, 1, 'login', 'User logged in', '::1', '2026-04-29 00:13:53'),
(100, 1, 'upload ai document', 'Uploaded AI knowledge document 1: ai_test_upload.txt', '::1', '2026-04-29 00:13:53'),
(101, 1, 'login', 'User logged in', '::1', '2026-04-29 00:14:06'),
(102, 1, 'login', 'User logged in', '::1', '2026-04-29 00:15:09'),
(103, 1, 'login', 'User logged in', '::1', '2026-04-29 00:16:23'),
(104, 1, 'login', 'User logged in', '::1', '2026-04-29 00:29:18'),
(105, 1, 'login', 'User logged in', '::1', '2026-04-29 00:33:30'),
(106, 1, 'login', 'User logged in', '::1', '2026-04-29 00:37:28'),
(107, 2, 'login', 'User logged in', '::1', '2026-04-29 00:37:28'),
(108, 1, 'login', 'User logged in', '::1', '2026-04-29 00:39:49'),
(109, 1, 'login', 'User logged in', '::1', '2026-04-29 00:45:12'),
(110, 1, 'login', 'User logged in', '::1', '2026-04-29 00:49:17'),
(111, 1, 'login', 'User logged in', '::1', '2026-04-29 00:49:41'),
(112, 2, 'login', 'User logged in', '::1', '2026-04-29 00:49:41'),
(113, 1, 'update ai settings', 'Updated AI chat settings', '::1', '2026-04-29 01:12:04'),
(114, 1, 'login', 'User logged in', '::1', '2026-04-29 01:13:47'),
(115, 1, 'login', 'User logged in', '::1', '2026-04-29 01:21:52'),
(116, 1, 'login', 'User logged in', '::1', '2026-04-29 01:52:45'),
(117, 1, 'login', 'User logged in', '::1', '2026-04-29 01:53:01'),
(118, 2, 'login', 'User logged in', '::1', '2026-04-29 01:59:59'),
(119, 1, 'login', 'User logged in', '::1', '2026-04-29 01:59:59'),
(120, 1, 'logout', 'User logged out', '::1', '2026-04-29 02:24:11'),
(121, 2, 'login', 'User logged in', '::1', '2026-04-29 02:24:22'),
(122, 2, 'login', 'User logged in', '::1', '2026-04-29 02:28:21'),
(123, 2, 'logout', 'User logged out', '::1', '2026-04-29 02:31:05'),
(124, 3, 'login', 'User logged in', '::1', '2026-04-29 02:31:24'),
(125, 3, 'login', 'User logged in', '::1', '2026-04-29 02:34:03'),
(126, 1, 'login', 'User logged in', '::1', '2026-05-01 13:34:03'),
(127, 1, 'seed realistic demo dataset', 'Seeded 3 admins, 5 doctors, 5 nurses, 20 patients, devices, vitals, alerts, notes, and telemedicine sessions.', '127.0.0.1', '2026-05-01 14:07:14'),
(128, 1, 'deactivate old test demo accounts', 'Deactivated old Test Doctor/Nurse/Patient accounts so active demo dataset matches requested counts.', '127.0.0.1', '2026-05-01 14:07:46'),
(129, 1, 'seed realistic demo dataset', 'Seeded 3 admins, 5 doctors, 5 nurses, 20 patients, devices, vitals, alerts, notes, and telemedicine sessions.', '127.0.0.1', '2026-05-01 14:08:14'),
(130, 1, 'logout', 'User logged out', '::1', '2026-05-01 14:09:33'),
(131, 8, 'login', 'User logged in', '::1', '2026-05-01 14:10:28'),
(132, 8, 'logout', 'User logged out', '::1', '2026-05-01 14:14:42'),
(133, 1, 'login', 'User logged in', '::1', '2026-05-01 14:14:45');

-- --------------------------------------------------------

--
-- Table structure for table `devices`
--

CREATE TABLE `devices` (
  `id` int(11) NOT NULL,
  `mac_address` varchar(50) DEFAULT NULL,
  `device_name` varchar(100) DEFAULT NULL,
  `firmware_version` varchar(50) DEFAULT NULL,
  `connection_type` enum('wifi','bluetooth') DEFAULT 'wifi',
  `status` enum('unassigned','assigned','inactive') DEFAULT 'unassigned',
  `battery_level` int(11) DEFAULT 0,
  `last_seen` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `devices`
--

INSERT INTO `devices` (`id`, `mac_address`, `device_name`, `firmware_version`, `connection_type`, `status`, `battery_level`, `last_seen`, `created_at`, `updated_at`) VALUES
(1, 'A4:B1:C2:D3:E4:F5', 'SyncCare Watch 001', '1.2.0', 'wifi', 'assigned', 87, '2026-05-01 09:00:00', '2026-04-28 08:49:16', '2026-05-01 14:08:14'),
(2, 'A4:B1:C2:D3:E4:02', 'SyncCare Watch 002', '1.2.0', 'wifi', 'assigned', 61, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(3, 'A4:B1:C2:D3:E4:03', 'SyncCare Watch 003', '1.2.0', 'wifi', 'assigned', 76, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(4, 'A4:B1:C2:D3:E4:04', 'SyncCare Watch 004', '1.2.0', 'wifi', 'assigned', 54, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(5, 'A4:B1:C2:D3:E4:05', 'SyncCare Watch 005', '1.2.0', 'wifi', 'assigned', 70, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(6, 'A4:B1:C2:D3:E4:06', 'SyncCare Watch 006', '1.2.0', 'wifi', 'assigned', 92, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(7, 'A4:B1:C2:D3:E4:07', 'SyncCare Watch 007', '1.2.0', 'wifi', 'assigned', 43, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(8, 'A4:B1:C2:D3:E4:08', 'SyncCare Watch 008', '1.2.0', 'wifi', 'assigned', 80, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(9, 'A4:B1:C2:D3:E4:09', 'SyncCare Watch 009', '1.2.0', 'wifi', 'assigned', 68, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(10, 'A4:B1:C2:D3:E4:10', 'SyncCare Watch 010', '1.2.0', 'wifi', 'assigned', 72, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(11, 'A4:B1:C2:D3:E4:11', 'SyncCare Watch 011', '1.2.0', 'wifi', 'assigned', 52, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(12, 'A4:B1:C2:D3:E4:12', 'SyncCare Watch 012', '1.2.0', 'wifi', 'assigned', 18, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(13, 'A4:B1:C2:D3:E4:13', 'SyncCare Watch 013', '1.2.0', 'wifi', 'assigned', 89, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(14, 'A4:B1:C2:D3:E4:14', 'SyncCare Watch 014', '1.2.0', 'wifi', 'assigned', 65, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(15, 'A4:B1:C2:D3:E4:15', 'SyncCare Watch 015', '1.2.0', 'wifi', 'assigned', 83, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(16, 'A4:B1:C2:D3:E4:16', 'SyncCare Watch 016', '1.2.0', 'wifi', 'assigned', 47, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(17, 'A4:B1:C2:D3:E4:17', 'SyncCare Watch 017', '1.2.0', 'wifi', 'assigned', 94, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(18, 'A4:B1:C2:D3:E4:18', 'SyncCare Watch 018', '1.2.0', 'wifi', 'assigned', 73, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(19, 'A4:B1:C2:D3:E4:19', 'SyncCare Watch 019', '1.2.0', 'wifi', 'assigned', 78, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(20, 'A4:B1:C2:D3:E4:20', 'SyncCare Watch 020', '1.2.0', 'wifi', 'assigned', 56, '2026-05-01 09:00:00', '2026-05-01 14:07:14', '2026-05-01 14:08:14');

-- --------------------------------------------------------

--
-- Table structure for table `device_assignments`
--

CREATE TABLE `device_assignments` (
  `id` int(11) NOT NULL,
  `device_id` int(11) NOT NULL,
  `patient_id` int(11) NOT NULL,
  `assigned_by` int(11) NOT NULL,
  `assigned_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` enum('active','inactive') DEFAULT 'active',
  `unassigned_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `device_assignments`
--

INSERT INTO `device_assignments` (`id`, `device_id`, `patient_id`, `assigned_by`, `assigned_at`, `status`, `unassigned_at`) VALUES
(1, 1, 1, 1, '2026-04-28 08:49:16', 'inactive', '2026-04-28 15:50:44'),
(2, 1, 1, 1, '2026-04-28 08:50:44', 'inactive', '2026-04-28 17:50:23'),
(3, 1, 1, 1, '2026-04-28 10:50:23', 'active', NULL),
(4, 2, 3, 1, '2026-05-01 00:00:00', 'active', NULL),
(5, 3, 4, 1, '2026-05-01 00:00:00', 'active', NULL),
(6, 4, 5, 1, '2026-05-01 00:00:00', 'active', NULL),
(7, 5, 6, 1, '2026-05-01 00:00:00', 'active', NULL),
(8, 6, 7, 1, '2026-05-01 00:00:00', 'active', NULL),
(9, 7, 8, 1, '2026-05-01 00:00:00', 'active', NULL),
(10, 8, 9, 1, '2026-05-01 00:00:00', 'active', NULL),
(11, 9, 10, 1, '2026-05-01 00:00:00', 'active', NULL),
(12, 10, 11, 1, '2026-05-01 00:00:00', 'active', NULL),
(13, 11, 12, 1, '2026-05-01 00:00:00', 'active', NULL),
(14, 12, 13, 1, '2026-05-01 00:00:00', 'active', NULL),
(15, 13, 14, 1, '2026-05-01 00:00:00', 'active', NULL),
(16, 14, 15, 1, '2026-05-01 00:00:00', 'active', NULL),
(17, 15, 16, 1, '2026-05-01 00:00:00', 'active', NULL),
(18, 16, 17, 1, '2026-05-01 00:00:00', 'active', NULL),
(19, 17, 18, 1, '2026-05-01 00:00:00', 'active', NULL),
(20, 18, 19, 1, '2026-05-01 00:00:00', 'active', NULL),
(21, 19, 20, 1, '2026-05-01 00:00:00', 'active', NULL),
(22, 20, 21, 1, '2026-05-01 00:00:00', 'active', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `patients`
--

CREATE TABLE `patients` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `patient_code` varchar(50) DEFAULT NULL,
  `full_name` varchar(150) NOT NULL,
  `gender` enum('male','female','other') NOT NULL,
  `birth_date` date DEFAULT NULL,
  `age` int(11) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `caregiver_name` varchar(150) DEFAULT NULL,
  `caregiver_phone` varchar(30) DEFAULT NULL,
  `doctor_id` int(11) DEFAULT NULL,
  `nurse_id` int(11) DEFAULT NULL,
  `risk_level` enum('green','yellow','red') DEFAULT 'green',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `hospital_number` varchar(50) DEFAULT NULL,
  `blood_type` varchar(10) DEFAULT NULL,
  `weight_kg` decimal(5,2) DEFAULT NULL,
  `height_cm` decimal(5,2) DEFAULT NULL,
  `chronic_diseases` text DEFAULT NULL,
  `drug_allergies` text DEFAULT NULL,
  `current_medications` text DEFAULT NULL,
  `caregiver_relation` varchar(100) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `patients`
--

INSERT INTO `patients` (`id`, `user_id`, `patient_code`, `full_name`, `gender`, `birth_date`, `age`, `address`, `caregiver_name`, `caregiver_phone`, `doctor_id`, `nurse_id`, `risk_level`, `created_at`, `updated_at`, `hospital_number`, `blood_type`, `weight_kg`, `height_cm`, `chronic_diseases`, `drug_allergies`, `current_medications`, `caregiver_relation`, `status`) VALUES
(1, 4, 'PT-2026-00125', 'John Smith', 'male', '1968-04-28', 58, '21 Sukhumvit Soi 24', 'Emily Johnson', '080-910-0001', 10, 16, 'red', '2026-04-28 08:49:16', '2026-05-01 14:08:14', 'HN-2026-00125', 'O+', 78.50, 172.00, 'Hypertension', 'None', 'Amlodipine 5 mg daily', 'Daughter', 'active'),
(2, 7, 'PT-175023', 'Test Patient175023', 'other', '1970-01-01', 56, NULL, 'Caregiver', '0800000000', 2, 3, 'green', '2026-04-28 10:50:23', '2026-05-01 14:08:14', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Family', 'inactive'),
(3, 18, 'PT-2026-00126', 'Somchai Prasert', 'male', '1959-01-13', 67, '14 On Nut Road', 'Malee Prasert', '080-910-0002', 2, 3, 'yellow', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00126', 'A+', 66.20, 168.00, 'Hypertension; dyslipidemia', 'Penicillin', 'Losartan 50 mg daily; Atorvastatin 20 mg nightly', 'Spouse', 'active'),
(4, 19, 'PT-2026-00127', 'Malee Wongsa', 'female', '1971-06-30', 54, '55 Ladprao Soi 15', 'Narin Wongsa', '080-910-0003', 12, 14, 'green', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00127', 'B+', 58.40, 158.00, 'Type 2 diabetes', 'None', 'Metformin 500 mg twice daily', 'Son', 'active'),
(5, 20, 'PT-2026-00128', 'Robert Tan', 'male', '1948-12-04', 77, '18 Sathorn Soi 7', 'Grace Tan', '080-910-0004', 13, 17, 'red', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00128', 'AB+', 72.30, 170.00, 'History of stroke; gait instability', 'Sulfa', 'Aspirin 81 mg daily', 'Daughter', 'active'),
(6, 21, 'PT-2026-00129', 'Suda Kittipong', 'female', '1965-08-19', 60, '73 Phahon Yothin Road', 'Pim Kittipong', '080-910-0005', 2, 15, 'yellow', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00129', 'O-', 64.10, 160.00, 'Chronic kidney disease stage 2', 'NSAIDs', 'Enalapril 5 mg daily', 'Sister', 'active'),
(7, 22, 'PT-2026-00130', 'Arun Mehta', 'male', '1980-02-07', 46, '29 Rama IX Soi 41', 'Nisha Mehta', '080-910-0006', 12, 14, 'green', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00130', 'A-', 83.90, 176.00, 'Obesity', 'None', 'Lifestyle modification plan', 'Spouse', 'active'),
(8, 23, 'PT-2026-00131', 'Linda Brooks', 'female', '1952-09-02', 73, '9 Wireless Road', 'Paul Brooks', '080-910-0007', 11, 15, 'red', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00131', 'B-', 59.30, 156.00, 'COPD; hypertension', 'None', 'Tiotropium inhaler daily; Losartan 50 mg daily', 'Spouse', 'active'),
(9, 24, 'PT-2026-00132', 'Krit Srisai', 'male', '1991-05-17', 34, '31 Bangna-Trad Road', 'Nok Srisai', '080-910-0008', 13, 17, 'green', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00132', 'O+', 72.00, 178.00, 'None', 'None', 'None', 'Mother', 'active'),
(10, 25, 'PT-2026-00133', 'Maria Garcia', 'female', '1960-11-23', 65, '6 Ari Samphan Road', 'Elena Garcia', '080-910-0009', 10, 16, 'yellow', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00133', 'A+', 62.80, 162.00, 'Coronary artery disease', 'Codeine', 'Bisoprolol 2.5 mg daily; Aspirin 81 mg daily', 'Daughter', 'active'),
(11, 26, 'PT-2026-00134', 'Narin Boonsri', 'male', '1976-07-05', 49, '100 Ramintra Road', 'Dao Boonsri', '080-910-0010', 2, 3, 'green', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00134', 'AB-', 88.70, 180.00, 'Hypertension', 'None', 'Amlodipine 5 mg daily', 'Spouse', 'active'),
(12, 27, 'PT-2026-00135', 'Peter Wilson', 'male', '1956-03-26', 70, '44 Sukhumvit Soi 49', 'Amy Wilson', '080-910-0011', 10, 16, 'red', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00135', 'O+', 75.10, 174.00, 'Atrial fibrillation', 'None', 'Apixaban 5 mg twice daily', 'Daughter', 'active'),
(13, 28, 'PT-2026-00136', 'Pimchanok Saneh', 'female', '1988-10-08', 37, '32 Charan Sanit Wong Road', 'Mali Saneh', '080-910-0012', 2, 14, 'yellow', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00136', 'B+', 49.50, 155.00, 'Iron deficiency anemia', 'None', 'Ferrous fumarate 200 mg daily', 'Mother', 'active'),
(14, 29, 'PT-2026-00137', 'Hiro Nakamura', 'male', '1970-04-12', 56, '8 Thonglor Soi 10', 'Yumi Nakamura', '080-910-0013', 12, 14, 'green', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00137', 'A+', 69.40, 171.00, 'Type 2 diabetes; hypertension', 'None', 'Metformin 500 mg twice daily; Losartan 50 mg daily', 'Spouse', 'active'),
(15, 30, 'PT-2026-00138', 'Anong Charoen', 'female', '1949-01-30', 77, '72 Pattanakarn Road', 'Nok Charoen', '080-910-0014', 11, 15, 'yellow', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00138', 'O-', 55.70, 151.00, 'COPD', 'Penicillin', 'Salbutamol inhaler as needed', 'Daughter', 'active'),
(16, 31, 'PT-2026-00139', 'David Miller', 'male', '1983-12-22', 42, '25 Silom Soi 9', 'Anna Miller', '080-910-0015', 11, 17, 'green', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00139', 'B-', 91.20, 182.00, 'Sleep apnea', 'None', 'CPAP therapy', 'Spouse', 'active'),
(17, 32, 'PT-2026-00140', 'Ladda Maneewan', 'female', '1954-06-15', 71, '19 Rama II Road', 'Korn Maneewan', '080-910-0016', 13, 15, 'red', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00140', 'A-', 57.90, 154.00, 'Recurrent urinary tract infection', 'Ciprofloxacin', 'Paracetamol as needed', 'Son', 'active'),
(18, 33, 'PT-2026-00141', 'Omar Hassan', 'male', '1969-09-09', 56, '61 Naradhiwas Road', 'Sara Hassan', '080-910-0017', 2, 3, 'green', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00141', 'AB+', 80.00, 175.00, 'Hypertension; gout', 'Allopurinol', 'Amlodipine 5 mg daily', 'Spouse', 'active'),
(19, 34, 'PT-2026-00142', 'Patchara Phong', 'female', '1978-02-24', 48, '53 Srinakarin Road', 'Wit Phong', '080-910-0018', 12, 14, 'yellow', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00142', 'O+', 63.40, 159.00, 'Thyroid disorder', 'None', 'Levothyroxine 50 mcg daily', 'Brother', 'active'),
(20, 35, 'PT-2026-00143', 'James Anderson', 'male', '1962-05-03', 63, '84 Rama III Road', 'Olivia Anderson', '080-910-0019', 10, 16, 'green', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00143', 'A+', 77.60, 177.00, 'Post myocardial infarction follow-up', 'None', 'Aspirin 81 mg daily; Atorvastatin 40 mg nightly', 'Daughter', 'active'),
(21, 36, 'PT-2026-00144', 'Benjawan Rojana', 'female', '1957-11-14', 68, '20 Kaset-Nawamin Road', 'Krit Rojana', '080-910-0020', 11, 17, 'red', '2026-05-01 14:07:14', '2026-05-01 14:08:14', 'HN-2026-00144', 'B+', 60.20, 157.00, 'COPD; frailty', 'None', 'Budesonide inhaler twice daily', 'Son', 'active');

-- --------------------------------------------------------

--
-- Table structure for table `patient_notes`
--

CREATE TABLE `patient_notes` (
  `id` int(11) NOT NULL,
  `patient_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `note_type` enum('monitoring','clinical','system') NOT NULL,
  `note_text` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `patient_notes`
--

INSERT INTO `patient_notes` (`id`, `patient_id`, `user_id`, `note_type`, `note_text`, `created_at`) VALUES
(1, 1, 16, 'clinical', 'Demo care note for PT-2026-00125: risk=red, latest HR=125, SpO2=88, Temp=37.2. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(2, 3, 3, 'monitoring', 'Demo care note for PT-2026-00126: risk=yellow, latest HR=108, SpO2=93, Temp=37.7. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(3, 4, 14, 'monitoring', 'Demo care note for PT-2026-00127: risk=green, latest HR=74, SpO2=98, Temp=36.6. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(4, 5, 17, 'clinical', 'Demo care note for PT-2026-00128: risk=red, latest HR=91, SpO2=95, Temp=36.8. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(5, 6, 15, 'monitoring', 'Demo care note for PT-2026-00129: risk=yellow, latest HR=86, SpO2=95, Temp=37.9. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(6, 7, 14, 'monitoring', 'Demo care note for PT-2026-00130: risk=green, latest HR=68, SpO2=98, Temp=36.5. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(7, 8, 15, 'clinical', 'Demo care note for PT-2026-00131: risk=red, latest HR=118, SpO2=86, Temp=38.4. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(8, 9, 17, 'monitoring', 'Demo care note for PT-2026-00132: risk=green, latest HR=77, SpO2=99, Temp=36.7. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(9, 10, 16, 'monitoring', 'Demo care note for PT-2026-00133: risk=yellow, latest HR=55, SpO2=95, Temp=36.9. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(10, 11, 3, 'monitoring', 'Demo care note for PT-2026-00134: risk=green, latest HR=82, SpO2=97, Temp=36.6. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(11, 12, 16, 'clinical', 'Demo care note for PT-2026-00135: risk=red, latest HR=132, SpO2=92, Temp=37.3. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(12, 13, 14, 'monitoring', 'Demo care note for PT-2026-00136: risk=yellow, latest HR=88, SpO2=96, Temp=36.8. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(13, 14, 14, 'monitoring', 'Demo care note for PT-2026-00137: risk=green, latest HR=79, SpO2=98, Temp=36.4. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(14, 15, 15, 'monitoring', 'Demo care note for PT-2026-00138: risk=yellow, latest HR=92, SpO2=92, Temp=37.1. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(15, 16, 17, 'monitoring', 'Demo care note for PT-2026-00139: risk=green, latest HR=84, SpO2=96, Temp=36.5. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(16, 17, 15, 'clinical', 'Demo care note for PT-2026-00140: risk=red, latest HR=105, SpO2=94, Temp=39.0. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(17, 18, 3, 'monitoring', 'Demo care note for PT-2026-00141: risk=green, latest HR=73, SpO2=98, Temp=36.6. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(18, 19, 14, 'monitoring', 'Demo care note for PT-2026-00142: risk=yellow, latest HR=103, SpO2=95, Temp=37.8. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(19, 20, 16, 'monitoring', 'Demo care note for PT-2026-00143: risk=green, latest HR=76, SpO2=97, Temp=36.7. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00'),
(20, 21, 17, 'clinical', 'Demo care note for PT-2026-00144: risk=red, latest HR=96, SpO2=89, Temp=37.4. Review according to SyncCare CDSS evidence.', '2026-05-01 02:05:00');

-- --------------------------------------------------------

--
-- Table structure for table `settings`
--

CREATE TABLE `settings` (
  `id` int(11) NOT NULL,
  `setting_key` varchar(100) DEFAULT NULL,
  `setting_value` text DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `settings`
--

INSERT INTO `settings` (`id`, `setting_key`, `setting_value`, `updated_at`) VALUES
(1, 'DEVICE_API_KEY', 'synccare-device-key-2026', '2026-04-28 08:49:16'),
(2, 'SYSTEM_NAME', 'SyncCare Watch', '2026-04-28 08:49:16'),
(3, 'POLLING_INTERVAL_SECONDS', '5', '2026-04-28 08:49:16'),
(4, 'AI_HF_API_TOKEN', '', '2026-04-29 01:13:38'),
(5, 'AI_HF_MODEL', 'openai/gpt-oss-120b:fastest', '2026-04-29 01:52:31'),
(6, 'AI_LOCAL_THRESHOLD', '1', '2026-04-29 01:12:04'),
(14, 'GRAPHRAG_API_URL', 'http://localhost:8001', '2026-05-01 14:07:14');

-- --------------------------------------------------------

--
-- Table structure for table `staff_profiles`
--

CREATE TABLE `staff_profiles` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `staff_code` varchar(50) NOT NULL,
  `staff_type` enum('doctor','nurse') NOT NULL,
  `license_number` varchar(100) DEFAULT NULL,
  `specialty` varchar(150) DEFAULT NULL,
  `department` varchar(150) DEFAULT NULL,
  `ward` varchar(150) DEFAULT NULL,
  `position` varchar(150) DEFAULT NULL,
  `hospital_name` varchar(150) DEFAULT NULL,
  `internal_phone` varchar(30) DEFAULT NULL,
  `work_shift` varchar(100) DEFAULT NULL,
  `telemedicine_room_url` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `staff_profiles`
--

INSERT INTO `staff_profiles` (`id`, `user_id`, `staff_code`, `staff_type`, `license_number`, `specialty`, `department`, `ward`, `position`, `hospital_name`, `internal_phone`, `work_shift`, `telemedicine_room_url`, `status`, `created_at`, `updated_at`) VALUES
(1, 2, 'DOC-001', 'doctor', 'MD-2026-001', 'Cardiology', 'Telemedicine Care', NULL, 'Attending Physician', 'SyncCare Hospital', '2201', NULL, 'telemedicine-room.php?doctor=DOC-001', 'active', '2026-04-28 09:49:18', '2026-05-01 14:08:14'),
(2, 3, 'NUR-001', 'nurse', 'RN-2026-001', NULL, 'Remote Monitoring', 'Telemedicine Unit', 'Remote Monitoring Nurse', 'SyncCare Hospital', '3301', 'Morning', 'telemedicine-room.php?nurse=NUR-001', 'active', '2026-04-28 09:49:18', '2026-05-01 14:08:14'),
(3, 5, 'DOC-175023', 'doctor', 'MD-175023', 'Internal Medicine', 'QA', NULL, NULL, NULL, NULL, NULL, NULL, 'inactive', '2026-04-28 10:50:23', '2026-05-01 14:08:14'),
(4, 6, 'NUR-175023', 'nurse', 'RN-175023', NULL, 'QA', 'Test Ward', NULL, NULL, NULL, 'Morning', NULL, 'inactive', '2026-04-28 10:50:23', '2026-05-01 14:08:14'),
(5, 10, 'DOC-002', 'doctor', 'MD-2026-002', 'Cardiology', 'Remote Cardiac Care', NULL, 'Senior Cardiologist', 'SyncCare Hospital', '2202', NULL, 'telemedicine-room.php?doctor=DOC-002', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(6, 11, 'DOC-003', 'doctor', 'MD-2026-003', 'Pulmonology', 'Respiratory Monitoring', NULL, 'Pulmonologist', 'SyncCare Hospital', '2203', NULL, 'telemedicine-room.php?doctor=DOC-003', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(7, 12, 'DOC-004', 'doctor', 'MD-2026-004', 'Endocrinology', 'Metabolic Care', NULL, 'Endocrinologist', 'SyncCare Hospital', '2204', NULL, 'telemedicine-room.php?doctor=DOC-004', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(8, 13, 'DOC-005', 'doctor', 'MD-2026-005', 'Emergency Medicine', 'Virtual Rapid Response', NULL, 'Emergency Physician', 'SyncCare Hospital', '2205', NULL, 'telemedicine-room.php?doctor=DOC-005', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(9, 14, 'NUR-002', 'nurse', 'RN-2026-002', NULL, 'Remote Monitoring', 'Telemedicine Unit', 'RPM Nurse', 'SyncCare Hospital', '3302', 'Morning', 'telemedicine-room.php?nurse=NUR-002', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(10, 15, 'NUR-003', 'nurse', 'RN-2026-003', NULL, 'Clinical Triage', 'Telemedicine Unit', 'Triage Nurse', 'SyncCare Hospital', '3303', 'Afternoon', 'telemedicine-room.php?nurse=NUR-003', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(11, 16, 'NUR-004', 'nurse', 'RN-2026-004', NULL, 'Remote Cardiac Care', 'Cardiology Unit', 'Cardiac RPM Nurse', 'SyncCare Hospital', '3304', 'Evening', 'telemedicine-room.php?nurse=NUR-004', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(12, 17, 'NUR-005', 'nurse', 'RN-2026-005', NULL, 'Virtual Rapid Response', 'Night Monitoring', 'Night Shift Nurse', 'SyncCare Hospital', '3305', 'Night', 'telemedicine-room.php?nurse=NUR-005', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14');

-- --------------------------------------------------------

--
-- Table structure for table `telemedicine_sessions`
--

CREATE TABLE `telemedicine_sessions` (
  `id` int(11) NOT NULL,
  `patient_id` int(11) NOT NULL,
  `doctor_id` int(11) NOT NULL,
  `session_title` varchar(150) DEFAULT NULL,
  `session_status` enum('scheduled','active','completed','cancelled') DEFAULT 'scheduled',
  `session_url` varchar(255) DEFAULT NULL,
  `scheduled_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `telemedicine_sessions`
--

INSERT INTO `telemedicine_sessions` (`id`, `patient_id`, `doctor_id`, `session_title`, `session_status`, `session_url`, `scheduled_at`, `created_at`) VALUES
(1, 1, 2, 'Remote consultation follow-up', 'active', 'telemedicine-room.php?session_id=1', '2026-04-29 15:49:16', '2026-04-28 08:49:16'),
(2, 1, 10, 'RPM follow-up for PT-2026-00125', 'scheduled', 'telemedicine-room.php?session_id=2', '2026-05-02 10:00:00', '2026-05-01 14:07:14'),
(3, 3, 2, 'RPM follow-up for PT-2026-00126', 'completed', 'telemedicine-room.php?session_id=3', '2026-04-30 14:00:00', '2026-05-01 14:07:14'),
(4, 5, 13, 'RPM follow-up for PT-2026-00128', 'scheduled', 'telemedicine-room.php?session_id=4', '2026-05-02 10:00:00', '2026-05-01 14:07:14'),
(5, 6, 2, 'RPM follow-up for PT-2026-00129', 'completed', 'telemedicine-room.php?session_id=5', '2026-04-30 14:00:00', '2026-05-01 14:07:14'),
(6, 8, 11, 'RPM follow-up for PT-2026-00131', 'scheduled', 'telemedicine-room.php?session_id=6', '2026-05-02 10:00:00', '2026-05-01 14:07:14'),
(7, 10, 10, 'RPM follow-up for PT-2026-00133', 'completed', 'telemedicine-room.php?session_id=7', '2026-04-30 14:00:00', '2026-05-01 14:07:14'),
(8, 12, 10, 'RPM follow-up for PT-2026-00135', 'scheduled', 'telemedicine-room.php?session_id=8', '2026-05-02 10:00:00', '2026-05-01 14:07:14'),
(9, 13, 2, 'RPM follow-up for PT-2026-00136', 'completed', 'telemedicine-room.php?session_id=9', '2026-04-30 14:00:00', '2026-05-01 14:07:14'),
(10, 15, 11, 'RPM follow-up for PT-2026-00138', 'completed', 'telemedicine-room.php?session_id=10', '2026-04-30 14:00:00', '2026-05-01 14:07:14'),
(11, 17, 13, 'RPM follow-up for PT-2026-00140', 'scheduled', 'telemedicine-room.php?session_id=11', '2026-05-02 10:00:00', '2026-05-01 14:07:14'),
(12, 19, 12, 'RPM follow-up for PT-2026-00142', 'completed', 'telemedicine-room.php?session_id=12', '2026-04-30 14:00:00', '2026-05-01 14:07:14'),
(13, 21, 11, 'RPM follow-up for PT-2026-00144', 'scheduled', 'telemedicine-room.php?session_id=13', '2026-05-02 10:00:00', '2026-05-01 14:07:14');

-- --------------------------------------------------------

--
-- Table structure for table `telemedicine_signals`
--

CREATE TABLE `telemedicine_signals` (
  `id` int(11) NOT NULL,
  `session_id` int(11) NOT NULL,
  `sender_user_id` int(11) NOT NULL,
  `signal_type` enum('offer','answer','candidate','leave') NOT NULL,
  `payload` longtext NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `telemedicine_signals`
--

INSERT INTO `telemedicine_signals` (`id`, `session_id`, `sender_user_id`, `signal_type`, `payload`, `created_at`) VALUES
(9, 1, 4, 'leave', '{\"left_at\":\"2026-04-28T13:08:34.779Z\"}', '2026-04-28 13:08:34');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('admin','doctor','nurse','patient') NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `last_login_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `full_name`, `email`, `password_hash`, `role`, `phone`, `status`, `created_at`, `updated_at`, `last_login_at`) VALUES
(1, 'System Administrator', 'admin@synccare.local', '$2y$10$IyoLmNu5Tm5jrX//OeOKLO4tzWUQbFmbk1aQtF6/dJQb/E8W.wmh2', 'admin', '080-100-0001', 'active', '2026-04-28 08:49:16', '2026-05-01 14:14:45', '2026-05-01 21:14:45'),
(2, 'Dr. Sarah Johnson', 'doctor@synccare.local', '$2y$10$3b82.gfUtmt.OI4J8l1u1e13kLGgwbA.omY5XEQWRC0J0bjqJlzDm', 'doctor', '080-200-0001', 'active', '2026-04-28 08:49:16', '2026-05-01 14:08:14', NULL),
(3, 'Nurse Emily Carter', 'nurse@synccare.local', '$2y$10$Tjg8kGK5SE4Lbn92xt7HGeb3AzfWAP3oc4TNqhR7uFk5G1l5flL0.', 'nurse', '080-300-0001', 'active', '2026-04-28 08:49:16', '2026-05-01 14:08:14', NULL),
(4, 'John Smith', 'patient@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0001', 'active', '2026-04-28 08:49:16', '2026-05-01 14:08:14', NULL),
(5, 'Test Doctor175023', 'doctor175023@synccare.local', '$2y$10$kdnYBLO9lRWNvvrsujb06.cpr4/Z0fzfh5eTR96CRgcLdsyB1bZZC', 'doctor', NULL, 'inactive', '2026-04-28 10:50:23', '2026-05-01 14:08:14', NULL),
(6, 'Test Nurse175023', 'nurse175023@synccare.local', '$2y$10$IU2HARhptVSpT99sXbPx7.CDo3uZx.9BcXYz9A6mo0lztFyimsiv2', 'nurse', NULL, 'inactive', '2026-04-28 10:50:23', '2026-05-01 14:08:14', NULL),
(7, 'Test Patient175023', 'patient175023@synccare.local', '$2y$10$zeBDR6Qo7nXCP1IfWKsEn.BCiGSs3X1NCyxLCb4PruBbWFJOIxhMe', 'patient', NULL, 'inactive', '2026-04-28 10:50:23', '2026-05-01 14:08:14', NULL),
(8, 'Niran Chaiyaporn', 'admin.ops@synccare.local', '$2y$10$IyoLmNu5Tm5jrX//OeOKLO4tzWUQbFmbk1aQtF6/dJQb/E8W.wmh2', 'admin', '080-100-0002', 'active', '2026-05-01 14:07:14', '2026-05-01 14:10:28', '2026-05-01 21:10:28'),
(9, 'Mira Sutham', 'admin.security@synccare.local', '$2y$10$IyoLmNu5Tm5jrX//OeOKLO4tzWUQbFmbk1aQtF6/dJQb/E8W.wmh2', 'admin', '080-100-0003', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(10, 'Dr. Ananda Ratanakul', 'doctor.cardiology@synccare.local', '$2y$10$3b82.gfUtmt.OI4J8l1u1e13kLGgwbA.omY5XEQWRC0J0bjqJlzDm', 'doctor', '080-200-0002', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(11, 'Dr. Lila Morgan', 'doctor.pulmonary@synccare.local', '$2y$10$3b82.gfUtmt.OI4J8l1u1e13kLGgwbA.omY5XEQWRC0J0bjqJlzDm', 'doctor', '080-200-0003', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(12, 'Dr. Victor Chen', 'doctor.endocrine@synccare.local', '$2y$10$3b82.gfUtmt.OI4J8l1u1e13kLGgwbA.omY5XEQWRC0J0bjqJlzDm', 'doctor', '080-200-0004', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(13, 'Dr. Priya Nair', 'doctor.emergency@synccare.local', '$2y$10$3b82.gfUtmt.OI4J8l1u1e13kLGgwbA.omY5XEQWRC0J0bjqJlzDm', 'doctor', '080-200-0005', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(14, 'Nurse Natcha Wong', 'nurse.remote@synccare.local', '$2y$10$Tjg8kGK5SE4Lbn92xt7HGeb3AzfWAP3oc4TNqhR7uFk5G1l5flL0.', 'nurse', '080-300-0002', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(15, 'Nurse Daniel Lee', 'nurse.triage@synccare.local', '$2y$10$Tjg8kGK5SE4Lbn92xt7HGeb3AzfWAP3oc4TNqhR7uFk5G1l5flL0.', 'nurse', '080-300-0003', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(16, 'Nurse Sofia Rivera', 'nurse.cardiology@synccare.local', '$2y$10$Tjg8kGK5SE4Lbn92xt7HGeb3AzfWAP3oc4TNqhR7uFk5G1l5flL0.', 'nurse', '080-300-0004', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(17, 'Nurse Kanya Boonmee', 'nurse.night@synccare.local', '$2y$10$Tjg8kGK5SE4Lbn92xt7HGeb3AzfWAP3oc4TNqhR7uFk5G1l5flL0.', 'nurse', '080-300-0005', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(18, 'Somchai Prasert', 'patient02@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0002', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(19, 'Malee Wongsa', 'patient03@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0003', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(20, 'Robert Tan', 'patient04@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0004', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(21, 'Suda Kittipong', 'patient05@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0005', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(22, 'Arun Mehta', 'patient06@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0006', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(23, 'Linda Brooks', 'patient07@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0007', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(24, 'Krit Srisai', 'patient08@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0008', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(25, 'Maria Garcia', 'patient09@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0009', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(26, 'Narin Boonsri', 'patient10@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0010', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(27, 'Peter Wilson', 'patient11@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0011', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(28, 'Pimchanok Saneh', 'patient12@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0012', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(29, 'Hiro Nakamura', 'patient13@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0013', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(30, 'Anong Charoen', 'patient14@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0014', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(31, 'David Miller', 'patient15@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0015', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(32, 'Ladda Maneewan', 'patient16@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0016', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(33, 'Omar Hassan', 'patient17@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0017', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(34, 'Patchara Phong', 'patient18@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0018', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(35, 'James Anderson', 'patient19@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0019', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL),
(36, 'Benjawan Rojana', 'patient20@synccare.local', '$2y$10$f6XTQG9jEQdxZBzaE2/k9uVVryKYiw0KNVVdJGi.kp6MpAmdFIwGm', 'patient', '080-400-0020', 'active', '2026-05-01 14:07:14', '2026-05-01 14:08:14', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `user_profiles`
--

CREATE TABLE `user_profiles` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(30) DEFAULT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `gender` enum('male','female','other') DEFAULT NULL,
  `birth_date` date DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `district` varchar(100) DEFAULT NULL,
  `province` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `profile_image` varchar(255) DEFAULT NULL,
  `emergency_contact_name` varchar(150) DEFAULT NULL,
  `emergency_contact_relation` varchar(100) DEFAULT NULL,
  `emergency_contact_phone` varchar(30) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user_profiles`
--

INSERT INTO `user_profiles` (`id`, `user_id`, `title`, `first_name`, `last_name`, `gender`, `birth_date`, `phone`, `address`, `district`, `province`, `postal_code`, `profile_image`, `emergency_contact_name`, `emergency_contact_relation`, `emergency_contact_phone`, `created_at`, `updated_at`) VALUES
(1, 1, 'Admin', 'System', 'Administrator', 'other', NULL, '080-100-0001', 'SyncCare Command Center, Bangkok', 'Pathum Wan', 'Bangkok', '10330', NULL, NULL, NULL, NULL, '2026-04-28 09:49:18', '2026-05-01 14:08:14'),
(2, 2, 'Dr.', 'Sarah', 'Johnson', 'female', '1979-07-11', '080-200-0001', '45 Sukhumvit Road', 'Watthana', 'Bangkok', '10110', NULL, NULL, NULL, NULL, '2026-04-28 09:49:18', '2026-05-01 14:08:14'),
(3, 3, 'Nurse', 'Emily', 'Carter', 'female', '1987-04-04', '080-300-0001', '24 Phaya Thai Road', 'Ratchathewi', 'Bangkok', '10400', NULL, NULL, NULL, NULL, '2026-04-28 09:49:18', '2026-05-01 14:08:14'),
(4, 4, 'Mr.', 'John', 'Smith', 'male', '1968-04-28', '080-400-0001', '21 Sukhumvit Soi 24', 'Khlong Toei', 'Bangkok', '10110', NULL, 'Emily Johnson', 'Daughter', '080-910-0001', '2026-04-28 09:49:18', '2026-05-01 14:08:14'),
(5, 5, NULL, 'Test', 'Doctor175023', 'other', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-04-28 10:50:23', '2026-04-28 10:50:23'),
(6, 6, NULL, 'Test', 'Nurse175023', 'other', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-04-28 10:50:23', '2026-04-28 10:50:23'),
(7, 7, NULL, 'Test', 'Patient175023', 'other', '1970-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-04-28 10:50:23', '2026-04-28 10:50:23'),
(8, 8, 'Mr.', 'Niran', 'Chaiyaporn', 'male', '1984-03-15', '080-100-0002', '88 Rama I Road', 'Pathum Wan', 'Bangkok', '10330', NULL, 'Kanya Chaiyaporn', 'Spouse', '080-900-0002', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(9, 9, 'Ms.', 'Mira', 'Sutham', 'female', '1988-09-22', '080-100-0003', '120 Sathorn Road', 'Sathorn', 'Bangkok', '10120', NULL, 'Arun Sutham', 'Brother', '080-900-0003', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(10, 10, 'Dr.', 'Ananda', 'Ratanakul', 'male', '1975-02-03', '080-200-0002', '91 Phetchaburi Road', 'Ratchathewi', 'Bangkok', '10400', NULL, NULL, NULL, NULL, '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(11, 13, 'Dr.', 'Priya', 'Nair', 'female', '1977-12-09', '080-200-0005', '66 Ratchadaphisek Road', 'Din Daeng', 'Bangkok', '10400', NULL, NULL, NULL, NULL, '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(12, 12, 'Dr.', 'Victor', 'Chen', 'male', '1980-05-26', '080-200-0004', '52 Silom Road', 'Bang Rak', 'Bangkok', '10500', NULL, NULL, NULL, NULL, '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(13, 11, 'Dr.', 'Lila', 'Morgan', 'female', '1982-11-18', '080-200-0003', '17 Rama IX Road', 'Huai Khwang', 'Bangkok', '10310', NULL, NULL, NULL, NULL, '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(14, 16, 'Nurse', 'Sofia', 'Rivera', 'female', '1989-10-10', '080-300-0004', '78 Charoen Krung Road', 'Bang Rak', 'Bangkok', '10500', NULL, NULL, NULL, NULL, '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(15, 17, 'Nurse', 'Kanya', 'Boonmee', 'female', '1992-06-21', '080-300-0005', '39 Rama IV Road', 'Khlong Toei', 'Bangkok', '10110', NULL, NULL, NULL, NULL, '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(16, 14, 'Nurse', 'Natcha', 'Wong', 'female', '1990-08-16', '080-300-0002', '36 Lat Phrao Road', 'Chatuchak', 'Bangkok', '10900', NULL, NULL, NULL, NULL, '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(17, 15, 'Nurse', 'Daniel', 'Lee', 'male', '1986-01-29', '080-300-0003', '11 Vibhavadi Rangsit Road', 'Chatuchak', 'Bangkok', '10900', NULL, NULL, NULL, NULL, '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(18, 18, 'Mr.', 'Somchai', 'Prasert', 'male', '1959-01-13', '080-400-0002', '14 On Nut Road', 'Suan Luang', 'Bangkok', '10250', NULL, 'Malee Prasert', 'Spouse', '080-910-0002', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(19, 19, 'Mrs.', 'Malee', 'Wongsa', 'female', '1971-06-30', '080-400-0003', '55 Ladprao Soi 15', 'Chatuchak', 'Bangkok', '10900', NULL, 'Narin Wongsa', 'Son', '080-910-0003', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(20, 20, 'Mr.', 'Robert', 'Tan', 'male', '1948-12-04', '080-400-0004', '18 Sathorn Soi 7', 'Sathorn', 'Bangkok', '10120', NULL, 'Grace Tan', 'Daughter', '080-910-0004', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(21, 21, 'Ms.', 'Suda', 'Kittipong', 'female', '1965-08-19', '080-400-0005', '73 Phahon Yothin Road', 'Phaya Thai', 'Bangkok', '10400', NULL, 'Pim Kittipong', 'Sister', '080-910-0005', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(22, 22, 'Mr.', 'Arun', 'Mehta', 'male', '1980-02-07', '080-400-0006', '29 Rama IX Soi 41', 'Suan Luang', 'Bangkok', '10250', NULL, 'Nisha Mehta', 'Spouse', '080-910-0006', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(23, 23, 'Mrs.', 'Linda', 'Brooks', 'female', '1952-09-02', '080-400-0007', '9 Wireless Road', 'Pathum Wan', 'Bangkok', '10330', NULL, 'Paul Brooks', 'Spouse', '080-910-0007', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(24, 24, 'Mr.', 'Krit', 'Srisai', 'male', '1991-05-17', '080-400-0008', '31 Bangna-Trad Road', 'Bang Na', 'Bangkok', '10260', NULL, 'Nok Srisai', 'Mother', '080-910-0008', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(25, 25, 'Mrs.', 'Maria', 'Garcia', 'female', '1960-11-23', '080-400-0009', '6 Ari Samphan Road', 'Phaya Thai', 'Bangkok', '10400', NULL, 'Elena Garcia', 'Daughter', '080-910-0009', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(26, 26, 'Mr.', 'Narin', 'Boonsri', 'male', '1976-07-05', '080-400-0010', '100 Ramintra Road', 'Bang Khen', 'Bangkok', '10220', NULL, 'Dao Boonsri', 'Spouse', '080-910-0010', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(27, 27, 'Mr.', 'Peter', 'Wilson', 'male', '1956-03-26', '080-400-0011', '44 Sukhumvit Soi 49', 'Watthana', 'Bangkok', '10110', NULL, 'Amy Wilson', 'Daughter', '080-910-0011', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(28, 28, 'Ms.', 'Pimchanok', 'Saneh', 'female', '1988-10-08', '080-400-0012', '32 Charan Sanit Wong Road', 'Bang Phlat', 'Bangkok', '10700', NULL, 'Mali Saneh', 'Mother', '080-910-0012', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(29, 29, 'Mr.', 'Hiro', 'Nakamura', 'male', '1970-04-12', '080-400-0013', '8 Thonglor Soi 10', 'Watthana', 'Bangkok', '10110', NULL, 'Yumi Nakamura', 'Spouse', '080-910-0013', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(30, 30, 'Mrs.', 'Anong', 'Charoen', 'female', '1949-01-30', '080-400-0014', '72 Pattanakarn Road', 'Suan Luang', 'Bangkok', '10250', NULL, 'Nok Charoen', 'Daughter', '080-910-0014', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(31, 31, 'Mr.', 'David', 'Miller', 'male', '1983-12-22', '080-400-0015', '25 Silom Soi 9', 'Bang Rak', 'Bangkok', '10500', NULL, 'Anna Miller', 'Spouse', '080-910-0015', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(32, 32, 'Mrs.', 'Ladda', 'Maneewan', 'female', '1954-06-15', '080-400-0016', '19 Rama II Road', 'Bang Khun Thian', 'Bangkok', '10150', NULL, 'Korn Maneewan', 'Son', '080-910-0016', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(33, 33, 'Mr.', 'Omar', 'Hassan', 'male', '1969-09-09', '080-400-0017', '61 Naradhiwas Road', 'Yan Nawa', 'Bangkok', '10120', NULL, 'Sara Hassan', 'Spouse', '080-910-0017', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(34, 34, 'Ms.', 'Patchara', 'Phong', 'female', '1978-02-24', '080-400-0018', '53 Srinakarin Road', 'Prawet', 'Bangkok', '10250', NULL, 'Wit Phong', 'Brother', '080-910-0018', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(35, 35, 'Mr.', 'James', 'Anderson', 'male', '1962-05-03', '080-400-0019', '84 Rama III Road', 'Yan Nawa', 'Bangkok', '10120', NULL, 'Olivia Anderson', 'Daughter', '080-910-0019', '2026-05-01 14:07:14', '2026-05-01 14:08:14'),
(36, 36, 'Mrs.', 'Benjawan', 'Rojana', 'female', '1957-11-14', '080-400-0020', '20 Kaset-Nawamin Road', 'Lat Phrao', 'Bangkok', '10230', NULL, 'Krit Rojana', 'Son', '080-910-0020', '2026-05-01 14:07:14', '2026-05-01 14:08:14');

-- --------------------------------------------------------

--
-- Table structure for table `vital_signs`
--

CREATE TABLE `vital_signs` (
  `id` int(11) NOT NULL,
  `device_id` int(11) NOT NULL,
  `patient_id` int(11) DEFAULT NULL,
  `heart_rate` int(11) DEFAULT NULL,
  `spo2` int(11) DEFAULT NULL,
  `temperature` decimal(4,1) DEFAULT NULL,
  `battery_level` int(11) DEFAULT NULL,
  `fall_detected` tinyint(1) DEFAULT 0,
  `motion_level` enum('none','low','medium','high') DEFAULT 'low',
  `connection_status` enum('connected','disconnected') DEFAULT 'connected',
  `recorded_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `is_valid` tinyint(1) DEFAULT 1,
  `invalid_reason` text DEFAULT NULL,
  `marked_invalid_by` int(11) DEFAULT NULL,
  `marked_invalid_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `vital_signs`
--

INSERT INTO `vital_signs` (`id`, `device_id`, `patient_id`, `heart_rate`, `spo2`, `temperature`, `battery_level`, `fall_detected`, `motion_level`, `connection_status`, `recorded_at`, `is_valid`, `invalid_reason`, `marked_invalid_by`, `marked_invalid_at`) VALUES
(1, 1, 1, 70, 98, 36.5, 87, 0, 'low', 'connected', '2026-04-28 07:51:16', 1, NULL, NULL, NULL),
(2, 1, 1, 71, 98, 36.5, 87, 0, 'low', 'connected', '2026-04-28 07:53:16', 1, NULL, NULL, NULL),
(3, 1, 1, 69, 99, 36.4, 87, 0, 'low', 'connected', '2026-04-28 07:55:16', 1, NULL, NULL, NULL),
(4, 1, 1, 72, 98, 36.6, 87, 0, 'low', 'connected', '2026-04-28 07:57:16', 1, NULL, NULL, NULL),
(5, 1, 1, 73, 97, 36.6, 87, 0, 'medium', 'connected', '2026-04-28 07:59:16', 1, NULL, NULL, NULL),
(6, 1, 1, 71, 98, 36.5, 87, 0, 'low', 'connected', '2026-04-28 08:01:16', 1, NULL, NULL, NULL),
(7, 1, 1, 70, 99, 36.4, 87, 0, 'low', 'connected', '2026-04-28 08:03:16', 1, NULL, NULL, NULL),
(8, 1, 1, 74, 98, 36.7, 87, 0, 'medium', 'connected', '2026-04-28 08:05:16', 1, NULL, NULL, NULL),
(9, 1, 1, 72, 98, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:07:16', 1, NULL, NULL, NULL),
(10, 1, 1, 71, 97, 36.5, 87, 0, 'low', 'connected', '2026-04-28 08:09:16', 1, NULL, NULL, NULL),
(11, 1, 1, 70, 98, 36.5, 87, 0, 'low', 'connected', '2026-04-28 08:11:16', 1, NULL, NULL, NULL),
(12, 1, 1, 69, 99, 36.4, 87, 0, 'none', 'connected', '2026-04-28 08:13:16', 1, NULL, NULL, NULL),
(13, 1, 1, 72, 98, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:15:16', 1, NULL, NULL, NULL),
(14, 1, 1, 73, 98, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:17:16', 1, NULL, NULL, NULL),
(15, 1, 1, 74, 97, 36.7, 87, 0, 'medium', 'connected', '2026-04-28 08:19:16', 1, NULL, NULL, NULL),
(16, 1, 1, 75, 98, 36.8, 87, 0, 'medium', 'connected', '2026-04-28 08:21:16', 1, NULL, NULL, NULL),
(17, 1, 1, 73, 98, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:23:16', 1, NULL, NULL, NULL),
(18, 1, 1, 72, 99, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:25:16', 1, NULL, NULL, NULL),
(19, 1, 1, 71, 98, 36.5, 87, 0, 'low', 'connected', '2026-04-28 08:27:16', 1, NULL, NULL, NULL),
(20, 1, 1, 70, 98, 36.5, 87, 0, 'low', 'connected', '2026-04-28 08:29:16', 1, NULL, NULL, NULL),
(21, 1, 1, 69, 99, 36.4, 87, 0, 'none', 'connected', '2026-04-28 08:31:16', 1, NULL, NULL, NULL),
(22, 1, 1, 70, 98, 36.5, 87, 0, 'low', 'connected', '2026-04-28 08:33:16', 1, NULL, NULL, NULL),
(23, 1, 1, 71, 98, 36.5, 87, 0, 'low', 'connected', '2026-04-28 08:35:16', 1, NULL, NULL, NULL),
(24, 1, 1, 72, 97, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:37:16', 1, NULL, NULL, NULL),
(25, 1, 1, 73, 98, 36.6, 87, 0, 'medium', 'connected', '2026-04-28 08:39:16', 1, NULL, NULL, NULL),
(26, 1, 1, 72, 98, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:41:16', 1, NULL, NULL, NULL),
(27, 1, 1, 71, 99, 36.5, 87, 0, 'low', 'connected', '2026-04-28 08:43:16', 1, NULL, NULL, NULL),
(28, 1, 1, 72, 98, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:45:16', 1, NULL, NULL, NULL),
(29, 1, 1, 73, 98, 36.7, 87, 0, 'medium', 'connected', '2026-04-28 08:47:16', 1, NULL, NULL, NULL),
(30, 1, 1, 72, 98, 36.6, 87, 0, 'low', 'connected', '2026-04-28 08:49:16', 1, NULL, NULL, NULL),
(31, 1, 1, 122, 89, 37.0, 87, 0, 'medium', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(32, 1, 1, 124, 88, 37.1, 87, 0, 'medium', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(33, 1, 1, 125, 88, 37.2, 86, 0, 'medium', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(34, 1, 1, 126, 87, 37.2, 86, 0, 'medium', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(35, 1, 1, 127, 87, 37.3, 85, 0, 'medium', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(36, 1, 1, 125, 88, 37.2, 85, 0, 'medium', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(37, 2, 3, 105, 94, 37.5, 61, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(38, 2, 3, 107, 93, 37.6, 61, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(39, 2, 3, 108, 93, 37.7, 60, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(40, 2, 3, 109, 92, 37.7, 60, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(41, 2, 3, 110, 92, 37.8, 59, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(42, 2, 3, 108, 93, 37.7, 59, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(43, 3, 4, 71, 99, 36.4, 76, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(44, 3, 4, 73, 98, 36.5, 76, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(45, 3, 4, 74, 98, 36.6, 75, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(46, 3, 4, 75, 97, 36.6, 75, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(47, 3, 4, 76, 97, 36.7, 74, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(48, 3, 4, 74, 98, 36.6, 74, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(49, 4, 5, 88, 96, 36.6, 54, 1, 'high', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(50, 4, 5, 90, 95, 36.7, 54, 1, 'high', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(51, 4, 5, 91, 95, 36.8, 53, 1, 'high', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(52, 4, 5, 92, 94, 36.8, 53, 1, 'high', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(53, 4, 5, 93, 94, 36.9, 52, 1, 'high', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(54, 4, 5, 91, 95, 36.8, 52, 1, 'high', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(55, 5, 6, 83, 96, 37.7, 70, 0, 'medium', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(56, 5, 6, 85, 95, 37.8, 70, 0, 'medium', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(57, 5, 6, 86, 95, 37.9, 69, 0, 'medium', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(58, 5, 6, 87, 94, 37.9, 69, 0, 'medium', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(59, 5, 6, 88, 94, 38.0, 68, 0, 'medium', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(60, 5, 6, 86, 95, 37.9, 68, 0, 'medium', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(61, 6, 7, 65, 99, 36.3, 92, 0, 'medium', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(62, 6, 7, 67, 98, 36.4, 92, 0, 'medium', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(63, 6, 7, 68, 98, 36.5, 91, 0, 'medium', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(64, 6, 7, 69, 97, 36.5, 91, 0, 'medium', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(65, 6, 7, 70, 97, 36.6, 90, 0, 'medium', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(66, 6, 7, 68, 98, 36.5, 90, 0, 'medium', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(67, 7, 8, 115, 87, 38.2, 43, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(68, 7, 8, 117, 86, 38.3, 43, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(69, 7, 8, 118, 86, 38.4, 42, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(70, 7, 8, 119, 85, 38.4, 42, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(71, 7, 8, 120, 85, 38.5, 41, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(72, 7, 8, 118, 86, 38.4, 41, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(73, 8, 9, 74, 100, 36.5, 80, 0, 'high', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(74, 8, 9, 76, 99, 36.6, 80, 0, 'high', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(75, 8, 9, 77, 99, 36.7, 79, 0, 'high', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(76, 8, 9, 78, 98, 36.7, 79, 0, 'high', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(77, 8, 9, 79, 98, 36.8, 78, 0, 'high', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(78, 8, 9, 77, 99, 36.7, 78, 0, 'high', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(79, 9, 10, 52, 96, 36.7, 68, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(80, 9, 10, 54, 95, 36.8, 68, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(81, 9, 10, 55, 95, 36.9, 67, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(82, 9, 10, 56, 94, 36.9, 67, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(83, 9, 10, 57, 94, 37.0, 66, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(84, 9, 10, 55, 95, 36.9, 66, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(85, 10, 11, 79, 98, 36.4, 72, 0, 'medium', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(86, 10, 11, 81, 97, 36.5, 72, 0, 'medium', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(87, 10, 11, 82, 97, 36.6, 71, 0, 'medium', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(88, 10, 11, 83, 96, 36.6, 71, 0, 'medium', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(89, 10, 11, 84, 96, 36.7, 70, 0, 'medium', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(90, 10, 11, 82, 97, 36.6, 70, 0, 'medium', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(91, 11, 12, 129, 93, 37.1, 52, 0, 'medium', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(92, 11, 12, 131, 92, 37.2, 52, 0, 'medium', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(93, 11, 12, 132, 92, 37.3, 51, 0, 'medium', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(94, 11, 12, 133, 91, 37.3, 51, 0, 'medium', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(95, 11, 12, 134, 91, 37.4, 50, 0, 'medium', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(96, 11, 12, 132, 92, 37.3, 50, 0, 'medium', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(97, 12, 13, 85, 97, 36.6, 18, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(98, 12, 13, 87, 96, 36.7, 18, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(99, 12, 13, 88, 96, 36.8, 17, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(100, 12, 13, 89, 95, 36.8, 17, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(101, 12, 13, 90, 95, 36.9, 16, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(102, 12, 13, 88, 96, 36.8, 16, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(103, 13, 14, 76, 99, 36.2, 89, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(104, 13, 14, 78, 98, 36.3, 89, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(105, 13, 14, 79, 98, 36.4, 88, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(106, 13, 14, 80, 97, 36.4, 88, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(107, 13, 14, 81, 97, 36.5, 87, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(108, 13, 14, 79, 98, 36.4, 87, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(109, 14, 15, 89, 93, 36.9, 65, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(110, 14, 15, 91, 92, 37.0, 65, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(111, 14, 15, 92, 92, 37.1, 64, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(112, 14, 15, 93, 91, 37.1, 64, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(113, 14, 15, 94, 91, 37.2, 63, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(114, 14, 15, 92, 92, 37.1, 63, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(115, 15, 16, 81, 97, 36.3, 83, 0, 'none', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(116, 15, 16, 83, 96, 36.4, 83, 0, 'none', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(117, 15, 16, 84, 96, 36.5, 82, 0, 'none', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(118, 15, 16, 85, 95, 36.5, 82, 0, 'none', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(119, 15, 16, 86, 95, 36.6, 81, 0, 'none', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(120, 15, 16, 84, 96, 36.5, 81, 0, 'none', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(121, 16, 17, 102, 95, 38.8, 47, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(122, 16, 17, 104, 94, 38.9, 47, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(123, 16, 17, 105, 94, 39.0, 46, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(124, 16, 17, 106, 93, 39.0, 46, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(125, 16, 17, 107, 93, 39.1, 45, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(126, 16, 17, 105, 94, 39.0, 45, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(127, 17, 18, 70, 99, 36.4, 94, 0, 'medium', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(128, 17, 18, 72, 98, 36.5, 94, 0, 'medium', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(129, 17, 18, 73, 98, 36.6, 93, 0, 'medium', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(130, 17, 18, 74, 97, 36.6, 93, 0, 'medium', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(131, 17, 18, 75, 97, 36.7, 92, 0, 'medium', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(132, 17, 18, 73, 98, 36.6, 92, 0, 'medium', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(133, 18, 19, 100, 96, 37.6, 73, 0, 'medium', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(134, 18, 19, 102, 95, 37.7, 73, 0, 'medium', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(135, 18, 19, 103, 95, 37.8, 72, 0, 'medium', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(136, 18, 19, 104, 94, 37.8, 72, 0, 'medium', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(137, 18, 19, 105, 94, 37.9, 71, 0, 'medium', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(138, 18, 19, 103, 95, 37.8, 71, 0, 'medium', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(139, 19, 20, 73, 98, 36.5, 78, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(140, 19, 20, 75, 97, 36.6, 78, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(141, 19, 20, 76, 97, 36.7, 77, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(142, 19, 20, 77, 96, 36.7, 77, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(143, 19, 20, 78, 96, 36.8, 76, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(144, 19, 20, 76, 97, 36.7, 76, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL),
(145, 20, 21, 93, 90, 37.2, 56, 0, 'low', 'connected', '2026-05-01 01:00:00', 1, NULL, NULL, NULL),
(146, 20, 21, 95, 89, 37.3, 56, 0, 'low', 'connected', '2026-05-01 01:10:00', 1, NULL, NULL, NULL),
(147, 20, 21, 96, 89, 37.4, 55, 0, 'low', 'connected', '2026-05-01 01:20:00', 1, NULL, NULL, NULL),
(148, 20, 21, 97, 88, 37.4, 55, 0, 'low', 'connected', '2026-05-01 01:30:00', 1, NULL, NULL, NULL),
(149, 20, 21, 98, 88, 37.5, 54, 0, 'low', 'connected', '2026-05-01 01:40:00', 1, NULL, NULL, NULL),
(150, 20, 21, 96, 89, 37.4, 54, 0, 'low', 'connected', '2026-05-01 01:50:00', 1, NULL, NULL, NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `ai_chat_messages`
--
ALTER TABLE `ai_chat_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_ai_chat_user` (`user_id`,`created_at`);

--
-- Indexes for table `ai_documents`
--
ALTER TABLE `ai_documents`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_ai_documents_status` (`status`),
  ADD KEY `idx_ai_documents_uploaded_by` (`uploaded_by`);

--
-- Indexes for table `ai_document_chunks`
--
ALTER TABLE `ai_document_chunks`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_ai_chunks_document` (`document_id`,`chunk_index`);
ALTER TABLE `ai_document_chunks` ADD FULLTEXT KEY `ft_ai_chunk_content` (`content`);

--
-- Indexes for table `alerts`
--
ALTER TABLE `alerts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_alert_device` (`device_id`),
  ADD KEY `fk_alert_resolver` (`resolved_by`),
  ADD KEY `idx_alerts_patient_status` (`patient_id`,`status`);

--
-- Indexes for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_audit_user` (`user_id`);

--
-- Indexes for table `devices`
--
ALTER TABLE `devices`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `mac_address` (`mac_address`),
  ADD KEY `idx_devices_mac` (`mac_address`);

--
-- Indexes for table `device_assignments`
--
ALTER TABLE `device_assignments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_da_patient` (`patient_id`),
  ADD KEY `fk_da_user` (`assigned_by`),
  ADD KEY `idx_da_device_patient_status` (`device_id`,`patient_id`,`status`);

--
-- Indexes for table `patients`
--
ALTER TABLE `patients`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `patient_code` (`patient_code`),
  ADD KEY `fk_patients_user` (`user_id`),
  ADD KEY `idx_patients_code` (`patient_code`),
  ADD KEY `idx_patients_doctor` (`doctor_id`),
  ADD KEY `idx_patients_nurse` (`nurse_id`),
  ADD KEY `idx_patients_risk` (`risk_level`);

--
-- Indexes for table `patient_notes`
--
ALTER TABLE `patient_notes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_patient_notes_patient` (`patient_id`),
  ADD KEY `idx_patient_notes_user` (`user_id`);

--
-- Indexes for table `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `setting_key` (`setting_key`);

--
-- Indexes for table `staff_profiles`
--
ALTER TABLE `staff_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD UNIQUE KEY `staff_code` (`staff_code`),
  ADD UNIQUE KEY `license_number` (`license_number`),
  ADD KEY `idx_staff_type` (`staff_type`),
  ADD KEY `idx_staff_department` (`department`),
  ADD KEY `idx_staff_status` (`status`);

--
-- Indexes for table `telemedicine_sessions`
--
ALTER TABLE `telemedicine_sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_session_patient` (`patient_id`),
  ADD KEY `fk_session_doctor` (`doctor_id`);

--
-- Indexes for table `telemedicine_signals`
--
ALTER TABLE `telemedicine_signals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_signal_session_id` (`session_id`,`id`),
  ADD KEY `idx_signal_sender` (`sender_user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_users_role` (`role`),
  ADD KEY `idx_users_status` (`status`);

--
-- Indexes for table `user_profiles`
--
ALTER TABLE `user_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD KEY `idx_user_profiles_name` (`first_name`,`last_name`);

--
-- Indexes for table `vital_signs`
--
ALTER TABLE `vital_signs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_vitals_patient_recorded` (`patient_id`,`recorded_at`),
  ADD KEY `idx_vitals_device_recorded` (`device_id`,`recorded_at`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `ai_chat_messages`
--
ALTER TABLE `ai_chat_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=59;

--
-- AUTO_INCREMENT for table `ai_documents`
--
ALTER TABLE `ai_documents`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `ai_document_chunks`
--
ALTER TABLE `ai_document_chunks`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `alerts`
--
ALTER TABLE `alerts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=57;

--
-- AUTO_INCREMENT for table `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=134;

--
-- AUTO_INCREMENT for table `devices`
--
ALTER TABLE `devices`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT for table `device_assignments`
--
ALTER TABLE `device_assignments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `patients`
--
ALTER TABLE `patients`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `patient_notes`
--
ALTER TABLE `patient_notes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT for table `settings`
--
ALTER TABLE `settings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `staff_profiles`
--
ALTER TABLE `staff_profiles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `telemedicine_sessions`
--
ALTER TABLE `telemedicine_sessions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `telemedicine_signals`
--
ALTER TABLE `telemedicine_signals`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- AUTO_INCREMENT for table `user_profiles`
--
ALTER TABLE `user_profiles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- AUTO_INCREMENT for table `vital_signs`
--
ALTER TABLE `vital_signs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=158;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `ai_chat_messages`
--
ALTER TABLE `ai_chat_messages`
  ADD CONSTRAINT `ai_chat_messages_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `ai_documents`
--
ALTER TABLE `ai_documents`
  ADD CONSTRAINT `ai_documents_ibfk_1` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `ai_document_chunks`
--
ALTER TABLE `ai_document_chunks`
  ADD CONSTRAINT `ai_document_chunks_ibfk_1` FOREIGN KEY (`document_id`) REFERENCES `ai_documents` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `alerts`
--
ALTER TABLE `alerts`
  ADD CONSTRAINT `fk_alert_device` FOREIGN KEY (`device_id`) REFERENCES `devices` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_alert_patient` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_alert_resolver` FOREIGN KEY (`resolved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD CONSTRAINT `fk_audit_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `device_assignments`
--
ALTER TABLE `device_assignments`
  ADD CONSTRAINT `fk_da_device` FOREIGN KEY (`device_id`) REFERENCES `devices` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_da_patient` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_da_user` FOREIGN KEY (`assigned_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `patients`
--
ALTER TABLE `patients`
  ADD CONSTRAINT `fk_patients_doctor` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_patients_nurse` FOREIGN KEY (`nurse_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_patients_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `telemedicine_sessions`
--
ALTER TABLE `telemedicine_sessions`
  ADD CONSTRAINT `fk_session_doctor` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_session_patient` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `telemedicine_signals`
--
ALTER TABLE `telemedicine_signals`
  ADD CONSTRAINT `fk_signal_sender` FOREIGN KEY (`sender_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_signal_session` FOREIGN KEY (`session_id`) REFERENCES `telemedicine_sessions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `vital_signs`
--
ALTER TABLE `vital_signs`
  ADD CONSTRAINT `fk_vitals_device` FOREIGN KEY (`device_id`) REFERENCES `devices` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_vitals_patient` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
