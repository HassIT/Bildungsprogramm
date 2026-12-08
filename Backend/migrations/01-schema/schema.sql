-- =============================================================================
-- Bildungsprogramm – Schema Definition
-- =============================================================================
-- Erstellt alle Tabellen für die Bildungsprogramm-App
-- Datenbank: bildungsprogramm
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Kurse
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS courses (
    id            UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    name          VARCHAR(255) NOT NULL,
    description   TEXT,
    category      VARCHAR(100) NOT NULL DEFAULT 'allgemein',
    target_group  VARCHAR(100) NOT NULL DEFAULT 'alle',
    max_participants INT       DEFAULT 30,
    min_age       INT         DEFAULT 0,
    max_age       INT         DEFAULT 100,
    status        VARCHAR(20) NOT NULL DEFAULT 'entwurf'
                CHECK (status IN ('entwurf', 'aktiv', 'pausiert', 'beendet')),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at    TIMESTAMP NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_courses_category ON courses(category);
CREATE INDEX idx_courses_status ON courses(status);

-- ---------------------------------------------------------------------------
-- Veranstaltungen / Events
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS events (
    id              UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    course_id       UUID         NOT NULL,
    title           VARCHAR(255) NOT NULL,
    description     TEXT,
    location        VARCHAR(255),
    start_time      DATETIME     NOT NULL,
    end_time        DATETIME,
    max_participants INT         DEFAULT 50,
    status          VARCHAR(20) NOT NULL DEFAULT 'geplant'
                CHECK (status IN ('geplant', 'angemeldet', 'stattfinden', 'abgesagt', 'abgeschlossen')),
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP NULL,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_events_course ON events(course_id);
CREATE INDEX idx_events_start_time ON events(start_time);

-- ---------------------------------------------------------------------------
-- Teilnehmer / Personen
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS persons (
    id              UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100) NOT NULL,
    email           VARCHAR(255) UNIQUE,
    phone           VARCHAR(30),
    date_of_birth   DATE,
    role            VARCHAR(20) NOT NULL DEFAULT 'teilnehmer'
                CHECK (role IN ('teilnehmer', 'eltern', 'kind', 'lehrer', 'organisator')),
    notes           TEXT,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_persons_email ON persons(email);
CREATE INDEX idx_persons_role ON persons(role);

-- ---------------------------------------------------------------------------
-- Anmeldung / Registration
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS registrations (
    id              UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    person_id       UUID         NOT NULL,
    event_id        UUID         NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'angemeldet'
                CHECK (status IN ('angemeldet', 'bestaetigt', 'teilgenommen', 'abgemeldet', 'warteliste')),
    registered_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cancelled_at    TIMESTAMP NULL,
    notes           TEXT,
    FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    UNIQUE KEY unique_registration (person_id, event_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_registrations_person ON registrations(person_id);
CREATE INDEX idx_registrations_event ON registrations(event_id);

-- ---------------------------------------------------------------------------
-- Eltern-Kind Beziehung
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS family_relationships (
    id          UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    parent_id   UUID         NOT NULL,
    child_id    UUID         NOT NULL,
    relationship_type VARCHAR(50) NOT NULL DEFAULT 'vater'
                CHECK (relationship_type IN ('vater', 'mutter', 'erziehungsberechtigter', 'vormund')),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_id) REFERENCES persons(id) ON DELETE CASCADE,
    FOREIGN KEY (child_id) REFERENCES persons(id) ON DELETE CASCADE,
    UNIQUE KEY unique_family (parent_id, child_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Bildungsinhalte / Learning Materials
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS learning_materials (
    id              UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    course_id       UUID         NOT NULL,
    title           VARCHAR(255) NOT NULL,
    description     TEXT,
    content_url     VARCHAR(500),
    file_path       VARCHAR(500),
    material_type   VARCHAR(50) NOT NULL DEFAULT 'dokument'
                CHECK (material_type IN ('dokument', 'video', 'audio', 'bild', 'link', 'präsentation', 'arbeit')),
    file_size_bytes BIGINT,
    download_count  INT DEFAULT 0,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP NULL,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_materials_course ON learning_materials(course_id);
CREATE INDEX idx_materials_type ON learning_materials(material_type);

-- ---------------------------------------------------------------------------
-- Feedback / Bewertungen
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS feedbacks (
    id          UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    person_id   UUID         NOT NULL,
    course_id   UUID         NOT NULL,
    event_id    UUID,
    rating      TINYINT CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_feedbacks_course ON feedbacks(course_id);
CREATE INDEX idx_feedbacks_person ON feedbacks(person_id);

-- ---------------------------------------------------------------------------
-- Aktivitäts-Log
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS activity_log (
    id          UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    person_id   UUID,
    action      VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id   UUID,
    details     JSON,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_activity_log_action ON activity_log(action);
CREATE INDEX idx_activity_log_entity ON activity_log(entity_type, entity_id);
CREATE INDEX idx_activity_log_person ON activity_log(person_id);

-- ---------------------------------------------------------------------------
-- Einstellungen / System Config
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS system_config (
    id          UUID         DEFAULT gen_random_uuid() PRIMARY KEY,
    key_name    VARCHAR(100) NOT NULL UNIQUE,
    value       TEXT,
    description TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
