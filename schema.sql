-- =====================================================================
-- schema.sql — схема базы данных "СУБД для лаборатории технопарка"
-- СУБД: SQLite (встроенная, не требует установки сервера)
-- =====================================================================

PRAGMA foreign_keys = ON;

-- =====================================================================
-- Таблица 1: users (пользователи системы — для авторизации)
-- Роли: admin (полный доступ), operator (базовые операции), viewer (только просмотр)
-- =====================================================================
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role TEXT DEFAULT 'viewer' CHECK(role IN ('admin', 'operator', 'viewer')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================================
-- Таблица 2: laboratories (лаборатории)
-- =====================================================================
CREATE TABLE IF NOT EXISTS laboratories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(200),
    description TEXT,
    image_url TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================================
-- Таблица 3: rooms (помещения)
-- =====================================================================
CREATE TABLE IF NOT EXISTS rooms (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    laboratory_id INTEGER NOT NULL,
    capacity INTEGER,
    floor INTEGER,
    image_url TEXT,
    FOREIGN KEY (laboratory_id) REFERENCES laboratories(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================================================================
-- Таблица 4: equipment (оборудование)
-- СТАРАЯ СТРУКТУРА: содержит laboratory_id напрямую
-- ДОБАВЛЕНО: image_url для хранения URL изображения
-- =====================================================================
CREATE TABLE IF NOT EXISTS equipment (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(150) NOT NULL,
    category VARCHAR(50),
    serial_number VARCHAR(100) UNIQUE,
    manufacturer VARCHAR(100),
    purchase_date DATE,
    purchase_price NUMERIC(10, 2),
    status TEXT DEFAULT 'available' CHECK(status IN ('available', 'in_use', 'maintenance', 'decommissioned')),
    room_id INTEGER,
    laboratory_id INTEGER,
    notes TEXT,
    image_url TEXT,
    FOREIGN KEY (room_id) REFERENCES rooms(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (laboratory_id) REFERENCES laboratories(id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- =====================================================================
-- Таблица 5: residents (резиденты/посетители)
-- =====================================================================
CREATE TABLE IF NOT EXISTS residents (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    organization VARCHAR(150),
    role TEXT DEFAULT 'student' CHECK(role IN ('student', 'researcher', 'engineer', 'manager')),
    registration_date DATE DEFAULT (DATE('now')),
    photo_url TEXT
);

-- =====================================================================
-- Таблица 6: equipment_usage (использование оборудования)
-- =====================================================================
CREATE TABLE IF NOT EXISTS equipment_usage (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    equipment_id INTEGER NOT NULL,
    resident_id INTEGER NOT NULL,
    start_datetime DATETIME NOT NULL,
    end_datetime DATETIME,
    purpose TEXT,
    status TEXT DEFAULT 'active' CHECK(status IN ('active', 'completed', 'cancelled')),
    FOREIGN KEY (equipment_id) REFERENCES equipment(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (resident_id) REFERENCES residents(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================================================================
-- Индексы для ускорения запросов
-- =====================================================================
CREATE INDEX IF NOT EXISTS idx_equipment_status ON equipment(status);
CREATE INDEX IF NOT EXISTS idx_equipment_category ON equipment(category);
CREATE INDEX IF NOT EXISTS idx_equipment_laboratory ON equipment(laboratory_id);
CREATE INDEX IF NOT EXISTS idx_equipment_room ON equipment(room_id);
CREATE INDEX IF NOT EXISTS idx_residents_full_name ON residents(full_name);
CREATE INDEX IF NOT EXISTS idx_usage_status ON equipment_usage(status);
CREATE INDEX IF NOT EXISTS idx_usage_equipment ON equipment_usage(equipment_id);
CREATE INDEX IF NOT EXISTS idx_usage_resident ON equipment_usage(resident_id);

-- =====================================================================
-- Таблица 7: equipment_sources (источники информации по оборудованию)
-- Хранит ссылки на документацию, статьи, методички, видео по оборудованию
-- =====================================================================
CREATE TABLE IF NOT EXISTS equipment_sources (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    equipment_id INTEGER NOT NULL,
    title VARCHAR(200) NOT NULL,
    url TEXT NOT NULL,
    description TEXT,
    source_type TEXT DEFAULT 'article' CHECK(source_type IN ('documentation', 'article', 'video', 'method', 'other')),
    added_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (equipment_id) REFERENCES equipment(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_sources_equipment ON equipment_sources(equipment_id);