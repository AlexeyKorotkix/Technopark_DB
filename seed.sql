-- =====================================================================
-- seed.sql — тестовые данные для БД
-- Пользователи создаются в init_db.py, здесь их добавлять НЕ нужно!
-- =====================================================================

PRAGMA foreign_keys = ON;

-- ---------- Лаборатории ----------
INSERT INTO laboratories (name, location, description, image_url) VALUES
('Лаборатория 209', 'Корпус А, 2 этаж, каб. 209',
 'Робототехника и программирование микроконтроллеров.',
 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=800'),
('Лаборатория 112', 'Корпус Б, 1 этаж, каб. 112',
 'Аддитивные технологии и прототипирование. 3D-печать, лазерная резка, работа с БПЛА.',
 'https://images.unsplash.com/photo-1581092918056-0c4c3acd3789?w=800');

-- ---------- Помещения ----------
INSERT INTO rooms (name, laboratory_id, capacity, floor, image_url) VALUES
('Основной зал лаборатории 209', 1, 15, 2, 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=800'),
('Монтажная зона лаборатории 112', 2, 10, 1, 'https://images.unsplash.com/photo-1581092918056-0c4c3acd3789?w=800');

-- ---------- Оборудование ----------
INSERT INTO equipment (name, category, serial_number, manufacturer, purchase_date, purchase_price, status, room_id, laboratory_id, notes, image_url) VALUES
('Робот-манипулятор ARM-6', 'Роботы', 'ROB-2024-001', 'RoboTech', '2024-03-15', 185000.00, 'available', 1, 1, '6 степеней свободы', 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=400'),
('Набор Arduino Uno R3 (10 шт.)', 'Микроконтроллеры', 'ARD-2024-010', 'Arduino', '2024-01-10', 15000.00, 'available', 1, 1, 'Учебный комплект', 'https://images.unsplash.com/photo-1553406830-ef2513450d76?w=400'),
('Набор Raspberry Pi 4 (5 шт.)', 'Микроконтроллеры', 'RPI-2024-005', 'Raspberry Pi Foundation', '2024-02-20', 35000.00, 'in_use', 1, 1, 'Проект компьютерного зрения', 'https://images.unsplash.com/photo-1629654297299-c8506221ca97?w=400'),
('Осциллограф Rigol DS1054Z', 'Измерительное оборудование', 'RIG-2023-042', 'Rigol', '2023-09-01', 48000.00, 'available', 1, 1, '4 канала, 50 МГц', 'https://images.unsplash.com/photo-1580894894513-541e068a3e2b?w=400'),
('Паяльная станция Lukey 702', 'Инструменты', 'LUK-2024-003', 'Lukey', '2024-04-05', 12500.00, 'available', 1, 1, NULL, 'https://images.unsplash.com/photo-1580894894513-541e068a3e2b?w=400'),
('Рабочая станция HP Z2 Tower', 'Компьютеры', 'HP-2023-118', 'HP', '2023-08-15', 145000.00, 'available', 1, 1, 'Intel Xeon, 32 ГБ RAM', 'https://images.unsplash.com/photo-1587831990718-2793870b9f27?w=400'),
('Набор датчиков для роботов', 'Комплектующие', 'SENS-2024-020', 'DFRobot', '2024-05-12', 8500.00, 'available', 1, 1, 'Ультразвуковые, ИК, гироскопы', 'https://images.unsplash.com/photo-1553406830-ef2513450d76?w=400'),
('3D-принтер Creality Ender-3 V2', '3D-принтеры', 'CR-2024-001', 'Creality', '2024-01-20', 28000.00, 'in_use', 2, 2, 'Печать PLA/PETG', 'https://images.unsplash.com/photo-1631541909061-71e349d1f203?w=400'),
('3D-принтер Prusa i3 MK3S+', '3D-принтеры', 'PRU-2023-007', 'Prusa Research', '2023-11-10', 75000.00, 'available', 2, 2, 'Профессиональный', 'https://images.unsplash.com/photo-1631541909061-71e349d1f203?w=400'),
('Лазерный гравер xTool D1 Pro', 'Станки ЧПУ', 'XT-2024-002', 'xTool', '2024-03-01', 95000.00, 'maintenance', 2, 2, 'Требуется замена лазерного модуля', 'https://images.unsplash.com/photo-1504328345606-18bbc8c9d7d1?w=400'),
('Квадрокоптер DJI Mini 3 Pro', 'БПЛА', 'DJI-2024-015', 'DJI', '2024-04-18', 85000.00, 'available', 2, 2, 'Съёмка 4K', 'https://images.unsplash.com/photo-1473968512647-3e447244af8f?w=400'),
('Квадрокоптер FPV iFlight Nazgul', 'БПЛА', 'FPV-2024-003', 'iFlight', '2024-05-05', 62000.00, 'in_use', 2, 2, 'Спортивный FPV-дрон', 'https://images.unsplash.com/photo-1507608616759-54f48f0af0ee?w=400'),
('VR-шлем Meta Quest 3', 'VR/AR', 'MQ-2024-008', 'Meta', '2024-02-14', 55000.00, 'available', 2, 2, 'Для разработки VR-приложений', 'https://images.unsplash.com/photo-1622979135225-d2ba269cf1ac?w=400'),
('Комплект для сборки БПЛА', 'БПЛА', 'KIT-2024-012', 'HobbyKing', '2024-06-01', 18000.00, 'available', 2, 2, 'Рама, моторы, контроллер', 'https://images.unsplash.com/photo-1507608616759-54f48f0af0ee?w=400'),
('Микроскоп цифровой Levenhuk', 'Измерительное оборудование', 'LEV-2023-019', 'Levenhuk', '2023-10-20', 14500.00, 'available', 2, 2, 'Увеличение до 1000x', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=400'),
('Фрезерный станок CNC 3018 Pro', 'Станки ЧПУ', 'CNC-2024-004', 'Genmitsu', '2024-01-30', 32000.00, 'decommissioned', 2, 2, 'Списан', 'https://images.unsplash.com/photo-1504328345606-18bbc8c9d7d1?w=400');

-- ---------- Резиденты ----------
INSERT INTO residents (full_name, email, phone, organization, role, registration_date, photo_url) VALUES
('Иванов Иван Иванович', 'ivanov@technopark.ru', '+7 (900) 123-45-67', 'Школа №42', 'student', '2024-09-01', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200'),
('Петрова Анна Сергеевна', 'petrova@technopark.ru', '+7 (900) 234-56-78', 'Стартап RoboKids', 'researcher', '2024-08-15', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200'),
('Смирнов Алексей Дмитриевич', 'smirnov@technopark.ru', '+7 (900) 345-67-89', 'МГТУ им. Баумана', 'student', '2024-09-10', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200'),
('Козлова Мария Павловна', 'kozlova@technopark.ru', '+7 (900) 456-78-90', 'Школа №15', 'student', '2024-09-05', 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200'),
('Новиков Дмитрий Александрович', 'novikov@technopark.ru', '+7 (900) 567-89-01', 'Инженерный стартап DronLab', 'engineer', '2024-07-20', 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200'),
('Фёдорова Елена Викторовна', 'fedorova@technopark.ru', '+7 (900) 678-90-12', 'Технопарк', 'manager', '2024-06-01', 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200'),
('Соколов Артём Игоревич', 'sokolov@school15.ru', '+7 (900) 789-01-23', 'Школа №15', 'student', '2024-10-01', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200'),
('Белова Софья Максимовна', 'belova@school42.ru', NULL, 'Школа №42', 'student', '2024-10-15', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200');

-- ---------- Использование оборудования ----------
INSERT INTO equipment_usage (equipment_id, resident_id, start_datetime, end_datetime, purpose, status) VALUES
(3, 2, '2026-10-15 10:00:00', NULL, 'Разработка системы компьютерного зрения', 'active'),
(8, 3, '2026-10-20 14:30:00', NULL, 'Печать корпуса для дипломного проекта', 'active'),
(12, 5, '2026-10-18 09:00:00', NULL, 'Подготовка к соревнованиям по FPV-гонкам', 'active');

INSERT INTO equipment_usage (equipment_id, resident_id, start_datetime, end_datetime, purpose, status) VALUES
(1, 1, '2026-09-10 11:00:00', '2026-09-10 15:00:00', 'Учебное занятие по программированию роботов', 'completed'),
(4, 3, '2026-09-15 13:00:00', '2026-09-15 17:30:00', 'Лабораторная работа по электронике', 'completed'),
(10, 5, '2026-09-20 10:00:00', '2026-09-20 12:00:00', 'Гравировка логотипа для стартапа', 'completed'),
(13, 7, '2026-10-05 14:00:00', '2026-10-05 16:00:00', 'Экскурсия для школьников: тестирование VR', 'completed'),
(8, 4, '2026-10-10 09:00:00', '2026-10-10 18:00:00', 'Печать модели для школьного проекта', 'completed'),
(11, 8, '2026-10-12 11:00:00', '2026-10-12 13:00:00', 'Экскурсия: ознакомление с БПЛА', 'completed');
-- ---------- Источники информации по оборудованию ----------

-- Робот-манипулятор ARM-6 (equipment_id = 1)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(1, 'Applied Robotics — образовательные решения', 'https://appliedrobotics.ru/?page_id=670', 'Официальный сайт поставщика образовательных робототехнических комплексов', 'documentation'),
(1, 'Applied Robotics — о компании', 'https://appliedrobotics.ru/?page_id=19', 'Информация о компании и её продуктах', 'article');

-- Набор Arduino Uno R3 (equipment_id = 2)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(2, 'STEM Lab — образовательная линия', 'https://wiki.appliedrobotics.ru/EDUCATION/#stem-lab-line', 'Материалы по проведению занятий в STEM-лабораториях', 'method'),
(2, 'STEM Master. Часть 1', 'https://wiki.appliedrobotics.ru/metod/STEM_master_pt1/PDF.html', 'Методическое пособие по работе со STEM-конструкторами', 'method');

-- Набор Raspberry Pi 4 (equipment_id = 3)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(3, 'ИФизМат — робототехника', 'https://ifizmat.blogspot.com/search?q=%D0%A0%D0%BE%D0%B1%D0%BE%D1%82%D0%BE%D1%82%D0%B5%D1%85%D0%BD%D0%B8%D0%BA%D0%B0', 'Сборка материалов по робототехнике', 'article'),
(3, 'ИФизМат — курс 115robotics2023', 'https://ifizmat.blogspot.com/2023/02/115robotics2023.html', 'Учебный курс по робототехнике 2023 года', 'method');

-- 3D-принтер Creality Ender-3 (equipment_id = 8)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(8, 'Методичка по 3D-печати (часть 1)', 'https://drive.google.com/file/d/1mtb_jUTCxL5nYeR6QBGsha_d9QOJmRE4/edit', 'PDF-документ по основам 3D-печати', 'method'),
(8, 'Методичка по 3D-печати (часть 2)', 'https://drive.google.com/file/d/1uqUdL8oIbTx-JtBzQBYnGOWmOcCCd1Eh/edit', 'PDF-документ по настройке принтера', 'method');

-- 3D-принтер Prusa i3 MK3S+ (equipment_id = 9)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(9, 'Методичка по 3D-моделированию', 'https://drive.google.com/file/d/1SOgA_dDbrMBsLACrWDxiXBNvQnIxi7Mp/edit', 'Создание моделей для 3D-печати', 'method');

-- Лазерный гравер xTool D1 Pro (equipment_id = 10)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(10, 'Методичка по лазерной резке', 'https://drive.google.com/file/d/16P3A2UlCBupPS3WMDtgt7oHZ2jwBbG2T/edit', 'Техника безопасности и работа с лазером', 'method');

-- Квадрокоптер DJI Mini 3 Pro (equipment_id = 11)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(11, 'Методичка по БПЛА', 'https://drive.google.com/file/d/1Spf_19r64ZB78uVPuBbylVsswfWWfIWU/edit', 'Основы управления беспилотниками', 'method');

-- Квадрокоптер FPV iFlight (equipment_id = 12)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(12, 'Методичка по FPV-дронам', 'https://drive.google.com/file/d/1uiFAC7kYLhr_zl0_nGI7JvLd4LBTEQEW/edit', 'Сборка и настройка FPV-дронов', 'method');

-- VR-шлем Meta Quest 3 (equipment_id = 13)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(13, 'ИФизМат — образовательный портал', 'https://ifizmat.blogspot.com/', 'Материалы по STEM-образованию', 'article');

-- Набор датчиков (equipment_id = 7)
INSERT INTO equipment_sources (equipment_id, title, url, description, source_type) VALUES
(7, 'Поиск по образовательным материалам', 'https://www.google.com/search?q=ifizmat', 'Поисковый запрос для расширения источников', 'other');