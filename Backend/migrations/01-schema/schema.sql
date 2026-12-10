-- =============================================================================
-- Bildungsprogramm – Basis-Schema
-- =============================================================================
-- Erstellt alle Kern-Tabellen der Bildungsprogramm-App.
-- Datenbank: bildungsprogramm
-- Zielsystem: MariaDB >= 11.4
--
-- Hinweis: Alle IDs sind native MariaDB-UUIDs (128 Bit). Die App/API erhält sie
-- als normalen UUID-String (z. B. "6c56c0a1-3f37-596c-b825-aa2ecdf46f1f").
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Kurse
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS courses (
    id               UUID         DEFAULT UUID() PRIMARY KEY,
    name             VARCHAR(255) NOT NULL,
    description      TEXT,
    category         VARCHAR(100) NOT NULL DEFAULT 'allgemein',
    target_group     VARCHAR(100) NOT NULL DEFAULT 'alle',
    max_participants INT          DEFAULT 30,
    min_age          INT          DEFAULT 0,
    max_age          INT          DEFAULT 100,
    status           VARCHAR(20)  NOT NULL DEFAULT 'entwurf'
                     CHECK (status IN ('entwurf', 'aktiv', 'pausiert', 'beendet')),
    created_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at       TIMESTAMP    NULL,
    INDEX idx_courses_category (category),
    INDEX idx_courses_status (status),
    INDEX idx_courses_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Veranstaltungen / Events
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS events (
    id               UUID         DEFAULT UUID() PRIMARY KEY,
    course_id        UUID         NOT NULL,
    title            VARCHAR(255) NOT NULL,
    description      TEXT,
    location         VARCHAR(255),
    address          VARCHAR(500),
    latitude         DECIMAL(9,6),
    longitude        DECIMAL(9,6),
    start_time       DATETIME     NOT NULL,
    end_time         DATETIME,
    max_participants INT          DEFAULT 50,
    status           VARCHAR(20)  NOT NULL DEFAULT 'geplant'
                     CHECK (status IN ('geplant', 'angemeldet', 'stattfinden', 'abgesagt', 'abgeschlossen')),
    created_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at       TIMESTAMP    NULL,
    CONSTRAINT fk_events_course FOREIGN KEY (course_id)
        REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_events_course (course_id),
    INDEX idx_events_start_time (start_time),
    INDEX idx_events_status (status),
    INDEX idx_events_geo (latitude, longitude)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bestehende Datenbanken nachziehen.
ALTER TABLE events ADD COLUMN IF NOT EXISTS address VARCHAR(500) AFTER location;
ALTER TABLE events ADD COLUMN IF NOT EXISTS latitude DECIMAL(9,6) AFTER address;
ALTER TABLE events ADD COLUMN IF NOT EXISTS longitude DECIMAL(9,6) AFTER latitude;
ALTER TABLE events ADD INDEX IF NOT EXISTS idx_events_geo (latitude, longitude);

-- ---------------------------------------------------------------------------
-- Personen (Eltern, Kinder, Lehrer, Organisatoren)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS persons (
    id            UUID         DEFAULT UUID() PRIMARY KEY,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(255) UNIQUE,
    phone         VARCHAR(30),
    date_of_birth DATE,
    role          VARCHAR(20)  NOT NULL DEFAULT 'teilnehmer'
                  CHECK (role IN ('teilnehmer', 'eltern', 'kind', 'lehrer', 'organisator')),
    notes         TEXT,
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at    TIMESTAMP    NULL,
    INDEX idx_persons_role (role),
    INDEX idx_persons_last_name (last_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Anmeldungen
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS registrations (
    id            UUID         DEFAULT UUID() PRIMARY KEY,
    person_id     UUID         NOT NULL,
    event_id      UUID         NOT NULL,
    status        VARCHAR(20)  NOT NULL DEFAULT 'angemeldet'
                  CHECK (status IN ('angemeldet', 'bestaetigt', 'teilgenommen', 'abgemeldet', 'warteliste')),
    registered_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    cancelled_at  TIMESTAMP    NULL,
    notes         TEXT,
    CONSTRAINT fk_registrations_person FOREIGN KEY (person_id)
        REFERENCES persons(id) ON DELETE CASCADE,
    CONSTRAINT fk_registrations_event FOREIGN KEY (event_id)
        REFERENCES events(id) ON DELETE CASCADE,
    UNIQUE KEY unique_registration (person_id, event_id),
    INDEX idx_registrations_event (event_id),
    INDEX idx_registrations_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Eltern-Kind-Beziehungen
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS family_relationships (
    id                UUID        DEFAULT UUID() PRIMARY KEY,
    parent_id         UUID        NOT NULL,
    child_id          UUID        NOT NULL,
    relationship_type VARCHAR(50) NOT NULL DEFAULT 'vater'
                      CHECK (relationship_type IN ('vater', 'mutter', 'erziehungsberechtigter', 'vormund')),
    created_at        TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_family_parent FOREIGN KEY (parent_id)
        REFERENCES persons(id) ON DELETE CASCADE,
    CONSTRAINT fk_family_child FOREIGN KEY (child_id)
        REFERENCES persons(id) ON DELETE CASCADE,
    UNIQUE KEY unique_family (parent_id, child_id),
    INDEX idx_family_child (child_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Bildungsinhalte / Materialien
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS learning_materials (
    id              UUID         DEFAULT UUID() PRIMARY KEY,
    course_id       UUID         NOT NULL,
    title           VARCHAR(255) NOT NULL,
    description     TEXT,
    content         LONGTEXT,
    content_url     VARCHAR(500),
    file_path       VARCHAR(500),
    material_type   VARCHAR(50)  NOT NULL DEFAULT 'dokument'
                    CHECK (material_type IN ('dokument', 'video', 'audio', 'bild', 'link', 'präsentation', 'arbeit')),
    file_size_bytes BIGINT,
    download_count  INT          DEFAULT 0,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP    NULL,
    CONSTRAINT fk_materials_course FOREIGN KEY (course_id)
        REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_materials_course (course_id),
    INDEX idx_materials_type (material_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bestehende Datenbanken nachziehen (MariaDB unterstützt IF NOT EXISTS).
ALTER TABLE learning_materials ADD COLUMN IF NOT EXISTS content LONGTEXT AFTER description;

-- ---------------------------------------------------------------------------
-- Feedback / Bewertungen
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS feedbacks (
    id         UUID      DEFAULT UUID() PRIMARY KEY,
    person_id  UUID      NOT NULL,
    course_id  UUID      NOT NULL,
    event_id   UUID      NULL,
    rating     TINYINT   CHECK (rating BETWEEN 1 AND 5),
    comment    TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_feedbacks_person FOREIGN KEY (person_id)
        REFERENCES persons(id) ON DELETE CASCADE,
    CONSTRAINT fk_feedbacks_course FOREIGN KEY (course_id)
        REFERENCES courses(id) ON DELETE CASCADE,
    CONSTRAINT fk_feedbacks_event FOREIGN KEY (event_id)
        REFERENCES events(id) ON DELETE SET NULL,
    INDEX idx_feedbacks_course (course_id),
    INDEX idx_feedbacks_person (person_id),
    INDEX idx_feedbacks_event (event_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Aktivitäts-Protokoll
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS activity_log (
    id          UUID         DEFAULT UUID() PRIMARY KEY,
    person_id   UUID         NULL,
    action      VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50)  NOT NULL,
    entity_id   UUID         NULL,
    details     JSON,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_activity_person FOREIGN KEY (person_id)
        REFERENCES persons(id) ON DELETE SET NULL,
    INDEX idx_activity_action (action),
    INDEX idx_activity_entity (entity_type, entity_id),
    INDEX idx_activity_person (person_id),
    INDEX idx_activity_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Einstellungen
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS system_config (
    id          UUID         DEFAULT UUID() PRIMARY KEY,
    key_name    VARCHAR(100) NOT NULL UNIQUE,
    value       TEXT,
    description TEXT,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
