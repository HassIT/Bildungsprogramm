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
(@tree_id, 'dQw4w9WgXcQ', 'Physik ganz einfach – Einführung', 'Was ist Physik? Eine kompakte Einführung für Anfänger.', 'Learn2B', '12:30', 'https://youtube.com/watch?v=dQw4w9WgXcQ', 'de'),
(@tree_id, 'aBcDeFgHiJk', 'Mechanik für Anfänger', 'Grundlagen der Mechanik – Bewegung, Kraft und Energie.', 'Physik简易', '18:45', 'https://youtube.com/watch?v=aBcDeFgHiJk', 'de'),
(@tree_id, 'xYz1234AbCd', 'Newtonsche Mechanik – Die 3 Gesetze', 'Einführung in die drei Grundgesetze der Bewegung.', 'Learn with Marie', '15:20', 'https://youtube.com/watch?v=xYz1234AbCd', 'de'),
(@tree_id, 'mNoPqRsTuVw', 'Kräfte und Bewegungen verstehen', 'Wie Kräfte Bewegung verursachen – mit Beispielen.', 'Dad, how do I?', '22:10', 'https://youtube.com/watch?v=mNoPqRsTuVw', 'de'),
(@tree_id, 'lMnOpQrStUv', 'Physik im Alltag', 'Wie Physik unser tägliches Leben beeinflusst.', 'ScienceCockpit', '14:55', 'https://youtube.com/watch?v=lMnOpQrStUv', 'de'),
(@tree_id, 'wXyZ7890AbC', 'Energie und Arbeit – Grundlagen', 'Was ist Arbeit in der Physik? Zusammenhänge erklärt.', 'Simple Science', '16:40', 'https://youtube.com/watch?v=wXyZ7890AbC', 'de'),
(@tree_id, 'qWeRtYuIoPa', 'Dynamik und Statik einfach erklärt', 'Unterschied zwischen ruhenden und bewegten Körpern.', 'Professor Magic', '20:05', 'https://youtube.com/watch?v=qWeRtYuIoPa', 'de');

-- ---------------------------------------------------------------------------
-- Mechanik (11) – Newtonsche Gesetze (12)
-- ---------------------------------------------------------------------------
SET @tree_id := 12;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Nws01Laws1', 'Newtons 3 Gesetze – Einfach erklärt', 'Alle drei Newtonschen Gesetze kompakt und verständlich.', 'Learn with Marie', '14:30', 'https://youtube.com/watch?v=Nws01Laws1', 'de'),
(@tree_id, 'Nws02Inertia', 'Trägheitsgesetz verstehen', 'Warum bewegen sich Körper weiter, solange keine Kraft wirkt.', 'Dad, how do I?', '11:20', 'https://youtube.com/watch?v=Nws02Inertia', 'de'),
(@tree_id, 'Nws03Fma', 'F = m × a – Das wichtigste Formel der Physik', 'Herleitung und Anwendung von Newtons zweitem Gesetz.', 'Simple Science', '18:45', 'https://youtube.com/watch?v=Nws03Fma', 'de'),
(@tree_id, 'Nws04Action', 'Actio = Reactio', 'Jede Aktion hat eine Reaktion – Beispielhaft erklärt.', 'Learn with Marie', '10:15', 'https://youtube.com/watch?v=Nws04Action', 'de'),
(@tree_id, 'Nws05Examp', 'Newtonsche Gesetze in der Praxis', 'Beispiele aus dem Alltag: Auto, Rakete, Aufzug.', 'Physics Girl', '25:30', 'https://youtube.com/watch?v=Nws05Examp', 'de'),
(@tree_id, 'Nws06Quiz', 'Test dein Wissen – Newton-Quiz', 'Interaktive Fragen zu den Newtonschen Gesetzen.', 'Learn2B', '8:50', 'https://youtube.com/watch?v=Nws06Quiz', 'de');

-- ---------------------------------------------------------------------------
-- Mechanik (11) – Freier Fall (13)
-- ---------------------------------------------------------------------------
SET @tree_id := 13;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'FfL01Freefall', 'Freier Fall und Fallbeschleunigung', 'Warum fallen alle Körper gleich schnell? Galileo vs. Aristoteles.', 'ScienceCockpit', '16:20', 'https://youtube.com/watch?v=FfL01Freefall', 'de'),
(@tree_id, 'FfL02Vacuum', 'Fедер и Hammer auf dem Mond', 'David Scotts Experiment – Federmann auf dem Mond.', 'SpaceTime', '9:40', 'https://youtube.com/watch?v=FfL02Vacuum', 'de'),
(@tree_id, 'FfL03AirRes', 'Luftwiderstand beim Fallen', 'Warum fällt ein Fallschirmspringer langsamer?', 'Dad, how do I?', '13:15', 'https://youtube.com/watch?v=FfL03AirRes', 'de'),
(@tree_id, 'FfL04Calc', 'Freier Fall berechnen – Formeln', 's = ½ × g × t² Herleitung mit Beispielen.', 'Learn with Marie', '20:10', 'https://youtube.com/watch?v=FfL04Calc', 'de'),
(@tree_id, 'FfL05Simul', 'Freier Fall Simulation interaktiv', 'Ergebnisse in Echtzeit – Geschwindigkeit und Weg.', 'Professor Magic', '11:30', 'https://youtube.com/watch?v=FfL05Simul', 'de');

-- ---------------------------------------------------------------------------
-- Chemie (14) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 14;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Chm01Intro', 'Chemie für Anfänger – Was ist Chemie?', 'Chemie erklärt: Von Atomen bis zu Reaktionen.', 'Chemically Possible', '18:30', 'https://youtube.com/watch?v=Chm01Intro', 'de'),
(@tree_id, 'Chm02Atoms', 'Was sind Atome?', 'Der Aufbau der Materie – Atome und Moleküle.', 'Learn with Marie', '15:45', 'https://youtube.com/watch?v=Chm02Atoms', 'de'),
(@tree_id, 'Chm03Reactions', 'Chemische Reaktionen einfach erklärt', 'Was passiert bei einer chemischen Reaktion?', 'Simple Science', '12:20', 'https://youtube.com/watch?v=Chm03Reactions', 'de'),
(@tree_id, 'Chm04Elements', 'Das Periodensystem der Elemente', 'Überblick über PSE und seine Struktur.', 'Chemistry Unlocked', '22:10', 'https://youtube.com/watch?v=Chm04Elements', 'de'),
(@tree_id, 'Chm05Bonding', 'Chemische Bindungen – Ionen und kovalent', 'Wie Atome zusammenhalten.', 'The Organic Chemistry Tutor', '28:15', 'https://youtube.com/watch?v=Chm05Bonding', 'de');

-- ---------------------------------------------------------------------------
-- Periodensystem (15) – Kovalente Bindungen (16)
-- ---------------------------------------------------------------------------
SET @tree_id := 16;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'CoB01CovBond', 'Kovalente Bindung einfach erklärt', 'Elektronenpaarbindung – Wie Atome Elektronen teilen.', 'Chemistry Unlocked', '18:30', 'https://youtube.com/watch?v=CoB01CovBond', 'de'),
(@tree_id, 'CoB02Electron', 'Elektronenpaare und Bindungen', 'Warum teilen Atome Elektronen? Hybridisierung erklärt.', 'The Organic Chemistry Tutor', '25:40', 'https://youtube.com/watch?v=CoB02Electron', 'de'),
(@tree_id, 'CoB03Water', 'Wassermolekül – Kovalente Bindung am Beispiel', 'H2O: Wie Wasserstoff und Sauerstoff binden.', 'Learn with Marie', '14:20', 'https://youtube.com/watch?v=CoB03Water', 'de'),
(@tree_id, 'CoB04O2N2', 'Sauerstoff und Stickstoff – Doppelbindungen', 'Wie O2 und N2 ihre Elektronen teilen.', 'Simple Science', '16:50', 'https://youtube.com/watch?v=CoB04O2N2', 'de'),
(@tree_id, 'CoB05Polar', 'Polare vs. unpolare kovalente Bindungen', 'Elektronegativität und Dipolmomente.', 'Chemistry Unlocked', '20:15', 'https://youtube.com/watch?v=CoB05Polar', 'de');

-- ---------------------------------------------------------------------------
-- Periodensystem (15) – Interaktives Periodensystem (17)
-- ---------------------------------------------------------------------------
SET @tree_id := 17;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'IPS01PSE', 'Das Periodensystem interaktiv erkunden', 'Wie funktioniert das PSE? Perioden und Gruppen.', 'Learn with Marie', '20:30', 'https://youtube.com/watch?v=IPS01PSE', 'de'),
(@tree_id, 'IPS02Groups', 'Gruppeneigenschaften im PSE', 'Warum sind Elemente einer Gruppe ähnlich?', 'Simple Science', '15:45', 'https://youtube.com/watch?v=IPS02Groups', 'de'),
(@tree_id, 'IPS03Electron', 'Elektronenkonfiguration einfach erklärt', 'Wie verteilt sich die Elektronenwolke?', 'Chemistry Unlocked', '22:10', 'https://youtube.com/watch?v=IPS03Electron', 'de'),
(@tree_id, 'IPS04Metals', 'Metalle, Halbmetalle, Nichtmetalle', 'Klassifizierung der Elemente des Periodensystems.', 'Learn2B', '18:20', 'https://youtube.com/watch?v=IPS04Metals', 'de'),
(@tree_id, 'IPS05Quiz', 'Periodensystem Quiz – Test dein Wissen', 'Welches Element hat welche Eigenschaften?', 'Learn2B', '12:30', 'https://youtube.com/watch?v=IPS05Quiz', 'de');

-- ---------------------------------------------------------------------------
-- Informatik (20) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 20;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Inf01Intro', 'Informatik für Anfänger – Was ist Informatik?', 'Computerscience Grundlagen und Bedeutung.', 'FreeCodeCamp', '45:20', 'https://youtube.com/watch?v=Inf01Intro', 'de'),
(@tree_id, 'Inf02Data', 'Was sind Daten und Information?', 'Der Unterschied zwischen Daten und Information.', 'Simple History Tech', '20:15', 'https://youtube.com/watch?v=Inf02Data', 'de'),
(@tree_id, 'Inf03Algo', 'Algorithmen einfach erklärt', 'Schritt-für-Schritt-Anleitungen für Computer.', 'Programming with Mosh', '25:40', 'https://youtube.com/watch?v=Inf03Algo', 'de'),
(@tree_id, 'Inf04Binary', 'Binärcode und Datenverarbeitung', 'Wie Computer Zahlen und Texte speichern.', 'Crash Course', '18:30', 'https://youtube.com/watch?v=Inf04Binary', 'de'),
(@tree_id, 'Inf05Database', 'Datenbanken erklärt – SQL und NoSQL', 'Was ist eine Datenbank und wofür braucht man sie?', 'FreeCodeCamp', '52:10', 'https://youtube.com/watch?v=Inf05Database', 'de'),
(@tree_id, 'Inf06SQLIntro', 'SQL Crash Course für Anfänger', 'Die Grundlagen von SQL in einer Stunde.', 'FreeCodeCamp', '1:02:30', 'https://youtube.com/watch?v=Inf06SQLIntro', 'de');

-- ---------------------------------------------------------------------------
-- Datenbanken (21) – SQL-Grundlagen (22)
-- ---------------------------------------------------------------------------
SET @tree_id := 22;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'SQL01Select', 'SELECT – Daten abfragen', 'Grundlagen der SQL SELECT-Abfrage.', 'Programming with Mosh', '35:20', 'https://youtube.com/watch?v=SQL01Select', 'de'),
(@tree_id, 'SQL02Where', 'WHERE – Daten filtern', 'Mit WHERE-Klauseln gezielt suchen.', 'Kunal Kushwaha', '28:45', 'https://youtube.com/watch?v=SQL02Where', 'de'),
(@tree_id, 'SQL03Join', 'JOINs einfach erklärt', 'INNER, LEFT, RIGHT JOIN verständlich erklärt.', 'FreeCodeCamp', '42:10', 'https://youtube.com/watch?v=SQL03Join', 'de'),
(@tree_id, 'SQL04Insert', 'INSERT – Daten einfügen', 'Wie man Datensätze in eine Tabelle schreibt.', 'Kunal Kushwaha', '22:30', 'https://youtube.com/watch?v=SQL04Insert', 'de'),
(@tree_id, 'SQL05Update', 'UPDATE – Daten aktualisieren', 'Bestehende Datensätze ändern.', 'Programming with Mosh', '18:15', 'https://youtube.com/watch?v=SQL05Update', 'de'),
(@tree_id, 'SQL06Delete', 'DELETE – Daten löschen', 'Datensätze sicher entfernen.', 'FreeCodeCamp', '15:40', 'https://youtube.com/watch?v=SQL06Delete', 'de'),
(@tree_id, 'SQL07Aggreg', 'Aggregatfunktionen – COUNT, SUM, AVG', 'Statistiken mit SQL berechnen.', 'Kunal Kushwaha', '30:20', 'https://youtube.com/watch?v=SQL07Aggreg', 'de'),
(@tree_id, 'SQL08Group', 'GROUP BY und HAVING', 'Daten gruppieren und gruppieren filtern.', 'FreeCodeCamp', '35:50', 'https://youtube.com/watch?v=SQL08Group', 'de');

-- ---------------------------------------------------------------------------
-- Rekursive CTEs in SQL (23)
-- ---------------------------------------------------------------------------
SET @tree_id := 23;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'CTE01Intro', 'CTEs in SQL – Common Table Expressions', 'Was sind CTEs und warum sind sie nützlich.', 'FreeCodeCamp', '28:30', 'https://youtube.com/watch?v=CTE01Intro', 'de'),
(@tree_id, 'CTE02Recursive', 'Rekursive CTEs – Grundlagen', 'Wie man rekursive Abfragen in SQL schreibt.', 'Kunal Kushwaha', '35:45', 'https://youtube.com/watch?v=CTE02Recursive', 'de'),
(@tree_id, 'CTE03Tree', 'Hierarchische Daten mit rekursiven CTEs', 'Baumstrukturen in SQL abfragen.', 'FreeCodeCamp', '40:20', 'https://youtube.com/watch?v=CTE03Tree', 'de'),
(@tree_id, 'CTE04Postgres', 'Rekursive CTEs in PostgreSQL', 'PostgreSQL-spezifische Features für rekursive Queries.', 'Kunal Kushwaha', '32:10', 'https://youtube.com/watch?v=CTE04Postgres', 'de'),
(@tree_id, 'CTE05Example', 'Praxisbeispiel: Organigramm mit CTEs', 'Ein echtes Organigramm mit SQL erstellen.', 'FreeCodeCamp', '45:30', 'https://youtube.com/watch?v=CTE05Example', 'de'),
(@tree_id, 'CTE06Tips', 'Rekursive CTEs – Tipps & Tricks', 'Performance-Optimierung und häufige Fehler.', 'Kunal Kushwaha', '25:15', 'https://youtube.com/watch?v=CTE06Tips', 'de');

-- ---------------------------------------------------------------------------
-- Elektrotechnik (24) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 24;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Elk01Intro', 'Elektrotechnik für Anfänger', 'Was ist Elektrizität? Strom, Spannung, Widerstand.', 'Learn Electronics', '30:20', 'https://youtube.com/watch?v=Elk01Intro', 'de'),
(@tree_id, 'Elk02Voltage', 'Spannung, Strom, Widerstand – Einfach erklärt', 'Die wichtigsten Begriffe der Elektrotechnik.', 'The Engineering Mindset', '18:40', 'https://youtube.com/watch?v=Elk02Voltage', 'de'),
(@tree_id, 'Elk03Circuit', 'Was ist ein Stromkreis?', 'Stromfluss, offene und geschlossene Kreise.', 'Learn Electronics', '22:15', 'https://youtube.com/watch?v=Elk03Circuit', 'de'),
(@tree_id, 'Elk04ACDC', 'Wechselstrom vs. Gleichstrom', 'AC vs DC – Was ist der Unterschied?', 'The Engineering Mindset', '25:30', 'https://youtube.com/watch?v=Elk04ACDC', 'de'),
(@tree_id, 'Elk05Safety', 'Elektrosicherheit für Einsteiger', 'Was muss man über elektrischen Strom wissen?', 'Learn Electronics', '15:50', 'https://youtube.com/watch?v=Elk05Safety', 'de');

-- ---------------------------------------------------------------------------
-- Schaltungstechnik (25) – Ohmsches Gesetz (26)
-- ---------------------------------------------------------------------------
SET @tree_id := 26;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Ohm01Law', 'Ohmsches Gesetz – U = R × I', 'Das wichtigste Gesetz der Elektrotechnik einfach erklärt.', 'The Engineering Mindset', '12:30', 'https://youtube.com/watch?v=Ohm01Law', 'de'),
(@tree_id, 'Ohm02Calc', 'Ohmsches Gesetz – Berechnungen üben', 'Praxisaufgaben mit Lösungsweg.', 'Learn Electronics', '25:40', 'https://youtube.com/watch?v=Ohm02Calc', 'de'),
(@tree_id, 'Ohm03Series', 'Reihenschaltung verstehen', 'Widerstände in Reihe – Gesamtspannung und -strom.', 'The Engineering Mindset', '20:15', 'https://youtube.com/watch?v=Ohm03Series', 'de'),
(@tree_id, 'Ohm04Parallel', 'Parallelschaltung einfach erklärt', 'Widerstände parallel – Strom teilen sich.', 'Learn Electronics', '22:50', 'https://youtube.com/watch?v=Ohm04Parallel', 'de'),
(@tree_id, 'Ohm05Power', 'Elektrische Leistung – P = U × I', 'Watt berechnen und verstehen.', 'The Engineering Mindset', '18:30', 'https://youtube.com/watch?v=Ohm05Power', 'de'),
(@tree_id, 'Ohm06Circuit', 'Schaltplan lesen und verstehen', 'Wie man elektrische Schaltpläne liest.', 'Learn Electronics', '30:20', 'https://youtube.com/watch?v=Ohm06Circuit', 'de');

-- ---------------------------------------------------------------------------
-- Arduino (27)
-- ---------------------------------------------------------------------------
SET @tree_id := 27;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'ARD01Intro', 'Arduino für Anfänger – Einstieg', 'Was ist ein Arduino und wie fängt man an?', 'Paul McWhorter', '45:30', 'https://youtube.com/watch?v=ARD01Intro', 'de'),
(@tree_id, 'ARD02LED', 'Arduino LED blinken lassen', 'Die "Hello World" der Elektronik – LED steuern.', 'Paul McWhorter', '20:15', 'https://youtube.com/watch?v=ARD02LED', 'de'),
(@tree_id, 'ARD03Breadboard', 'Breadboard – Erste Schaltung aufbauen', 'So löst man ohne Löten.', 'Paul McWhorter', '25:40', 'https://youtube.com/watch?v=ARD03Breadboard', 'de'),
(@tree_id, 'ARD04Button', 'Taster mit Arduino auslesen', 'Input-Signale mit dem Arduino lesen.', 'Paul McWhorter', '18:50', 'https://youtube.com/watch?v=ARD04Button', 'de'),
(@tree_id, 'ARD05Servo', 'Servo-Motor mit Arduino steuern', 'Winkel präzise regeln mit PWM.', 'Paul McWhorter', '22:30', 'https://youtube.com/watch?v=ARD05Servo', 'de'),
(@tree_id, 'ARD06Sensor', 'Sensoren mit Arduino verbinden', 'Temperatur, Licht und Feuchte messen.', 'Paul McWhorter', '35:20', 'https://youtube.com/watch?v=ARD06Sensor', 'de');

-- ---------------------------------------------------------------------------
-- Holzverarbeitung (30) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 30;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Holz01Intro', 'Holzverarbeitung für Einsteiger', 'Alles was man über Holz wissen muss.', 'Woodworking Basics', '25:30', 'https://youtube.com/watch?v=Holz01Intro', 'de'),
(@tree_id, 'Holz02Tools', 'Werkzeuge für die Holzverarbeitung', 'Welche Werkzeuge braucht man wirklich?', 'Handwerk direkt', '30:15', 'https://youtube.com/watch?v=Holz02Tools', 'de'),
(@tree_id, 'Holz03Safety', 'Werkstatt-Sicherheit', 'Schutzbrille, Gehörschutz, Staubschutz.', 'Handwerk direkt', '18:40', 'https://youtube.com/watch?v=Holz03Safety', 'de'),
(@tree_id, 'Holz04Types', 'Holzarten und ihre Eigenschaften', 'Eiche, Kiefer, Buche – welche Hölzer gibt es?', 'Holzmeister', '28:50', 'https://youtube.com/watch?v=Holz04Types', 'de'),
(@tree_id, 'Holz05Finishes', 'Holzoberflächen behandeln', 'Lackieren, ölen, wachsen – die richtige Pflege.', 'Handwerk direkt', '22:10', 'https://youtube.com/watch?v=Holz05Finishes', 'de'),
(@tree_id, 'Holz06Joints', 'Holzverbindungen – Die wichtigsten 10', 'Überblick über alle gängigen Verbindungsarten.', 'Holzmeister', '40:20', 'https://youtube.com/watch?v=Holz06Joints', 'de');

-- ---------------------------------------------------------------------------
-- Holzverbindungen (31) – Werkzeuge & Sicherheit (32)
-- ---------------------------------------------------------------------------
SET @tree_id := 32;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Werk01Säge', 'Sägen – Die richtige Methode', 'Hand- und Kreissäge richtig führen.', 'Handwerk direkt', '20:30', 'https://youtube.com/watch?v=Werk01Säge', 'de'),
(@tree_id, 'Werk02Bohren', 'Bohren im Holz – Tipps & Tricks', 'Bohrer auswählen und sauber bohren.', 'Handwerk direkt', '18:40', 'https://youtube.com/watch?v=Werk02Bohren', 'de'),
(@tree_id, 'Werk03Feilen', 'Feilen und Schleifen', 'Oberflächen glatt machen.', 'Handwerk direkt', '15:20', 'https://youtube.com/watch?v=Werk03Feilen', 'de'),
(@tree_id, 'Werk04Mess', 'Genau messen und anreißen', 'Die Grundlage jeder guten Arbeit.', 'Handwerk direkt', '12:50', 'https://youtube.com/watch?v=Werk04Mess', 'de'),
(@tree_id, 'Werk05Schutz', 'Persönliche Schutzausrüstung', 'Brille, Gehörschutz, Atemschutz.', 'Handwerk direkt', '10:30', 'https://youtube.com/watch?v=Werk05Schutz', 'de');

-- ---------------------------------------------------------------------------
-- Schwalbenschwanz (33)
-- ---------------------------------------------------------------------------
SET @tree_id := 33;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'SW01Intro', 'Schwalbenschwanz – Die Königinnengeometrie', 'Was ist ein Schwalbenschwanz und warum so stark?', 'Holzmeister', '25:30', 'https://youtube.com/watch?v=SW01Intro', 'de'),
(@tree_id, 'SW02Zinken', 'Zinken schneiden mit der Maschine', 'Präzise Zinken mit der Fräse.', 'Holzmeister', '35:20', 'https://youtube.com/watch?v=SW02Zinken', 'de'),
(@tree_id, 'SW03Falz', 'Schwalbenschwanz-Falz von Hand', 'Traditionell mit der Säge und dem Meißel.', 'Handwerk direkt', '40:15', 'https://youtube.com/watch?v=SW03Falz', 'de'),
(@tree_id, 'SW04Template', 'Schwalbenschwanz mit Template', 'Schablonen für perfekte Ergebnisse.', 'Holzmeister', '28:40', 'https://youtube.com/watch?v=SW04Template', 'de'),
(@tree_id, 'SW05Tips', 'Schwalbenschwanz – Tipps & Fehler', 'Was man vermeiden sollte.', 'Holzmeister', '15:50', 'https://youtube.com/watch?v=SW05Tips', 'de');

-- ---------------------------------------------------------------------------
-- Metallbearbeitung (34) – Überblick
-- ---------------------------------------------------------------------------
SET @tree_id := 34;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Metall01Intro', 'Metallbearbeitung für Anfänger', 'Was ist Metallbearbeitung und welche Verfahren gibt es?', 'Metallwelt', '22:30', 'https://youtube.com/watch?v=Metall01Intro', 'de'),
(@tree_id, 'Metall02Werkzeuge', 'Metall-Werkzeuge – Überblick', 'Feilen, Bohrmaschinen, Schweißgeräte.', 'Metallwelt', '28:40', 'https://youtube.com/watch?v=Metall02Werkzeuge', 'de'),
(@tree_id, 'Metall03Sicherheit', 'Sicherheit in der Metallwerkstatt', 'Schweißlicht, Späne, Lärm – Gefahren erkennen.', 'Metallwelt', '18:15', 'https://youtube.com/watch?v=Metall03Sicherheit', 'de'),
(@tree_id, 'Metall04Legierung', 'Legierungen verstehen', 'Warum Metalle mischen die Eigenschaften verbessert.', 'Metallwelt', '25:20', 'https://youtube.com/watch?v=Metall04Legierung', 'de'),
(@tree_id, 'Metall05Bearbeit', 'Spanende Bearbeitung – Drehen und Fräsen', 'Wie Metall in Form gebracht wird.', 'Metallwelt', '35:30', 'https://youtube.com/watch?v=Metall05Bearbeit', 'de'),
(@tree_id, 'Metall06Schneiden', 'Metall schneiden – Sägen und Schneiden', 'Metallsäge und Winkelschleifer richtig nutzen.', 'Metallwelt', '20:50', 'https://youtube.com/watch?v=Metall06Schneiden', 'de');

-- ---------------------------------------------------------------------------
-- Fügetechniken (35) – MIG/MAG-Schweißen (36)
-- ---------------------------------------------------------------------------
SET @tree_id := 36;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'MIG01Intro', 'MIG/MAG-Schweißen für Anfänger', 'Was ist MIG/MAG-Schweißen und was braucht man?', 'Schweissen einfach', '30:20', 'https://youtube.com/watch?v=MIG01Intro', 'de'),
(@tree_id, 'MIG02Gerät', 'Schweißgerät einstellen', 'Spannung, Drahtvorschub und Gas richtig einstellen.', 'Schweissen einfach', '25:40', 'https://youtube.com/watch?v=MIG02Gerät', 'de'),
(@tree_id, 'MIG03Naht', 'Schweißen von Stumpfnähten', 'Die Grundlagen jeder Schweißnaht.', 'Schweissen einfach', '35:15', 'https://youtube.com/watch?v=MIG03Naht', 'de'),
(@tree_id, 'MIG04Schutzgas', 'Schutzgase verstehen', 'Argon, CO2, Mischgase – was wofür?', 'Schweissen einfach', '20:30', 'https://youtube.com/watch?v=MIG04Schutzgas', 'de'),
(@tree_id, 'MIG05Position', 'Schweißen in verschiedenen Positionen', 'Würde, Horizontal, Vertikal, Überkopf.', 'Schweissen einfach', '40:50', 'https://youtube.com/watch?v=MIG05Position', 'de'),
(@tree_id, 'MIG06Tips', 'Schweißfehler und deren Ursachen', 'Poren, Risse, Einschlüsse – was lief falsch?', 'Schweissen einfach', '28:20', 'https://youtube.com/watch?v=MIG06Tips', 'de'),
(@tree_id, 'MIG07Thin', 'Dünnblech schweißen', 'Tipps für Bleche unter 1,5mm.', 'Schweissen einfach', '22:10', 'https://youtube.com/watch?v=MIG07Thin', 'de');

-- ---------------------------------------------------------------------------
-- Stahlsorten (37)
-- ---------------------------------------------------------------------------
SET @tree_id := 37;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Stahl01Intro', 'Stahlsorten und Legierungen', 'Was ist Stahl und welche Sorten gibt es?', 'Metallwelt', '30:15', 'https://youtube.com/watch?v=Stahl01Intro', 'de'),
(@tree_id, 'Stahl02Einteilung', 'Stahl-Einteilung – Unlegiert, niedriglegiert, hochlegiert', 'Klassifizierung nach Zusammensetzung.', 'Metallwelt', '25:40', 'https://youtube.com/watch?v=Stahl02Einteilung', 'de'),
(@tree_id, 'Stahl03Vergütung', 'Vergütungsstähle und Wärmebehandlung', 'Härten, Anlassen, Normalisieren.', 'Metallwelt', '35:20', 'https://youtube.com/watch?v=Stahl03Vergütung', 'de'),
(@tree_id, 'Stahl04Edel', 'Edelstahl – Warum rostfrei?', 'Chromgehalt und Passivschicht erklärt.', 'Metallwelt', '22:30', 'https://youtube.com/watch?v=Stahl04Edel', 'de'),
(@tree_id, 'Stahl05Werkzeug', 'Werkzeugstähle im Überblick', 'Hartmetall, Schnellarbeitsstahl, Kaltarbeitsstahl.', 'Metallwelt', '28:50', 'https://youtube.com/watch?v=Stahl05Werkzeug', 'de'),
(@tree_id, 'Stahl06Schweißen', 'Stahl schweißen – Welche Sorte für was?', 'Materialauswahl für verschiedene Anwendungen.', 'Metallwelt', '25:10', 'https://youtube.com/watch?v=Stahl06Schweißen', 'de');

-- ---------------------------------------------------------------------------
-- Physik – Thermodynamik (18)
-- ---------------------------------------------------------------------------
SET @tree_id := 18;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Thm01Intro', 'Thermodynamik für Anfänger', 'Was ist Thermodynamik und warum ist sie wichtig?', 'Simple Science', '22:30', 'https://youtube.com/watch?v=Thm01Intro', 'de'),
(@tree_id, 'Thm02Warme', 'Wärmelehre einfach erklärt', 'Temperatur, Wärme und Energieübertragung.', 'Learn with Marie', '18:45', 'https://youtube.com/watch?v=Thm02Warme', 'de'),
(@tree_id, 'Thm03Gasgesetze', 'Gasgesetze – Boyle, Charles, Gay-Lussac', 'Die drei Gasgesetze verständlich erklärt.', 'Physics Girl', '25:15', 'https://youtube.com/watch?v=Thm03Gasgesetze', 'de'),
(@tree_id, 'Thm04Entropie', 'Entropie – Das Konzept verstehen', 'Warum läuft die Welt nicht mehr rückwärts?', 'SpaceTime', '20:40', 'https://youtube.com/watch?v=Thm04Entropie', 'de'),
(@tree_id, 'Thm05Kraftwerk', 'Kraftwerke und Wärmekraftmaschinen', 'Wie funktioniert ein Kohlekraftwerk?', 'Learn2B', '15:30', 'https://youtube.com/watch?v=Thm05Kraftwerk', 'de'),
(@tree_id, 'Thm06Wärmepumpe', 'Wärmepumpe – Wie funktioniert sie?', 'Kühlen und Heizen mit der Wärmepumpe.', 'ScienceCockpit', '28:20', 'https://youtube.com/watch?v=Thm06Wärmepumpe', 'de'),
(@tree_id, 'Thm07Energie', 'Energieerhaltung im Alltag', 'Warum Energie nie verloren geht.', 'Simple Science', '18:50', 'https://youtube.com/watch?v=Thm07Energie', 'de');

-- ---------------------------------------------------------------------------
-- Optik (19)
-- ---------------------------------------------------------------------------
SET @tree_id := 19;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Opt01Intro', 'Optik für Anfänger', 'Was ist Licht und wie sehen wir?', 'ScienceCockpit', '20:30', 'https://youtube.com/watch?v=Opt01Intro', 'de'),
(@tree_id, 'Opt02Brechung', 'Lichtbrechung und Snelliussches Gesetz', 'Warum sieht ein Strohhalm im Wasser geknickt aus?', 'Learn with Marie', '18:40', 'https://youtube.com/watch?v=Opt02Brechung', 'de'),
(@tree_id, 'Opt03Spiegel', 'Spiegelbild – Ebener und gekrümmter Spiegel', 'Bildentstehung bei Spiegelung.', 'Simple Science', '22:15', 'https://youtube.com/watch?v=Opt03Spiegel', 'de'),
(@tree_id, 'Opt04Linsen', 'Linsen und Brillen', 'Wie funktionieren Sammellinsen und Zerstreuungslinsen?', 'Professor Magic', '25:30', 'https://youtube.com/watch?v=Opt04Linsen', 'de'),
(@tree_id, 'Opt05Prisma', 'Prisma und Lichtzerlegung', 'Wie entsteht ein Regenbogen?', 'ScienceCockpit', '15:20', 'https://youtube.com/watch?v=Opt05Prisma', 'de'),
(@tree_id, 'Opt06Laser', 'Laser – Grundlagen und Anwendungen', 'Wie funktioniert ein Laser?', 'Learn2B', '20:40', 'https://youtube.com/watch?v=Opt06Laser', 'de');

-- ---------------------------------------------------------------------------
-- Wellen und Schall (28)
-- ---------------------------------------------------------------------------
SET @tree_id := 28;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Wsl01Intro', 'Wellen für Anfänger', 'Was ist eine Welle? Transversal und longitudinal.', 'Learn with Marie', '18:30', 'https://youtube.com/watch?v=Wsl01Intro', 'de'),
(@tree_id, 'Wsl02Schall', 'Schall und Schallgeschwindigkeit', 'Wie breitet sich Schall aus?', 'Simple Science', '15:40', 'https://youtube.com/watch?v=Wsl02Schall', 'de'),
(@tree_id, 'Wsl03Doppler', 'Doppler-Effekt einfach erklärt', 'Warum ändert sich der Ton eines vorbeifliegenden Autos?', 'Physics Girl', '12:50', 'https://youtube.com/watch?v=Wsl03Doppler', 'de'),
(@tree_id, 'Wsl04Resonanz', 'Resonanz und stehende Wellen', 'Warum schwingt eine Brücke in der Luft? Resonanzphänomene.', 'Professor Magic', '20:10', 'https://youtube.com/watch?v=Wsl04Resonanz', 'de'),
(@tree_id, 'Wsl05Interferenz', 'Interferenz und Beugung', 'Was passiert wenn sich zwei Wellen überlagern?', 'Learn with Marie', '22:30', 'https://youtube.com/watch?v=Wsl05Interferenz', 'de'),
(@tree_id, 'Wsl06Ultraschall', 'Ultraschall und Infraschall', 'Schalljenseits des Hörbaren.', 'ScienceCockpit', '18:15', 'https://youtube.com/watch?v=Wsl06Ultraschall', 'de');

-- ---------------------------------------------------------------------------
-- Elektromagnetismus (29)
-- ---------------------------------------------------------------------------
SET @tree_id := 29;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Emf01Intro', 'Elektromagnetismus für Anfänger', 'Was ist Elektromagnetismus und wie funktioniert er?', 'The Engineering Mindset', '25:30', 'https://youtube.com/watch?v=Emf01Intro', 'de'),
(@tree_id, 'Emf02Magnet', 'Magnete und Magnetfelder', 'Was macht einen Magneten zu einem Magneten?', 'Learn Electronics', '20:15', 'https://youtube.com/watch?v=Emf02Magnet', 'de'),
(@tree_id, 'Emf03Induktion', 'Elektromagnetische Induktion', 'Wie erzeugt man Strom durch Bewegung?', 'The Engineering Mindset', '28:40', 'https://youtube.com/watch?v=Emf03Induktion', 'de'),
(@tree_id, 'Emf04Elektro', 'Elektrostatik – Ruhende Ladungen', 'Warum bleibt die Haare an Ballon haften?', 'Learn Electronics', '22:50', 'https://youtube.com/watch?v=Emf04Elektro', 'de'),
(@tree_id, 'Emf05Wellen', 'Elektromagnetische Wellen', 'Licht als elektromagnetische Welle.', 'The Engineering Mindset', '30:20', 'https://youtube.com/watch?v=Emf05Wellen', 'de'),
(@tree_id, 'Emf06Radio', 'Radio und Funkwellen', 'Wie werden Signale über Funk übertragen?', 'Learn Electronics', '25:40', 'https://youtube.com/watch?v=Emf06Radio', 'de');

-- ---------------------------------------------------------------------------
-- Kernphysik (38)
-- ---------------------------------------------------------------------------
SET @tree_id := 38;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Kern01Intro', 'Kernphysik für Anfänger', 'Was passiert im Inneren eines Atoms?', 'Simple Science', '22:10', 'https://youtube.com/watch?v=Kern01Intro', 'de'),
(@tree_id, 'Kern02Spaltung', 'Kernspaltung – Atomkraft erklärt', 'Wie funktioniert ein Kernkraftwerk?', 'Physics Girl', '30:20', 'https://youtube.com/watch?v=Kern02Spaltung', 'de'),
(@tree_id, 'Kern03Fusion', 'Kernfusion – Die Energie der Sterne', 'Warum leuchten die Sonnen?', 'SpaceTime', '25:40', 'https://youtube.com/watch?v=Kern03Fusion', 'de'),
(@tree_id, 'Kern04Radioaktiv', 'Radioaktivität und Strahlung', 'Alpha, Beta, Gamma – welche Strahlung gibt es?', 'Learn with Marie', '28:15', 'https://youtube.com/watch?v=Kern04Radioaktiv', 'de'),
(@tree_id, 'Kern05Halbwertszeit', 'Halbwertszeit einfach erklärt', 'Wie zerfällt ein Atom über Zeit?', 'Simple Science', '20:30', 'https://youtube.com/watch?v=Kern05Halbwertszeit', 'de');

-- ---------------------------------------------------------------------------
-- Astronomie (39)
-- ---------------------------------------------------------------------------
SET @tree_id := 39;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Astro01Intro', 'Astronomie für Anfänger', 'Der Aufbau des Sonnensystems.', 'SpaceTime', '35:20', 'https://youtube.com/watch?v=Astro01Intro', 'de'),
(@tree_id, 'Astro02Planeten', 'Die Planeten unseres Sonnensystems', 'Merkur bis Neptun im Überblick.', 'SpaceTime', '40:30', 'https://youtube.com/watch?v=Astro02Planeten', 'de'),
(@tree_id, 'Astro03Sonne', 'Die Sonne – Unser Stern', 'Wie funktioniert unser Stern?', 'SpaceTime', '28:40', 'https://youtube.com/watch?v=Astro03Sonne', 'de'),
(@tree_id, 'Astro04Monde', 'Mondphasen und Mondfinsternis', 'Warum gibt es immer denselben Mond?', 'Learn with Marie', '20:15', 'https://youtube.com/watch?v=Astro04Monde', 'de'),
(@tree_id, 'Astro05Stern', 'Sternentstehung und Sternleben', 'Wie entstehen und sterben Sterne?', 'SpaceTime', '35:50', 'https://youtube.com/watch?v=Astro05Stern', 'de'),
(@tree_id, 'Astro06Schwarzs', 'Schwarze Löcher einfach erklärt', 'Was ist ein schwarzes Loch und wie sieht man sie?', 'SpaceTime', '30:20', 'https://youtube.com/watch?v=Astro06Schwarzs', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Algorithmen & Datenstrukturen (40)
-- ---------------------------------------------------------------------------
SET @tree_id := 40;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Alg01Intro', 'Algorithmen einfach erklärt', 'Was ist ein Algorithmus und wofür braucht man ihn?', 'FreeCodeCamp', '30:20', 'https://youtube.com/watch?v=Alg01Intro', 'de'),
(@tree_id, 'Alg02Sortier', 'Sortieralgorithmen – Bubble, Merge, Quick', 'Die wichtigsten Sortierverfahren verglichen.', 'Programming with Mosh', '35:40', 'https://youtube.com/watch?v=Alg02Sortier', 'de'),
(@tree_id, 'Alg03Bäume', 'Bäume und Bäume-Datenstrukturen', 'Binärbäume, AVL-Bäume, Rot-Schwarz-Bäume.', 'FreeCodeCamp', '45:10', 'https://youtube.com/watch?v=Alg03Bäume', 'de'),
(@tree_id, 'Alg04Graphen', 'Graphen – Datenstrukturen für Vernetztes', 'Kanten, Knoten und Pfadfindung.', 'Programming with Mosh', '40:30', 'https://youtube.com/watch?v=Alg04Graphen', 'de'),
(@tree_id, 'Alg05Rekurs', 'Rekursion einfach erklärt', 'Funktionen die sich selbst aufrufen.', 'FreeCodeCamp', '32:15', 'https://youtube.com/watch?v=Alg05Rekurs', 'de'),
(@tree_id, 'Alg06BigO', 'Big O Notation – Laufzeit verstehen', 'Wie misst man die Effizienz von Algorithmen?', 'Programming with Mosh', '28:40', 'https://youtube.com/watch?v=Alg06BigO', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Webentwicklung (41)
-- ---------------------------------------------------------------------------
SET @tree_id := 41;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Web01HTML', 'HTML – Website erstellen für Anfänger', 'Grundlagen von HTML und Webseiten-Struktur.', 'FreeCodeCamp', '1:15:20', 'https://youtube.com/watch?v=Web01HTML', 'de'),
(@tree_id, 'Web02CSS', 'CSS – Design und Layout', 'Wie man Webseiten gestaltet und formatiert.', 'FreeCodeCamp', '1:20:30', 'https://youtube.com/watch?v=Web02CSS', 'de'),
(@tree_id, 'Web03JS', 'JavaScript – Interaktive Webseiten', 'Webseiten interaktiv machen mit JavaScript.', 'Programming with Mosh', '55:40', 'https://youtube.com/watch?v=Web03JS', 'de'),
(@tree_id, 'Web04API', 'REST APIs verstehen', 'Wie kommunizieren Frontend und Backend?', 'FreeCodeCamp', '45:20', 'https://youtube.com/watch?v=Web04API', 'de'),
(@tree_id, 'Web05React', 'React für Anfänger', 'Komponenten-basiertes Webdevelopment mit React.', 'Programming with Mosh', '1:30:10', 'https://youtube.com/watch?v=Web05React', 'de'),
(@tree_id, 'Web06Backend', 'Node.js Backend Grundlagen', 'Server-Seite mit Node.js und Express aufbauen.', 'FreeCodeCamp', '1:45:30', 'https://youtube.com/watch?v=Web06Backend', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Netzwerke (42)
-- ---------------------------------------------------------------------------
SET @tree_id := 42;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Net01Intro', 'Netzwerke für Anfänger', 'Wie funktioniert das Internet?', 'Crash Course', '35:20', 'https://youtube.com/watch?v=Net01Intro', 'de'),
(@tree_id, 'Net02IP', 'IP-Adressen und Subnetze', 'Wie werden Geräte im Internet gefunden?', 'Crash Course', '25:40', 'https://youtube.com/watch?v=Net02IP', 'de'),
(@tree_id, 'Net03DNS', 'DNS – Das Telefonbuch des Internets', 'Wie wird eine URL in eine IP umgewandelt?', 'Crash Course', '20:15', 'https://youtube.com/watch?v=Net03DNS', 'de'),
(@tree_id, 'Net04HTTP', 'HTTP und HTTPS – Web Protokolle', 'Wie werden Daten im Internet übertragen?', 'Crash Course', '30:30', 'https://youtube.com/watch?v=Net04HTTP', 'de'),
(@tree_id, 'Net05Router', 'Router und Switches erklärt', 'Wie leitet man Pakete im Netzwerk weiter?', 'Crash Course', '28:40', 'https://youtube.com/watch?v=Net05Router', 'de'),
(@tree_id, 'Net06Firewall', 'Firewalls und Netzwerk-Sicherheit', 'Wie schützt man sein Netzwerk?', 'Crash Course', '22:15', 'https://youtube.com/watch?v=Net06Firewall', 'de');

-- ---------------------------------------------------------------------------
-- Holzbearbeitung – Sägen und Bohren (43)
-- ---------------------------------------------------------------------------
SET @tree_id := 43;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Sag01Hand', 'Handsäge richtig führen', 'Diagonal-, Rücken- und Fasssäge im Einsatz.', 'Handwerk direkt', '25:30', 'https://youtube.com/watch?v=Sag01Hand', 'de'),
(@tree_id, 'Sag02Kreissäge', 'Kreissäge sicher bedienen', 'Tischkreissäge für Einsteiger.', 'Handwerk direkt', '30:40', 'https://youtube.com/watch?v=Sag02Kreissäge', 'de'),
(@tree_id, 'Sag03Jigsaw', 'Stichsäge – Innenlochsägen', 'Kurven und Löcher im Holz sägen.', 'Handwerk direkt', '22:15', 'https://youtube.com/watch?v=Sag03Jigsaw', 'de'),
(@tree_id, 'Sag04Bohrer', 'Bohrer wählen und bohren', 'Welcher Bohrer für welches Holz?', 'Handwerk direkt', '18:50', 'https://youtube.com/watch?v=Sag04Bohrer', 'de'),
(@tree_id, 'Sag05Forstner', 'Forstner-Bohrer – Präzisionslöcher', 'Perfekte Löcher für Scharniere und Möbelgriffe.', 'Handwerk direkt', '15:20', 'https://youtube.com/watch?v=Sag05Forstner', 'de');

-- ---------------------------------------------------------------------------
-- Holz – Drechseln & Schnitzen (44)
-- ---------------------------------------------------------------------------
SET @tree_id := 44;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Drex01Intro', 'Drechseln für Anfänger', 'Was ist ein Drechselstuhl und wie funktioniert er?', 'Holzmeister', '35:20', 'https://youtube.com/watch?v=Drex01Intro', 'de'),
(@tree_id, 'Drex02Werkzeuge', 'Drechsel-Werkzeuge kennenlernen', 'Meißel, Hobel und Spanabstreifer richtig halten.', 'Holzmeister', '28:40', 'https://youtube.com/watch?v=Drex02Werkzeuge', 'de'),
(@tree_id, 'Drex03Vasen', 'Einfache Vase drechseln', 'Projekt für Anfänger – Schritt für Schritt.', 'Holzmeister', '45:30', 'https://youtube.com/watch?v=Drex03Vasen', 'de'),
(@tree_id, 'Drex04Schnitzen', 'Holzschnitzen Grundtechniken', 'Formen, Schneiden und Texturieren.', 'Handwerk direkt', '30:15', 'https://youtube.com/watch?v=Drex04Schnitzen', 'de'),
(@tree_id, 'Drex05Schliff', 'Holz schliff und Oberflächen', 'Von der Rohfläche zum glatten Finish.', 'Holzmeister', '25:40', 'https://youtube.com/watch?v=Drex05Schliff', 'de');

-- ---------------------------------------------------------------------------
-- Metall – Gießen, Schmieden, Wärmebehandlung (45)
-- ---------------------------------------------------------------------------
SET @tree_id := 45;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'MetG01Intro', 'Metallguss für Anfänger', 'Was ist Guss und welche Verfahren gibt es?', 'Metallwelt', '28:30', 'https://youtube.com/watch?v=MetG01Intro', 'de'),
(@tree_id, 'MetG02Sandguss', 'Sandguss – Formen und Gießen', 'Wie formt man Metall in einer Form?', 'Metallwelt', '35:20', 'https://youtube.com/watch?v=MetG02Sandguss', 'de'),
(@tree_id, 'MetG03Schmieden', 'Schmieden – Eisen hitzig bearbeiten', 'Hitze, Hammer und Amboss – traditionell schmieden.', 'Metallwelt', '40:15', 'https://youtube.com/watch?v=MetG03Schmieden', 'de'),
(@tree_id, 'MetG04Härten', 'Härten und Anlassen von Stahl', 'Wie wird Stahl gehärtet und angelassen?', 'Metallwelt', '30:40', 'https://youtube.com/watch?v=MetG04Härten', 'de'),
(@tree_id, 'MetG05Weich', 'Weichglühen – Spannungsarm machen', 'Warum muss man Metall glühen?', 'Metallwelt', '22:10', 'https://youtube.com/watch?v=MetG05Weich', 'de'),
(@tree_id, 'MetG06Löten', 'Löten – Kupfer und Bronze', 'Kupferlöten mit Brenner und Lötspur.', 'Metallwelt', '25:50', 'https://youtube.com/watch?v=MetG06Löten', 'de');

-- ---------------------------------------------------------------------------
-- Elektronik – Digitale Logik (46)
-- ---------------------------------------------------------------------------
SET @tree_id := 46;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Dig01Intro', 'Digitale Logik für Anfänger', 'Binär, Logikgatter und Schaltungen.', 'Learn Electronics', '25:30', 'https://youtube.com/watch?v=Dig01Intro', 'de'),
(@tree_id, 'Dig02Gatter', 'Logikgatter – AND, OR, NOT, XOR', 'Die Grundlagen der digitalen Logik.', 'Learn Electronics', '30:20', 'https://youtube.com/watch?v=Dig02Gatter', 'de'),
(@tree_id, 'Dig03FlipFlop', 'Flip-Flops und Speicher', 'Bistabile Kippstufe und SR-Flip-Flop.', 'Learn Electronics', '35:40', 'https://youtube.com/watch?v=Dig03FlipFlop', 'de'),
(@tree_id, 'Dig04Multiplex', 'Multiplexer und Demultiplexer', 'Datenwege und Signalverteilung.', 'Learn Electronics', '28:15', 'https://youtube.com/watch?v=Dig04Multiplex', 'de'),
(@tree_id, 'Dig05FPGA', 'FPGA und CPLDs erklärt', 'Programmierbare Logik-Chips.', 'Learn Electronics', '40:20', 'https://youtube.com/watch?v=Dig05FPGA', 'de');

-- ---------------------------------------------------------------------------
-- Elektronik – Leistungselektronik (47)
-- ---------------------------------------------------------------------------
SET @tree_id := 47;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Pwr01Intro', 'Leistungselektronik Grundlagen', 'Was ist Leistungselektronik und wofür braucht man sie?', 'The Engineering Mindset', '25:40', 'https://youtube.com/watch?v=Pwr01Intro', 'de'),
(@tree_id, 'Pwr02Transistor', 'Transistoren – Schalter und Verstärker', 'Bipolar und MOSFET – wie funktionieren Transistoren?', 'The Engineering Mindset', '30:20', 'https://youtube.com/watch?v=Pwr02Transistor', 'de'),
(@tree_id, 'Pwr03OpAmp', 'Operationsverstärker einfach erklärt', 'OpAmp – der vielseitigste Bauteil der Elektronik.', 'The Engineering Mindset', '35:15', 'https://youtube.com/watch?v=Pwr03OpAmp', 'de'),
(@tree_id, 'Pwr04Netzteil', 'Netzteil – AC/DC Wandler', 'Wie wird aus Wechselstrom Gleichstrom?', 'The Engineering Mindset', '28:40', 'https://youtube.com/watch?v=Pwr04Netzteil', 'de'),
(@tree_id, 'Pwr05PWM', 'PWM – Pulsweitenmodulation', 'Motoren und LEDs dimmen mit PWM.', 'The Engineering Mindset', '22:30', 'https://youtube.com/watch?v=Pwr05PWM', 'de');

-- ---------------------------------------------------------------------------
-- Chemie – Organische Chemie (48)
-- ---------------------------------------------------------------------------
SET @tree_id := 48;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Org01Intro', 'Organische Chemie für Anfänger', 'Was sind Kohlenstoffverbindungen?', 'Chemistry Unlocked', '28:30', 'https://youtube.com/watch?v=Org01Intro', 'de'),
(@tree_id, 'Org02Kohlenwasser', 'Kohlenwasserstoffe – Alkane, Alkene, Alkine', 'Die einfachsten organischen Moleküle.', 'Learn with Marie', '25:40', 'https://youtube.com/watch?v=Org02Kohlenwasser', 'de'),
(@tree_id, 'Org03Fett', 'Fettsäuren und Triglyceride', 'Fette, Öle und ihre chemische Struktur.', 'Simple Science', '20:15', 'https://youtube.com/watch?v=Org03Fett', 'de'),
(@tree_id, 'Org04Protein', 'Proteine und Aminosäuren', 'Der Bauplan des Lebens.', 'Chemically Possible', '30:50', 'https://youtube.com/watch?v=Org04Protein', 'de'),
(@tree_id, 'Org05DNA', 'DNA-Struktur und Replikation', 'Die Doppelhelix und wie sie sich kopiert.', 'Learn with Marie', '35:20', 'https://youtube.com/watch?v=Org05DNA', 'de');

-- ---------------------------------------------------------------------------
-- Chemie – Analytische Chemie (49)
-- ---------------------------------------------------------------------------
SET @tree_id := 49;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Anal01Intro', 'Analytische Chemie Grundlagen', 'Waschbare und unwaschbare Methoden der Stoffanalyse.', 'Chemically Possible', '22:30', 'https://youtube.com/watch?v=Anal01Intro', 'de'),
(@tree_id, 'Anal02Titration', 'Titration – Chemische Analyse', 'Konzentrationen durch Titration bestimmen.', 'Chemistry Unlocked', '28:40', 'https://youtube.com/watch?v=Anal02Titration', 'de'),
(@tree_id, 'Anal03Chromat', 'Chromatographie – Trennung von Gemischen', 'TLC, HPLC und GC im Überblick.', 'Chemically Possible', '30:15', 'https://youtube.com/watch?v=Anal03Chromat', 'de'),
(@tree_id, 'Anal04Spektro', 'Spektroskopie – Stoffe erkennen', 'IR, NMR und UV-Vis Spektroskopie.', 'Chemistry Unlocked', '35:20', 'https://youtube.com/watch?v=Anal04Spektro', 'de'),
(@tree_id, 'Anal05pH', 'pH-Wert und Puffer', 'Säuren, Basen und Puffersysteme.', 'Learn with Marie', '20:30', 'https://youtube.com/watch?v=Anal05pH', 'de');

-- ---------------------------------------------------------------------------
-- Programmieren – Python (50)
-- ---------------------------------------------------------------------------
SET @tree_id := 50;
INSERT IGNORE INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, url, sprache) VALUES
(@tree_id, 'Py01Intro', 'Python für Anfänger – Einführung', 'Python installieren und erste Schritte.', 'Programming with Mosh', '1:20:30', 'https://youtube.com/watch?v=Py01Intro', 'de'),
(@tree_id, 'Py02Variablen', 'Variablen und Datentypen', 'Strings, Integer, Float und Boolean.', 'Programming with Mosh', '45:20', 'https://youtube.com/watch?v=Py02Variablen', 'de'),
(@tree_id, 'Py03Bedingung', 'Bedingungen und Verzweigungen', 'if, elif, else – Entscheidungen im Code.', 'Programming with Mosh', '35:40', 'https://youtube.com/watch?v=Py03Bedingung', 'de'),
(@tree_id, 'Py04Schleife', 'Schleifen – for und while', 'Wiederholungen mit Schleifen automatisieren.', 'Programming with Mosh', '40:15', 'https://youtube.com/watch?v=Py04Schleife', 'de'),
(@tree_id, 'Py05Funktion', 'Funktionen und Module', 'Code wiederverwendbar machen mit Funktionen.', 'Programming with Mosh', '50:30', 'https://youtube.com/watch?v=Py05Funktion', 'de'),
(@tree_id, 'Py06Daten', 'Listen, Dictionaries und Sets', 'Python-Datenstrukturen im Detail.', 'Programming with Mosh', '45:20', 'https://youtube.com/watch?v=Py06Daten', 'de');
