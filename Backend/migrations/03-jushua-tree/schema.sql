-- =============================================================================
-- Jushua-Tree: Wissens-Baum – Schema
-- =============================================================================
-- Rekursiver Wissensbaum mit MIME-Referenzen und Community-Notizen.
-- Wird nach migrations/03-jushua-tree/ kopiert.
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Jushua-Tree (Wissens-Baum)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS jushua_tree (
    id                  INT            PRIMARY KEY,
    parent_id           INT,
    detailgrad          TINYINT  NOT NULL DEFAULT 0
                         CHECK (detailgrad BETWEEN 0 AND 3),
    status              VARCHAR(20)  NOT NULL DEFAULT 'angelegt'
                         CHECK (status IN ('angelegt', 'in_pruefung', 'geprueft')),
    titel               VARCHAR(255) NOT NULL,
    beschreibung        TEXT,
    schwierigkeit       VARCHAR(20)  CHECK (schwierigkeit IN ('basis', 'fortgeschritten', 'experte')),
    lernzeit_min        INT,
    voraussetzung_id    INT,
    mime_id             VARCHAR(10),
    youtube_video_ids TEXT,
    FOREIGN KEY (parent_id)   REFERENCES jushua_tree(id) ON DELETE SET NULL,
    FOREIGN KEY (voraussetzung_id) REFERENCES jushua_tree(id) ON DELETE SET NULL,
    FOREIGN KEY (mime_id)     REFERENCES mime_references(id) ON DELETE SET NULL,
    UNIQUE KEY unique_parent_child (parent_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_tree_parent ON jushua_tree(parent_id);
CREATE INDEX idx_tree_status ON jushua_tree(status);
CREATE INDEX idx_tree_detail ON jushua_tree(detailgrad);

-- ---------------------------------------------------------------------------
-- MIME-Referenzen (Medientypen)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mime_references (
    id                 VARCHAR(10)    PRIMARY KEY,
    mime_type          VARCHAR(100)   NOT NULL UNIQUE,
    dateiendung        VARCHAR(10)    NOT NULL UNIQUE,
    medienkategorie    VARCHAR(50)    NOT NULL,
    beschreibung       TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_mime_kategorie ON mime_references(medienkategorie);

-- ---------------------------------------------------------------------------
-- Community-Notizen (Anmerkungen & Qualitätsprüfung)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS community_notes (
    note_id        VARCHAR(10)    PRIMARY KEY,
    tree_id        INT            NOT NULL,
    autor          VARCHAR(100)   NOT NULL,
    erstellt_am    DATE           NOT NULL,
    kategor        VARCHAR(30)    NOT NULL
                         CHECK (kategorie IN ('korrektur', 'ergaenzung', 'pruefhinweis', 'praxistipp')),
    notiz_text     TEXT           NOT NULL,
    verifiziert    BOOLEAN        DEFAULT FALSE,
    FOREIGN KEY (tree_id) REFERENCES jushua_tree(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_notes_tree ON community_notes(tree_id);
CREATE INDEX idx_notes_kategorie ON community_notes(kategorie);
CREATE INDEX idx_notes_autor ON community_notes(autor);

-- ---------------------------------------------------------------------------
-- YouTube-Videos (externe Lernvideos pro Wissens-Knoten)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS youtube_videos (
    id              INT            PRIMARY KEY AUTO_INCREMENT,
    tree_id         INT            NOT NULL,
    video_id        VARCHAR(20)    NOT NULL,
    titel           VARCHAR(255)   NOT NULL,
    beschreibung    TEXT,
    kanal           VARCHAR(100)   NOT NULL,
    dauer           VARCHAR(10),
    thumbnail_url   VARCHAR(500),
    url             VARCHAR(500)   NOT NULL,
    sprach          VARCHAR(10)    NOT NULL DEFAULT 'de',
    Schwierigkeit   VARCHAR(20),
    FOREIGN KEY (tree_id) REFERENCES jushua_tree(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_yt_tree ON youtube_videos(tree_id);
CREATE INDEX idx_yt_sprache ON youtube_videos(sprach);
CREATE INDEX idx_yt_kanal ON youtube_videos(kanal);
