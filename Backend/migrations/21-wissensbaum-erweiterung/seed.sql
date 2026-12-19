-- =============================================================================
-- Wissensbaum-Erweiterung und empfohlenes Mindestalter
-- =============================================================================
-- Idempotent: INSERT IGNORE mit festen IDs, Updates nur für noch nicht
-- gesetzte Mindestalter.
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Fehlende Themenzweige im joshua_tree
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO joshua_tree
    (id, parent_id, detailgrad, status, titel, beschreibung, schwierigkeit, lernzeit_min, voraussetzung_id, mime_id)
VALUES
-- Wissenschaftliche Themen ohne eigenen Knoten
(74, 1,  1, 'angelegt', 'Sport & Fitness',       'Bewegung, Training, Calisthenics und körperliche Fitness.',            NULL, NULL, NULL, NULL),
(75, 1,  1, 'angelegt', 'Ernährung & Kochen',    'Lebensmittel, Rezepte und ausgewogene Ernährung.',                     NULL, NULL, NULL, NULL),
(76, 1,  1, 'angelegt', 'Medizin & Gesundheit',  'Krankheitsbilder, Therapien und Gesundheitsvorsorge.',                 NULL, NULL, NULL, NULL),
(77, 1,  1, 'angelegt', 'Sprache & Literatur',   'Sprachen, Grammatik, Rechtschreibung und literarische Texte.',         NULL, NULL, NULL, NULL),
(78, 1,  1, 'angelegt', 'Kinder & Vorschule',    'Lern- und Alltagsinhalte für Kinder im Vorschulalter.',                NULL, NULL, NULL, NULL),
-- Wirtschaft als Unterthema von Gesellschaft & Politik (#71)
(79, 71, 2, 'angelegt', 'Wirtschaft',            'Wirtschaftspolitik, Märkte, Finanzen und Unternehmen.',                NULL, NULL, NULL, NULL),
-- Basteln & DIY unter Handwerk (#3)
(80, 3,  1, 'angelegt', 'Basteln & DIY',         'Kreatives Gestalten und Do-it-yourself-Projekte.',                     NULL, NULL, NULL, NULL);

-- ---------------------------------------------------------------------------
-- Empfohlenes Mindestalter für bestehende Videos (nur leere Werte)
-- ---------------------------------------------------------------------------
UPDATE youtube_channel_videos v
JOIN joshua_tree t ON t.id = v.assigned_tree_id
SET v.empfohlenes_mindestalter = CASE
    WHEN t.titel = 'Kinder & Vorschule' THEN 3
    WHEN t.titel = 'Basteln & DIY' THEN 8
    WHEN t.titel IN ('Sport & Fitness', 'Medizin & Gesundheit',
                     'Gesellschaft & Politik', 'Philosophie & Ethik', 'Wirtschaft') THEN 14
    WHEN t.titel IN ('Ernährung & Kochen', 'Geschichte') THEN 12
    ELSE 10
END
WHERE v.empfohlenes_mindestalter IS NULL;

UPDATE youtube_channel_videos
SET empfohlenes_mindestalter = 10
WHERE empfohlenes_mindestalter IS NULL;

UPDATE youtube_videos v
JOIN joshua_tree t ON t.id = v.tree_id
SET v.empfohlenes_mindestalter = CASE
    WHEN t.titel = 'Kinder & Vorschule' THEN 3
    WHEN t.titel = 'Basteln & DIY' THEN 8
    WHEN t.titel IN ('Sport & Fitness', 'Medizin & Gesundheit',
                     'Gesellschaft & Politik', 'Philosophie & Ethik', 'Wirtschaft') THEN 14
    WHEN t.titel IN ('Ernährung & Kochen', 'Geschichte') THEN 12
    ELSE 10
END
WHERE v.empfohlenes_mindestalter IS NULL;

UPDATE youtube_videos
SET empfohlenes_mindestalter = 10
WHERE empfohlenes_mindestalter IS NULL;

-- Wissensbereiche für ihre bestehende Sprache freischalten.
INSERT IGNORE INTO joshua_tree_sprachen (tree_id, sprache)
SELECT id, sprache FROM joshua_tree;
