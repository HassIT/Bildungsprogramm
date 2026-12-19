-- =============================================================================
-- Joshua-Tree: Wissens-Baum – Schema
-- =============================================================================
-- Rekursiver Wissensbaum mit MIME-Referenzen, YouTube-Videos und
-- Community-Notizen. Zielsystem: MariaDB >= 11.4.
--
-- Wichtig: mime_references wird zuerst erstellt, weil joshua_tree darauf
-- per Fremdschlüssel verweist.
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- MIME-Referenzen (Medientypen)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mime_references (
    id              VARCHAR(10)  PRIMARY KEY,
    mime_type       VARCHAR(100) NOT NULL UNIQUE,
    dateiendung     VARCHAR(10)  NOT NULL UNIQUE,
    medienkategorie VARCHAR(50)  NOT NULL,
    beschreibung    TEXT,
    INDEX idx_mime_kategorie (medienkategorie)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Joshua-Tree (Wissens-Baum)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS joshua_tree (
    id               INT          PRIMARY KEY,
    parent_id        INT          NULL,
    detailgrad       TINYINT      NOT NULL DEFAULT 0
                     CHECK (detailgrad BETWEEN 0 AND 3),
    status           VARCHAR(20)  NOT NULL DEFAULT 'angelegt'
                     CHECK (status IN ('angelegt', 'in_pruefung', 'geprueft')),
    sprache          VARCHAR(10)  NOT NULL DEFAULT 'de',
    titel            VARCHAR(255) NOT NULL,
    beschreibung     TEXT,
    schwierigkeit    VARCHAR(20)  NULL
                     CHECK (schwierigkeit IN ('basis', 'fortgeschritten', 'experte')),
    lernzeit_min     INT          NULL,
    voraussetzung_id INT          NULL,
    mime_id          VARCHAR(10)  NULL,
    created_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_tree_parent FOREIGN KEY (parent_id)
        REFERENCES joshua_tree(id) ON DELETE SET NULL,
    CONSTRAINT fk_tree_voraussetzung FOREIGN KEY (voraussetzung_id)
        REFERENCES joshua_tree(id) ON DELETE SET NULL,
    CONSTRAINT fk_tree_mime FOREIGN KEY (mime_id)
        REFERENCES mime_references(id) ON DELETE SET NULL,
    INDEX idx_tree_parent (parent_id),
    INDEX idx_tree_status (status),
    INDEX idx_tree_detail (detailgrad),
    INDEX idx_tree_titel (titel),
    INDEX idx_tree_sprache (sprache)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Community-Notizen (Anmerkungen & Qualitätsprüfung)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS community_notes (
    note_id     VARCHAR(10)  PRIMARY KEY,
    tree_id     INT          NOT NULL,
    autor       VARCHAR(100) NOT NULL,
    erstellt_am DATE         NOT NULL,
    kategorie   VARCHAR(30)  NOT NULL
                CHECK (kategorie IN ('korrektur', 'ergaenzung', 'pruefhinweis', 'praxistipp')),
    notiz_text  TEXT         NOT NULL,
    verifiziert BOOLEAN      DEFAULT FALSE,
    CONSTRAINT fk_notes_tree FOREIGN KEY (tree_id)
        REFERENCES joshua_tree(id) ON DELETE CASCADE,
    INDEX idx_notes_tree (tree_id),
    INDEX idx_notes_kategorie (kategorie),
    INDEX idx_notes_autor (autor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Wissensbaum-Sprachen: Ein Wissensbereich (ID) kann in mehreren Sprachen
-- verfügbar sein. Die Zuordnung erfolgt unabhängig von Titel/Inhalt.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS joshua_tree_sprachen (
    tree_id      INT         NOT NULL,
    sprache      VARCHAR(10) NOT NULL,
    created_at   TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (tree_id, sprache),
    INDEX idx_tree_sprachen_sprache (sprache),
    CONSTRAINT fk_tree_sprachen_tree FOREIGN KEY (tree_id)
        REFERENCES joshua_tree(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- YouTube-Videos (externe Lernvideos pro Wissens-Knoten)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS youtube_videos (
    id            INT          PRIMARY KEY AUTO_INCREMENT,
    tree_id       INT          NOT NULL,
    video_id      VARCHAR(32)  NOT NULL,
    titel         VARCHAR(255) NOT NULL,
    beschreibung  TEXT,
    transkript    LONGTEXT,
    kanal         VARCHAR(100) NOT NULL,
    dauer         VARCHAR(10),
    thumbnail_url VARCHAR(500),
    url           VARCHAR(500) NOT NULL,
    sprache       VARCHAR(10)  NOT NULL DEFAULT 'de',
    sprachen      VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'Kommagetrennte Sprachen inkl. Übersetzungsmöglichkeiten',
    empfohlenes_mindestalter TINYINT UNSIGNED NULL COMMENT 'Empfohlenes Mindestalter in Jahren',
    schwierigkeit VARCHAR(20)  NULL,
    CONSTRAINT fk_youtube_tree FOREIGN KEY (tree_id)
        REFERENCES joshua_tree(id) ON DELETE CASCADE,
    UNIQUE KEY unique_video (video_id),
    INDEX idx_yt_tree (tree_id),
    INDEX idx_yt_sprache (sprache),
    INDEX idx_yt_kanal (kanal),
    INDEX idx_yt_titel (titel)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bestehende Datenbanken nachziehen.
ALTER TABLE youtube_videos ADD COLUMN IF NOT EXISTS transkript LONGTEXT AFTER beschreibung;
