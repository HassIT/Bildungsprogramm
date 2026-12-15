-- =============================================================================
-- Bildungsprogramm – Seed-Daten
-- =============================================================================
-- Test- und Beispiel-Daten für die Bildungsprogramm-App.
-- Idempotent: alle Datensätze verwenden feste UUIDs + INSERT IGNORE.
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Kurse
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO courses (id, name, description, category, target_group, max_participants, min_age, max_age, status) VALUES
('6c56c0a1-3f37-596c-b825-aa2ecdf46f1f', 'Sprachwerkstatt',          'Gemeinsam Sprachen entdecken – Deutsch, Englisch und mehr',        'sprache', 'alle', 20, 6,  100, 'geplant'),
('0e1c0247-bae2-5e42-b845-76b55215612b', 'Kreatives Gestalten',      'Malen, Basteln und kreative Projekte für Kinder und Eltern',       'kunst',   'alle', 15, 4,  100, 'geplant'),
('710d916e-5f9d-52ba-add3-9634d99a52d4', 'Natur erkunden',           'Outdoor-Abenteuer und naturwissenschaftliche Experimente',         'natur',   'alle', 25, 6,  14,  'geplant'),
('3dcf055e-f1be-5225-b7bc-37a4b52cc6b7', 'Musik und Rhythmus',       'Instrumente entdecken, singen und tanzen',                         'musik',   'alle', 20, 3,  100, 'geplant'),
('0b58220c-33dc-55d9-84ba-dd657d8a012c', 'Kochen mit Spaß',          'Einfache Rezepte und kulinarische Abenteuer',                      'kochen',  'alle', 12, 8,  100, 'geplant'),
('4275cc79-510c-555e-b742-7876614b7357', 'Digital für Anfänger',     'Einführung in Tablet, Smartphone und Computer',                    'digital', 'alle', 15, 16, 100, 'geplant'),
('c9d622ed-d1c3-5e65-90e1-ca4f93ae91dc', 'Bewegung und Sport',       'Gemeinsam aktiv sein – für Groß und Klein',                        'sport',   'alle', 30, 4,  100, 'geplant'),
('5c9a5523-0f8f-5376-a1ca-4d66ceceae1c', 'Geschichten und Theater',  'Sich ausdrücken durch Sprache und Darstellung',                    'theater', 'alle', 15, 6,  100, 'geplant');

-- ---------------------------------------------------------------------------
-- Personen – Eltern
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO persons (id, first_name, last_name, email, phone, date_of_birth, role, notes) VALUES
('f184e754-9a5f-54c3-8fb1-3d27524fb6f2', 'Max',     'Mustermann', 'max.mustermann@email.de',     '+49 123 4567890', '1985-03-15', 'eltern', 'Grillmeister des Teams'),
('96ebb7c8-1a1f-52a8-8b8c-6bd417734ac9', 'Maria',   'Mustermann', 'maria.mustermann@email.de',   '+49 123 4567891', '1987-07-22', 'eltern', 'Organisations-Talent'),
('f47929cc-00bb-5c8b-827d-152bad95f1ec', 'Thomas',  'Schmidt',    'thomas.schmidt@email.de',     '+49 176 1234567', '1983-11-08', 'eltern', 'Tech-Experte'),
('ecac5fdf-cbaf-5ab3-b62c-83f31f875041', 'Lisa',    'Schmidt',    'lisa.schmidt@email.de',       '+49 176 1234568', '1986-04-14', 'eltern', 'Kreativkopf'),
('7f0f8fd4-b2ac-5bee-9b70-cee87826bf14', 'Stefan',  'Müller',     'stefan.mueller@email.de',     '+49 170 9876543', '1980-01-30', 'eltern', 'Projektverantwortlicher'),
('d01f242c-b7c6-586c-99fd-a9c7b52cccf2', 'Anna',    'Müller',     'anna.mueller@email.de',       '+49 170 9876544', '1982-09-12', 'eltern', 'Verwaltungs-Ass'),
('c1e70f39-fb7c-5a33-9bbe-aaab60b3e8b0', 'Michael', 'Wagner',     'michael.wagner@email.de',     '+49 151 55551234', '1988-06-25', 'eltern', 'Foto-Enthusiast'),
('ab58ce6b-94fb-5777-a2c5-601bd4b2fd3b', 'Sarah',   'Wagner',     'sarah.wagner@email.de',       '+49 151 55551235', '1989-12-03', 'eltern', 'Event-Organisatorin'),
('8b96ae9e-d66d-52a9-b528-5546417125c2', 'Peter',   'Fischer',    'peter.fischer@email.de',      '+49 170 1112223', '1984-02-17', 'eltern', 'Kochen-Profi'),
('bda54107-ec65-5902-9440-18d73709f7a0', 'Claudia', 'Fischer',    'claudia.fischer@email.de',    '+49 170 1112224', '1985-08-28', 'eltern', 'Kreativ-Expertin');

-- ---------------------------------------------------------------------------
-- Personen – Kinder (ohne E-Mail/Telefon => NULL, damit UNIQUE nicht kollidiert)
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO persons (id, first_name, last_name, email, phone, date_of_birth, role, notes) VALUES
('61ca1437-003b-5852-9f50-ffcb0cb45f6a', 'Tom',    'Mustermann', NULL, NULL, '2016-05-10', 'kind', 'Liebt Basteln und Malen'),
('07e63b6b-af20-5f18-a588-336ab987b60d', 'Emma',   'Mustermann', NULL, NULL, '2019-09-22', 'kind', 'Kleine Künstlerin'),
('132115bb-1ed3-5678-ac1e-9e9359e00c71', 'Jonas',  'Schmidt',    NULL, NULL, '2017-03-14', 'kind', 'Naturforscher'),
('b3d95273-7c76-5b7d-848b-95d0118d5ce6', 'Lena',   'Schmidt',    NULL, NULL, '2020-01-05', 'kind', 'Tanzbegeistert'),
('be0890eb-dc21-5d07-9eb4-bac90a994165', 'Finn',   'Müller',     NULL, NULL, '2015-11-20', 'kind', 'Tech-Nerd'),
('e6aa040a-ecb1-579c-8a4a-7673ed76785a', 'Lina',   'Wagner',     NULL, NULL, '2018-07-08', 'kind', 'Sängerin'),
('f2a8a30a-5e07-5581-bb7a-7d659f1a440c', 'Noah',   'Wagner',     NULL, NULL, '2021-04-02', 'kind', 'Abenteurer'),
('438ecb77-2dd0-5c33-b31c-1ebf8d640050', 'Sophie', 'Fischer',    NULL, NULL, '2014-06-15', 'kind', 'Bücherwurm');

-- ---------------------------------------------------------------------------
-- Eltern-Kind-Beziehungen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO family_relationships (parent_id, child_id, relationship_type) VALUES
('f184e754-9a5f-54c3-8fb1-3d27524fb6f2', '61ca1437-003b-5852-9f50-ffcb0cb45f6a', 'vater'),
('96ebb7c8-1a1f-52a8-8b8c-6bd417734ac9', '61ca1437-003b-5852-9f50-ffcb0cb45f6a', 'mutter'),
('f184e754-9a5f-54c3-8fb1-3d27524fb6f2', '07e63b6b-af20-5f18-a588-336ab987b60d', 'vater'),
('96ebb7c8-1a1f-52a8-8b8c-6bd417734ac9', '07e63b6b-af20-5f18-a588-336ab987b60d', 'mutter'),
('f47929cc-00bb-5c8b-827d-152bad95f1ec', '132115bb-1ed3-5678-ac1e-9e9359e00c71', 'vater'),
('ecac5fdf-cbaf-5ab3-b62c-83f31f875041', '132115bb-1ed3-5678-ac1e-9e9359e00c71', 'mutter'),
('f47929cc-00bb-5c8b-827d-152bad95f1ec', 'b3d95273-7c76-5b7d-848b-95d0118d5ce6', 'vater'),
('ecac5fdf-cbaf-5ab3-b62c-83f31f875041', 'b3d95273-7c76-5b7d-848b-95d0118d5ce6', 'mutter'),
('7f0f8fd4-b2ac-5bee-9b70-cee87826bf14', 'be0890eb-dc21-5d07-9eb4-bac90a994165', 'vater'),
('d01f242c-b7c6-586c-99fd-a9c7b52cccf2', 'be0890eb-dc21-5d07-9eb4-bac90a994165', 'mutter'),
('c1e70f39-fb7c-5a33-9bbe-aaab60b3e8b0', 'e6aa040a-ecb1-579c-8a4a-7673ed76785a', 'vater'),
('ab58ce6b-94fb-5777-a2c5-601bd4b2fd3b', 'e6aa040a-ecb1-579c-8a4a-7673ed76785a', 'mutter'),
('c1e70f39-fb7c-5a33-9bbe-aaab60b3e8b0', 'f2a8a30a-5e07-5581-bb7a-7d659f1a440c', 'vater'),
('ab58ce6b-94fb-5777-a2c5-601bd4b2fd3b', 'f2a8a30a-5e07-5581-bb7a-7d659f1a440c', 'mutter'),
('8b96ae9e-d66d-52a9-b528-5546417125c2', '438ecb77-2dd0-5c33-b31c-1ebf8d640050', 'vater'),
('bda54107-ec65-5902-9440-18d73709f7a0', '438ecb77-2dd0-5c33-b31c-1ebf8d640050', 'mutter');

-- ---------------------------------------------------------------------------
-- Veranstaltungen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO events (id, course_id, title, description, location, start_time, end_time, max_participants, status) VALUES
('c7511081-543a-5aa4-9532-e80b67a99712', '0e1c0247-bae2-5e42-b845-76b55215612b', 'Erstes Bastel-Afternoon', 'Kennenlernen und erste kreative Projekte',  'Schule, Raum 201',   '2027-09-15 14:00:00', '2027-09-15 17:00:00', 15, 'geplant'),
('5af05c58-3c09-56b3-847c-0e2b63b78c0e', '0e1c0247-bae2-5e42-b845-76b55215612b', 'Farben und Formen',       'Mit Wasserfarben und Ton arbeiten',          'Schule, Kunst-Raum', '2027-09-22 14:00:00', '2027-09-22 17:00:00', 15, 'geplant'),
('28a40a5c-6a14-5247-ba85-055413bd1b21', '710d916e-5f9d-52ba-add3-9634d99a52d4', 'Herbstliche Entdeckertour', 'Natur erkunden und sammeln',               'Stadtpark',          '2027-10-05 10:00:00', '2027-10-05 15:00:00', 25, 'geplant'),
('f5b17b85-1bd3-5489-b258-a9657d8425b6', '0b58220c-33dc-55d9-84ba-dd657d8a012c', 'Pizza selbst machen',     'Teig zubereiten und backen',                 'Schule, Küche',      '2027-10-12 15:00:00', '2027-10-12 18:00:00', 12, 'geplant'),
('0507c7b9-4b07-5b6a-8d43-7cfaf87cbe9b', '6c56c0a1-3f37-596c-b825-aa2ecdf46f1f', 'Geschichten-Stunde',      'Gemeinsam lesen und erzählen',               'Schule, Bibliothek', '2027-10-19 16:00:00', '2027-10-19 18:00:00', 20, 'geplant'),
('a47d027f-944d-5407-b22a-ede74e12a24c', '4275cc79-510c-555e-b742-7876614b7357', 'Tablet-Kennenlernen',     'Erster Umgang mit dem iPad',                 'Schule, PC-Raum',    '2027-10-26 14:00:00', '2027-10-26 16:00:00', 15, 'geplant'),
('98c94528-266f-510e-a703-4d6b783295ac', '3dcf055e-f1be-5225-b7bc-37a4b52cc6b7', 'Instrumenten-Basar',      'Verschiedene Instrumente ausprobieren',      'Schule, Aula',       '2027-11-02 15:00:00', '2027-11-02 18:00:00', 20, 'geplant'),
('45f4a749-23d4-5c06-8762-f0ea4bd086a9', 'c9d622ed-d1c3-5e65-90e1-ca4f93ae91dc', 'Olympiade der Kleinen',   'Sportliche Wettbewerbe',                     'Schulhof',           '2027-11-09 10:00:00', '2027-11-09 14:00:00', 30, 'geplant');

-- ---------------------------------------------------------------------------
-- Bildungsmaterialien
-- ---------------------------------------------------------------------------
INSERT INTO learning_materials (id, course_id, title, description, material_type, file_size_bytes, content_url, content) VALUES
('998c0cbc-f526-52b6-bab1-926bca431d7e', '0e1c0247-bae2-5e42-b845-76b55215612b', 'Bastel-Anleitung Fabelwesen', 'Schritt-für-Schritt Anleitung zum Basteln', 'dokument', NULL, NULL, '## Das brauchst du
- Toilettenpapierrollen oder Pappröhren
- Buntes Tonpapier und Filzreste
- Wackelaugen, Federn, Glitzersteine
- Schere, Klebestift und Flüssigkleber
- Wasserfarben oder Filzstifte

## Schritt für Schritt
1. Grundkörper formen: Die Pappröhre flach drücken und an den Enden leicht einbiegen, damit Ohren oder Flügel entstehen.
2. Anmalen: Zuerst mit Wasserfarbe grundieren und trocknen lassen. Filzstifte halten besser auf trockener Farbe.
3. Gesicht gestalten: Wackelaugen aufkleben, Nase und Mund mit Filzstift zeichnen.
4. Extras ergänzen: Federn, Filzflügel oder eine Mähne aus Wollfäden ankleben.
5. Trocknen lassen: Mindestens 30 Minuten stehen lassen, bevor gespielt wird.

## Tipp
Erfundene Namen machen die Wesen lebendig. Überlegt euch gemeinsam eine kleine Geschichte zu jedem Fabelwesen.

## Für die ganz Kleinen
Ab 4 Jahren mit Unterstützung: Augen und große Teile aufkleben lassen, das Schneiden übernimmt eine erwachsene Person.'),
('aa1279bc-8c14-5b61-9126-c727a067b6a6', '0e1c0247-bae2-5e42-b845-76b55215612b', 'Material-Liste', 'Alle benötigten Materialien', 'dokument', NULL, NULL, '## Grundausstattung
- Tonpapier DIN A4, 1 Packung, bunte Mischung
- Kinderschere, 1 pro Kind, abgerundete Spitzen
- Klebestift, 1 pro Kind, lösungsmittelfrei
- Wasserfarben, 1 Kasten pro Gruppe, mit Deckweiß
- Pinsel, 2 pro Kind, dünn und breit
- Wachsmalstifte, 1 Kasten pro Gruppe, abwaschbar

## Deko- und Bastelmaterial
- Wackelaugen in verschiedenen Größen
- Federn und Filzreste
- Wollfäden und Kordel
- Glitzersteine und Sticker
- Gesammelte Toilettenpapierrollen

## Wichtig
Bitte keine Materialien mit scharfen Kanten oder starkem Geruch mitbringen. Bei Kleinteilen auf Kinder unter 3 Jahren achten.'),
('cc83b2e0-313f-52cb-a143-4604a86880f8', '710d916e-5f9d-52ba-add3-9634d99a52d4', 'Pflanzen-Bestimmung', 'Wald- und Wiesenpflanzen erkennen', 'link', NULL, NULL, '## Vorgehen
1. Standort notieren: Waldboden, Wiese, Wegrand oder Ufer.
2. Blätter ansehen: Form, Rand, Anordnung und Nervatur.
3. Blüte prüfen: Farbe, Anzahl der Blütenblätter, Blütenstand.
4. Geruch testen: vorsichtig an zerriebenen Blättern riechen.
5. Mit Bestimmungsbuch abgleichen: mindestens zwei Merkmale müssen passen.

## Häufige Pflanzen
- Gänseblümchen: weiße Blüte mit gelber Mitte, bodennah; Wiese und Rasen
- Löwenzahn: gelbe Blüte, gezackte Blätter, Milchsaft; Wiese und Wegrand
- Spitzwegerich: lange Blätter mit Längsnerven; Wegrand und Wiese
- Efeu: immergrün, kletternd, gelappte Blätter; Wald und Mauer
- Buchenblatt: elliptisch mit gezacktem Rand; Laubwald

## Sicherheit
Pflanzen nie probieren. Giftige Doppelgänger sind häufig. Im Zweifel nicht anfassen und Fotos für die Nachbestimmung machen.'),
('ce94a1a9-b0d5-535a-a20f-e7d28456be74', '0b58220c-33dc-55d9-84ba-dd657d8a012c', 'Grundteig-Rezept', 'Basis für Pizza, Flammkuchen und mehr', 'dokument', NULL, NULL, '## Zutaten für 4 Portionen
- 500 g Weizenmehl Type 550
- 300 ml lauwarmes Wasser
- 21 g frische Hefe
- 1 TL Salz
- 2 EL Olivenöl
- 1 Prise Zucker

## Zubereitung
1. Hefe mit lauwarmem Wasser und Zucker verrühren, 10 Minuten stehen lassen.
2. Mehl und Salz mischen und in die Mitte eine Mulde drücken.
3. Hefewasser und Öl hineingeben und alles 8 bis 10 Minuten zu einem glatten Teig kneten.
4. Teig abdecken und an einem warmen Ort etwa 60 Minuten gehen lassen.
5. Nochmals kurz durchkneten, ausrollen und belegen.
6. Bei 220 Grad Ober- und Unterhitze etwa 12 bis 15 Minuten backen.

## Tipp
Für einen besonders knusprigen Boden den Teig sehr dünn ausrollen und das Blech vorheizen. Der Teig lässt sich gut einfrieren.'),
('052342a4-498d-5edd-a803-73ecc2751f11', '6c56c0a1-3f37-596c-b825-aa2ecdf46f1f', 'Laut-Buchstabentabelle', 'Alphabet und Aussprache', 'präsentation', NULL, NULL, '## Das Alphabet
- A a: wie in Apfel
- B b: wie in Ball
- C c: wie in Computer
- D d: wie in Dose
- E e: wie in Elefant
- F f: wie in Fisch
- G g: wie in Garten
- H h: wie in Haus
- I i: wie in Insel
- J j: wie in Jahr
- K k: wie in Katze
- L l: wie in Lampe
- M m: wie in Maus
- N n: wie in Nase
- O o: wie in Ofen
- P p: wie in Pilz
- Q q: wie in Quelle
- R r: wie in Rose
- S s: wie in Sonne
- T t: wie in Tisch
- U u: wie in Uhr
- V v: wie in Vogel
- W w: wie in Wasser
- X x: wie in Xylophon
- Y y: wie in Yoga
- Z z: wie in Zebra

## Hinweis
Die Lautangaben sind eine Annäherung an das gesprochene Deutsch. Aussprache am besten gemeinsam üben und mit Hörbeispielen ergänzen.'),
('569481f5-bdce-5455-8807-0bf4212ae0e5', '4275cc79-510c-555e-b742-7876614b7357', 'iPad-Einführung', 'Erste Schritte mit dem Tablet', 'video', NULL, NULL, '## 1. Gerät einschalten
Die Taste an der oberen Kante gedrückt halten, bis das Apple-Logo erscheint. Zum Entsperren nach oben wischen und den Code eingeben.

## 2. Wichtige Grundfunktionen
- App öffnen: Symbol auf dem Home-Bildschirm antippen
- Zurück: vom linken Rand nach rechts wischen oder Zurück-Pfeil tippen
- Home: vom unteren Rand nach oben wischen
- Mehrere Apps: nach oben wischen und kurz halten
- Bildschirm sperren: Seitentaste drücken

## 3. WLAN verbinden
1. Einstellungen über das Zahnrad-Symbol öffnen.
2. WLAN auswählen und aktivieren.
3. Netzwerk antippen und Passwort eingeben.

## 4. Sicherheitstipps
- Bildschirmcode nicht weitergeben
- Apps nur aus dem App Store installieren
- Automatische Updates aktivieren
- Bei Fragen eine Kursleitung ansprechen

## Übung
Öffne die Kamera-App und mache ein Foto vom Kursraum. Schau es dir an und lösche es danach wieder.')
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    description = VALUES(description),
    material_type = VALUES(material_type),
    content = VALUES(content),
    content_url = NULL;

-- ---------------------------------------------------------------------------
-- Anmeldungen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO registrations (id, person_id, event_id, status, notes) VALUES
('db25b344-9c73-554b-9988-b46e581d5324', 'f184e754-9a5f-54c3-8fb1-3d27524fb6f2', 'c7511081-543a-5aa4-9532-e80b67a99712', 'bestaetigt', NULL),
('a34341c3-42c5-5ca8-be3f-2658accd3a30', '96ebb7c8-1a1f-52a8-8b8c-6bd417734ac9', 'c7511081-543a-5aa4-9532-e80b67a99712', 'bestaetigt', NULL),
('10766b61-1104-5d79-800d-73f5286a1498', 'f47929cc-00bb-5c8b-827d-152bad95f1ec', '28a40a5c-6a14-5247-ba85-055413bd1b21', 'angemeldet', NULL),
('58a517a0-2e01-51c0-83e0-699be4ab3b11', 'ecac5fdf-cbaf-5ab3-b62c-83f31f875041', '28a40a5c-6a14-5247-ba85-055413bd1b21', 'angemeldet', NULL),
('53e3b394-03c2-5823-b26c-d6351a06f0c3', '8b96ae9e-d66d-52a9-b528-5546417125c2', 'f5b17b85-1bd3-5489-b258-a9657d8425b6', 'warteliste', 'Möchte beim Backen helfen'),
('44574a16-bf89-5c4b-b9a5-0c429db33c29', 'c1e70f39-fb7c-5a33-9bbe-aaab60b3e8b0', '0507c7b9-4b07-5b6a-8d43-7cfaf87cbe9b', 'angemeldet', NULL);

-- ---------------------------------------------------------------------------
-- Feedback
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO feedbacks (id, person_id, course_id, event_id, rating, comment) VALUES
('f039802f-cc43-5669-b345-a7a8710c9bf7', 'f184e754-9a5f-54c3-8fb1-3d27524fb6f2', '6c56c0a1-3f37-596c-b825-aa2ecdf46f1f', NULL, 5, 'Tolle Geschichten, die Kinder waren begeistert.'),
('7164872c-ff27-5ae1-983d-138f5a0e0855', 'ecac5fdf-cbaf-5ab3-b62c-83f31f875041', '0e1c0247-bae2-5e42-b845-76b55215612b', 'c7511081-543a-5aa4-9532-e80b67a99712', 5, 'Sehr entspannte Atmosphäre und gutes Material.'),
('8cc5acf1-d3fc-5d4a-ab06-d7750a374191', '8b96ae9e-d66d-52a9-b528-5546417125c2', '0b58220c-33dc-55d9-84ba-dd657d8a012c', 'f5b17b85-1bd3-5489-b258-a9657d8425b6', 4, 'Lecker, aber die Küche war etwas eng.'),
('16d662a0-e631-5992-834c-b1dadd3f8c18', 'bda54107-ec65-5902-9440-18d73709f7a0', '710d916e-5f9d-52ba-add3-9634d99a52d4', '28a40a5c-6a14-5247-ba85-055413bd1b21', 5, 'Die Kinder haben viel entdeckt.');

-- ---------------------------------------------------------------------------
-- System-Einstellungen
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO system_config (key_name, value, description) VALUES
('app_name',                    'Bildungsprogramm', 'Name der Anwendung'),
('app_version',                 '1.0.0',            'Aktuelle Versionsnummer'),
('max_registrations_per_person','5',                'Maximale Anzahl an Anmeldungen pro Person'),
('event_reminder_hours',        '24',               'Erinnerung Stunden vor Event'),
('grill_event_enabled',         'true',             'Grill-Event aktiviert'),
('disco_event_enabled',         'true',             'Disco-Event aktiviert');
