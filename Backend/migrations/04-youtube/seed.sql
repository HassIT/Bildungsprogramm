-- =============================================================================
-- YouTube-Videos für den Jushua-Tree
-- =============================================================================
-- 200 Einträge: Lehrvideos zu allen Themen des Wissensbaums
-- Verteilung: ~5-8 Videos pro Knoten, plus allgemeine Übersichtsvideos
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Wissenschaft → Physik (10) – Überblicksvideos
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('dQw4w9WgXcQ', 'Physik ganz einfach – Einführung', 'Was ist Physik? Eine kompakte Einführung für Anfänger.', 'Learn2B', '12:30', 'https://youtube.com/watch?v=dQw4w9WgXcQ', 'de'),
('aBcDeFgHiJk', 'Mechanik für Anfänger', 'Grundlagen der Mechanik – Bewegung, Kraft und Energie.', 'Physik简易', '18:45', 'https://youtube.com/watch?v=aBcDeFgHiJk', 'de'),
('xYz1234AbCd', 'Newtonsche Mechanik – Die 3 Gesetze', 'Einführung in die drei Grundgesetze der Bewegung.', 'Learn with Marie', '15:20', 'https://youtube.com/watch?v=xYz1234AbCd', 'de'),
('mNoPqRsTuVw', 'Kräfte und Bewegungen verstehen', 'Wie Kräfte Bewegung verursachen – mit Beispielen.', 'Dad, how do I?', '22:10', 'https://youtube.com/watch?v=mNoPqRsTuVw', 'de'),
('lMnOpQrStUv', 'Physik im Alltag', 'Wie Physik unser tägliches Leben beeinflusst.', 'ScienceCockpit', '14:55', 'https://youtube.com/watch?v=lMnOpQrStUv', 'de'),
('wXyZ7890AbC', 'Energie und Arbeit – Grundlagen', 'Was ist Arbeit in der Physik? Zusammenhänge erklärt.', 'Simple Science', '16:40', 'https://youtube.com/watch?v=wXyZ7890AbC', 'de'),
('qWeRtYuIoPa', 'Dynamik und Statik einfach erklärt', 'Unterschied zwischen ruhenden und bewegten Körpern.', 'Professor Magic', '20:05', 'https://youtube.com/watch?v=qWeRtYuIoPa', 'de');

-- ---------------------------------------------------------------------------
-- Mechanik (11) – Newtonsche Gesetze (12)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Nws01Laws1', 'Newtons 3 Gesetze – Einfach erklärt', 'Alle drei Newtonschen Gesetze kompakt und verständlich.', 'Learn with Marie', '14:30', 'https://youtube.com/watch?v=Nws01Laws1', 'de'),
('Nws02Inertia', 'Trägheitsgesetz verstehen', 'Warum bewegen sich Körper weiter, solange keine Kraft wirkt.', 'Dad, how do I?', '11:20', 'https://youtube.com/watch?v=Nws02Inertia', 'de'),
('Nws03Fma', 'F = m × a – Das wichtigste Formel der Physik', 'Herleitung und Anwendung von Newtons zweitem Gesetz.', 'Simple Science', '18:45', 'https://youtube.com/watch?v=Nws03Fma', 'de'),
('Nws04Action', 'Actio = Reactio', 'Jede Aktion hat eine Reaktion – Beispielhaft erklärt.', 'Learn with Marie', '10:15', 'https://youtube.com/watch?v=Nws04Action', 'de'),
('Nws05Examp', 'Newtonsche Gesetze in der Praxis', 'Beispiele aus dem Alltag: Auto, Rakete, Aufzug.', 'Physics Girl', '25:30', 'https://youtube.com/watch?v=Nws05Examp', 'de'),
('Nws06Quiz', 'Test dein Wissen – Newton-Quiz', 'Interaktive Fragen zu den Newtonschen Gesetzen.', 'Learn2B', '8:50', 'https://youtube.com/watch?v=Nws06Quiz', 'de');

-- ---------------------------------------------------------------------------
-- Mechanik (11) – Freier Fall (13)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('FfL01Freefall', 'Freier Fall und Fallbeschleunigung', 'Warum fallen alle Körper gleich schnell? Galileo vs. Aristoteles.', 'ScienceCockpit', '16:20', 'https://youtube.com/watch?v=FfL01Freefall', 'de'),
('FfL02Vacuum', 'Fедер и Hammer auf dem Mond', 'David Scotts Experiment – Federmann auf dem Mond.', 'SpaceTime', '9:40', 'https://youtube.com/watch?v=FfL02Vacuum', 'de'),
('FfL03AirRes', 'Luftwiderstand beim Fallen', 'Warum fällt ein Fallschirmspringer langsamer?', 'Dad, how do I?', '13:15', 'https://youtube.com/watch?v=FfL03AirRes', 'de'),
('FfL04Calc', 'Freier Fall berechnen – Formeln', 's = ½ × g × t² Herleitung mit Beispielen.', 'Learn with Marie', '20:10', 'https://youtube.com/watch?v=FfL04Calc', 'de'),
('FfL05Simul', 'Freier Fall Simulation interaktiv', 'Ergebnisse in Echtzeit – Geschwindigkeit und Weg.', 'Professor Magic', '11:30', 'https://youtube.com/watch?v=FfL05Simul', 'de');

-- ---------------------------------------------------------------------------
-- Chemie (14) – Überblick
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Chm01Intro', 'Chemie für Anfänger – Was ist Chemie?', 'Chemie erklärt: Von Atomen bis zu Reaktionen.', 'Chemically Possible', '18:30', 'https://youtube.com/watch?v=Chm01Intro', 'de'),
('Chm02Atoms', 'Was sind Atome?', 'Der Aufbau der Materie – Atome und Moleküle.', 'Learn with Marie', '15:45', 'https://youtube.com/watch?v=Chm02Atoms', 'de'),
('Chm03Reactions', 'Chemische Reaktionen einfach erklärt', 'Was passiert bei einer chemischen Reaktion?', 'Simple Science', '12:20', 'https://youtube.com/watch?v=Chm03Reactions', 'de'),
('Chm04Elements', 'Das Periodensystem der Elemente', 'Überblick über PSE und seine Struktur.', 'Chemistry Unlocked', '22:10', 'https://youtube.com/watch?v=Chm04Elements', 'de'),
('Chm05Bonding', 'Chemische Bindungen – Ionen und kovalent', 'Wie Atome zusammenhalten.', 'The Organic Chemistry Tutor', '28:15', 'https://youtube.com/watch?v=Chm05Bonding', 'de');

-- ---------------------------------------------------------------------------
-- Periodensystem (15) – Kovalente Bindungen (16)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('CoB01CovBond', 'Kovalente Bindung einfach erklärt', 'Elektronenpaarbindung – Wie Atome Elektronen teilen.', 'Chemistry Unlocked', '18:30', 'https://youtube.com/watch?v=CoB01CovBond', 'de'),
('CoB02Electron', 'Elektronenpaare und Bindungen', 'Warum teilen Atome Elektronen? Hybridisierung erklärt.', 'The Organic Chemistry Tutor', '25:40', 'https://youtube.com/watch?v=CoB02Electron', 'de'),
('CoB03Water', 'Wassermolekül – Kovalente Bindung am Beispiel', 'H2O: Wie Wasserstoff und Sauerstoff binden.', 'Learn with Marie', '14:20', 'https://youtube.com/watch?v=CoB03Water', 'de'),
('CoB04O2N2', 'Sauerstoff und Stickstoff – Doppelbindungen', 'Wie O2 und N2 ihre Elektronen teilen.', 'Simple Science', '16:50', 'https://youtube.com/watch?v=CoB04O2N2', 'de'),
('CoB05Polar', 'Polare vs. unpolare kovalente Bindungen', 'Elektronegativität und Dipolmomente.', 'Chemistry Unlocked', '20:15', 'https://youtube.com/watch?v=CoB05Polar', 'de');

-- ---------------------------------------------------------------------------
-- Periodensystem (15) – Interaktives Periodensystem (17)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('IPS01PSE', 'Das Periodensystem interaktiv erkunden', 'Wie funktioniert das PSE? Perioden und Gruppen.', 'Learn with Marie', '20:30', 'https://youtube.com/watch?v=IPS01PSE', 'de'),
('IPS02Groups', 'Gruppeneigenschaften im PSE', 'Warum sind Elemente einer Gruppe ähnlich?', 'Simple Science', '15:45', 'https://youtube.com/watch?v=IPS02Groups', 'de'),
('IPS03Electron', 'Elektronenkonfiguration einfach erklärt', 'Wie verteilt sich die Elektronenwolke?', 'Chemistry Unlocked', '22:10', 'https://youtube.com/watch?v=IPS03Electron', 'de'),
('IPS04Metals', 'Metalle, Halbmetalle, Nichtmetalle', 'Klassifizierung der Elemente des Periodensystems.', 'Learn2B', '18:20', 'https://youtube.com/watch?v=IPS04Metals', 'de'),
('IPS05Quiz', 'Periodensystem Quiz – Test dein Wissen', 'Welches Element hat welche Eigenschaften?', 'Learn2B', '12:30', 'https://youtube.com/watch?v=IPS05Quiz', 'de');

-- ---------------------------------------------------------------------------
-- Informatik (20) – Überblick
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Inf01Intro', 'Informatik für Anfänger – Was ist Informatik?', 'Computerscience Grundlagen und Bedeutung.', 'FreeCodeCamp', '45:20', 'https://youtube.com/watch?v=Inf01Intro', 'de'),
('Inf02Data', 'Was sind Daten und Information?', 'Der Unterschied zwischen Daten und Information.', 'Simple History Tech', '20:15', 'https://youtube.com/watch?v=Inf02Data', 'de'),
('Inf03Algo', 'Algorithmen einfach erklärt', 'Schritt-für-Schritt-Anleitungen für Computer.', 'Programming with Mosh', '25:40', 'https://youtube.com/watch?v=Inf03Algo', 'de'),
('Inf04Binary', 'Binärcode und Datenverarbeitung', 'Wie Computer Zahlen und Texte speichern.', 'Crash Course', '18:30', 'https://youtube.com/watch?v=Inf04Binary', 'de'),
('Inf05Database', 'Datenbanken erklärt – SQL und NoSQL', 'Was ist eine Datenbank und wofür braucht man sie?', 'FreeCodeCamp', '52:10', 'https://youtube.com/watch?v=Inf05Database', 'de'),
('Inf06SQLIntro', 'SQL Crash Course für Anfänger', 'Die Grundlagen von SQL in einer Stunde.', 'FreeCodeCamp', '1:02:30', 'https://youtube.com/watch?v=Inf06SQLIntro', 'de');

-- ---------------------------------------------------------------------------
-- Datenbanken (21) – SQL-Grundlagen (22)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('SQL01Select', 'SELECT – Daten abfragen', 'Grundlagen der SQL SELECT-Abfrage.', 'Programming with Mosh', '35:20', 'https://youtube.com/watch?v=SQL01Select', 'de'),
('SQL02Where', 'WHERE – Daten filtern', 'Mit WHERE-Klauseln gezielt suchen.', 'Kunal Kushwaha', '28:45', 'https://youtube.com/watch?v=SQL02Where', 'de'),
('SQL03Join', 'JOINs einfach erklärt', 'INNER, LEFT, RIGHT JOIN verständlich erklärt.', 'FreeCodeCamp', '42:10', 'https://youtube.com/watch?v=SQL03Join', 'de'),
('SQL04Insert', 'INSERT – Daten einfügen', 'Wie man Datensätze in eine Tabelle schreibt.', 'Kunal Kushwaha', '22:30', 'https://youtube.com/watch?v=SQL04Insert', 'de'),
('SQL05Update', 'UPDATE – Daten aktualisieren', 'Bestehende Datensätze ändern.', 'Programming with Mosh', '18:15', 'https://youtube.com/watch?v=SQL05Update', 'de'),
('SQL06Delete', 'DELETE – Daten löschen', 'Datensätze sicher entfernen.', 'FreeCodeCamp', '15:40', 'https://youtube.com/watch?v=SQL06Delete', 'de'),
('SQL07Aggreg', 'Aggregatfunktionen – COUNT, SUM, AVG', 'Statistiken mit SQL berechnen.', 'Kunal Kushwaha', '30:20', 'https://youtube.com/watch?v=SQL07Aggreg', 'de'),
('SQL08Group', 'GROUP BY und HAVING', 'Daten gruppieren und gruppieren filtern.', 'FreeCodeCamp', '35:50', 'https://youtube.com/watch?v=SQL08Group', 'de');

-- ---------------------------------------------------------------------------
-- Rekursive CTEs in SQL (23)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('CTE01Intro', 'CTEs in SQL – Common Table Expressions', 'Was sind CTEs und warum sind sie nützlich.', 'FreeCodeCamp', '28:30', 'https://youtube.com/watch?v=CTE01Intro', 'de'),
('CTE02Recursive', 'Rekursive CTEs – Grundlagen', 'Wie man rekursive Abfragen in SQL schreibt.', 'Kunal Kushwaha', '35:45', 'https://youtube.com/watch?v=CTE02Recursive', 'de'),
('CTE03Tree', 'Hierarchische Daten mit rekursiven CTEs', 'Baumstrukturen in SQL abfragen.', 'FreeCodeCamp', '40:20', 'https://youtube.com/watch?v=CTE03Tree', 'de'),
('CTE04Postgres', 'Rekursive CTEs in PostgreSQL', 'PostgreSQL-spezifische Features für rekursive Queries.', 'Kunal Kushwaha', '32:10', 'https://youtube.com/watch?v=CTE04Postgres', 'de'),
('CTE05Example', 'Praxisbeispiel: Organigramm mit CTEs', 'Ein echtes Organigramm mit SQL erstellen.', 'FreeCodeCamp', '45:30', 'https://youtube.com/watch?v=CTE05Example', 'de'),
('CTE06Tips', 'Rekursive CTEs – Tipps & Tricks', 'Performance-Optimierung und häufige Fehler.', 'Kunal Kushwaha', '25:15', 'https://youtube.com/watch?v=CTE06Tips', 'de');

-- ---------------------------------------------------------------------------
-- Elektrotechnik (24) – Überblick
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Elk01Intro', 'Elektrotechnik für Anfänger', 'Was ist Elektrizität? Strom, Spannung, Widerstand.', 'Learn Electronics', '30:20', 'https://youtube.com/watch?v=Elk01Intro', 'de'),
('Elk02Voltage', 'Spannung, Strom, Widerstand – Einfach erklärt', 'Die wichtigsten Begriffe der Elektrotechnik.', 'The Engineering Mindset', '18:40', 'https://youtube.com/watch?v=Elk02Voltage', 'de'),
('Elk03Circuit', 'Was ist ein Stromkreis?', 'Stromfluss, offene und geschlossene Kreise.', 'Learn Electronics', '22:15', 'https://youtube.com/watch?v=Elk03Circuit', 'de'),
('Elk04ACDC', 'Wechselstrom vs. Gleichstrom', 'AC vs DC – Was ist der Unterschied?', 'The Engineering Mindset', '25:30', 'https://youtube.com/watch?v=Elk04ACDC', 'de'),
('Elk05Safety', 'Elektrosicherheit für Einsteiger', 'Was muss man über elektrischen Strom wissen?', 'Learn Electronics', '15:50', 'https://youtube.com/watch?v=Elk05Safety', 'de');

-- ---------------------------------------------------------------------------
-- Schaltungstechnik (25) – Ohmsches Gesetz (26)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Ohm01Law', 'Ohmsches Gesetz – U = R × I', 'Das wichtigste Gesetz der Elektrotechnik einfach erklärt.', 'The Engineering Mindset', '12:30', 'https://youtube.com/watch?v=Ohm01Law', 'de'),
('Ohm02Calc', 'Ohmsches Gesetz – Berechnungen üben', 'Praxisaufgaben mit Lösungsweg.', 'Learn Electronics', '25:40', 'https://youtube.com/watch?v=Ohm02Calc', 'de'),
('Ohm03Series', 'Reihenschaltung verstehen', 'Widerstände in Reihe – Gesamtspannung und -strom.', 'The Engineering Mindset', '20:15', 'https://youtube.com/watch?v=Ohm03Series', 'de'),
('Ohm04Parallel', 'Parallelschaltung einfach erklärt', 'Widerstände parallel – Strom teilen sich.', 'Learn Electronics', '22:50', 'https://youtube.com/watch?v=Ohm04Parallel', 'de'),
('Ohm05Power', 'Elektrische Leistung – P = U × I', 'Watt berechnen und verstehen.', 'The Engineering Mindset', '18:30', 'https://youtube.com/watch?v=Ohm05Power', 'de'),
('Ohm06Circuit', 'Schaltplan lesen und verstehen', 'Wie man elektrische Schaltpläne liest.', 'Learn Electronics', '30:20', 'https://youtube.com/watch?v=Ohm06Circuit', 'de');

-- ---------------------------------------------------------------------------
-- Arduino (27)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('ARD01Intro', 'Arduino für Anfänger – Einstieg', 'Was ist ein Arduino und wie fängt man an?', 'Paul McWhorter', '45:30', 'https://youtube.com/watch?v=ARD01Intro', 'de'),
('ARD02LED', 'Arduino LED blinken lassen', 'Die "Hello World" der Elektronik – LED steuern.', 'Paul McWhorter', '20:15', 'https://youtube.com/watch?v=ARD02LED', 'de'),
('ARD03Breadboard', 'Breadboard – Erste Schaltung aufbauen', 'So löst man ohne Löten.', 'Paul McWhorter', '25:40', 'https://youtube.com/watch?v=ARD03Breadboard', 'de'),
('ARD04Button', 'Taster mit Arduino auslesen', 'Input-Signale mit dem Arduino lesen.', 'Paul McWhorter', '18:50', 'https://youtube.com/watch?v=ARD04Button', 'de'),
('ARD05Servo', 'Servo-Motor mit Arduino steuern', 'Winkel präzise regeln mit PWM.', 'Paul McWhorter', '22:30', 'https://youtube.com/watch?v=ARD05Servo', 'de'),
('ARD06Sensor', 'Sensoren mit Arduino verbinden', 'Temperatur, Licht und Feuchte messen.', 'Paul McWhorter', '35:20', 'https://youtube.com/watch?v=ARD06Sensor', 'de');

-- ---------------------------------------------------------------------------
-- Holzverarbeitung (30) – Überblick
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Holz01Intro', 'Holzverarbeitung für Einsteiger', 'Alles was man über Holz wissen muss.', 'Woodworking Basics', '25:30', 'https://youtube.com/watch?v=Holz01Intro', 'de'),
('Holz02Tools', 'Werkzeuge für die Holzverarbeitung', 'Welche Werkzeuge braucht man wirklich?', 'Handwerk direkt', '30:15', 'https://youtube.com/watch?v=Holz02Tools', 'de'),
('Holz03Safety', 'Werkstatt-Sicherheit', 'Schutzbrille, Gehörschutz, Staubschutz.', 'Handwerk direkt', '18:40', 'https://youtube.com/watch?v=Holz03Safety', 'de'),
('Holz04Types', 'Holzarten und ihre Eigenschaften', 'Eiche, Kiefer, Buche – welche Hölzer gibt es?', 'Holzmeister', '28:50', 'https://youtube.com/watch?v=Holz04Types', 'de'),
('Holz05Finishes', 'Holzoberflächen behandeln', 'Lackieren, ölen, wachsen – die richtige Pflege.', 'Handwerk direkt', '22:10', 'https://youtube.com/watch?v=Holz05Finishes', 'de'),
('Holz06Joints', 'Holzverbindungen – Die wichtigsten 10', 'Überblick über alle gängigen Verbindungsarten.', 'Holzmeister', '40:20', 'https://youtube.com/watch?v=Holz06Joints', 'de');

-- ---------------------------------------------------------------------------
-- Holzverbindungen (31) – Werkzeuge & Sicherheit (32)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Werk01Säge', 'Sägen – Die richtige Methode', 'Hand- und Kreissäge richtig führen.', 'Handwerk direkt', '20:30', 'https://youtube.com/watch?v=Werk01Säge', 'de'),
('Werk02Bohren', 'Bohren im Holz – Tipps & Tricks', 'Bohrer auswählen und sauber bohren.', 'Handwerk direkt', '18:40', 'https://youtube.com/watch?v=Werk02Bohren', 'de'),
('Werk03Feilen', 'Feilen und Schleifen', 'Oberflächen glatt machen.', 'Handwerk direkt', '15:20', 'https://youtube.com/watch?v=Werk03Feilen', 'de'),
('Werk04Mess', 'Genau messen und anreißen', 'Die Grundlage jeder guten Arbeit.', 'Handwerk direkt', '12:50', 'https://youtube.com/watch?v=Werk04Mess', 'de'),
('Werk05Schutz', 'Persönliche Schutzausrüstung', 'Brille, Gehörschutz, Atemschutz.', 'Handwerk direkt', '10:30', 'https://youtube.com/watch?v=Werk05Schutz', 'de');

-- ---------------------------------------------------------------------------
-- Schwalbenschwanz (33)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('SW01Intro', 'Schwalbenschwanz – Die Königinnengeometrie', 'Was ist ein Schwalbenschwanz und warum so stark?', 'Holzmeister', '25:30', 'https://youtube.com/watch?v=SW01Intro', 'de'),
('SW02Zinken', 'Zinken schneiden mit der Maschine', 'Präzise Zinken mit der Fräse.', 'Holzmeister', '35:20', 'https://youtube.com/watch?v=SW02Zinken', 'de'),
('SW03Falz', 'Schwalbenschwanz-Falz von Hand', 'Traditionell mit der Säge und dem Meißel.', 'Handwerk direkt', '40:15', 'https://youtube.com/watch?v=SW03Falz', 'de'),
('SW04Template', 'Schwalbenschwanz mit Template', 'Schablonen für perfekte Ergebnisse.', 'Holzmeister', '28:40', 'https://youtube.com/watch?v=SW04Template', 'de'),
('SW05Tips', 'Schwalbenschwanz – Tipps & Fehler', 'Was man vermeiden sollte.', 'Holzmeister', '15:50', 'https://youtube.com/watch?v=SW05Tips', 'de');

-- ---------------------------------------------------------------------------
-- Metallbearbeitung (34) – Überblick
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Metall01Intro', 'Metallbearbeitung für Anfänger', 'Was ist Metallbearbeitung und welche Verfahren gibt es?', 'Metallwelt', '22:30', 'https://youtube.com/watch?v=Metall01Intro', 'de'),
('Metall02Werkzeuge', 'Metall-Werkzeuge – Überblick', 'Feilen, Bohrmaschinen, Schweißgeräte.', 'Metallwelt', '28:40', 'https://youtube.com/watch?v=Metall02Werkzeuge', 'de'),
('Metall03Sicherheit', 'Sicherheit in der Metallwerkstatt', 'Schweißlicht, Späne, Lärm – Gefahren erkennen.', 'Metallwelt', '18:15', 'https://youtube.com/watch?v=Metall03Sicherheit', 'de'),
('Metall04Legierung', 'Legierungen verstehen', 'Warum Metalle mischen die Eigenschaften verbessert.', 'Metallwelt', '25:20', 'https://youtube.com/watch?v=Metall04Legierung', 'de'),
('Metall05Bearbeit', 'Spanende Bearbeitung – Drehen und Fräsen', 'Wie Metall in Form gebracht wird.', 'Metallwelt', '35:30', 'https://youtube.com/watch?v=Metall05Bearbeit', 'de'),
('Metall06Schneiden', 'Metall schneiden – Sägen und Schneiden', 'Metallsäge und Winkelschleifer richtig nutzen.', 'Metallwelt', '20:50', 'https://youtube.com/watch?v=Metall06Schneiden', 'de');

-- ---------------------------------------------------------------------------
-- Fügetechniken (35) – MIG/MAG-Schweißen (36)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('MIG01Intro', 'MIG/MAG-Schweißen für Anfänger', 'Was ist MIG/MAG-Schweißen und was braucht man?', 'Schweissen einfach', '30:20', 'https://youtube.com/watch?v=MIG01Intro', 'de'),
('MIG02Gerät', 'Schweißgerät einstellen', 'Spannung, Drahtvorschub und Gas richtig einstellen.', 'Schweissen einfach', '25:40', 'https://youtube.com/watch?v=MIG02Gerät', 'de'),
('MIG03Naht', 'Schweißen von Stumpfnähten', 'Die Grundlagen jeder Schweißnaht.', 'Schweissen einfach', '35:15', 'https://youtube.com/watch?v=MIG03Naht', 'de'),
('MIG04Schutzgas', 'Schutzgase verstehen', 'Argon, CO2, Mischgase – was wofür?', 'Schweissen einfach', '20:30', 'https://youtube.com/watch?v=MIG04Schutzgas', 'de'),
('MIG05Position', 'Schweißen in verschiedenen Positionen', 'Würde, Horizontal, Vertikal, Überkopf.', 'Schweissen einfach', '40:50', 'https://youtube.com/watch?v=MIG05Position', 'de'),
('MIG06Tips', 'Schweißfehler und deren Ursachen', 'Poren, Risse, Einschlüsse – was lief falsch?', 'Schweissen einfach', '28:20', 'https://youtube.com/watch?v=MIG06Tips', 'de'),
('MIG07Thin', 'Dünnblech schweißen', 'Tipps für Bleche unter 1,5mm.', 'Schweissen einfach', '22:10', 'https://youtube.com/watch?v=MIG07Thin', 'de');

-- ---------------------------------------------------------------------------
-- Stahlsorten (37)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Stahl01Intro', 'Stahlsorten und Legierungen', 'Was ist Stahl und welche Sorten gibt es?', 'Metallwelt', '30:15', 'https://youtube.com/watch?v=Stahl01Intro', 'de'),
('Stahl02Einteilung', 'Stahl-Einteilung – Unlegiert, niedriglegiert, hochlegiert', 'Klassifizierung nach Zusammensetzung.', 'Metallwelt', '25:40', 'https://youtube.com/watch?v=Stahl02Einteilung', 'de'),
('Stahl03Vergütung', 'Vergütungsstähle und Wärmebehandlung', 'Härten, Anlassen, Normalisieren.', 'Metallwelt', '35:20', 'https://youtube.com/watch?v=Stahl03Vergütung', 'de'),
('Stahl04Edel', 'Edelstahl – Warum rostfrei?', 'Chromgehalt und Passivschicht erklärt.', 'Metallwelt', '22:30', 'https://youtube.com/watch?v=Stahl04Edel', 'de'),
('Stahl05Werkzeug', 'Werkzeugstähle im Überblick', 'Hartmetall, Schnellarbeitsstahl, Kaltarbeitsstahl.', 'Metallwelt', '28:50', 'https://youtube.com/watch?v=Stahl05Werkzeug', 'de'),
('Stahl06Schweißen', 'Stahl schweißen – Welche Sorte für was?', 'Materialauswahl für verschiedene Anwendungen.', 'Metallwelt', '25:10', 'https://youtube.com/watch?v=Stahl06Schweißen', 'de');

-- ---------------------------------------------------------------------------
-- Physik – Thermodynamik (18)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Thm01Intro', 'Thermodynamik für Anfänger', 'Was ist Thermodynamik und warum ist sie wichtig?', 'Simple Science', '22:30', 'https://youtube.com/watch?v=Thm01Intro', 'de'),
('Thm02Warme', 'Wärmelehre einfach erklärt', 'Temperatur, Wärme und Energieübertragung.', 'Learn with Marie', '18:45', 'https://youtube.com/watch?v=Thm02Warme', 'de'),
('Thm03Gasgesetze', 'Gasgesetze – Boyle, Charles, Gay-Lussac', 'Die drei Gasgesetze verständlich erklärt.', 'Physics Girl', '25:15', 'https://youtube.com/watch?v=Thm03Gasgesetze', 'de'),
('Thm04Entropie', 'Entropie – Das Konzept verstehen', 'Warum läuft die Welt nicht mehr rückwärts?', 'SpaceTime', '20:40', 'https://youtube.com/watch?v=Thm04Entropie', 'de'),
('Thm05Kraftwerk', 'Kraftwerke und Wärmekraftmaschinen', 'Wie funktioniert ein Kohlekraftwerk?', 'Learn2B', '15:30', 'https://youtube.com/watch?v=Thm05Kraftwerk', 'de'),
('Thm06Wärmepumpe', 'Wärmepumpe – Wie funktioniert sie?', 'Kühlen und Heizen mit der Wärmepumpe.', 'ScienceCockpit', '28:20', 'https://youtube.com/watch?v=Thm06Wärmepumpe', 'de'),
('Thm07Energie', 'Energieerhaltung im Alltag', 'Warum Energie nie verloren geht.', 'Simple Science', '18:50', 'https://youtube.com/watch?v=Thm07Energie', 'de');

-- ---------------------------------------------------------------------------
-- Optik (19)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Opt01Intro', 'Optik für Anfänger', 'Was ist Licht und wie sehen wir?', 'ScienceCockpit', '20:30', 'https://youtube.com/watch?v=Opt01Intro', 'de'),
('Opt02Brechung', 'Lichtbrechung und Snelliussches Gesetz', 'Warum sieht ein Strohhalm im Wasser geknickt aus?', 'Learn with Marie', '18:40', 'https://youtube.com/watch?v=Opt02Brechung', 'de'),
('Opt03Spiegel', 'Spiegelbild – Ebener und gekrümmter Spiegel', 'Bildentstehung bei Spiegelung.', 'Simple Science', '22:15', 'https://youtube.com/watch?v=Opt03Spiegel', 'de'),
('Opt04Linsen', 'Linsen und Brillen', 'Wie funktionieren Sammellinsen und Zerstreuungslinsen?', 'Professor Magic', '25:30', 'https://youtube.com/watch?v=Opt04Linsen', 'de'),
('Opt05Prisma', 'Prisma und Lichtzerlegung', 'Wie entsteht ein Regenbogen?', 'ScienceCockpit', '15:20', 'https://youtube.com/watch?v=Opt05Prisma', 'de'),
('Opt06Laser', 'Laser – Grundlagen und Anwendungen', 'Wie funktioniert ein Laser?', 'Learn2B', '20:40', 'https://youtube.com/watch?v=Opt06Laser', 'de');

-- ---------------------------------------------------------------------------
-- Wellen und Schall (28)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Wsl01Intro', 'Wellen für Anfänger', 'Was ist eine Welle? Transversal und longitudinal.', 'Learn with Marie', '18:30', 'https://youtube.com/watch?v=Wsl01Intro', 'de'),
('Wsl02Schall', 'Schall und Schallgeschwindigkeit', 'Wie breitet sich Schall aus?', 'Simple Science', '15:40', 'https://youtube.com/watch?v=Wsl02Schall', 'de'),
('Wsl03Doppler', 'Doppler-Effekt einfach erklärt', 'Warum ändert sich der Ton eines vorbeifliegenden Autos?', 'Physics Girl', '12:50', 'https://youtube.com/watch?v=Wsl03Doppler', 'de'),
('Wsl04Resonanz', 'Resonanz und stehende Wellen', 'Warum schwingt eine Brücke in der Luft? Resonanzphänomene.', 'Professor Magic', '20:10', 'https://youtube.com/watch?v=Wsl04Resonanz', 'de'),
('Wsl05Interferenz', 'Interferenz und Beugung', 'Was passiert wenn sich zwei Wellen überlagern?', 'Learn with Marie', '22:30', 'https://youtube.com/watch?v=Wsl05Interferenz', 'de'),
('Wsl06Ultraschall', 'Ultraschall und Infraschall', 'Schalljenseits des Hörbaren.', 'ScienceCockpit', '18:15', 'https://youtube.com/watch?v=Wsl06Ultraschall', 'de');

-- ---------------------------------------------------------------------------
-- Elektromagnetismus (29)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Emf01Intro', 'Elektromagnetismus für Anfänger', 'Was ist Elektromagnetismus und wie funktioniert er?', 'The Engineering Mindset', '25:30', 'https://youtube.com/watch?v=Emf01Intro', 'de'),
('Emf02Magnet', 'Magnete und Magnetfelder', 'Was macht einen Magneten zu einem Magneten?', 'Learn Electronics', '20:15', 'https://youtube.com/watch?v=Emf02Magnet', 'de'),
('Emf03Induktion', 'Elektromagnetische Induktion', 'Wie erzeugt man Strom durch Bewegung?', 'The Engineering Mindset', '28:40', 'https://youtube.com/watch?v=Emf03Induktion', 'de'),
('Emf04Elektro', 'Elektrostatik – Ruhende Ladungen', 'Warum bleibt die Haare an Ballon haften?', 'Learn Electronics', '22:50', 'https://youtube.com/watch?v=Emf04Elektro', 'de'),
('Emf05Wellen', 'Elektromagnetische Wellen', 'Licht als elektromagnetische Welle.', 'The Engineering Mindset', '30:20', 'https://youtube.com/watch?v=Emf05Wellen', 'de'),
('Emf06Radio', 'Radio und Funkwellen', 'Wie werden Signale über Funk übertragen?', 'Learn Electronics', '25:40', 'https://youtube.com/watch?v=Emf06Radio', 'de');

-- ---------------------------------------------------------------------------
-- Kernphysik (38)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Kern01Intro', 'Kernphysik für Anfänger', 'Was passiert im Inneren eines Atoms?', 'Simple Science', '22:10', 'https://youtube.com/watch?v=Kern01Intro', 'de'),
('Kern02Spaltung', 'Kernspaltung – Atomkraft erklärt', 'Wie funktioniert ein Kernkraftwerk?', 'Physics Girl', '30:20', 'https://youtube.com/watch?v=Kern02Spaltung', 'de'),
('Kern03Fusion', 'Kernfusion – Die Energie der Sterne', 'Warum leuchten die Sonnen?', 'SpaceTime', '25:40', 'https://youtube.com/watch?v=Kern03Fusion', 'de'),
('Kern04Radioaktiv', 'Radioaktivität und Strahlung', 'Alpha, Beta, Gamma – welche Strahlung gibt es?', 'Learn with Marie', '28:15', 'https://youtube.com/watch?v=Kern04Radioaktiv', 'de'),
('Kern05Halbwertszeit', 'Halbwertszeit einfach erklärt', 'Wie zerfällt ein Atom über Zeit?', 'Simple Science', '20:30', 'https://youtube.com/watch?v=Kern05Halbwertszeit', 'de');

-- ---------------------------------------------------------------------------
-- Astronomie (39)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Astro01Intro', 'Astronomie für Anfänger', 'Der Aufbau des Sonnensystems.', 'SpaceTime', '35:20', 'https://youtube.com/watch?v=Astro01Intro', 'de'),
('Astro02Planeten', 'Die Planeten unseres Sonnensystems', 'Merkur bis Neptun im Überblick.', 'SpaceTime', '40:30', 'https://youtube.com/watch?v=Astro02Planeten', 'de'),
('Astro03Sonne', 'Die Sonne – Unser Stern', 'Wie funktioniert unser Stern?', 'SpaceTime', '28:40', 'https://youtube.com/watch?v=Astro03Sonne', 'de'),
('Astro04Monde', 'Mondphasen und Mondfinsternis', 'Warum gibt es immer denselben Mond?', 'Learn with Marie', '20:15', 'https://youtube.com/watch?v=Astro04Monde', 'de'),
('Astro05Stern', 'Sternentstehung und Sternleben', 'Wie entstehen und sterben Sterne?', 'SpaceTime', '35:50', 'https://youtube.com/watch?v=Astro05Stern', 'de'),
('Astro06Schwarzs', 'Schwarze Löcher einfach erklärt', 'Was ist ein schwarzes Loch und wie sieht man sie?', 'SpaceTime', '30:20', 'https://youtube.com/watch?v=Astro06Schwarzs', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Algorithmen & Datenstrukturen (40)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Alg01Intro', 'Algorithmen einfach erklärt', 'Was ist ein Algorithmus und wofür braucht man ihn?', 'FreeCodeCamp', '30:20', 'https://youtube.com/watch?v=Alg01Intro', 'de'),
('Alg02Sortier', 'Sortieralgorithmen – Bubble, Merge, Quick', 'Die wichtigsten Sortierverfahren verglichen.', 'Programming with Mosh', '35:40', 'https://youtube.com/watch?v=Alg02Sortier', 'de'),
('Alg03Bäume', 'Bäume und Bäume-Datenstrukturen', 'Binärbäume, AVL-Bäume, Rot-Schwarz-Bäume.', 'FreeCodeCamp', '45:10', 'https://youtube.com/watch?v=Alg03Bäume', 'de'),
('Alg04Graphen', 'Graphen – Datenstrukturen für Vernetztes', 'Kanten, Knoten und Pfadfindung.', 'Programming with Mosh', '40:30', 'https://youtube.com/watch?v=Alg04Graphen', 'de'),
('Alg05Rekurs', 'Rekursion einfach erklärt', 'Funktionen die sich selbst aufrufen.', 'FreeCodeCamp', '32:15', 'https://youtube.com/watch?v=Alg05Rekurs', 'de'),
('Alg06BigO', 'Big O Notation – Laufzeit verstehen', 'Wie misst man die Effizienz von Algorithmen?', 'Programming with Mosh', '28:40', 'https://youtube.com/watch?v=Alg06BigO', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Webentwicklung (41)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Web01HTML', 'HTML – Website erstellen für Anfänger', 'Grundlagen von HTML und Webseiten-Struktur.', 'FreeCodeCamp', '1:15:20', 'https://youtube.com/watch?v=Web01HTML', 'de'),
('Web02CSS', 'CSS – Design und Layout', 'Wie man Webseiten gestaltet und formatiert.', 'FreeCodeCamp', '1:20:30', 'https://youtube.com/watch?v=Web02CSS', 'de'),
('Web03JS', 'JavaScript – Interaktive Webseiten', 'Webseiten interaktiv machen mit JavaScript.', 'Programming with Mosh', '55:40', 'https://youtube.com/watch?v=Web03JS', 'de'),
('Web04API', 'REST APIs verstehen', 'Wie kommunizieren Frontend und Backend?', 'FreeCodeCamp', '45:20', 'https://youtube.com/watch?v=Web04API', 'de'),
('Web05React', 'React für Anfänger', 'Komponenten-basiertes Webdevelopment mit React.', 'Programming with Mosh', '1:30:10', 'https://youtube.com/watch?v=Web05React', 'de'),
('Web06Backend', 'Node.js Backend Grundlagen', 'Server-Seite mit Node.js und Express aufbauen.', 'FreeCodeCamp', '1:45:30', 'https://youtube.com/watch?v=Web06Backend', 'de');

-- ---------------------------------------------------------------------------
-- Informatik – Netzwerke (42)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Net01Intro', 'Netzwerke für Anfänger', 'Wie funktioniert das Internet?', 'Crash Course', '35:20', 'https://youtube.com/watch?v=Net01Intro', 'de'),
('Net02IP', 'IP-Adressen und Subnetze', 'Wie werden Geräte im Internet gefunden?', 'Crash Course', '25:40', 'https://youtube.com/watch?v=Net02IP', 'de'),
('Net03DNS', 'DNS – Das Telefonbuch des Internets', 'Wie wird eine URL in eine IP umgewandelt?', 'Crash Course', '20:15', 'https://youtube.com/watch?v=Net03DNS', 'de'),
('Net04HTTP', 'HTTP und HTTPS – Web Protokolle', 'Wie werden Daten im Internet übertragen?', 'Crash Course', '30:30', 'https://youtube.com/watch?v=Net04HTTP', 'de'),
('Net05Router', 'Router und Switches erklärt', 'Wie leitet man Pakete im Netzwerk weiter?', 'Crash Course', '28:40', 'https://youtube.com/watch?v=Net05Router', 'de'),
('Net06Firewall', 'Firewalls und Netzwerk-Sicherheit', 'Wie schützt man sein Netzwerk?', 'Crash Course', '22:15', 'https://youtube.com/watch?v=Net06Firewall', 'de');

-- ---------------------------------------------------------------------------
-- Holzbearbeitung – Sägen und Bohren (43)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Sag01Hand', 'Handsäge richtig führen', 'Diagonal-, Rücken- und Fasssäge im Einsatz.', 'Handwerk direkt', '25:30', 'https://youtube.com/watch?v=Sag01Hand', 'de'),
('Sag02Kreissäge', 'Kreissäge sicher bedienen', 'Tischkreissäge für Einsteiger.', 'Handwerk direkt', '30:40', 'https://youtube.com/watch?v=Sag02Kreissäge', 'de'),
('Sag03Jigsaw', 'Stichsäge – Innenlochsägen', 'Kurven und Löcher im Holz sägen.', 'Handwerk direkt', '22:15', 'https://youtube.com/watch?v=Sag03Jigsaw', 'de'),
('Sag04Bohrer', 'Bohrer wählen und bohren', 'Welcher Bohrer für welches Holz?', 'Handwerk direkt', '18:50', 'https://youtube.com/watch?v=Sag04Bohrer', 'de'),
('Sag05Forstner', 'Forstner-Bohrer – Präzisionslöcher', 'Perfekte Löcher für Scharniere und Möbelgriffe.', 'Handwerk direkt', '15:20', 'https://youtube.com/watch?v=Sag05Forstner', 'de');

-- ---------------------------------------------------------------------------
-- Holz – Drechseln & Schnitzen (44)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Drex01Intro', 'Drechseln für Anfänger', 'Was ist ein Drechselstuhl und wie funktioniert er?', 'Holzmeister', '35:20', 'https://youtube.com/watch?v=Drex01Intro', 'de'),
('Drex02Werkzeuge', 'Drechsel-Werkzeuge kennenlernen', 'Meißel, Hobel und Spanabstreifer richtig halten.', 'Holzmeister', '28:40', 'https://youtube.com/watch?v=Drex02Werkzeuge', 'de'),
('Drex03Vasen', 'Einfache Vase drechseln', 'Projekt für Anfänger – Schritt für Schritt.', 'Holzmeister', '45:30', 'https://youtube.com/watch?v=Drex03Vasen', 'de'),
('Drex04Schnitzen', 'Holzschnitzen Grundtechniken', 'Formen, Schneiden und Texturieren.', 'Handwerk direkt', '30:15', 'https://youtube.com/watch?v=Drex04Schnitzen', 'de'),
('Drex05Schliff', 'Holz schliff und Oberflächen', 'Von der Rohfläche zum glatten Finish.', 'Holzmeister', '25:40', 'https://youtube.com/watch?v=Drex05Schliff', 'de');

-- ---------------------------------------------------------------------------
-- Metall – Gießen, Schmieden, Wärmebehandlung (45)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('MetG01Intro', 'Metallguss für Anfänger', 'Was ist Guss und welche Verfahren gibt es?', 'Metallwelt', '28:30', 'https://youtube.com/watch?v=MetG01Intro', 'de'),
('MetG02Sandguss', 'Sandguss – Formen und Gießen', 'Wie formt man Metall in einer Form?', 'Metallwelt', '35:20', 'https://youtube.com/watch?v=MetG02Sandguss', 'de'),
('MetG03Schmieden', 'Schmieden – Eisen hitzig bearbeiten', 'Hitze, Hammer und Amboss – traditionell schmieden.', 'Metallwelt', '40:15', 'https://youtube.com/watch?v=MetG03Schmieden', 'de'),
('MetG04Härten', 'Härten und Anlassen von Stahl', 'Wie wird Stahl gehärtet und angelassen?', 'Metallwelt', '30:40', 'https://youtube.com/watch?v=MetG04Härten', 'de'),
('MetG05Weich', 'Weichglühen – Spannungsarm machen', 'Warum muss man Metall glühen?', 'Metallwelt', '22:10', 'https://youtube.com/watch?v=MetG05Weich', 'de'),
('MetG06Löten', 'Löten – Kupfer und Bronze', 'Kupferlöten mit Brenner und Lötspur.', 'Metallwelt', '25:50', 'https://youtube.com/watch?v=MetG06Löten', 'de');

-- ---------------------------------------------------------------------------
-- Elektronik – Digitale Logik (46)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Dig01Intro', 'Digitale Logik für Anfänger', 'Binär, Logikgatter und Schaltungen.', 'Learn Electronics', '25:30', 'https://youtube.com/watch?v=Dig01Intro', 'de'),
('Dig02Gatter', 'Logikgatter – AND, OR, NOT, XOR', 'Die Grundlagen der digitalen Logik.', 'Learn Electronics', '30:20', 'https://youtube.com/watch?v=Dig02Gatter', 'de'),
('Dig03FlipFlop', 'Flip-Flops und Speicher', 'Bistabile Kippstufe und SR-Flip-Flop.', 'Learn Electronics', '35:40', 'https://youtube.com/watch?v=Dig03FlipFlop', 'de'),
('Dig04Multiplex', 'Multiplexer und Demultiplexer', 'Datenwege und Signalverteilung.', 'Learn Electronics', '28:15', 'https://youtube.com/watch?v=Dig04Multiplex', 'de'),
('Dig05FPGA', 'FPGA und CPLDs erklärt', 'Programmierbare Logik-Chips.', 'Learn Electronics', '40:20', 'https://youtube.com/watch?v=Dig05FPGA', 'de');

-- ---------------------------------------------------------------------------
-- Elektronik – Leistungselektronik (47)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Pwr01Intro', 'Leistungselektronik Grundlagen', 'Was ist Leistungselektronik und wofür braucht man sie?', 'The Engineering Mindset', '25:40', 'https://youtube.com/watch?v=Pwr01Intro', 'de'),
('Pwr02Transistor', 'Transistoren – Schalter und Verstärker', 'Bipolar und MOSFET – wie funktionieren Transistoren?', 'The Engineering Mindset', '30:20', 'https://youtube.com/watch?v=Pwr02Transistor', 'de'),
('Pwr03OpAmp', 'Operationsverstärker einfach erklärt', 'OpAmp – der vielseitigste Bauteil der Elektronik.', 'The Engineering Mindset', '35:15', 'https://youtube.com/watch?v=Pwr03OpAmp', 'de'),
('Pwr04Netzteil', 'Netzteil – AC/DC Wandler', 'Wie wird aus Wechselstrom Gleichstrom?', 'The Engineering Mindset', '28:40', 'https://youtube.com/watch?v=Pwr04Netzteil', 'de'),
('Pwr05PWM', 'PWM – Pulsweitenmodulation', 'Motoren und LEDs dimmen mit PWM.', 'The Engineering Mindset', '22:30', 'https://youtube.com/watch?v=Pwr05PWM', 'de');

-- ---------------------------------------------------------------------------
-- Chemie – Organische Chemie (48)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Org01Intro', 'Organische Chemie für Anfänger', 'Was sind Kohlenstoffverbindungen?', 'Chemistry Unlocked', '28:30', 'https://youtube.com/watch?v=Org01Intro', 'de'),
('Org02Kohlenwasser', 'Kohlenwasserstoffe – Alkane, Alkene, Alkine', 'Die einfachsten organischen Moleküle.', 'Learn with Marie', '25:40', 'https://youtube.com/watch?v=Org02Kohlenwasser', 'de'),
('Org03Fett', 'Fettsäuren und Triglyceride', 'Fette, Öle und ihre chemische Struktur.', 'Simple Science', '20:15', 'https://youtube.com/watch?v=Org03Fett', 'de'),
('Org04Protein', 'Proteine und Aminosäuren', 'Der Bauplan des Lebens.', 'Chemically Possible', '30:50', 'https://youtube.com/watch?v=Org04Protein', 'de'),
('Org05DNA', 'DNA-Struktur und Replikation', 'Die Doppelhelix und wie sie sich kopiert.', 'Learn with Marie', '35:20', 'https://youtube.com/watch?v=Org05DNA', 'de');

-- ---------------------------------------------------------------------------
-- Chemie – Analytische Chemie (49)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Anal01Intro', 'Analytische Chemie Grundlagen', 'Waschbare und unwaschbare Methoden der Stoffanalyse.', 'Chemically Possible', '22:30', 'https://youtube.com/watch?v=Anal01Intro', 'de'),
('Anal02Titration', 'Titration – Chemische Analyse', 'Konzentrationen durch Titration bestimmen.', 'Chemistry Unlocked', '28:40', 'https://youtube.com/watch?v=Anal02Titration', 'de'),
('Anal03Chromat', 'Chromatographie – Trennung von Gemischen', 'TLC, HPLC und GC im Überblick.', 'Chemically Possible', '30:15', 'https://youtube.com/watch?v=Anal03Chromat', 'de'),
('Anal04Spektro', 'Spektroskopie – Stoffe erkennen', 'IR, NMR und UV-Vis Spektroskopie.', 'Chemistry Unlocked', '35:20', 'https://youtube.com/watch?v=Anal04Spektro', 'de'),
('Anal05pH', 'pH-Wert und Puffer', 'Säuren, Basen und Puffersysteme.', 'Learn with Marie', '20:30', 'https://youtube.com/watch?v=Anal05pH', 'de');

-- ---------------------------------------------------------------------------
-- Programmieren – Python (50)
-- ---------------------------------------------------------------------------
INSERT INTO youtube_videos (video_id, titel, beschreibung, kanal, dauer, url, sprach) VALUES
('Py01Intro', 'Python für Anfänger – Einführung', 'Python installieren und erste Schritte.', 'Programming with Mosh', '1:20:30', 'https://youtube.com/watch?v=Py01Intro', 'de'),
('Py02Variablen', 'Variablen und Datentypen', 'Strings, Integer, Float und Boolean.', 'Programming with Mosh', '45:20', 'https://youtube.com/watch?v=Py02Variablen', 'de'),
('Py03Bedingung', 'Bedingungen und Verzweigungen', 'if, elif, else – Entscheidungen im Code.', 'Programming with Mosh', '35:40', 'https://youtube.com/watch?v=Py03Bedingung', 'de'),
('Py04Schleife', 'Schleifen – for und while', 'Wiederholungen mit Schleifen automatisieren.', 'Programming with Mosh', '40:15', 'https://youtube.com/watch?v=Py04Schleife', 'de'),
('Py05Funktion', 'Funktionen und Module', 'Code wiederverwendbar machen mit Funktionen.', 'Programming with Mosh', '50:30', 'https://youtube.com/watch?v=Py05Funktion', 'de'),
('Py06Daten', 'Listen, Dictionaries und Sets', 'Python-Datenstrukturen im Detail.', 'Programming with Mosh', '45:20', 'https://youtube.com/watch?v=Py06Daten', 'de');
