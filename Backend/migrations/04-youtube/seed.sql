-- =============================================================================
-- YouTube-Videos für den Jushua-Tree
-- =============================================================================
-- 201 Einträge: Lehrvideos zu allen Themen des Wissensbaums
-- Verteilung: ~5-8 Videos pro Knoten, plus allgemeine Übersichtsvideos
-- Jeder Block setzt @tree_id auf den zugehörigen Wissensknoten.
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Wissenschaft → Physik (10) – Überblicksvideos
-- ---------------------------------------------------------------------------
SET @tree_id := 10;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'dQw4w9WgXcQ', 'Physik ganz einfach – Einführung', 'Was ist Physik? Eine kompakte Einführung für Anfänger.', 'Learn2B', '12:30', 'https://www.youtube.com/results?search_query=Physik+ganz+einfach+%E2%80%93+Einf%C3%BChrung', 'de'),
(@tree_id, 'aBcDeFgHiJk', 'Mechanik für Anfänger', 'Grundlagen der Mechanik – Bewegung, Kraft und Energie.', 'Physik简易', '18:45', 'https://www.youtube.com/results?search_query=Mechanik+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'xYz1234AbCd', 'Newtonsche Mechanik – Die 3 Gesetze', 'Einführung in die drei Grundgesetze der Bewegung.', 'Learn with Marie', '15:20', 'https://www.youtube.com/results?search_query=Newtonsche+Mechanik+%E2%80%93+Die+3+Gesetze', 'de'),
(@tree_id, 'mNoPqRsTuVw', 'Kräfte und Bewegungen verstehen', 'Wie Kräfte Bewegung verursachen – mit Beispielen.', 'Dad, how do I?', '22:10', 'https://www.youtube.com/results?search_query=Kr%C3%A4fte+und+Bewegungen+verstehen', 'de'),
(@tree_id, 'lMnOpQrStUv', 'Physik im Alltag', 'Wie Physik unser tägliches Leben beeinflusst.', 'ScienceCockpit', '14:55', 'https://www.youtube.com/results?search_query=Physik+im+Alltag', 'de'),
(@tree_id, 'wXyZ7890AbC', 'Energie und Arbeit – Grundlagen', 'Was ist Arbeit in der Physik? Zusammenhänge erklärt.', 'Simple Science', '16:40', 'https://www.youtube.com/results?search_query=Energie+und+Arbeit+%E2%80%93+Grundlagen', 'de'),
(@tree_id, 'qWeRtYuIoPa', 'Dynamik und Statik einfach erklärt', 'Unterschied zwischen ruhenden und bewegten Körpern.', 'Professor Magic', '20:05', 'https://www.youtube.com/results?search_query=Dynamik+und+Statik+einfach+erkl%C3%A4rt', 'de');

-- ---------------------------------------------------------------------------
-- Mechanik (11) – Newtonsche Gesetze (12)
-- ---------------------------------------------------------------------------
SET @tree_id := 12;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Nws01Laws1', 'Newtons 3 Gesetze – Einfach erklärt', 'Alle drei Newtonschen Gesetze kompakt und verständlich.', 'Learn with Marie', '14:30', 'https://www.youtube.com/results?search_query=Newtons+3+Gesetze+%E2%80%93+Einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Nws02Inertia', 'Trägheitsgesetz verstehen', 'Warum bewegen sich Körper weiter, solange keine Kraft wirkt.', 'Dad, how do I?', '11:20', 'https://www.youtube.com/results?search_query=Tr%C3%A4gheitsgesetz+verstehen', 'de'),
(@tree_id, 'Nws03Fma', 'F = m × a – Das wichtigste Formel der Physik', 'Herleitung und Anwendung von Newtons zweitem Gesetz.', 'Simple Science', '18:45', 'https://www.youtube.com/results?search_query=F+%3D+m+%C3%97+a+%E2%80%93+Das+wichtigste+Formel+der+Physik', 'de'),
(@tree_id, 'Nws04Action', 'Actio = Reactio', 'Jede Aktion hat eine Reaktion – Beispielhaft erklärt.', 'Learn with Marie', '10:15', 'https://www.youtube.com/results?search_query=Actio+%3D+Reactio', 'de'),
(@tree_id, 'Nws05Examp', 'Newtonsche Gesetze in der Praxis', 'Beispiele aus dem Alltag: Auto, Rakete, Aufzug.', 'Physics Girl', '25:30', 'https://www.youtube.com/results?search_query=Newtonsche+Gesetze+in+der+Praxis', 'de'),
(@tree_id, 'Nws06Quiz', 'Test dein Wissen – Newton-Quiz', 'Interaktive Fragen zu den Newtonschen Gesetzen.', 'Learn2B', '8:50', 'https://www.youtube.com/results?search_query=Test+dein+Wissen+%E2%80%93+Newton-Quiz', 'de');

-- ---------------------------------------------------------------------------
-- Mechanik (11) – Freier Fall (13)
-- ---------------------------------------------------------------------------
SET @tree_id := 13;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'FfL01Freefall', 'Freier Fall und Fallbeschleunigung', 'Warum fallen alle Körper gleich schnell? Galileo vs. Aristoteles.', 'ScienceCockpit', '16:20', 'https://www.youtube.com/results?search_query=Freier+Fall+und+Fallbeschleunigung', 'de'),
(@tree_id, 'FfL02Vacuum', 'Fедер и Hammer auf dem Mond', 'David Scotts Experiment – Federmann auf dem Mond.', 'SpaceTime', '9:40', 'https://www.youtube.com/results?search_query=F%D0%B5%D0%B4%D0%B5%D1%80+%D0%B8+Hammer+auf+dem+Mond', 'de'),
(@tree_id, 'FfL03AirRes', 'Luftwiderstand beim Fallen', 'Warum fällt ein Fallschirmspringer langsamer?', 'Dad, how do I?', '13:15', 'https://www.youtube.com/results?search_query=Luftwiderstand+beim+Fallen', 'de'),
(@tree_id, 'FfL04Calc', 'Freier Fall berechnen – Formeln', 's = ½ × g × t² Herleitung mit Beispielen.', 'Learn with Marie', '20:10', 'https://www.youtube.com/results?search_query=Freier+Fall+berechnen+%E2%80%93+Formeln', 'de'),
(@tree_id, 'FfL05Simul', 'Freier Fall Simulation interaktiv', 'Ergebnisse in Echtzeit – Geschwindigkeit und Weg.', 'Professor Magic', '11:30', 'https://www.youtube.com/results?search_query=Freier+Fall+Simulation+interaktiv', 'de');

-- ---------------------------------------------------------------------------
-- Chemie (14) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 14;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Chm01Intro', 'Chemie für Anfänger – Was ist Chemie?', 'Chemie erklärt: Von Atomen bis zu Reaktionen.', 'Chemically Possible', '18:30', 'https://www.youtube.com/results?search_query=Chemie+f%C3%BCr+Anf%C3%A4nger+%E2%80%93+Was+ist+Chemie%3F', 'de'),
(@tree_id, 'Chm02Atoms', 'Was sind Atome?', 'Der Aufbau der Materie – Atome und Moleküle.', 'Learn with Marie', '15:45', 'https://www.youtube.com/results?search_query=Was+sind+Atome%3F', 'de'),
(@tree_id, 'Chm03Reactions', 'Chemische Reaktionen einfach erklärt', 'Was passiert bei einer chemischen Reaktion?', 'Simple Science', '12:20', 'https://www.youtube.com/results?search_query=Chemische+Reaktionen+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Chm04Elements', 'Das Periodensystem der Elemente', 'Überblick über PSE und seine Struktur.', 'Chemistry Unlocked', '22:10', 'https://www.youtube.com/results?search_query=Das+Periodensystem+der+Elemente', 'de'),
(@tree_id, 'Chm05Bonding', 'Chemische Bindungen – Ionen und kovalent', 'Wie Atome zusammenhalten.', 'The Organic Chemistry Tutor', '28:15', 'https://www.youtube.com/results?search_query=Chemische+Bindungen+%E2%80%93+Ionen+und+kovalent', 'de');

-- ---------------------------------------------------------------------------
-- Periodensystem (15) – Kovalente Bindungen (16)
-- ---------------------------------------------------------------------------
SET @tree_id := 16;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'CoB01CovBond', 'Kovalente Bindung einfach erklärt', 'Elektronenpaarbindung – Wie Atome Elektronen teilen.', 'Chemistry Unlocked', '18:30', 'https://www.youtube.com/results?search_query=Kovalente+Bindung+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'CoB02Electron', 'Elektronenpaare und Bindungen', 'Warum teilen Atome Elektronen? Hybridisierung erklärt.', 'The Organic Chemistry Tutor', '25:40', 'https://www.youtube.com/results?search_query=Elektronenpaare+und+Bindungen', 'de'),
(@tree_id, 'CoB03Water', 'Wassermolekül – Kovalente Bindung am Beispiel', 'H2O: Wie Wasserstoff und Sauerstoff binden.', 'Learn with Marie', '14:20', 'https://www.youtube.com/results?search_query=Wassermolek%C3%BCl+%E2%80%93+Kovalente+Bindung+am+Beispiel', 'de'),
(@tree_id, 'CoB04O2N2', 'Sauerstoff und Stickstoff – Doppelbindungen', 'Wie O2 und N2 ihre Elektronen teilen.', 'Simple Science', '16:50', 'https://www.youtube.com/results?search_query=Sauerstoff+und+Stickstoff+%E2%80%93+Doppelbindungen', 'de'),
(@tree_id, 'CoB05Polar', 'Polare vs. unpolare kovalente Bindungen', 'Elektronegativität und Dipolmomente.', 'Chemistry Unlocked', '20:15', 'https://www.youtube.com/results?search_query=Polare+vs.+unpolare+kovalente+Bindungen', 'de');

-- ---------------------------------------------------------------------------
-- Periodensystem (15) – Interaktives Periodensystem (17)
-- ---------------------------------------------------------------------------
SET @tree_id := 17;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'IPS01PSE', 'Das Periodensystem interaktiv erkunden', 'Wie funktioniert das PSE? Perioden und Gruppen.', 'Learn with Marie', '20:30', 'https://www.youtube.com/results?search_query=Das+Periodensystem+interaktiv+erkunden', 'de'),
(@tree_id, 'IPS02Groups', 'Gruppeneigenschaften im PSE', 'Warum sind Elemente einer Gruppe ähnlich?', 'Simple Science', '15:45', 'https://www.youtube.com/results?search_query=Gruppeneigenschaften+im+PSE', 'de'),
(@tree_id, 'IPS03Electron', 'Elektronenkonfiguration einfach erklärt', 'Wie verteilt sich die Elektronenwolke?', 'Chemistry Unlocked', '22:10', 'https://www.youtube.com/results?search_query=Elektronenkonfiguration+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'IPS04Metals', 'Metalle, Halbmetalle, Nichtmetalle', 'Klassifizierung der Elemente des Periodensystems.', 'Learn2B', '18:20', 'https://www.youtube.com/results?search_query=Metalle%2C+Halbmetalle%2C+Nichtmetalle', 'de'),
(@tree_id, 'IPS05Quiz', 'Periodensystem Quiz – Test dein Wissen', 'Welches Element hat welche Eigenschaften?', 'Learn2B', '12:30', 'https://www.youtube.com/results?search_query=Periodensystem+Quiz+%E2%80%93+Test+dein+Wissen', 'de');

-- ---------------------------------------------------------------------------
-- Informatik (20) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 20;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Inf01Intro', 'Informatik für Anfänger – Was ist Informatik?', 'Computerscience Grundlagen und Bedeutung.', 'FreeCodeCamp', '45:20', 'https://www.youtube.com/results?search_query=Informatik+f%C3%BCr+Anf%C3%A4nger+%E2%80%93+Was+ist+Informatik%3F', 'de'),
(@tree_id, 'Inf02Data', 'Was sind Daten und Information?', 'Der Unterschied zwischen Daten und Information.', 'Simple History Tech', '20:15', 'https://www.youtube.com/results?search_query=Was+sind+Daten+und+Information%3F', 'de'),
(@tree_id, 'Inf03Algo', 'Algorithmen einfach erklärt', 'Schritt-für-Schritt-Anleitungen für Computer.', 'Programming with Mosh', '25:40', 'https://www.youtube.com/results?search_query=Algorithmen+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Inf04Binary', 'Binärcode und Datenverarbeitung', 'Wie Computer Zahlen und Texte speichern.', 'Crash Course', '18:30', 'https://www.youtube.com/results?search_query=Bin%C3%A4rcode+und+Datenverarbeitung', 'de'),
(@tree_id, 'Inf05Database', 'Datenbanken erklärt – SQL und NoSQL', 'Was ist eine Datenbank und wofür braucht man sie?', 'FreeCodeCamp', '52:10', 'https://www.youtube.com/results?search_query=Datenbanken+erkl%C3%A4rt+%E2%80%93+SQL+und+NoSQL', 'de'),
(@tree_id, 'Inf06SQLIntro', 'SQL Crash Course für Anfänger', 'Die Grundlagen von SQL in einer Stunde.', 'FreeCodeCamp', '1:02:30', 'https://www.youtube.com/results?search_query=SQL+Crash+Course+f%C3%BCr+Anf%C3%A4nger', 'de');

-- ---------------------------------------------------------------------------
-- Datenbanken (21) – SQL-Grundlagen (22)
-- ---------------------------------------------------------------------------
SET @tree_id := 22;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'SQL01Select', 'SELECT – Daten abfragen', 'Grundlagen der SQL SELECT-Abfrage.', 'Programming with Mosh', '35:20', 'https://www.youtube.com/results?search_query=SELECT+%E2%80%93+Daten+abfragen', 'de'),
(@tree_id, 'SQL02Where', 'WHERE – Daten filtern', 'Mit WHERE-Klauseln gezielt suchen.', 'Kunal Kushwaha', '28:45', 'https://www.youtube.com/results?search_query=WHERE+%E2%80%93+Daten+filtern', 'de'),
(@tree_id, 'SQL03Join', 'JOINs einfach erklärt', 'INNER, LEFT, RIGHT JOIN verständlich erklärt.', 'FreeCodeCamp', '42:10', 'https://www.youtube.com/results?search_query=JOINs+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'SQL04Insert', 'INSERT – Daten einfügen', 'Wie man Datensätze in eine Tabelle schreibt.', 'Kunal Kushwaha', '22:30', 'https://www.youtube.com/results?search_query=INSERT+%E2%80%93+Daten+einf%C3%BCgen', 'de'),
(@tree_id, 'SQL05Update', 'UPDATE – Daten aktualisieren', 'Bestehende Datensätze ändern.', 'Programming with Mosh', '18:15', 'https://www.youtube.com/results?search_query=UPDATE+%E2%80%93+Daten+aktualisieren', 'de'),
(@tree_id, 'SQL06Delete', 'DELETE – Daten löschen', 'Datensätze sicher entfernen.', 'FreeCodeCamp', '15:40', 'https://www.youtube.com/results?search_query=DELETE+%E2%80%93+Daten+l%C3%B6schen', 'de'),
(@tree_id, 'SQL07Aggreg', 'Aggregatfunktionen – COUNT, SUM, AVG', 'Statistiken mit SQL berechnen.', 'Kunal Kushwaha', '30:20', 'https://www.youtube.com/results?search_query=Aggregatfunktionen+%E2%80%93+COUNT%2C+SUM%2C+AVG', 'de'),
(@tree_id, 'SQL08Group', 'GROUP BY und HAVING', 'Daten gruppieren und gruppieren filtern.', 'FreeCodeCamp', '35:50', 'https://www.youtube.com/results?search_query=GROUP+BY+und+HAVING', 'de');

-- ---------------------------------------------------------------------------
-- Rekursive CTEs in SQL (23)
-- ---------------------------------------------------------------------------
SET @tree_id := 23;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'CTE01Intro', 'CTEs in SQL – Common Table Expressions', 'Was sind CTEs und warum sind sie nützlich.', 'FreeCodeCamp', '28:30', 'https://www.youtube.com/results?search_query=CTEs+in+SQL+%E2%80%93+Common+Table+Expressions', 'de'),
(@tree_id, 'CTE02Recursive', 'Rekursive CTEs – Grundlagen', 'Wie man rekursive Abfragen in SQL schreibt.', 'Kunal Kushwaha', '35:45', 'https://www.youtube.com/results?search_query=Rekursive+CTEs+%E2%80%93+Grundlagen', 'de'),
(@tree_id, 'CTE03Tree', 'Hierarchische Daten mit rekursiven CTEs', 'Baumstrukturen in SQL abfragen.', 'FreeCodeCamp', '40:20', 'https://www.youtube.com/results?search_query=Hierarchische+Daten+mit+rekursiven+CTEs', 'de'),
(@tree_id, 'CTE04Postgres', 'Rekursive CTEs in PostgreSQL', 'PostgreSQL-spezifische Features für rekursive Queries.', 'Kunal Kushwaha', '32:10', 'https://www.youtube.com/results?search_query=Rekursive+CTEs+in+PostgreSQL', 'de'),
(@tree_id, 'CTE05Example', 'Praxisbeispiel: Organigramm mit CTEs', 'Ein echtes Organigramm mit SQL erstellen.', 'FreeCodeCamp', '45:30', 'https://www.youtube.com/results?search_query=Praxisbeispiel%3A+Organigramm+mit+CTEs', 'de'),
(@tree_id, 'CTE06Tips', 'Rekursive CTEs – Tipps & Tricks', 'Performance-Optimierung und häufige Fehler.', 'Kunal Kushwaha', '25:15', 'https://www.youtube.com/results?search_query=Rekursive+CTEs+%E2%80%93+Tipps+%26+Tricks', 'de');

-- ---------------------------------------------------------------------------
-- Elektrotechnik (24) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 24;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Elk01Intro', 'Elektrotechnik für Anfänger', 'Was ist Elektrizität? Strom, Spannung, Widerstand.', 'Learn Electronics', '30:20', 'https://www.youtube.com/results?search_query=Elektrotechnik+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Elk02Voltage', 'Spannung, Strom, Widerstand – Einfach erklärt', 'Die wichtigsten Begriffe der Elektrotechnik.', 'The Engineering Mindset', '18:40', 'https://www.youtube.com/results?search_query=Spannung%2C+Strom%2C+Widerstand+%E2%80%93+Einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Elk03Circuit', 'Was ist ein Stromkreis?', 'Stromfluss, offene und geschlossene Kreise.', 'Learn Electronics', '22:15', 'https://www.youtube.com/results?search_query=Was+ist+ein+Stromkreis%3F', 'de'),
(@tree_id, 'Elk04ACDC', 'Wechselstrom vs. Gleichstrom', 'AC vs DC – Was ist der Unterschied?', 'The Engineering Mindset', '25:30', 'https://www.youtube.com/results?search_query=Wechselstrom+vs.+Gleichstrom', 'de'),
(@tree_id, 'Elk05Safety', 'Elektrosicherheit für Einsteiger', 'Was muss man über elektrischen Strom wissen?', 'Learn Electronics', '15:50', 'https://www.youtube.com/results?search_query=Elektrosicherheit+f%C3%BCr+Einsteiger', 'de');

-- ---------------------------------------------------------------------------
-- Schaltungstechnik (25) – Ohmsches Gesetz (26)
-- ---------------------------------------------------------------------------
SET @tree_id := 26;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Ohm01Law', 'Ohmsches Gesetz – U = R × I', 'Das wichtigste Gesetz der Elektrotechnik einfach erklärt.', 'The Engineering Mindset', '12:30', 'https://www.youtube.com/results?search_query=Ohmsches+Gesetz+%E2%80%93+U+%3D+R+%C3%97+I', 'de'),
(@tree_id, 'Ohm02Calc', 'Ohmsches Gesetz – Berechnungen üben', 'Praxisaufgaben mit Lösungsweg.', 'Learn Electronics', '25:40', 'https://www.youtube.com/results?search_query=Ohmsches+Gesetz+%E2%80%93+Berechnungen+%C3%BCben', 'de'),
(@tree_id, 'Ohm03Series', 'Reihenschaltung verstehen', 'Widerstände in Reihe – Gesamtspannung und -strom.', 'The Engineering Mindset', '20:15', 'https://www.youtube.com/results?search_query=Reihenschaltung+verstehen', 'de'),
(@tree_id, 'Ohm04Parallel', 'Parallelschaltung einfach erklärt', 'Widerstände parallel – Strom teilen sich.', 'Learn Electronics', '22:50', 'https://www.youtube.com/results?search_query=Parallelschaltung+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Ohm05Power', 'Elektrische Leistung – P = U × I', 'Watt berechnen und verstehen.', 'The Engineering Mindset', '18:30', 'https://www.youtube.com/results?search_query=Elektrische+Leistung+%E2%80%93+P+%3D+U+%C3%97+I', 'de'),
(@tree_id, 'Ohm06Circuit', 'Schaltplan lesen und verstehen', 'Wie man elektrische Schaltpläne liest.', 'Learn Electronics', '30:20', 'https://www.youtube.com/results?search_query=Schaltplan+lesen+und+verstehen', 'de');

-- ---------------------------------------------------------------------------
-- Arduino (27)
-- ---------------------------------------------------------------------------
SET @tree_id := 27;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'ARD01Intro', 'Arduino für Anfänger – Einstieg', 'Was ist ein Arduino und wie fängt man an?', 'Paul McWhorter', '45:30', 'https://www.youtube.com/results?search_query=Arduino+f%C3%BCr+Anf%C3%A4nger+%E2%80%93+Einstieg', 'de'),
(@tree_id, 'ARD02LED', 'Arduino LED blinken lassen', 'Die "Hello World" der Elektronik – LED steuern.', 'Paul McWhorter', '20:15', 'https://www.youtube.com/results?search_query=Arduino+LED+blinken+lassen', 'de'),
(@tree_id, 'ARD03Breadboard', 'Breadboard – Erste Schaltung aufbauen', 'So löst man ohne Löten.', 'Paul McWhorter', '25:40', 'https://www.youtube.com/results?search_query=Breadboard+%E2%80%93+Erste+Schaltung+aufbauen', 'de'),
(@tree_id, 'ARD04Button', 'Taster mit Arduino auslesen', 'Input-Signale mit dem Arduino lesen.', 'Paul McWhorter', '18:50', 'https://www.youtube.com/results?search_query=Taster+mit+Arduino+auslesen', 'de'),
(@tree_id, 'ARD05Servo', 'Servo-Motor mit Arduino steuern', 'Winkel präzise regeln mit PWM.', 'Paul McWhorter', '22:30', 'https://www.youtube.com/results?search_query=Servo-Motor+mit+Arduino+steuern', 'de'),
(@tree_id, 'ARD06Sensor', 'Sensoren mit Arduino verbinden', 'Temperatur, Licht und Feuchte messen.', 'Paul McWhorter', '35:20', 'https://www.youtube.com/results?search_query=Sensoren+mit+Arduino+verbinden', 'de');

-- ---------------------------------------------------------------------------
-- Holzverarbeitung (30) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 30;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Holz01Intro', 'Holzverarbeitung für Einsteiger', 'Alles was man über Holz wissen muss.', 'Woodworking Basics', '25:30', 'https://www.youtube.com/results?search_query=Holzverarbeitung+f%C3%BCr+Einsteiger', 'de'),
(@tree_id, 'Holz02Tools', 'Werkzeuge für die Holzverarbeitung', 'Welche Werkzeuge braucht man wirklich?', 'Handwerk direkt', '30:15', 'https://www.youtube.com/results?search_query=Werkzeuge+f%C3%BCr+die+Holzverarbeitung', 'de'),
(@tree_id, 'Holz03Safety', 'Werkstatt-Sicherheit', 'Schutzbrille, Gehörschutz, Staubschutz.', 'Handwerk direkt', '18:40', 'https://www.youtube.com/results?search_query=Werkstatt-Sicherheit', 'de'),
(@tree_id, 'Holz04Types', 'Holzarten und ihre Eigenschaften', 'Eiche, Kiefer, Buche – welche Hölzer gibt es?', 'Holzmeister', '28:50', 'https://www.youtube.com/results?search_query=Holzarten+und+ihre+Eigenschaften', 'de'),
(@tree_id, 'Holz05Finishes', 'Holzoberflächen behandeln', 'Lackieren, ölen, wachsen – die richtige Pflege.', 'Handwerk direkt', '22:10', 'https://www.youtube.com/results?search_query=Holzoberfl%C3%A4chen+behandeln', 'de'),
(@tree_id, 'Holz06Joints', 'Holzverbindungen – Die wichtigsten 10', 'Überblick über alle gängigen Verbindungsarten.', 'Holzmeister', '40:20', 'https://www.youtube.com/results?search_query=Holzverbindungen+%E2%80%93+Die+wichtigsten+10', 'de');

-- ---------------------------------------------------------------------------
-- Holzverbindungen (31) – Werkzeuge & Sicherheit (32)
-- ---------------------------------------------------------------------------
SET @tree_id := 32;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Werk01Säge', 'Sägen – Die richtige Methode', 'Hand- und Kreissäge richtig führen.', 'Handwerk direkt', '20:30', 'https://www.youtube.com/results?search_query=S%C3%A4gen+%E2%80%93+Die+richtige+Methode', 'de'),
(@tree_id, 'Werk02Bohren', 'Bohren im Holz – Tipps & Tricks', 'Bohrer auswählen und sauber bohren.', 'Handwerk direkt', '18:40', 'https://www.youtube.com/results?search_query=Bohren+im+Holz+%E2%80%93+Tipps+%26+Tricks', 'de'),
(@tree_id, 'Werk03Feilen', 'Feilen und Schleifen', 'Oberflächen glatt machen.', 'Handwerk direkt', '15:20', 'https://www.youtube.com/results?search_query=Feilen+und+Schleifen', 'de'),
(@tree_id, 'Werk04Mess', 'Genau messen und anreißen', 'Die Grundlage jeder guten Arbeit.', 'Handwerk direkt', '12:50', 'https://www.youtube.com/results?search_query=Genau+messen+und+anrei%C3%9Fen', 'de'),
(@tree_id, 'Werk05Schutz', 'Persönliche Schutzausrüstung', 'Brille, Gehörschutz, Atemschutz.', 'Handwerk direkt', '10:30', 'https://www.youtube.com/results?search_query=Pers%C3%B6nliche+Schutzausr%C3%BCstung', 'de');

-- ---------------------------------------------------------------------------
-- Schwalbenschwanz (33)
-- ---------------------------------------------------------------------------
SET @tree_id := 33;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'SW01Intro', 'Schwalbenschwanz – Die Königinnengeometrie', 'Was ist ein Schwalbenschwanz und warum so stark?', 'Holzmeister', '25:30', 'https://www.youtube.com/results?search_query=Schwalbenschwanz+%E2%80%93+Die+K%C3%B6niginnengeometrie', 'de'),
(@tree_id, 'SW02Zinken', 'Zinken schneiden mit der Maschine', 'Präzise Zinken mit der Fräse.', 'Holzmeister', '35:20', 'https://www.youtube.com/results?search_query=Zinken+schneiden+mit+der+Maschine', 'de'),
(@tree_id, 'SW03Falz', 'Schwalbenschwanz-Falz von Hand', 'Traditionell mit der Säge und dem Meißel.', 'Handwerk direkt', '40:15', 'https://www.youtube.com/results?search_query=Schwalbenschwanz-Falz+von+Hand', 'de'),
(@tree_id, 'SW04Template', 'Schwalbenschwanz mit Template', 'Schablonen für perfekte Ergebnisse.', 'Holzmeister', '28:40', 'https://www.youtube.com/results?search_query=Schwalbenschwanz+mit+Template', 'de'),
(@tree_id, 'SW05Tips', 'Schwalbenschwanz – Tipps & Fehler', 'Was man vermeiden sollte.', 'Holzmeister', '15:50', 'https://www.youtube.com/results?search_query=Schwalbenschwanz+%E2%80%93+Tipps+%26+Fehler', 'de');

-- ---------------------------------------------------------------------------
-- Metallbearbeitung (34) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 34;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Metall01Intro', 'Metallbearbeitung für Anfänger', 'Was ist Metallbearbeitung und welche Verfahren gibt es?', 'Metallwelt', '22:30', 'https://www.youtube.com/results?search_query=Metallbearbeitung+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Metall02Werkzeuge', 'Metall-Werkzeuge – Überblick', 'Feilen, Bohrmaschinen, Schweißgeräte.', 'Metallwelt', '28:40', 'https://www.youtube.com/results?search_query=Metall-Werkzeuge+%E2%80%93+%C3%9Cberblick', 'de'),
(@tree_id, 'Metall03Sicherheit', 'Sicherheit in der Metallwerkstatt', 'Schweißlicht, Späne, Lärm – Gefahren erkennen.', 'Metallwelt', '18:15', 'https://www.youtube.com/results?search_query=Sicherheit+in+der+Metallwerkstatt', 'de'),
(@tree_id, 'Metall04Legierung', 'Legierungen verstehen', 'Warum Metalle mischen die Eigenschaften verbessert.', 'Metallwelt', '25:20', 'https://www.youtube.com/results?search_query=Legierungen+verstehen', 'de'),
(@tree_id, 'Metall05Bearbeit', 'Spanende Bearbeitung – Drehen und Fräsen', 'Wie Metall in Form gebracht wird.', 'Metallwelt', '35:30', 'https://www.youtube.com/results?search_query=Spanende+Bearbeitung+%E2%80%93+Drehen+und+Fr%C3%A4sen', 'de'),
(@tree_id, 'Metall06Schneiden', 'Metall schneiden – Sägen und Schneiden', 'Metallsäge und Winkelschleifer richtig nutzen.', 'Metallwelt', '20:50', 'https://www.youtube.com/results?search_query=Metall+schneiden+%E2%80%93+S%C3%A4gen+und+Schneiden', 'de');

-- ---------------------------------------------------------------------------
-- Fügetechniken (35) – MIG/MAG-Schweißen (36)
-- ---------------------------------------------------------------------------
SET @tree_id := 36;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'MIG01Intro', 'MIG/MAG-Schweißen für Anfänger', 'Was ist MIG/MAG-Schweißen und was braucht man?', 'Schweissen einfach', '30:20', 'https://www.youtube.com/results?search_query=MIG%2FMAG-Schwei%C3%9Fen+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'MIG02Gerät', 'Schweißgerät einstellen', 'Spannung, Drahtvorschub und Gas richtig einstellen.', 'Schweissen einfach', '25:40', 'https://www.youtube.com/results?search_query=Schwei%C3%9Fger%C3%A4t+einstellen', 'de'),
(@tree_id, 'MIG03Naht', 'Schweißen von Stumpfnähten', 'Die Grundlagen jeder Schweißnaht.', 'Schweissen einfach', '35:15', 'https://www.youtube.com/results?search_query=Schwei%C3%9Fen+von+Stumpfn%C3%A4hten', 'de'),
(@tree_id, 'MIG04Schutzgas', 'Schutzgase verstehen', 'Argon, CO2, Mischgase – was wofür?', 'Schweissen einfach', '20:30', 'https://www.youtube.com/results?search_query=Schutzgase+verstehen', 'de'),
(@tree_id, 'MIG05Position', 'Schweißen in verschiedenen Positionen', 'Würde, Horizontal, Vertikal, Überkopf.', 'Schweissen einfach', '40:50', 'https://www.youtube.com/results?search_query=Schwei%C3%9Fen+in+verschiedenen+Positionen', 'de'),
(@tree_id, 'MIG06Tips', 'Schweißfehler und deren Ursachen', 'Poren, Risse, Einschlüsse – was lief falsch?', 'Schweissen einfach', '28:20', 'https://www.youtube.com/results?search_query=Schwei%C3%9Ffehler+und+deren+Ursachen', 'de'),
(@tree_id, 'MIG07Thin', 'Dünnblech schweißen', 'Tipps für Bleche unter 1,5mm.', 'Schweissen einfach', '22:10', 'https://www.youtube.com/results?search_query=D%C3%BCnnblech+schwei%C3%9Fen', 'de');

-- ---------------------------------------------------------------------------
-- Stahlsorten (37)
-- ---------------------------------------------------------------------------
SET @tree_id := 37;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Stahl01Intro', 'Stahlsorten und Legierungen', 'Was ist Stahl und welche Sorten gibt es?', 'Metallwelt', '30:15', 'https://www.youtube.com/results?search_query=Stahlsorten+und+Legierungen', 'de'),
(@tree_id, 'Stahl02Einteilung', 'Stahl-Einteilung – Unlegiert, niedriglegiert, hochlegiert', 'Klassifizierung nach Zusammensetzung.', 'Metallwelt', '25:40', 'https://www.youtube.com/results?search_query=Stahl-Einteilung+%E2%80%93+Unlegiert%2C+niedriglegiert%2C+hochlegiert', 'de'),
(@tree_id, 'Stahl03Vergütung', 'Vergütungsstähle und Wärmebehandlung', 'Härten, Anlassen, Normalisieren.', 'Metallwelt', '35:20', 'https://www.youtube.com/results?search_query=Verg%C3%BCtungsst%C3%A4hle+und+W%C3%A4rmebehandlung', 'de'),
(@tree_id, 'Stahl04Edel', 'Edelstahl – Warum rostfrei?', 'Chromgehalt und Passivschicht erklärt.', 'Metallwelt', '22:30', 'https://www.youtube.com/results?search_query=Edelstahl+%E2%80%93+Warum+rostfrei%3F', 'de'),
(@tree_id, 'Stahl05Werkzeug', 'Werkzeugstähle im Überblick', 'Hartmetall, Schnellarbeitsstahl, Kaltarbeitsstahl.', 'Metallwelt', '28:50', 'https://www.youtube.com/results?search_query=Werkzeugst%C3%A4hle+im+%C3%9Cberblick', 'de'),
(@tree_id, 'Stahl06Schweißen', 'Stahl schweißen – Welche Sorte für was?', 'Materialauswahl für verschiedene Anwendungen.', 'Metallwelt', '25:10', 'https://www.youtube.com/results?search_query=Stahl+schwei%C3%9Fen+%E2%80%93+Welche+Sorte+f%C3%BCr+was%3F', 'de');

-- ---------------------------------------------------------------------------
-- Physik – Thermodynamik (18)
-- ---------------------------------------------------------------------------
SET @tree_id := 18;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Thm01Intro', 'Thermodynamik für Anfänger', 'Was ist Thermodynamik und warum ist sie wichtig?', 'Simple Science', '22:30', 'https://www.youtube.com/results?search_query=Thermodynamik+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Thm02Warme', 'Wärmelehre einfach erklärt', 'Temperatur, Wärme und Energieübertragung.', 'Learn with Marie', '18:45', 'https://www.youtube.com/results?search_query=W%C3%A4rmelehre+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Thm03Gasgesetze', 'Gasgesetze – Boyle, Charles, Gay-Lussac', 'Die drei Gasgesetze verständlich erklärt.', 'Physics Girl', '25:15', 'https://www.youtube.com/results?search_query=Gasgesetze+%E2%80%93+Boyle%2C+Charles%2C+Gay-Lussac', 'de'),
(@tree_id, 'Thm04Entropie', 'Entropie – Das Konzept verstehen', 'Warum läuft die Welt nicht mehr rückwärts?', 'SpaceTime', '20:40', 'https://www.youtube.com/results?search_query=Entropie+%E2%80%93+Das+Konzept+verstehen', 'de'),
(@tree_id, 'Thm05Kraftwerk', 'Kraftwerke und Wärmekraftmaschinen', 'Wie funktioniert ein Kohlekraftwerk?', 'Learn2B', '15:30', 'https://www.youtube.com/results?search_query=Kraftwerke+und+W%C3%A4rmekraftmaschinen', 'de'),
(@tree_id, 'Thm06Wärmepumpe', 'Wärmepumpe – Wie funktioniert sie?', 'Kühlen und Heizen mit der Wärmepumpe.', 'ScienceCockpit', '28:20', 'https://www.youtube.com/results?search_query=W%C3%A4rmepumpe+%E2%80%93+Wie+funktioniert+sie%3F', 'de'),
(@tree_id, 'Thm07Energie', 'Energieerhaltung im Alltag', 'Warum Energie nie verloren geht.', 'Simple Science', '18:50', 'https://www.youtube.com/results?search_query=Energieerhaltung+im+Alltag', 'de');

-- ---------------------------------------------------------------------------
-- Optik (19)
-- ---------------------------------------------------------------------------
SET @tree_id := 19;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Opt01Intro', 'Optik für Anfänger', 'Was ist Licht und wie sehen wir?', 'ScienceCockpit', '20:30', 'https://www.youtube.com/results?search_query=Optik+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Opt02Brechung', 'Lichtbrechung und Snelliussches Gesetz', 'Warum sieht ein Strohhalm im Wasser geknickt aus?', 'Learn with Marie', '18:40', 'https://www.youtube.com/results?search_query=Lichtbrechung+und+Snelliussches+Gesetz', 'de'),
(@tree_id, 'Opt03Spiegel', 'Spiegelbild – Ebener und gekrümmter Spiegel', 'Bildentstehung bei Spiegelung.', 'Simple Science', '22:15', 'https://www.youtube.com/results?search_query=Spiegelbild+%E2%80%93+Ebener+und+gekr%C3%BCmmter+Spiegel', 'de'),
(@tree_id, 'Opt04Linsen', 'Linsen und Brillen', 'Wie funktionieren Sammellinsen und Zerstreuungslinsen?', 'Professor Magic', '25:30', 'https://www.youtube.com/results?search_query=Linsen+und+Brillen', 'de'),
(@tree_id, 'Opt05Prisma', 'Prisma und Lichtzerlegung', 'Wie entsteht ein Regenbogen?', 'ScienceCockpit', '15:20', 'https://www.youtube.com/results?search_query=Prisma+und+Lichtzerlegung', 'de'),
(@tree_id, 'Opt06Laser', 'Laser – Grundlagen und Anwendungen', 'Wie funktioniert ein Laser?', 'Learn2B', '20:40', 'https://www.youtube.com/results?search_query=Laser+%E2%80%93+Grundlagen+und+Anwendungen', 'de');

-- ---------------------------------------------------------------------------
-- Wellen und Schall (28)
-- ---------------------------------------------------------------------------
SET @tree_id := 28;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Wsl01Intro', 'Wellen für Anfänger', 'Was ist eine Welle? Transversal und longitudinal.', 'Learn with Marie', '18:30', 'https://www.youtube.com/results?search_query=Wellen+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Wsl02Schall', 'Schall und Schallgeschwindigkeit', 'Wie breitet sich Schall aus?', 'Simple Science', '15:40', 'https://www.youtube.com/results?search_query=Schall+und+Schallgeschwindigkeit', 'de'),
(@tree_id, 'Wsl03Doppler', 'Doppler-Effekt einfach erklärt', 'Warum ändert sich der Ton eines vorbeifliegenden Autos?', 'Physics Girl', '12:50', 'https://www.youtube.com/results?search_query=Doppler-Effekt+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Wsl04Resonanz', 'Resonanz und stehende Wellen', 'Warum schwingt eine Brücke in der Luft? Resonanzphänomene.', 'Professor Magic', '20:10', 'https://www.youtube.com/results?search_query=Resonanz+und+stehende+Wellen', 'de'),
(@tree_id, 'Wsl05Interferenz', 'Interferenz und Beugung', 'Was passiert wenn sich zwei Wellen überlagern?', 'Learn with Marie', '22:30', 'https://www.youtube.com/results?search_query=Interferenz+und+Beugung', 'de'),
(@tree_id, 'Wsl06Ultraschall', 'Ultraschall und Infraschall', 'Schalljenseits des Hörbaren.', 'ScienceCockpit', '18:15', 'https://www.youtube.com/results?search_query=Ultraschall+und+Infraschall', 'de');

-- ---------------------------------------------------------------------------
-- Elektromagnetismus (29)
-- ---------------------------------------------------------------------------
SET @tree_id := 29;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Emf01Intro', 'Elektromagnetismus für Anfänger', 'Was ist Elektromagnetismus und wie funktioniert er?', 'The Engineering Mindset', '25:30', 'https://www.youtube.com/results?search_query=Elektromagnetismus+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Emf02Magnet', 'Magnete und Magnetfelder', 'Was macht einen Magneten zu einem Magneten?', 'Learn Electronics', '20:15', 'https://www.youtube.com/results?search_query=Magnete+und+Magnetfelder', 'de'),
(@tree_id, 'Emf03Induktion', 'Elektromagnetische Induktion', 'Wie erzeugt man Strom durch Bewegung?', 'The Engineering Mindset', '28:40', 'https://www.youtube.com/results?search_query=Elektromagnetische+Induktion', 'de'),
(@tree_id, 'Emf04Elektro', 'Elektrostatik – Ruhende Ladungen', 'Warum bleibt die Haare an Ballon haften?', 'Learn Electronics', '22:50', 'https://www.youtube.com/results?search_query=Elektrostatik+%E2%80%93+Ruhende+Ladungen', 'de'),
(@tree_id, 'Emf05Wellen', 'Elektromagnetische Wellen', 'Licht als elektromagnetische Welle.', 'The Engineering Mindset', '30:20', 'https://www.youtube.com/results?search_query=Elektromagnetische+Wellen', 'de'),
(@tree_id, 'Emf06Radio', 'Radio und Funkwellen', 'Wie werden Signale über Funk übertragen?', 'Learn Electronics', '25:40', 'https://www.youtube.com/results?search_query=Radio+und+Funkwellen', 'de');

-- ---------------------------------------------------------------------------
-- Kernphysik (38)
-- ---------------------------------------------------------------------------
SET @tree_id := 38;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Kern01Intro', 'Kernphysik für Anfänger', 'Was passiert im Inneren eines Atoms?', 'Simple Science', '22:10', 'https://www.youtube.com/results?search_query=Kernphysik+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Kern02Spaltung', 'Kernspaltung – Atomkraft erklärt', 'Wie funktioniert ein Kernkraftwerk?', 'Physics Girl', '30:20', 'https://www.youtube.com/results?search_query=Kernspaltung+%E2%80%93+Atomkraft+erkl%C3%A4rt', 'de'),
(@tree_id, 'Kern03Fusion', 'Kernfusion – Die Energie der Sterne', 'Warum leuchten die Sonnen?', 'SpaceTime', '25:40', 'https://www.youtube.com/results?search_query=Kernfusion+%E2%80%93+Die+Energie+der+Sterne', 'de'),
(@tree_id, 'Kern04Radioaktiv', 'Radioaktivität und Strahlung', 'Alpha, Beta, Gamma – welche Strahlung gibt es?', 'Learn with Marie', '28:15', 'https://www.youtube.com/results?search_query=Radioaktivit%C3%A4t+und+Strahlung', 'de'),
(@tree_id, 'Kern05Halbwertszeit', 'Halbwertszeit einfach erklärt', 'Wie zerfällt ein Atom über Zeit?', 'Simple Science', '20:30', 'https://www.youtube.com/results?search_query=Halbwertszeit+einfach+erkl%C3%A4rt', 'de');

-- ---------------------------------------------------------------------------
-- Astronomie (39)
-- ---------------------------------------------------------------------------
SET @tree_id := 39;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Astro01Intro', 'Astronomie für Anfänger', 'Der Aufbau des Sonnensystems.', 'SpaceTime', '35:20', 'https://www.youtube.com/results?search_query=Astronomie+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Astro02Planeten', 'Die Planeten unseres Sonnensystems', 'Merkur bis Neptun im Überblick.', 'SpaceTime', '40:30', 'https://www.youtube.com/results?search_query=Die+Planeten+unseres+Sonnensystems', 'de'),
(@tree_id, 'Astro03Sonne', 'Die Sonne – Unser Stern', 'Wie funktioniert unser Stern?', 'SpaceTime', '28:40', 'https://www.youtube.com/results?search_query=Die+Sonne+%E2%80%93+Unser+Stern', 'de'),
(@tree_id, 'Astro04Monde', 'Mondphasen und Mondfinsternis', 'Warum gibt es immer denselben Mond?', 'Learn with Marie', '20:15', 'https://www.youtube.com/results?search_query=Mondphasen+und+Mondfinsternis', 'de'),
(@tree_id, 'Astro05Stern', 'Sternentstehung und Sternleben', 'Wie entstehen und sterben Sterne?', 'SpaceTime', '35:50', 'https://www.youtube.com/results?search_query=Sternentstehung+und+Sternleben', 'de'),
(@tree_id, 'Astro06Schwarzs', 'Schwarze Löcher einfach erklärt', 'Was ist ein schwarzes Loch und wie sieht man sie?', 'SpaceTime', '30:20', 'https://www.youtube.com/results?search_query=Schwarze+L%C3%B6cher+einfach+erkl%C3%A4rt', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Algorithmen & Datenstrukturen (40)
-- ---------------------------------------------------------------------------
SET @tree_id := 40;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Alg01Intro', 'Algorithmen einfach erklärt', 'Was ist ein Algorithmus und wofür braucht man ihn?', 'FreeCodeCamp', '30:20', 'https://www.youtube.com/results?search_query=Algorithmen+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Alg02Sortier', 'Sortieralgorithmen – Bubble, Merge, Quick', 'Die wichtigsten Sortierverfahren verglichen.', 'Programming with Mosh', '35:40', 'https://www.youtube.com/results?search_query=Sortieralgorithmen+%E2%80%93+Bubble%2C+Merge%2C+Quick', 'de'),
(@tree_id, 'Alg03Bäume', 'Bäume und Bäume-Datenstrukturen', 'Binärbäume, AVL-Bäume, Rot-Schwarz-Bäume.', 'FreeCodeCamp', '45:10', 'https://www.youtube.com/results?search_query=B%C3%A4ume+und+B%C3%A4ume-Datenstrukturen', 'de'),
(@tree_id, 'Alg04Graphen', 'Graphen – Datenstrukturen für Vernetztes', 'Kanten, Knoten und Pfadfindung.', 'Programming with Mosh', '40:30', 'https://www.youtube.com/results?search_query=Graphen+%E2%80%93+Datenstrukturen+f%C3%BCr+Vernetztes', 'de'),
(@tree_id, 'Alg05Rekurs', 'Rekursion einfach erklärt', 'Funktionen die sich selbst aufrufen.', 'FreeCodeCamp', '32:15', 'https://www.youtube.com/results?search_query=Rekursion+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Alg06BigO', 'Big O Notation – Laufzeit verstehen', 'Wie misst man die Effizienz von Algorithmen?', 'Programming with Mosh', '28:40', 'https://www.youtube.com/results?search_query=Big+O+Notation+%E2%80%93+Laufzeit+verstehen', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Webentwicklung (41)
-- ---------------------------------------------------------------------------
SET @tree_id := 41;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Web01HTML', 'HTML – Website erstellen für Anfänger', 'Grundlagen von HTML und Webseiten-Struktur.', 'FreeCodeCamp', '1:15:20', 'https://www.youtube.com/results?search_query=HTML+%E2%80%93+Website+erstellen+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Web02CSS', 'CSS – Design und Layout', 'Wie man Webseiten gestaltet und formatiert.', 'FreeCodeCamp', '1:20:30', 'https://www.youtube.com/results?search_query=CSS+%E2%80%93+Design+und+Layout', 'de'),
(@tree_id, 'Web03JS', 'JavaScript – Interaktive Webseiten', 'Webseiten interaktiv machen mit JavaScript.', 'Programming with Mosh', '55:40', 'https://www.youtube.com/results?search_query=JavaScript+%E2%80%93+Interaktive+Webseiten', 'de'),
(@tree_id, 'Web04API', 'REST APIs verstehen', 'Wie kommunizieren Frontend und Backend?', 'FreeCodeCamp', '45:20', 'https://www.youtube.com/results?search_query=REST+APIs+verstehen', 'de'),
(@tree_id, 'Web05React', 'React für Anfänger', 'Komponenten-basiertes Webdevelopment mit React.', 'Programming with Mosh', '1:30:10', 'https://www.youtube.com/results?search_query=React+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Web06Backend', 'Node.js Backend Grundlagen', 'Server-Seite mit Node.js und Express aufbauen.', 'FreeCodeCamp', '1:45:30', 'https://www.youtube.com/results?search_query=Node.js+Backend+Grundlagen', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Netzwerke (42)
-- ---------------------------------------------------------------------------
SET @tree_id := 42;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Net01Intro', 'Netzwerke für Anfänger', 'Wie funktioniert das Internet?', 'Crash Course', '35:20', 'https://www.youtube.com/results?search_query=Netzwerke+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Net02IP', 'IP-Adressen und Subnetze', 'Wie werden Geräte im Internet gefunden?', 'Crash Course', '25:40', 'https://www.youtube.com/results?search_query=IP-Adressen+und+Subnetze', 'de'),
(@tree_id, 'Net03DNS', 'DNS – Das Telefonbuch des Internets', 'Wie wird eine URL in eine IP umgewandelt?', 'Crash Course', '20:15', 'https://www.youtube.com/results?search_query=DNS+%E2%80%93+Das+Telefonbuch+des+Internets', 'de'),
(@tree_id, 'Net04HTTP', 'HTTP und HTTPS – Web Protokolle', 'Wie werden Daten im Internet übertragen?', 'Crash Course', '30:30', 'https://www.youtube.com/results?search_query=HTTP+und+HTTPS+%E2%80%93+Web+Protokolle', 'de'),
(@tree_id, 'Net05Router', 'Router und Switches erklärt', 'Wie leitet man Pakete im Netzwerk weiter?', 'Crash Course', '28:40', 'https://www.youtube.com/results?search_query=Router+und+Switches+erkl%C3%A4rt', 'de'),
(@tree_id, 'Net06Firewall', 'Firewalls und Netzwerk-Sicherheit', 'Wie schützt man sein Netzwerk?', 'Crash Course', '22:15', 'https://www.youtube.com/results?search_query=Firewalls+und+Netzwerk-Sicherheit', 'de');

-- ---------------------------------------------------------------------------
-- Holzbearbeitung – Sägen und Bohren (43)
-- ---------------------------------------------------------------------------
SET @tree_id := 43;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Sag01Hand', 'Handsäge richtig führen', 'Diagonal-, Rücken- und Fasssäge im Einsatz.', 'Handwerk direkt', '25:30', 'https://www.youtube.com/results?search_query=Hands%C3%A4ge+richtig+f%C3%BChren', 'de'),
(@tree_id, 'Sag02Kreissäge', 'Kreissäge sicher bedienen', 'Tischkreissäge für Einsteiger.', 'Handwerk direkt', '30:40', 'https://www.youtube.com/results?search_query=Kreiss%C3%A4ge+sicher+bedienen', 'de'),
(@tree_id, 'Sag03Jigsaw', 'Stichsäge – Innenlochsägen', 'Kurven und Löcher im Holz sägen.', 'Handwerk direkt', '22:15', 'https://www.youtube.com/results?search_query=Stichs%C3%A4ge+%E2%80%93+Innenlochs%C3%A4gen', 'de'),
(@tree_id, 'Sag04Bohrer', 'Bohrer wählen und bohren', 'Welcher Bohrer für welches Holz?', 'Handwerk direkt', '18:50', 'https://www.youtube.com/results?search_query=Bohrer+w%C3%A4hlen+und+bohren', 'de'),
(@tree_id, 'Sag05Forstner', 'Forstner-Bohrer – Präzisionslöcher', 'Perfekte Löcher für Scharniere und Möbelgriffe.', 'Handwerk direkt', '15:20', 'https://www.youtube.com/results?search_query=Forstner-Bohrer+%E2%80%93+Pr%C3%A4zisionsl%C3%B6cher', 'de');

-- ---------------------------------------------------------------------------
-- Holz – Drechseln & Schnitzen (44)
-- ---------------------------------------------------------------------------
SET @tree_id := 44;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Drex01Intro', 'Drechseln für Anfänger', 'Was ist ein Drechselstuhl und wie funktioniert er?', 'Holzmeister', '35:20', 'https://www.youtube.com/results?search_query=Drechseln+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Drex02Werkzeuge', 'Drechsel-Werkzeuge kennenlernen', 'Meißel, Hobel und Spanabstreifer richtig halten.', 'Holzmeister', '28:40', 'https://www.youtube.com/results?search_query=Drechsel-Werkzeuge+kennenlernen', 'de'),
(@tree_id, 'Drex03Vasen', 'Einfache Vase drechseln', 'Projekt für Anfänger – Schritt für Schritt.', 'Holzmeister', '45:30', 'https://www.youtube.com/results?search_query=Einfache+Vase+drechseln', 'de'),
(@tree_id, 'Drex04Schnitzen', 'Holzschnitzen Grundtechniken', 'Formen, Schneiden und Texturieren.', 'Handwerk direkt', '30:15', 'https://www.youtube.com/results?search_query=Holzschnitzen+Grundtechniken', 'de'),
(@tree_id, 'Drex05Schliff', 'Holz schliff und Oberflächen', 'Von der Rohfläche zum glatten Finish.', 'Holzmeister', '25:40', 'https://www.youtube.com/results?search_query=Holz+schliff+und+Oberfl%C3%A4chen', 'de');

-- ---------------------------------------------------------------------------
-- Metall – Gießen, Schmieden, Wärmebehandlung (45)
-- ---------------------------------------------------------------------------
SET @tree_id := 45;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'MetG01Intro', 'Metallguss für Anfänger', 'Was ist Guss und welche Verfahren gibt es?', 'Metallwelt', '28:30', 'https://www.youtube.com/results?search_query=Metallguss+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'MetG02Sandguss', 'Sandguss – Formen und Gießen', 'Wie formt man Metall in einer Form?', 'Metallwelt', '35:20', 'https://www.youtube.com/results?search_query=Sandguss+%E2%80%93+Formen+und+Gie%C3%9Fen', 'de'),
(@tree_id, 'MetG03Schmieden', 'Schmieden – Eisen hitzig bearbeiten', 'Hitze, Hammer und Amboss – traditionell schmieden.', 'Metallwelt', '40:15', 'https://www.youtube.com/results?search_query=Schmieden+%E2%80%93+Eisen+hitzig+bearbeiten', 'de'),
(@tree_id, 'MetG04Härten', 'Härten und Anlassen von Stahl', 'Wie wird Stahl gehärtet und angelassen?', 'Metallwelt', '30:40', 'https://www.youtube.com/results?search_query=H%C3%A4rten+und+Anlassen+von+Stahl', 'de'),
(@tree_id, 'MetG05Weich', 'Weichglühen – Spannungsarm machen', 'Warum muss man Metall glühen?', 'Metallwelt', '22:10', 'https://www.youtube.com/results?search_query=Weichgl%C3%BChen+%E2%80%93+Spannungsarm+machen', 'de'),
(@tree_id, 'MetG06Löten', 'Löten – Kupfer und Bronze', 'Kupferlöten mit Brenner und Lötspur.', 'Metallwelt', '25:50', 'https://www.youtube.com/results?search_query=L%C3%B6ten+%E2%80%93+Kupfer+und+Bronze', 'de');

-- ---------------------------------------------------------------------------
-- Elektronik – Digitale Logik (46)
-- ---------------------------------------------------------------------------
SET @tree_id := 46;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Dig01Intro', 'Digitale Logik für Anfänger', 'Binär, Logikgatter und Schaltungen.', 'Learn Electronics', '25:30', 'https://www.youtube.com/results?search_query=Digitale+Logik+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Dig02Gatter', 'Logikgatter – AND, OR, NOT, XOR', 'Die Grundlagen der digitalen Logik.', 'Learn Electronics', '30:20', 'https://www.youtube.com/results?search_query=Logikgatter+%E2%80%93+AND%2C+OR%2C+NOT%2C+XOR', 'de'),
(@tree_id, 'Dig03FlipFlop', 'Flip-Flops und Speicher', 'Bistabile Kippstufe und SR-Flip-Flop.', 'Learn Electronics', '35:40', 'https://www.youtube.com/results?search_query=Flip-Flops+und+Speicher', 'de'),
(@tree_id, 'Dig04Multiplex', 'Multiplexer und Demultiplexer', 'Datenwege und Signalverteilung.', 'Learn Electronics', '28:15', 'https://www.youtube.com/results?search_query=Multiplexer+und+Demultiplexer', 'de'),
(@tree_id, 'Dig05FPGA', 'FPGA und CPLDs erklärt', 'Programmierbare Logik-Chips.', 'Learn Electronics', '40:20', 'https://www.youtube.com/results?search_query=FPGA+und+CPLDs+erkl%C3%A4rt', 'de');

-- ---------------------------------------------------------------------------
-- Elektronik – Leistungselektronik (47)
-- ---------------------------------------------------------------------------
SET @tree_id := 47;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Pwr01Intro', 'Leistungselektronik Grundlagen', 'Was ist Leistungselektronik und wofür braucht man sie?', 'The Engineering Mindset', '25:40', 'https://www.youtube.com/results?search_query=Leistungselektronik+Grundlagen', 'de'),
(@tree_id, 'Pwr02Transistor', 'Transistoren – Schalter und Verstärker', 'Bipolar und MOSFET – wie funktionieren Transistoren?', 'The Engineering Mindset', '30:20', 'https://www.youtube.com/results?search_query=Transistoren+%E2%80%93+Schalter+und+Verst%C3%A4rker', 'de'),
(@tree_id, 'Pwr03OpAmp', 'Operationsverstärker einfach erklärt', 'OpAmp – der vielseitigste Bauteil der Elektronik.', 'The Engineering Mindset', '35:15', 'https://www.youtube.com/results?search_query=Operationsverst%C3%A4rker+einfach+erkl%C3%A4rt', 'de'),
(@tree_id, 'Pwr04Netzteil', 'Netzteil – AC/DC Wandler', 'Wie wird aus Wechselstrom Gleichstrom?', 'The Engineering Mindset', '28:40', 'https://www.youtube.com/results?search_query=Netzteil+%E2%80%93+AC%2FDC+Wandler', 'de'),
(@tree_id, 'Pwr05PWM', 'PWM – Pulsweitenmodulation', 'Motoren und LEDs dimmen mit PWM.', 'The Engineering Mindset', '22:30', 'https://www.youtube.com/results?search_query=PWM+%E2%80%93+Pulsweitenmodulation', 'de');

-- ---------------------------------------------------------------------------
-- Chemie – Organische Chemie (48)
-- ---------------------------------------------------------------------------
SET @tree_id := 48;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Org01Intro', 'Organische Chemie für Anfänger', 'Was sind Kohlenstoffverbindungen?', 'Chemistry Unlocked', '28:30', 'https://www.youtube.com/results?search_query=Organische+Chemie+f%C3%BCr+Anf%C3%A4nger', 'de'),
(@tree_id, 'Org02Kohlenwasser', 'Kohlenwasserstoffe – Alkane, Alkene, Alkine', 'Die einfachsten organischen Moleküle.', 'Learn with Marie', '25:40', 'https://www.youtube.com/results?search_query=Kohlenwasserstoffe+%E2%80%93+Alkane%2C+Alkene%2C+Alkine', 'de'),
(@tree_id, 'Org03Fett', 'Fettsäuren und Triglyceride', 'Fette, Öle und ihre chemische Struktur.', 'Simple Science', '20:15', 'https://www.youtube.com/results?search_query=Fetts%C3%A4uren+und+Triglyceride', 'de'),
(@tree_id, 'Org04Protein', 'Proteine und Aminosäuren', 'Der Bauplan des Lebens.', 'Chemically Possible', '30:50', 'https://www.youtube.com/results?search_query=Proteine+und+Aminos%C3%A4uren', 'de'),
(@tree_id, 'Org05DNA', 'DNA-Struktur und Replikation', 'Die Doppelhelix und wie sie sich kopiert.', 'Learn with Marie', '35:20', 'https://www.youtube.com/results?search_query=DNA-Struktur+und+Replikation', 'de');

-- ---------------------------------------------------------------------------
-- Chemie – Analytische Chemie (49)
-- ---------------------------------------------------------------------------
SET @tree_id := 49;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Anal01Intro', 'Analytische Chemie Grundlagen', 'Waschbare und unwaschbare Methoden der Stoffanalyse.', 'Chemically Possible', '22:30', 'https://www.youtube.com/results?search_query=Analytische+Chemie+Grundlagen', 'de'),
(@tree_id, 'Anal02Titration', 'Titration – Chemische Analyse', 'Konzentrationen durch Titration bestimmen.', 'Chemistry Unlocked', '28:40', 'https://www.youtube.com/results?search_query=Titration+%E2%80%93+Chemische+Analyse', 'de'),
(@tree_id, 'Anal03Chromat', 'Chromatographie – Trennung von Gemischen', 'TLC, HPLC und GC im Überblick.', 'Chemically Possible', '30:15', 'https://www.youtube.com/results?search_query=Chromatographie+%E2%80%93+Trennung+von+Gemischen', 'de'),
(@tree_id, 'Anal04Spektro', 'Spektroskopie – Stoffe erkennen', 'IR, NMR und UV-Vis Spektroskopie.', 'Chemistry Unlocked', '35:20', 'https://www.youtube.com/results?search_query=Spektroskopie+%E2%80%93+Stoffe+erkennen', 'de'),
(@tree_id, 'Anal05pH', 'pH-Wert und Puffer', 'Säuren, Basen und Puffersysteme.', 'Learn with Marie', '20:30', 'https://www.youtube.com/results?search_query=pH-Wert+und+Puffer', 'de');

-- ---------------------------------------------------------------------------
-- Programmieren – Python (50)
-- ---------------------------------------------------------------------------
SET @tree_id := 50;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Py01Intro', 'Python für Anfänger – Einführung', 'Python installieren und erste Schritte.', 'Programming with Mosh', '1:20:30', 'https://www.youtube.com/results?search_query=Python+f%C3%BCr+Anf%C3%A4nger+%E2%80%93+Einf%C3%BChrung', 'de'),
(@tree_id, 'Py02Variablen', 'Variablen und Datentypen', 'Strings, Integer, Float und Boolean.', 'Programming with Mosh', '45:20', 'https://www.youtube.com/results?search_query=Variablen+und+Datentypen', 'de'),
(@tree_id, 'Py03Bedingung', 'Bedingungen und Verzweigungen', 'if, elif, else – Entscheidungen im Code.', 'Programming with Mosh', '35:40', 'https://www.youtube.com/results?search_query=Bedingungen+und+Verzweigungen', 'de'),
(@tree_id, 'Py04Schleife', 'Schleifen – for und while', 'Wiederholungen mit Schleifen automatisieren.', 'Programming with Mosh', '40:15', 'https://www.youtube.com/results?search_query=Schleifen+%E2%80%93+for+und+while', 'de'),
(@tree_id, 'Py05Funktion', 'Funktionen und Module', 'Code wiederverwendbar machen mit Funktionen.', 'Programming with Mosh', '50:30', 'https://www.youtube.com/results?search_query=Funktionen+und+Module', 'de'),
(@tree_id, 'Py06Daten', 'Listen, Dictionaries und Sets', 'Python-Datenstrukturen im Detail.', 'Programming with Mosh', '45:20', 'https://www.youtube.com/results?search_query=Listen%2C+Dictionaries+und+Sets', 'de');
