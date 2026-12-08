-- =============================================================================
-- Bildungsprogramm – Seed-Daten
-- =============================================================================
-- Test- und Beispiel-Daten für die Bildungsprogramm-App
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Kurse
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO courses (id, name, description, category, target_group, max_participants, min_age, max_age, status) VALUES
(UUID(), 'Sprachwerkstatt', 'Gemeinsam Sprachen entdecken – Deutsch, Englisch und mehr', 'sprache', 'alle', 20, 6, 100, 'aktiv'),
(UUID(), 'Kreatives Gestalten', 'Malen, Basteln und kreative Projekte für Kinder und Eltern', 'kunst', 'alle', 15, 4, 100, 'aktiv'),
(UUID(), 'Natur erkunden', 'Outdoor-Abenteuer und naturwissenschaftliche Experimente', 'natur', 'alle', 25, 6, 14, 'aktiv'),
(UUID(), 'Musik und Rhythmus', 'Instrumente entdecken, singen und tanzen', 'musik', 'alle', 20, 3, 100, 'entwurf'),
(UUID(), 'Kochen mit Spaß', 'Einfache Rezepte und kulinarische Abenteuer', 'kochen', 'alle', 12, 8, 100, 'aktiv'),
(UUID(), 'Digital für Anfänger', 'Einführung in Tablet, Smartphone und Computer', 'digital', 'alle', 15, 16, 100, 'aktiv'),
(UUID(), 'Bewegung und Sport', 'Gemeinsam aktiv sein – für Groß und Klein', 'sport', 'alle', 30, 4, 100, 'pausiert'),
(UUID(), 'Geschichten und Theater', 'Sich ausdrücken durch Sprache und Darstellung', 'theater', 'alle', 15, 6, 100, 'entwurf');

-- ---------------------------------------------------------------------------
-- Personen – Eltern
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO persons (id, first_name, last_name, email, phone, date_of_birth, role, notes) VALUES
-- Eltern
(UUID(), 'Max', 'Mustermann', 'max.mustermann@email.de', '+49 123 4567890', '1985-03-15', 'eltern', 'Grillmeister des Teams'),
(UUID(), 'Maria', 'Mustermann', 'maria.mustermann@email.de', '+49 123 4567891', '1987-07-22', 'eltern', 'Organisations-Talent'),
(UUID(), 'Thomas', 'Schmidt', 'thomas.schmidt@email.de', '+49 176 1234567', '1983-11-08', 'eltern', 'Tech-Experte'),
(UUID(), 'Lisa', 'Schmidt', 'lisa.schmidt@email.de', '+49 176 1234568', '1986-04-14', 'eltern', 'Kreativkopf'),
(UUID(), 'Stefan', 'Müller', 'stefan.mueller@email.de', '+49 170 9876543', '1980-01-30', 'eltern', 'Projektverantwortlicher'),
(UUID(), 'Anna', 'Müller', 'anna.mueller@email.de', '+49 170 9876544', '1982-09-12', 'eltern', 'Verwaltungs-Ass'),
(UUID(), 'Michael', 'Wagner', 'michael.wagner@email.de', '+49 151 55551234', '1988-06-25', 'eltern', 'Foto-Enthusiast'),
(UUID(), 'Sarah', 'Wagner', 'sarah.wagner@email.de', '+49 151 55551235', '1989-12-03', 'eltern', 'Event-Organisatorin'),
(UUID(), 'Peter', 'Fischer', 'peter.fischer@email.de', '+49 170 1112223', '1984-02-17', 'eltern', 'Kochen-Profi'),
(UUID(), 'Claudia', 'Fischer', 'claudia.fischer@email.de', '+49 170 1112224', '1985-08-28', 'eltern', 'Kreativ-Expertin');

-- ---------------------------------------------------------------------------
-- Personen – Kinder
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO persons (id, first_name, last_name, email, phone, date_of_birth, role, notes) VALUES
-- Kinder
(UUID(), 'Tom', 'Mustermann', '', '', '2016-05-10', 'kind', 'Liebt Basteln und Malen'),
(UUID(), 'Emma', 'Mustermann', '', '', '2019-09-22', 'kind', 'Kleine Künstlerin'),
(UUID(), 'Jonas', 'Schmidt', '', '', '2017-03-14', 'kind', 'Naturforscher'),
(UUID(), 'Lena', 'Schmidt', '', '', '2020-01-05', 'kind', 'Tanzbegeistert'),
(UUID(), 'Finn', 'Müller', '', '', '2015-11-20', 'kind', 'Tech-Nerd'),
(UUID(), 'Lina', 'Wagner', '', '', '2018-07-08', 'kind', 'Sängerin'),
(UUID(), 'Noah', 'Wagner', '', '', '2021-04-02', 'kind', 'Abenteurer'),
(UUID(), 'Sophie', 'Fischer', '', '', '2014-06-15', 'kind', 'Bücherwurm');

-- ---------------------------------------------------------------------------
-- Eltern-Kind Beziehungen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO family_relationships (parent_id, child_id, relationship_type) VALUES
((SELECT id FROM persons WHERE first_name = 'Max' AND last_name = 'Mustermann'), (SELECT id FROM persons WHERE first_name = 'Tom' AND last_name = 'Mustermann'), 'vater'),
((SELECT id FROM persons WHERE first_name = 'Maria' AND last_name = 'Mustermann'), (SELECT id FROM persons WHERE first_name = 'Tom' AND last_name = 'Mustermann'), 'mutter'),
((SELECT id FROM persons WHERE first_name = 'Max' AND last_name = 'Mustermann'), (SELECT id FROM persons WHERE first_name = 'Emma' AND last_name = 'Mustermann'), 'vater'),
((SELECT id FROM persons WHERE first_name = 'Maria' AND last_name = 'Mustermann'), (SELECT id FROM persons WHERE first_name = 'Emma' AND last_name = 'Mustermann'), 'mutter'),
((SELECT id FROM persons WHERE first_name = 'Thomas' AND last_name = 'Schmidt'), (SELECT id FROM persons WHERE first_name = 'Jonas' AND last_name = 'Schmidt'), 'vater'),
((SELECT id FROM persons WHERE first_name = 'Lisa' AND last_name = 'Schmidt'), (SELECT id FROM persons WHERE first_name = 'Jonas' AND last_name = 'Schmidt'), 'mutter'),
((SELECT id FROM persons WHERE first_name = 'Thomas' AND last_name = 'Schmidt'), (SELECT id FROM persons WHERE first_name = 'Lena' AND last_name = 'Schmidt'), 'vater'),
((SELECT id FROM persons WHERE first_name = 'Lisa' AND last_name = 'Schmidt'), (SELECT id FROM persons WHERE first_name = 'Lena' AND last_name = 'Schmidt'), 'mutter'),
((SELECT id FROM persons WHERE first_name = 'Stefan' AND last_name = 'Müller'), (SELECT id FROM persons WHERE first_name = 'Finn' AND last_name = 'Müller'), 'vater'),
((SELECT id FROM persons WHERE first_name = 'Anna' AND last_name = 'Müller'), (SELECT id FROM persons WHERE first_name = 'Finn' AND last_name = 'Müller'), 'mutter'),
((SELECT id FROM persons WHERE first_name = 'Michael' AND last_name = 'Wagner'), (SELECT id FROM persons WHERE first_name = 'Lina' AND last_name = 'Wagner'), 'vater'),
((SELECT id FROM persons WHERE first_name = 'Sarah' AND last_name = 'Wagner'), (SELECT id FROM persons WHERE first_name = 'Lina' AND last_name = 'Wagner'), 'mutter'),
((SELECT id FROM persons WHERE first_name = 'Michael' AND last_name = 'Wagner'), (SELECT id FROM persons WHERE first_name = 'Noah' AND last_name = 'Wagner'), 'vater'),
((SELECT id FROM persons WHERE first_name = 'Sarah' AND last_name = 'Wagner'), (SELECT id FROM persons WHERE first_name = 'Noah' AND last_name = 'Wagner'), 'mutter'),
((SELECT id FROM persons WHERE first_name = 'Peter' AND last_name = 'Fischer'), (SELECT id FROM persons WHERE first_name = 'Sophie' AND last_name = 'Fischer'), 'vater'),
((SELECT id FROM persons WHERE first_name = 'Claudia' AND last_name = 'Fischer'), (SELECT id FROM persons WHERE first_name = 'Sophie' AND last_name = 'Fischer'), 'mutter');

-- ---------------------------------------------------------------------------
-- Veranstaltungen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO events (id, course_id, title, description, location, start_time, end_time, max_participants, status) VALUES
(UUID(), (SELECT id FROM courses WHERE name = 'Kreatives Gestalten'), 'Erstes Bastel-Afternoon', 'Kennenlernen und erste kreative Projekte', 'Schule, Raum 201', '2026-09-15 14:00:00', '2026-09-15 17:00:00', 15, 'geplant'),
(UUID(), (SELECT id FROM courses WHERE name = 'Kreatives Gestalten'), 'Farben und Formen', 'Mit Wasserfarben und Ton arbeiten', 'Schule, Kunst-Raum', '2026-09-22 14:00:00', '2026-09-22 17:00:00', 15, 'geplant'),
(UUID(), (SELECT id FROM courses WHERE name = 'Natur erkunden'), 'Herbstliche Entdeckertour', 'Natur erkunden und sammeln', 'Stadtpark', '2026-10-05 10:00:00', '2026-10-05 15:00:00', 25, 'geplant'),
(UUID(), (SELECT id FROM courses WHERE name = 'Kochen mit Spaß'), 'Pizza selbst machen', 'Teig zubereiten und backen', 'Schule, Küche', '2026-10-12 15:00:00', '2026-10-12 18:00:00', 12, 'geplant'),
(UUID(), (SELECT id FROM courses WHERE name = 'Sprachwerkstatt'), 'Geschichten-Stunde', 'Gemeinsam lesen und erzählen', 'Schule, Bibliothek', '2026-10-19 16:00:00', '2026-10-19 18:00:00', 20, 'geplant'),
(UUID(), (SELECT id FROM courses WHERE name = 'Digital für Anfänger'), 'Tablet-Kennenlernen', 'Erster Umgang mit dem iPad', 'Schule, PC-Raum', '2026-10-26 14:00:00', '2026-10-26 16:00:00', 15, 'geplant'),
(UUID(), (SELECT id FROM courses WHERE name = 'Musik und Rhythmus'), 'Instrumenten-Basar', 'Verschiedene Instrumente ausprobieren', 'Schule, Aula', '2026-11-02 15:00:00', '2026-11-02 18:00:00', 20, 'geplant'),
(UUID(), (SELECT id FROM courses WHERE name = 'Bewegung und Sport'), 'Olympiade der Kleinen', 'Sportliche Wettbewerbe', 'Schulhof', '2026-11-09 10:00:00', '2026-11-09 14:00:00', 30, 'geplant');

-- ---------------------------------------------------------------------------
-- Bildungsmaterialien
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO learning_materials (id, course_id, title, description, material_type, file_size_bytes) VALUES
(UUID(), (SELECT id FROM courses WHERE name = 'Kreatives Gestalten'), 'Bastel-Anleitung Fabelwesen', 'Schritt-für-Schritt Anleitung zum Basteln', 'dokument', NULL),
(UUID(), (SELECT id FROM courses WHERE name = 'Kreatives Gestalten'), 'Material-Liste', 'Alle benötigten Materialien', 'dokument', NULL),
(UUID(), (SELECT id FROM courses WHERE name = 'Natur erkunden'), 'Pflanzen-Bestimmung', 'Wald- und Wiesenpflanzen erkennen', 'link', NULL),
(UUID(), (SELECT id FROM courses WHERE name = 'Kochen mit Spaß'), 'Grundteig-Rezept', 'Basis für Pizza, Flammkuchen und mehr', 'dokument', NULL),
(UUID(), (SELECT id FROM courses WHERE name = 'Sprachwerkstatt'), 'Laut-Buchstabentabelle', 'Alphabet und Aussprache', 'präsentation', NULL),
(UUID(), (SELECT id FROM courses WHERE name = 'Digital für Anfänger'), 'iPad-Einführung', 'Erste Schritte mit dem Tablet', 'video', NULL);

-- ---------------------------------------------------------------------------
-- System-Einstellungen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO system_config (key_name, value, description) VALUES
('app_name', 'Bildungsprogramm', 'Name der Anwendung'),
('app_version', '1.0.0', 'Aktuelle Versionsnummer'),
('max_registrations_per_person', '5', 'Maximale Anzahl an registrations pro Person'),
('event_reminder_hours', '24', 'Erinnerung Stunden vor Event'),
('grill_event_enabled', 'true', 'Grill-Event aktiviert'),
('disco_event_enabled', 'true', 'Disco-Event aktiviert');
