-- =============================================================================
-- Joshua-Tree: Seed-Daten
-- =============================================================================
-- Wissensbaum: Wissenschaft, Technik, Handwerk
-- MIME-Typen, Wissensknoten und Community-Notizen.
-- Idempotent: alle Statements verwenden INSERT IGNORE mit festen IDs.
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- MIME-Referenzen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO mime_references (id, mime_type, dateiendung, medienkategorie, beschreibung) VALUES
('M01', 'text/markdown',    '.md',   'Text / Skript', 'Strukturierte Lerntexte, Anleitungen und Zusammenfassungen.'),
('M02', 'application/pdf',  '.pdf',  'Dokument',      'Druckbare Arbeitsblätter, Baupläne und technische Zeichnungen.'),
('M03', 'video/mp4',        '.mp4',  'Video',         'Aufgezeichnete Vorlesungen, Tutorials und Praxis-Demonstrationen.'),
('M04', 'image/svg+xml',    '.svg',  'Grafik',        'Skalierbare Vektorgrafiken, Diagramme und Schaltpläne.'),
('M05', 'application/json', '.json', 'Interaktiv',    'Konfigurationsdaten für interaktive Quizze oder Simulationen.'),
('M06', 'audio/mpeg',       '.mp3',  'Audio',         'Podcasts, Hörbeiträge und Sprachaufnahmen.');

-- ---------------------------------------------------------------------------
-- Joshua-Tree: Wurzelknoten
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO joshua_tree (id, parent_id, detailgrad, status, titel, beschreibung, schwierigkeit, lernzeit_min, voraussetzung_id, mime_id) VALUES
-- Wissenschaft
(1,  NULL, 0, 'geprueft', 'Wissenschaft',        'Grundlagenforschung, Theorie und systematische Erkenntnisgewinnung.', NULL, NULL, NULL, NULL),
(10, 1,    1, 'geprueft', 'Physik',              'Lehre von den grundlegenden Phänomenen der Natur.',                   NULL, NULL, NULL, NULL),
(14, 1,    1, 'geprueft', 'Chemie',              'Lehre vom Aufbau, den Eigenschaften und der Umwandlung von Stoffen.', NULL, NULL, NULL, NULL),
-- Technik
(2,  NULL, 0, 'geprueft', 'Technik',             'Anwendung wissenschaftlicher Erkenntnisse zur Lösung praktischer Probleme.', NULL, NULL, NULL, NULL),
(20, 2,    1, 'geprueft', 'Informatik',          'Systematische Verarbeitung von Informationen und Daten.',             NULL, NULL, NULL, NULL),
(24, 2,    1, 'geprueft', 'Elektrotechnik',      'Technische Nutzung elektrischer Energie und Signale.',                NULL, NULL, NULL, NULL),
-- Handwerk
(3,  NULL, 0, 'geprueft', 'Handwerk',            'Praktische, manuelle und gestalterische Fertigkeiten sowie Materialkunde.', NULL, NULL, NULL, NULL),
(30, 3,    1, 'geprueft', 'Holzverarbeitung',    'Bearbeitung und Verbindung von Werkstoffen aus Holz.',                NULL, NULL, NULL, NULL),
(34, 3,    1, 'geprueft', 'Metallbearbeitung',   'Spanende und umformende Bearbeitung von Metallen.',                   NULL, NULL, NULL, NULL);

-- ---------------------------------------------------------------------------
-- Joshua-Tree: Themengebiete (Detailgrad 2)
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO joshua_tree (id, parent_id, detailgrad, status, titel, beschreibung, schwierigkeit, lernzeit_min, voraussetzung_id, mime_id) VALUES
-- Physik
(11, 10, 2, 'geprueft', 'Mechanik',                 'Bewegung von Körpern und Wirkung von Kräften.',            NULL, NULL, NULL, NULL),
(18, 10, 2, 'geprueft', 'Thermodynamik',            'Wärmelehre, Energie und Zustandsgrößen.',                  NULL, NULL, NULL, NULL),
(19, 10, 2, 'geprueft', 'Optik',                    'Licht, Linsen, Spiegel und optische Phänomene.',           NULL, NULL, NULL, NULL),
(28, 10, 2, 'geprueft', 'Wellen und Schall',        'Schwingungen, Wellenausbreitung und Akustik.',             NULL, NULL, NULL, NULL),
(29, 10, 2, 'geprueft', 'Elektromagnetismus',      'Elektrische und magnetische Felder sowie Induktion.',      NULL, NULL, NULL, NULL),
(38, 10, 2, 'geprueft', 'Kernphysik',               'Atomkerne, Radioaktivität und Kernenergie.',               NULL, NULL, NULL, NULL),
(39, 10, 2, 'geprueft', 'Astronomie',               'Sonnensystem, Sterne und das Universum.',                  NULL, NULL, NULL, NULL),
-- Chemie
(15, 14, 2, 'geprueft', 'Periodensystem & Bindungen', 'Aufbau der Atome und chemische Bindungsarten.',          NULL, NULL, NULL, NULL),
(48, 14, 2, 'geprueft', 'Organische Chemie',        'Kohlenstoffverbindungen und Bausteine des Lebens.',        NULL, NULL, NULL, NULL),
(49, 14, 2, 'geprueft', 'Analytische Chemie',       'Methoden zur Identifikation und Quantifizierung von Stoffen.', NULL, NULL, NULL, NULL),
-- Informatik
(21, 20, 2, 'geprueft', 'Datenbanken',              'Strukturierung und Abfrage relationaler Datenmodelle.',    NULL, NULL, NULL, NULL),
(40, 20, 2, 'geprueft', 'Algorithmen & Datenstrukturen', 'Sortieren, Suchen, Bäume, Graphen und Komplexität.',  NULL, NULL, NULL, NULL),
(41, 20, 2, 'geprueft', 'Webentwicklung',           'HTML, CSS, JavaScript, APIs und Backend-Grundlagen.',      NULL, NULL, NULL, NULL),
(42, 20, 2, 'geprueft', 'Netzwerke',                 'Internet, IP-Adressen, DNS, HTTP und Sicherheit.',         NULL, NULL, NULL, NULL),
(50, 20, 2, 'geprueft', 'Programmieren: Python',     'Einstieg in Python, Datentypen und Programmlogik.',        NULL, NULL, NULL, NULL),
-- Elektrotechnik
(25, 24, 2, 'geprueft', 'Schaltungstechnik',        'Grundlagen zu Stromkreisen, Widerständen und Bauteilen.',  NULL, NULL, NULL, NULL),
(46, 24, 2, 'geprueft', 'Digitale Logik',           'Logikgatter, Flip-Flops und programmierbare Logik.',       NULL, NULL, NULL, NULL),
(47, 24, 2, 'geprueft', 'Leistungselektronik',      'Transistoren, Netzteile und Leistungsumsetzung.',          NULL, NULL, NULL, NULL),
-- Holzverarbeitung
(31, 30, 2, 'geprueft', 'Holzverbindungen',         'Traditionelle und moderne Techniken zum Verbinden von Holzteilen.', NULL, NULL, NULL, NULL),
(43, 30, 2, 'geprueft', 'Sägen und Bohren',         'Werkzeuge und Techniken für präzise Schnitte und Bohrlöcher.', NULL, NULL, NULL, NULL),
(44, 30, 2, 'geprueft', 'Drechseln & Schnitzen',    'Gestaltende Holzbearbeitung mit Drechselbank und Schnitzwerkzeug.', NULL, NULL, NULL, NULL),
-- Metallbearbeitung
(35, 34, 2, 'geprueft', 'Fügetechniken',            'Dauerhaftes Verbinden metallischer Werkstücke.',           NULL, NULL, NULL, NULL),
(45, 34, 2, 'geprueft', 'Gießen, Schmieden & Wärmebehandlung', 'Urformen, Umformen und Gefügeveränderung von Metall.', NULL, NULL, NULL, NULL);

-- ---------------------------------------------------------------------------
-- Joshua-Tree: Lerneinheiten (Detailgrad 3)
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO joshua_tree (id, parent_id, detailgrad, status, titel, beschreibung, schwierigkeit, lernzeit_min, voraussetzung_id, mime_id) VALUES
-- Mechanik
(12, 11, 3, 'geprueft',    'Newtonsche Gesetze (Skript)', 'Einführung in die drei Grundgesetze der Bewegung.',                       'basis',           30, NULL, 'M01'),
(13, 11, 3, 'in_pruefung', 'Simulation: Freier Fall',     'Interaktive Web-Anwendung zur Berechnung der Fallbeschleunigung.',        'basis',           20, 12,   'M05'),
-- Periodensystem
(16, 15, 3, 'geprueft',    'Kovalente Bindungen',         'Erklärvideo zur Elektronenpaarbindung an einfachen Molekülen.',           'basis',           15, NULL, 'M03'),
(17, 15, 3, 'angelegt',    'Interaktives Periodensystem', 'Übungsmodul zur Bestimmung von Elektronegativität und Valenzelektronen.', 'fortgeschritten', 45, 16,   'M05'),
-- Datenbanken
(22, 21, 3, 'geprueft',    'SQL-Grundlagen (Video)',      'Erklärvideo zu SELECT, JOIN und hierarchischen Abfragen.',               'basis',           25, NULL, 'M03'),
(23, 21, 3, 'in_pruefung', 'Rekursive CTEs in SQL',       'Praxisleitfaden zur Abfrage von Baumstrukturen (wie dem Joshua-Tree).',   'experte',         60, 22,   'M01'),
-- Schaltungstechnik
(26, 25, 3, 'geprueft',    'Ohmsches Gesetz & Schaltpläne', 'Vektorgrafiken und Übungsaufgaben zu Reihen- und Parallelschaltungen.', 'basis',           35, NULL, 'M04'),
(27, 25, 3, 'angelegt',    'Mikrocontroller: Arduino Start', 'Anleitung zum Aufbau einer ersten LED-Schaltung mit Codebeispiel.',    'fortgeschritten', 50, 26,   'M02'),
-- Holzverbindungen
(32, 31, 3, 'geprueft',    'Werkzeuge & Sicherheit',      'Checkliste für den sicheren Umgang mit Stechbeitel und Säge.',            'basis',           15, NULL, 'M04'),
(33, 31, 3, 'in_pruefung', 'Bauplan: Schwalbenschwanz',   'Technische Zeichnung und Schritt-für-Schritt-Anleitung.',                 'fortgeschritten', 90, 32,   'M02'),
-- Fügetechniken
(36, 35, 3, 'geprueft',    'Grundlagen des MIG/MAG-Schweißens', 'Video-Tutorial zur Geräteeinstellung, Schutzgas und Nahtführung.',  'basis',           40, NULL, 'M03'),
(37, 35, 3, 'angelegt',    'Werkstoffkunde: Stahlsorten', 'Hörbeitrag und Übersicht zu Legierungen und Schweißbarkeit.',              'fortgeschritten', 30, 36,   'M06');

-- ---------------------------------------------------------------------------
-- Community-Notizen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO community_notes (note_id, tree_id, autor, erstellt_am, kategorie, notiz_text, verifiziert) VALUES
('CN01', 12, 'Physik_Max',    '2026-11-15', 'praxistipp',   'Das Beispiel mit dem Aufzug erklärt das Trägheitsprinzip besonders anschaulich.', TRUE),
('CN02', 13, 'Dr_Weber',      '2026-12-01', 'pruefhinweis', 'Luftwiderstand wird in der Simulation noch nicht berücksichtigt – bitte im Hinweistext ergänzen, bevor der Status auf „Geprüft“ gesetzt wird.', TRUE),
('CN03', 23, 'SQL_Ninja',     '2026-12-04', 'korrektur',    'Im Code-Beispiel für PostgreSQL fehlt bei WITH RECURSIVE ein Komma in Zeile 14.', FALSE),
('CN04', 33, 'Meister_Holz',  '2026-12-06', 'pruefhinweis', 'Bemaßung der Zinken auf Seite 2 des PDFs ist korrekt, aber die Angabe zur Holzfeuchte (8–10 %) sollte noch ergänzt werden.', TRUE),
('CN05', 36, 'SchweissProfi', '2026-12-07', 'ergaenzung',   'Für Dünnbleche unter 1,5 mm empfiehlt sich ergänzend der Hinweis auf das Impulsschweißen.', FALSE);

-- Wissensbereiche für ihre bestehende Sprache freischalten.
INSERT IGNORE INTO joshua_tree_sprachen (tree_id, sprache)
SELECT id, sprache FROM joshua_tree;
