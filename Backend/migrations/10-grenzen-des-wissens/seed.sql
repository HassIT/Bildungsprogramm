-- =============================================================================
-- Grenzen des Wissens – Wissensknoten + YouTube-Videos
-- =============================================================================
-- Quelle: https://www.youtube.com/@GrenzendesWissens (Prof. Gerd Ganteför)
-- Stand: 2026-12-12 – 137 Videos, 4926 Minuten
-- Idempotent: feste Knoten-IDs, Videos über video_id eindeutig.
-- =============================================================================

SET NAMES utf8mb4;

-- Wissensknoten -------------------------------------------------------------
INSERT INTO joshua_tree (id, parent_id, detailgrad, status, titel, beschreibung, schwierigkeit, lernzeit_min, voraussetzung_id, mime_id) VALUES
(60, NULL, 0, 'geprueft', 'Grenzen des Wissens', 'YouTube-Kanal von Prof. Gerd Ganteför: 137 Videos, nach Themen sortiert – von Urknall und Dunkler Materie über Klima und Evolution bis zu Gesellschaft, KI und Glaube.', NULL, 4926, NULL, NULL),
(61, 60, 1, 'geprueft', 'Kosmologie & Astrophysik', 'Urknall, Dunkle Materie, Schwarze Löcher, Galaxien, Neutrinos und die Suche nach außerirdischem Leben.', NULL, 1299, NULL, NULL),
(62, 60, 1, 'geprueft', 'Physik & Relativität', 'Zeit, Relativität, Quantenphysik, Schwerkraft, Elementarteilchen und Einsteins Weltformel.', NULL, 836, NULL, NULL),
(63, 60, 1, 'geprueft', 'Klima & Erde', 'Klimaforschung, Dürren, Hitze, CO2, IPCC, Kipppunkte und die Debatte um Klimapolitik.', NULL, 1001, NULL, NULL),
(64, 60, 1, 'geprueft', 'Leben & Evolution', 'Ursprung und Entwicklung des Lebens, Epigenetik und die Frage nach Leben im Universum.', NULL, 151, NULL, NULL),
(65, 60, 1, 'geprueft', 'Gesellschaft & Politik', 'Deutschland, Europa, China, USA, Migration, Niedergang, Eliten, Moral und Bürgerkrieg.', NULL, 1255, NULL, NULL),
(66, 60, 1, 'geprueft', 'KI, Bewusstsein & Zukunft', 'Künstliche Intelligenz, Bewusstsein, Wirklichkeit und die Zukunft der Gesellschaft.', NULL, 255, NULL, NULL),
(67, 60, 1, 'geprueft', 'Glaube & Philosophie', 'Atheismus, Religion, Schöpfung und das Verhältnis von Glaube und Physik.', NULL, 129, NULL, NULL)
ON DUPLICATE KEY UPDATE titel=VALUES(titel), beschreibung=VALUES(beschreibung), lernzeit_min=VALUES(lernzeit_min);

-- Videos --------------------------------------------------------------------
-- Kosmologie & Astrophysik (30 Videos)
INSERT INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, thumbnail_url, url, sprache, aufrufe, veroeffentlicht) VALUES
(61, '6zYjesEmpzc', 'Suche nach außerirdischem Leben: Stand der Dinge', 'Eine Zusammenfassung der 13 Videolektionen des aktuellen Stands der Suche nach außerirdischem Leben im Sonnensystem und auf Exoplaneten wird präsentiert. Finden wir auch nur einen Einzeller auf einem anderen Planeten, wird dies unter Weltbild tiefgreifend verändern. Die 13 Videolektionen sind ein separat zugänglicher Kurs der Sammlung physikforum dot com.

------------
Videosammlung: https://www.physikforum.com
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '27:35', 'https://i.ytimg.com/vi/6zYjesEmpzc/hqdefault.jpg', 'https://www.youtube.com/watch?v=6zYjesEmpzc', 'de', 63224, '2026-12-01'),
(61, 'UPQ45B20zLA', 'Die Zivilisation in der Dunkelwolke', 'Woran kann man erkennen, dass man nur ein begrenztes Wissen über die Wirklichkeit hat und die Theorien, die mach sich denkt, am Ende falsch sind? Man kann es an den vielen offenen Fragen und Unzulänglichkeiten erkennen. In einem kleinen Gleichnis illustriere ich diese Situation. Nur Menschen, die absolut von ihren Theorien überzeugt sind, wischen Fragen beiseite und bekämpfen Skeptiker. Die Naturwissenschaft der Aufklärung war sich der Begrenztheit des eigenen Denkens und Wissens bewusst.

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '23:28', 'https://i.ytimg.com/vi/UPQ45B20zLA/hqdefault.jpg', 'https://www.youtube.com/watch?v=UPQ45B20zLA', 'de', 59475, '2026-11-17'),
(61, 'bHFE6dZ-k3c', '8 Fragen zum Urknall', 'Die Urknalltheorie ist der Schöpfungsmythos der Physik. Es gibt überzeugende Indizien, dass die Vorstellung der Entstehung unseres Universums in einem Urknall richtig ist. Aber es gibt auch offene Fragen. In diesem Video werden die Hauptindizien, die für die Theorie sprechen, kurz skizziert und dann 8 Fragen und Probleme diskutiert. Ist die Urknalltheorie wirklich die letzte Antwort der Physik zur Entstehung des Universums? 
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '55:31', 'https://i.ytimg.com/vi/bHFE6dZ-k3c/hqdefault.jpg', 'https://www.youtube.com/watch?v=bHFE6dZ-k3c', 'de', 103853, '2026-11-03'),
(61, 'bZCsdbLatlc', 'Und dann kam ein dunkles Zeitalter', 'Wie erging es den Menschen nach dem Zusammenbruch der Hochzivilisation der Römer? Der Zusammenbruch und die Übernahme durch die Barbaren markierte des Ende der Antike und den Beginn des Frühmittelalters. Manche sagen, es war ein Dunkles Zeitalter. Es dauert 500 Jahre.
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '27:44', 'https://i.ytimg.com/vi/bZCsdbLatlc/hqdefault.jpg', 'https://www.youtube.com/watch?v=bZCsdbLatlc', 'de', 84250, '2026-10-30'),
(61, '-oWvxoHOUZ8', 'Voids: Die großen Leerräume im Universum', 'Es gibt ein kosmisches Netz aus Filamenten, Knoten und Clustern der Materie. Eingeschlossen von den Filamenten gibt es riesige Leerräume, die insgesamt mehr als die Hälfte des Universums ausfüllen. Das Problem: Die Leerräume hätten in der zur Verfügung stehenden Zeit nicht so groß werden können. Irgendetwas stimmt nicht mit dem Urknallmodell.
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '33:34', 'https://i.ytimg.com/vi/-oWvxoHOUZ8/hqdefault.jpg', 'https://www.youtube.com/watch?v=-oWvxoHOUZ8', 'de', 80597, '2026-10-27'),
(61, 'P6ezLGMylU4', 'Transgalaktische Neutrinos', 'Mit dem Antarktischen Neutrinodetektor ist es gelungen, den Ursprungsort extrem hochenergetischer Neutrinos zu bestimmen. Ihr Ursprung ist transgalaktisch und sie legen Milliarden von Lichtjahren zurück, um schließlich im Riesendetektor am Südpol nachgewiesen zu werden. Sie künden von extrem energiereichen Prozessen. 

0:00 Einführung und Rückblick auf die erste Folge
3:32 Der Aufbau des Detektors
6:32 Hochenergetische Neutrinos
11:25 Kosmische Strahlung
17:01 Quellen transgalaktischer Neutrinos
19:25 Das Oh-My-God-Particle
21:33 Wie ein Partikel durch den Detektor rast
25:33 Der Vorteil der Neutrinos
26:20 Neutrinos aus dem Urknall?
29:21 Wie viele Neutrinos wurden bisher nachgewiesen?
32:41 Das berühmte Ereignis vom 22.9.2017
34:32 Die stärkste Quelle NGC1068
38:36 Der Blazar TXS0506-056
42:00 Was haben wir gelernt und was nicht?
44.52 Die verbleibenden großen Rätsel der Neutrinos

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '51:35', 'https://i.ytimg.com/vi/P6ezLGMylU4/hqdefault.jpg', 'https://www.youtube.com/watch?v=P6ezLGMylU4', 'de', 53316, '2026-10-20'),
(61, '_YcP5RBrSQI', 'Physiknobelpreis 2026: Antarktis-Neutrinoexperiment', 'Am 6. Oktober 2025 wurde der Physik-Nobelpreis an den belgisch-amerikanische Physiker Francis Halzen für seine entscheidenden Beiträge zum Icecube-Neutrino-Experiment in der Antarktis vergeben. Neutrinos sind die Geisterteilchen des Universums und sie zu vermessen und ihre Quellen zu finden, ist die große Herausforderung. Aber was sind eigentlich Neutrinos. Brauchen wir oder die Natur für irgendwas? Und wozu dieser Aufwand in der Antarktis?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '47:27', 'https://i.ytimg.com/vi/_YcP5RBrSQI/hqdefault.jpg', 'https://www.youtube.com/watch?v=_YcP5RBrSQI', 'de', 110486, '2026-10-13'),
(61, 't1jlXPy3598', 'Urknall: Die ernsteren Probleme', 'Die Urknalltheorie ist zwar allgemein akzeptiert, aber sie hat Mängel. Und es gibt auch wirklich ernste Probleme. Im Video werden diese tieferen Probleme kurz beschrieben. Nach der Sommerpause wird jedes einzelne Problem genauer behandelt. Highlights sind die Stringtheorie und die Schleifenquantengravitation. 

0:00 Einleitung
7:10 Schleifenquantengravitation
12:54 Stringtheorie
15:50 Die Maßschneiderung des Universums
16:53 Variable Naturkonstanten?
20:49 Vereinigung der Naturkräfte
22:50 War die Zeit immer gleich?
25:51 Was ist Zeit?
27:54 Was ist Masse?
31:57 Was ist Information?
34:33 Die Erweiterung unseres Weltbildes
36:40 Zusammenfassung

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '39:03', 'https://i.ytimg.com/vi/t1jlXPy3598/hqdefault.jpg', 'https://www.youtube.com/watch?v=t1jlXPy3598', 'de', 79409, '2026-06-23'),
(61, '8VAo0J09Frw', 'Mängelliste des Urknallmodells', 'Es gibt zwar starke Argumente, das tatsächlich am Beginn unserer Welt ein Urknall stattfand. Aber es gibt immer mehr Daten, die nicht zum Urknallmodell passen. Vielleicht müssen wir unserer Vorstellung davon, wie unsere Welt entstanden ist, nochmals revidieren. 

00:00 Das Ende der Welt ist auch der Anfang
02:35 Wie kam es zum Urknall?
05:56 Urknalle?
14:27 Begann des Universum mit Schwarzen Löchern?
17:40 Riesen-Baby-Galaxien
19:52 Gerade mal 5% sind bekannt
23:08 Rätselhafte Dunkle Materie
24:54 Unheimliche Dunkle Energie
26:53 Vakuumenergie: Vollkommen daneben
30:10 Das Horizontproblem des Universums
33:33 Ueberlichtschnelle Inflation
37:19 Die Singularität am Anfang der Zeit
41:00 Uebersicht: Vieles ist unklar

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '43:55', 'https://i.ytimg.com/vi/8VAo0J09Frw/hqdefault.jpg', 'https://www.youtube.com/watch?v=8VAo0J09Frw', 'de', 72791, '2026-06-16'),
(61, 'wg7ftaFsD04', 'Wie plausibel ist die Urknall-Theorie noch ?', 'Die Physik sagt, es gäbe keinen Zweifel daran, dass das Universum in einem Urknall entstanden sei. Dafür gäbe es viele überzeugende Indizien. Aber es sind nur Indizien. Daneben hat das Urknall-Modell schon die ganze Zeit große Probleme und jetzt kommen immer mehr neue Daten hinzu, die auch nicht ins Bild passen. Stehen wir vor einer Revolution im Weltbild der Physik?

0:00 Einleitung und Weltbild der Physik
2:25 Das Problem mit Singularitäten
3:25 Pro und Contra des Urknallmodells
7:29 Erstes Indiz: Die Rotverschiebung
10:35 Reicht die Kritische Dichte zum Abbremsen?
15:15 Der Dichteparameter und die Dunkle Energie
18:07 Die Expansion beschleunigt!
26:30 Zweites Indiz: Die Elementverteilung
29:00 Drittes Indiz: Die Hintergrundstrahlung
35:13 Das Powerspektrum der Hintergrundstrahlung
39:30 Unser Universum ist flach!
47:01 Das Universum ist noch unfassbar viel größer!
51:01 Fazit des ersten Teils

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 
------------
Homepage: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '53:00', 'https://i.ytimg.com/vi/wg7ftaFsD04/hqdefault.jpg', 'https://www.youtube.com/watch?v=wg7ftaFsD04', 'de', 152970, '2026-06-09'),
(61, '9RHJnCxnG6I', 'Rätselhafte rote Punkte am Rand des Universums', 'Das neue James-Webb-Weltraumteleskop hat ganz am Rand unseres Universums kleine rote Punkte entdeckt. Sie haben eine gewaltige Masse ähnlich einer ganzen Galaxie, aber sie sind klein. Sie müssen etwas mit Schwarzen Löchern zu tun haben, aber so große Schwarze Löcher kann es in dieser frühen Phase im Universum nicht gegeben haben. Oder unsere Vorstellung vom Entstehen von Galaxien und Schwarzen Löchern ist falsch. Komplett falsch.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '52:48', 'https://i.ytimg.com/vi/9RHJnCxnG6I/hqdefault.jpg', 'https://www.youtube.com/watch?v=9RHJnCxnG6I', 'de', 77223, '2026-06-04'),
(61, 'aZPcNvll9YQ', 'Schwarze Mikrolöcher zur Energiegewinnung', 'Könnte man Masse direkt in Energie umwandeln, würden wenige 100 Gramm pro Jahr für die Versorgung eines Landes ausreichen. Mit Schwarzen Löchern geht das im Prinzip, aber sie sind unhandlich. Nach der Theorie gibt es Schwarze Minilöcher, die man vielleicht zähmen könnte. Allerdings nur, wenn sie stabil sind. Bisher ist nicht einmal klar, ob es solche Minilöcher überhaupt gibt.

0:00 Einleitung
2:02 Wenn ein Stellares Schwarzes Loch der Erde zu nahe kommt
4:15 Die Idee der Energieerzeugung
8:00 Welche Schwarzen Löcher sind geeignet?
11:27 Übersicht: Massen und Lebensdauern
16:18 Wie ein Schwarzes Loch kontrollieren?
18:05 Wie ein Schwarzes Loch herstellen?
22:03 Drei Arten kosmischer Schwarzer Löcher
24:00 Eine Milliarde Schwarzer Löcher in der Milchstraße
26:55 Das nächstgelegene Schwarze Loch
28:11 Ur-Löcher aus dem Ur-Knall
29:43 Besteht die Dunkle Materie aus Schwarzen Löchern?
32:18 Wie Schwarze Mikro-Löcher kontrollieren?
34:39 Wie es gehen könnte
35:56 Wie gefährlich sind Schwarze Mikro-Löcher?
39:07 Fazit

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '41:27', 'https://i.ytimg.com/vi/aZPcNvll9YQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=aZPcNvll9YQ', 'de', 21383, '2026-05-26'),
(61, 'tGcHqLvabcE', 'Gibt es ein Parallel-Universum aus Dunkler Materie?', '"Dunkle Materie" ist der Name, den die Physik einer Gravitationswirkung unbekannter Herkunft gegeben hat. Es könnte eine geisterhafte Masse sein, die Teile des Universums erfüllt. Oder es könnte eine Kraftwirkung aus einem anderen Raumzeit-Kontinuum sein. Die Gravitation wäre dann eine Naturkraft, die auch zwischen verschiedenen Universen wirkt. Ähnlich wie die Bässe der Musik, die durch die Wand in benachbarte Wohnungen hinüberdröhnen. Was ist der Stand der Forschung zu diesem großen Rätsel der Physik?

0:00 Einleitung
2:47 Indizien für Dunkle Materie
4:04 Simulationen künstlicher Universen
7:00 Halos der Dunklen Materie
7:38 Was wir über Dunkle Materie sicher wissen
13:44 Hypothese: Anti-Universum
17:57 Hypothese: Neues Elementarteilchen
22:53 Systematik der bekannten Elementarteilchen
28:48 Hypothese: Sterile Neutrinos
32:00 Hypothese: Supersymmetrische Teilchen und Neutralino
37:57 Hypothese: Axionen
41:18 Hypothese: Parallel-Universum
45:05: Fazit: Problem ungelöst

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '47:36', 'https://i.ytimg.com/vi/tGcHqLvabcE/hqdefault.jpg', 'https://www.youtube.com/watch?v=tGcHqLvabcE', 'de', 38395, '2026-05-19'),
(61, '-VC81U8cVNM', 'Wie konnte sich die Dunkle Materie so rasch abkühlen?', 'Im Urknall war das Universum extrem heiß und ist dann abgekühlt. Hört sich einfach an, aber wenn man genauer drüber nachdenkt, wird es immer rätselhafter. Zum Beispiel ist die kosmische Hintergrundstrahlung sozusagen "unterwegs" im Vakuum des Weltraums abgekühlt. Wie soll das gehen? Noch rätselhafter ist das Verhalten der Dunklen Materie. Sie war schon wenige Sekunden nach dem Urknall kalt. Wie geht eine so schnelle Abkühlung?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '43:23', 'https://i.ytimg.com/vi/-VC81U8cVNM/hqdefault.jpg', 'https://www.youtube.com/watch?v=-VC81U8cVNM', 'de', 29380, '2026-05-12'),
(61, 'Jdb8IHMxp3A', 'Ohne Dunkle Materie keine Galaxien und kein Leben', 'Dunkle Materie ist eines der größten Rätsel der Physik. Es muss sie geben, denn ohne sie gäbe es keine Galaxien und kein Leben. Nur mit ihrer zusätzlichen Schwerkraft konnten sich aus den winzigen Dichteschwankungen des Urgases erste Sterne und Galaxien bilden. Mit den Computersimulationen verstehen wir das Entstehen der großen Strukturen im Kosmos: Die riesigen Leerräume, genannt Voids, die Filamente und die gigantischen Galaxienhaufen. Es geht nur mit Dunkler Materie und muss sehr viel von ihr geben. Aber wir wissen nicht, was es ist.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.com
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '41:35', 'https://i.ytimg.com/vi/Jdb8IHMxp3A/hqdefault.jpg', 'https://www.youtube.com/watch?v=Jdb8IHMxp3A', 'de', 30138, '2026-05-07'),
(61, '_PyJYlo7sws', 'Das Rätsel der Dunklen Materie', 'Alles, was Masse hat, zieht sich gegenseitig an. Aber es gibt im Universum eine zusätzliche Gravitationsanziehung unbekannter Herkunft. Die Physik tappt im Dunklen und nennt daher die Quelle dieser zusätzlichen Gravitationsanziehung "Dunkle Materie". Es gibt zwei Haupt-Indizien für die Existenz der Dunklen Materie: Die Rotationskurven der Galaxien und die Einsteinringe.

0:00 Einführung Dunkle Materie und Dunkle Energie
1:53 Kollidierende Galaxienhaufen
6:29 Woraus unser Universum besteht
7:44 Was wir wissen und was wir vermuten
11:19 DAS ERSTE INDIZ: Rotationskurven der Galaxien
12:36 Newtons Gravitationsgesetz
15:17 Rotationskurven: Theorie versus Experiment
19:20 Rotationskurve der Milchstraße
23:33 Rotationskurven anderer Galaxien
26:14 Das Problem mit den frühen Galaxien
31:31 DAS ZWEITE INDIZ: Gravitationslinsen
36:10 Prinzip der Gravitationslinse
38:17 Einsteinringe
40:12 Verteilung der Dunklen Materie in Galaxienhaufen
44:09: Die beste Messung der Dunklen Materie
47:41 Zusammenfassung

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '50:50', 'https://i.ytimg.com/vi/_PyJYlo7sws/hqdefault.jpg', 'https://www.youtube.com/watch?v=_PyJYlo7sws', 'de', 38176, '2026-04-28'),
(61, 'DfKo1e2KdYU', 'Der Krieg um das Schwarze Loch', 'Ist die Information in einem Buch verloren, wenn das Buch in ein Schwarzes Loch fällt? Das war eine epische Auseinandersetzung zwischen Leonard Susskind und Stephen Hawking. Es ging eigentlich darum, welche Naturgesetze wichtiger sind: Die der Quantenphysik oder die der Relativitätstheorie. Die Quantenphysik hat gewonnen. Es gibt in unserem Universum einen Erhaltungssatz der Information. Und das hat Konsequenzen für uns alle. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '32:11', 'https://i.ytimg.com/vi/DfKo1e2KdYU/hqdefault.jpg', 'https://www.youtube.com/watch?v=DfKo1e2KdYU', 'de', 21790, '2026-04-26'),
(61, 'hkZ_Jd-v5BI', 'Wie entstanden Galaxien so kurz nach dem Urknall?', 'Unsere Milchstraße ist fast so alt wie das Universum. Und das James-Webb-Weltraum-Teleskop hat große Galaxien fast am Beginn der Zeit entdeckt. Wie kann das sein? So schnell können sie nicht gewachsen sein. Es stimmt etwas nicht mit unserer Vorstellung, wie das Universum gestartet ist.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '48:10', 'https://i.ytimg.com/vi/hkZ_Jd-v5BI/hqdefault.jpg', 'https://www.youtube.com/watch?v=hkZ_Jd-v5BI', 'de', 35597, '2026-04-21'),
(61, 'TW1r5ztTHsQ', 'Unsere Galaxis rotiert zu schnell', 'Auf unserer Reise zum Ende der Welt werden wir viele Galaxien besuchen. Um ihren Aufbau und ihre Dynamik zu verstehen, fangen wir mit unserer eigenen Galaxis, der Milchstraße an. Wie kann man ein Selfie der Milchstraße machen? Was sollen die ganzen Kugelsternhaufen drumherum? Was ist die Halo der Milchstraße und warum ist die Scheibe so dermaßen dünn?

00:00 Einführung
08:18 Die Rotation ist zu schnell
11:51 Unsere Galaxis ist verbogen
14:25 Wie die Scheibe entsteht
26:13 Aufbau der Milchstraße
34:34 Die 21cm Linie des Wasserstoffs
40:36 Das größte Radioteleskop der Welt
43:26 Wasserstoffverteilung in der Milchstraße
49:25 Messung der Drehung
53:15 Mehr Fragen als Antworten

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '57:56', 'https://i.ytimg.com/vi/TW1r5ztTHsQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=TW1r5ztTHsQ', 'de', 61547, '2026-04-14'),
(61, '7Qc_W4lEk2Y', 'Das Feld, das alles im Universum verbindet', 'Es gibt ein das Universum ausfüllendes Informationsfeld. Für Objekte, die mit ihm in Kontakt stehen, gelten unsere Naturgesetze. Für Objekte außerhalb dieses Feldes gelten andere Naturgesetze: Beispiele sind die Quantenverschränkung oder die Quantenteleportation. Die Welt außerhalb des Feldes ist zeitlos. Also hängt alles, was zu unserem Universum gehört, tatsächlich zusammen. Durch ein sehr merkwürdiges Feld.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '28:48', 'https://i.ytimg.com/vi/7Qc_W4lEk2Y/hqdefault.jpg', 'https://www.youtube.com/watch?v=7Qc_W4lEk2Y', 'de', 50926, '2026-04-12'),
(61, 'iKuKySUvy5E', 'These: Das Universum ist voller Leben', 'Nach dem mechanistischen Weltbild ist Leben extrem unwahrscheinlich, weil auch ein simpler Einzeller ein kompliziertes Innenleben hat. Es wäre so, als würde auf einem unbewohnten Planeten spontan eine Schweizer Uhr entstehen. Das passiert natürlich nicht und also wir sind die Einzigen im ganzen Universum. Aber das mechanistische Weltbild ist unvollständig. Das Leben entsteht vermutlich in einem kontinuierlichen Prozess, der bei einfachen Molekülen beginnt. Wenn die Theorie der präbiotischen Evolution stimmt, ist das Weltall voller Leben und es muss auch höheres Leben geben.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '48:18', 'https://i.ytimg.com/vi/iKuKySUvy5E/hqdefault.jpg', 'https://www.youtube.com/watch?v=iKuKySUvy5E', 'de', 59729, '2026-03-17'),
(61, '2P2ruqpoDis', 'Krise des Urknallmodells', '"Hubble Tension" ist eine Diskrepanz zwischen verschiedenen Messungen der Expansionsgeschwindigkeit unseres Universums. Eine Messmethode ergibt eine höhere Geschwindigkeit, eine andere eine niedrigere. Die Abweichung ist nicht besonders groß, aber es bedeutet, dass etwas in unserer Vorstellung, in was für einer Welt wir leben, falsch sein muss. Es stimmt etwas nicht mit unserem Weltbild.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
FACEBOOK: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '33:23', 'https://i.ytimg.com/vi/2P2ruqpoDis/hqdefault.jpg', 'https://www.youtube.com/watch?v=2P2ruqpoDis', 'de', 96662, '2026-02-10'),
(61, 'v4qQnO5UxDA', 'Gibt es Ewiges im Universum?', 'Gibt es die Ewigkeit irgendwo? Gibt es Objekte, deren Existenz aus Sicht der Physik prinzipiell unbegrenzt ist? Wie alt sind die ältesten Objekte auf der Erde? Wie lange wird es die Erde geben? Wie lange die Sonne? Und was bleibt von der Sonne? Ist ein einzelnes Atom im leeren intergalaktischen Raum ewig? Oder ein Elektron? Oder wenigstens ein Photon? Oder ist alles vergänglich?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '48:55', 'https://i.ytimg.com/vi/v4qQnO5UxDA/hqdefault.jpg', 'https://www.youtube.com/watch?v=v4qQnO5UxDA', 'de', 113452, '2025-12-02'),
(61, 'Dqo-aDs-MrM', 'Können wir Schwarze Löcher künstlich herstellen?', 'Mini-Schwarze-Löcher eignen sich vielleicht als Energiequellen oder als Raumschiffantrieb. Aber bisher ist unklar, ob es sie überhaupt gibt. Wäre es denkbar, vagabundierende Mini-Löcher einzufangen? Oder selber welche zu erzeugen? 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '44:27', 'https://i.ytimg.com/vi/Dqo-aDs-MrM/hqdefault.jpg', 'https://www.youtube.com/watch?v=Dqo-aDs-MrM', 'de', 36583, '2025-09-30'),
(61, 'NQURba6560I', 'Was ist ein Schwarzes Loch?', 'Schwarze Löcher sind die faszinierendsten Objekte der Astrophysik. Vor kurzem gelang es, ein Foto vom Schwarzen Loch im Zentrum unserer Milchstraße zu machen. Aber wieso geht das? Es ist doch schwarz? Und wieso ist es schwarz? Wir werden sehen, dass es deshalb schwarz ist, weil dort die Zeit stehen bleibt. Es ist die Ewigkeit.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
FACEBOOK: https://www.facebook.com/Gerd.Gantefoer
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '47:42', 'https://i.ytimg.com/vi/NQURba6560I/hqdefault.jpg', 'https://www.youtube.com/watch?v=NQURba6560I', 'de', 61841, '2025-09-23'),
(61, 'O-ML8Hc-OlA', 'Der bisher stärkste Hinweis auf außerirdisches Leben', 'Es gibt eine neue Publikation der NASA über Daten des Mars-Rovers Perseverance. Der Roboter hatte schon vor einiger Zeit grünliche Flecken auf einem Stein in einem alten Flussbett gefunden. Nun gibt es chemische Analysen dazu. Und sie sind aufregend.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '43:20', 'https://i.ytimg.com/vi/O-ML8Hc-OlA/hqdefault.jpg', 'https://www.youtube.com/watch?v=O-ML8Hc-OlA', 'de', 54487, '2025-09-17'),
(61, 'iPwg3tQmMY4', 'Ein Foto von unserem Schwarzen Loch', 'Drei Highlights unserer Galaxis in diesem Video: Die Fermi-Bubbles, die kreisenden Sterne und das zentrale Schwarze Loch.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '49:17', 'https://i.ytimg.com/vi/iPwg3tQmMY4/hqdefault.jpg', 'https://www.youtube.com/watch?v=iPwg3tQmMY4', 'de', 34147, '2025-09-09'),
(61, 'nDVCryvlBh0', 'Im Zentrum der Milchstrasse', 'In einem gigantischen Gaswirbel verschlingt im Zentrum der Milchstraße ein supermassives Schwarzes Loch ständig Materie und wächst dabei.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '45:12', 'https://i.ytimg.com/vi/nDVCryvlBh0/hqdefault.jpg', 'https://www.youtube.com/watch?v=nDVCryvlBh0', 'de', 34440, '2025-09-02'),
(61, 'z2Rk--JNCIU', 'Auf dem Weg zum Zentrum unserer Galaxie', 'Das nächste Ziel auf unserer Reise zum Ende der Welt ist das Zentrum unserer eigenen Galaxie, der Milchstraße. Aber was ist eine Galaxie? Wieso ist sie so flach und doch verbogen? Und wie schaffen wir es durch die Dunkelwolken, die zwischen uns und dem Zentrum liegen? 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

-----------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '46:19', 'https://i.ytimg.com/vi/z2Rk--JNCIU/hqdefault.jpg', 'https://www.youtube.com/watch?v=z2Rk--JNCIU', 'de', 49429, '2025-08-26'),
(61, 't9bULShXe-0', 'Sommerquiz Astrophysik', 'Je eine Frage und vier mögliche Antworten. Wo sind die Außerirdischen? Warum gibt es Ebbe und Flut alle 6 Stunden und nicht alle 12 Stunden?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '44:43', 'https://i.ytimg.com/vi/t9bULShXe-0/hqdefault.jpg', 'https://www.youtube.com/watch?v=t9bULShXe-0', 'de', 9223, '2025-08-19')
ON DUPLICATE KEY UPDATE tree_id=VALUES(tree_id), titel=VALUES(titel), beschreibung=VALUES(beschreibung), kanal=VALUES(kanal), dauer=VALUES(dauer), thumbnail_url=VALUES(thumbnail_url), url=VALUES(url), sprache=VALUES(sprache), aufrufe=VALUES(aufrufe), veroeffentlicht=VALUES(veroeffentlicht);

-- Physik & Relativität (18 Videos)
INSERT INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, thumbnail_url, url, sprache, aufrufe, veroeffentlicht) VALUES
(62, '5ahRYc1C69M', 'Wie kann Schödingers Katze gleichzeitig tot und lebendig sein?', 'Nach den Regeln der Quantenphysik muss die Katze in Erwin Schrödingers Gedankenexperiment tatsächlich gleichzeitig tot und lebendig sein. So wie ein Quantenbit gleichzeitig Null und Eins ist. Aber wie kann das sein? Im Video wird eine Interpretation der Quantenphysik angeboten, die einen Weg öffnet, diese uns fremde Welt jenseits unserer Wirklichkeit doch noch zu verstehen.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '27:15', 'https://i.ytimg.com/vi/5ahRYc1C69M/hqdefault.jpg', 'https://www.youtube.com/watch?v=5ahRYc1C69M', 'de', 28191, '2026-03-03'),
(62, 'Va3kL2aqlmM', 'Was, wenn alle Elementarteilchen doppelt so schwer wären?', 'Hat die Zeit etwas mit der Masse zu tun? Um das zu klären diskutieren wir ein hypothetisches Universum, in dem die Massen aller Elementarteilchen doppelt so groß sind. Wäre es langsamer? Nein, es passiert etwas ganz anders.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '44:19', 'https://i.ytimg.com/vi/Va3kL2aqlmM/hqdefault.jpg', 'https://www.youtube.com/watch?v=Va3kL2aqlmM', 'de', 27534, '2026-02-03'),
(62, 'ILsxQSU2oSQ', 'Elementarprozesse der Zeit', 'Dem Wesen der Zeit auf der Spur: In beiden Relativitätstheorien hängen Zeit, Masse und Raum eng zusammen. Eine Verdichtung des Raums (Längenkontraktion) führt zu einer Erhöhung der Masse. Parallel dazu dehnt sich die Zeit (Zeitdilatation). Ist die Massenerhöhung die Ursache der Zeitdilatation? Um das herauszufinden, überlegen wir, was geschieht, wenn wir in ausgewählten Elementarprozessen die Masse erhöhen. Wäre ein schwereres Universum langsamer? 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

HOMEPAGE: www.gantefoer.ch

------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '39:05', 'https://i.ytimg.com/vi/ILsxQSU2oSQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=ILsxQSU2oSQ', 'de', 46210, '2026-01-20'),
(62, 'd-uLlWOj8eE', 'Ist die Zukunft vorbestimmt?', 'Es gibt die Theorie des Block-Universum. Danach existieren Vergangenheit, Gegenwart und Zukunft gleichzeitig und die "Zeit" ist nur eine Täuschung. Dann wäre die Zukunft festgelegt. Aber die Quantenphysik zeigt uns, dass die Zukunft nicht vorbestimmt ist. Es gibt nur die Gegenwart und die Zukunft ist offen. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '23:09', 'https://i.ytimg.com/vi/d-uLlWOj8eE/hqdefault.jpg', 'https://www.youtube.com/watch?v=d-uLlWOj8eE', 'de', 34026, '2026-01-13'),
(62, 'HJuxhQsDoD0', 'Und wenn Zeit und Raum doch quantisiert sind?', 'Vieles in unserer Welt ist quantisiert - also gepixelt. Man könnte fast meinen wir sind eine Computersimulation. Alles Mögliche kommt in kleinsten Einheiten: Materie besteht aus Atomen, Licht aus Photonen und sogar der Drehimpuls ist gequantelt. Nur Raum und Zeit scheinen nicht gepixelt zu sein. Und genau das ist eines der größten Probleme der Physik. Die Quantentheorie und Einsteins Theorie von Raum und Zeit passen nicht zusammen.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '40:19', 'https://i.ytimg.com/vi/HJuxhQsDoD0/hqdefault.jpg', 'https://www.youtube.com/watch?v=HJuxhQsDoD0', 'de', 63173, '2026-01-06'),
(62, 'aQTuWzaJcYk', 'Ist wirklich alles relativ?', 'Eines der größten Probleme der Physik ist die Vereinigung von Quantentheorie und Relativitätstheorie. Das würde vielleicht gelingen, wenn Raum und Zeit quantisiert wären. Aber sie können nicht quantisiert sein, wenn Einstein mit seiner Aussage, dass alles relativ sei, recht hat. Aber ist wirklich alles relativ? 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMAPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '1:10:17', 'https://i.ytimg.com/vi/aQTuWzaJcYk/hqdefault.jpg', 'https://www.youtube.com/watch?v=aQTuWzaJcYk', 'de', 58482, '2025-12-30'),
(62, '0XKNTdIu_xk', 'Ein neues Weltbild', 'Es gibt zwei konkurrierende Weltbilder. Eines wird von dem Glauben beherrscht, ein göttliches Wesen habe die Welt und den Menschen erschaffen. Das andere sieht das Universum als eine gigantische Dampfmaschine an, die mit dem Urknall in Gang gesetzt wurde. Die Physik hat erkannt, dass uns solche allzu menschlichen Denkweisen nicht weiterhelfen. Das Universum ist gigantisch und unvorstellbar. Und es ist nicht geistlos.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMAPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '35:34', 'https://i.ytimg.com/vi/0XKNTdIu_xk/hqdefault.jpg', 'https://www.youtube.com/watch?v=0XKNTdIu_xk', 'de', 41111, '2025-12-25'),
(62, '6OKVyTrWTYc', 'Der Fluss der Zeit', 'Im Video wird versucht, eine anschauliche Erklärung für das Zwillingsparadoxon gegeben. In einem Raumschiff vergeht die Zeit langsamer ähnlich wie auf der Oberfläche eines Neutronensterns. Wie können wir das verstehen?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '36:28', 'https://i.ytimg.com/vi/6OKVyTrWTYc/hqdefault.jpg', 'https://www.youtube.com/watch?v=6OKVyTrWTYc', 'de', 27301, '2025-12-23'),
(62, 'asFnvcMS9w8', 'Das Zwillingsparadoxon', 'In einem bewegten System wie einem Rauschiff vergeht die Zeit langsamer. Ein Zwilling, der zu einem anderen Stern reist, kommt jung geblieben zurück, während sein Bruder auf der Erde normal älter geworden ist. Das Video ist ein weiterer Schritt, um dem Wesen der Zeit auf die Spur zu kommen.

00:00 Die wirklichen Zwillinge
04:58 Axiome der speziellen Relativitätstheorie
09:04 Die Effekte der speziellen Relativitätstheorie
19:15 Zeitdilatation und Längenkontraktion
27:21 Beispiel: Raumschiff mit 80% Lichtgeschwindigkeit
36:28 Einführung Minkowski Diagramm
42:00 Minkowski Diagramm aus Sicht der Reisenden
45:30 Minkowski Diagramm aus Sicht der Erde
46:50 Es ist immer noch symmetrisch
48:37 Warum bleibt der reisende Zwilling jünger?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '56:17', 'https://i.ytimg.com/vi/asFnvcMS9w8/hqdefault.jpg', 'https://www.youtube.com/watch?v=asFnvcMS9w8', 'de', 46236, '2025-12-16'),
(62, 's2KYJK0LGbk', 'Ist die Zeit ewig?', 'Hat die Zeit einen Anfang und ein Ende? Das Universum hat einen Anfang: Den Urknall. Ist dabei die Zeit mit entstanden oder war sie schon vorher da? Und wird sie irgendwann enden? Endet sie mit dem Universum? Gibt es im Universum Objekte, die ewig existieren werden? Die Antwort ist ja: Es gibt ewige Objekte nach unserem heutigen Wissen. Dann kann das Universum auch nicht enden. 

00:00 Das Urknallmodel
06:35 Die drei Säulen des Urknallmodells
13:22 Das uns zugängliche Universum
16:55 Entwicklungsphasen des Universums
20:52 Der z-Wert
30:48 Der Methusalem-Stern
33:14 Die älteste Galaxie
36:10 Fossile Galaxien
41:50 Wie sterben Galaxien?
46:10 Einsame Schwarze Löcher
52:00 Wie lange leben Schwarze Löcher?
57:47 Das Ende des Universums
59:24 Was letztlich bleibt 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '1:05:32', 'https://i.ytimg.com/vi/s2KYJK0LGbk/hqdefault.jpg', 'https://www.youtube.com/watch?v=s2KYJK0LGbk', 'de', 111244, '2025-12-09'),
(62, 'Dm_bcCWLE2g', 'Zeit und Evolution', 'Die Zeit hat zwei Gesicher. Eines ist das des Alterns und des Verfalls. Aber es gibt auch ein schönes Gesicht der Zeit: Die allgegenwärtige Evolution hin zum Komplexen. Evolution gibt es überall im Universum und sie wird angetrieben durch Energie. Unser Universum ist eine perfekte Bühne für die Entwicklung von Komplexität und Leben. Daher ist das Universum vermutlich voller Leben.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
Homepage: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '44:15', 'https://i.ytimg.com/vi/Dm_bcCWLE2g/hqdefault.jpg', 'https://www.youtube.com/watch?v=Dm_bcCWLE2g', 'de', 34237, '2025-11-25'),
(62, 'hfCkd9SFSfc', 'Was ist Zeit?', 'Zeit ist etwas sehr Rätselhaftes. Sie bestimmt unseren Alltag, aber trotzdem kann kaum jemand sagen, was Zeit eigentlich ist. Sie hat jedenfalls zwei Gesichter. Es gibt eine weniger schöne Seite der Zeit und eine wunderbare. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '41:35', 'https://i.ytimg.com/vi/hfCkd9SFSfc/hqdefault.jpg', 'https://www.youtube.com/watch?v=hfCkd9SFSfc', 'de', 72612, '2025-11-18'),
(62, 'fz8_MvYZRLs', 'Wie die Physik die Natur beschreibt', 'Die wichtigste Informationsquelle über das Universum ist das Licht. Es gehört zu den elektromagnetischen Wellen. Die vier Maxwellschen Gleichungen beschreiben die Eigenschaften der elektromagnetischen Naturkraft vollständig. Ich versuche einen Eindruck zu vermitteln, was es mit diesen Differentialgleichungen auf sich hat.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

----------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '51:04', 'https://i.ytimg.com/vi/fz8_MvYZRLs/hqdefault.jpg', 'https://www.youtube.com/watch?v=fz8_MvYZRLs', 'de', 21804, '2025-11-11'),
(62, 'eSVqRMDu1nQ', 'Was ist eine Differentialgleichung?', 'Auf unserer Reise zum Ende der Welt brauchen wir Einsteins Relativitätstheorie. Zentral sind dabei die Feldgleichungen, die die Krümmung der Raumzeit und Schwarze Löcher beschreiben. Es wäre gut, wenigstens etwas zu verstehen, wie die Physik versucht, mit Mathematik die Naturgesetze zu erfassen. Differentialgleichungen sind dabei zentral.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '51:15', 'https://i.ytimg.com/vi/eSVqRMDu1nQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=eSVqRMDu1nQ', 'de', 138145, '2025-11-04'),
(62, 'nEHzExwwTaA', 'Einsteins Weltformel einfach erklärt', 'Die bisher größte intellektuelle Leistung der Menschheit ist Einsteins Weltformel der allgemeinen Relativitätstheorie. Sie beschreibt Gravitationswellen und Schwarze Löcher. Es ist ein mathematisches Monster, aber ich versuche trotzdem, die Grundidee veranschaulichen.

00:00 Impressionen des Inhalts
03:54 Vorbeiflug am Schwarzen Loch
14:04 Einsteins Weltformel (nur mal anschauen)
19:55 Konsequenzen der Formel (Science Fiction)
22:49 Differentialgleichungen sind Formenfilter
26:03 Beispiel Schiefer Wurf (in aller Ruhe)
44:00 Differentialgleichung Schiefer Wurf
54:28 Differentialgleichung Federpendel
1:05:05 Die Einsteinschen Feldgleichungen
1:07:14 Zusammenfassung

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '1:10:44', 'https://i.ytimg.com/vi/nEHzExwwTaA/hqdefault.jpg', 'https://www.youtube.com/watch?v=nEHzExwwTaA', 'de', 66693, '2025-10-28'),
(62, '0y0Ovu3MPlM', 'Krümmung der Zeit?', 'Einsteins Allgemeine Relativitätstheorie ist unserem gesunden Menschenverstand fremd. Die Schwerkraft wird als Hineinziehen in Zonen langsamer vergehender Zeit erklärt und der Raum wird durch ein rotierendes massereiches Objekt mitgerissen. Das alles hört sich nach einem Science-Fiction-Film an und Einsteins Weltformel ist ein Mathematikmonster. Aber die Formel beschreibt die Welt in der wir leben.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '49:08', 'https://i.ytimg.com/vi/0y0Ovu3MPlM/hqdefault.jpg', 'https://www.youtube.com/watch?v=0y0Ovu3MPlM', 'de', 62825, '2025-10-21'),
(62, '5SDlruoXTa0', 'Was ist Schwerkraft?', 'Auf unserer Reise zum Ende der Welt trafen wir auf ein supermassives Schwarzes Loch im Zentrum unserer Milchstraße. Es besitzt eine übermächtige Schwerkraft und nicht einmal Licht kommt heraus. Was ist Schwerkraft überhaupt? Einstein sagt, es ist eine Krümmung der Raumzeit. Aber wohin krümmt es denn? In eine höhere Dimension?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '44:50', 'https://i.ytimg.com/vi/5SDlruoXTa0/hqdefault.jpg', 'https://www.youtube.com/watch?v=5SDlruoXTa0', 'de', 111029, '2025-10-14'),
(62, 'YqHdtv6NZ-s', 'Hawking-Strahlung einfach erklärt', 'Schwarze Löcher sind laut Stephen Hawking doch nicht ganz schwarz. Sie strahlen Wärme ab. Das folgt aus einer Kombination von Quantentheorie und Relativitätstheorie. Ein genialer Ansatz. Aber es fehlt noch die experimentelle Bestätigung. Im Video versuche ich, diese schwierige Physik verständlich zu erklären.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '45:38', 'https://i.ytimg.com/vi/YqHdtv6NZ-s/hqdefault.jpg', 'https://www.youtube.com/watch?v=YqHdtv6NZ-s', 'de', 33922, '2025-10-07')
ON DUPLICATE KEY UPDATE tree_id=VALUES(tree_id), titel=VALUES(titel), beschreibung=VALUES(beschreibung), kanal=VALUES(kanal), dauer=VALUES(dauer), thumbnail_url=VALUES(thumbnail_url), url=VALUES(url), sprache=VALUES(sprache), aufrufe=VALUES(aufrufe), veroeffentlicht=VALUES(veroeffentlicht);

-- Klima & Erde (34 Videos)
INSERT INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, thumbnail_url, url, sprache, aufrufe, veroeffentlicht) VALUES
(63, 'K9UnYgzZCEI', 'Wie es zur Dustbowl-Dürre in den USA kam', 'In den 1930er Jahren gab es in den USA eine Dürrekatastrophe, die einige Bundestaaten im mittleren Westen betraf. Millionen Menschen flüchteten aus der Region nach Westen. Was war die Ursache dieser Katastrophe? Kann sie in Zukunft vermieden werden?
------------
Videosammlung Grenzen-des-Wissens: www.physikforum.com 
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '34:39', 'https://i.ytimg.com/vi/K9UnYgzZCEI/hqdefault.jpg', 'https://www.youtube.com/watch?v=K9UnYgzZCEI', 'de', 18494, '2026-12-11'),
(63, 'a-oRhlT_zC8', 'Dürren: Die Entstehung der Sahara', 'Die vielleicht schlimmste Dürre der letzten Jahrtausende war die Entstehung der Sahara. Wenn wir 5000 Jahre zurückgehen, war die Zentralsahara eine lebensfreundliche Feuchtsavanne mit Flüssen und Seen. Heute ist es die größte Wüste der Erde. Wir konnte das passieren?

------------
Videosammlung: www.physikforum.com 
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '25:23', 'https://i.ytimg.com/vi/a-oRhlT_zC8/hqdefault.jpg', 'https://www.youtube.com/watch?v=a-oRhlT_zC8', 'de', 63461, '2026-12-04'),
(63, 'jQgOxeMQNoE', 'Warum die Klimabewegung in Deutschland so viel Einfluss hat', 'Aus Sicht der politisch neutralen Naturwissenschaft sind manche Verhaltensmuster der Klimabewegung unverständlich. Aber sie werden verständlich, wenn man sich mit den Ursprüngen der Bewegung beschäftigt. Es geht zurück auf die Romantik und die Idee des "Zurück zur Natur". Es wird dann auch verständlich, warum diese Bewegung gerade in Deutschland so fest verankert ist.
------------
Internetakademie: www.physikforum.com 
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '27:21', 'https://i.ytimg.com/vi/jQgOxeMQNoE/hqdefault.jpg', 'https://www.youtube.com/watch?v=jQgOxeMQNoE', 'de', 53687, '2026-11-29'),
(63, 'LrmGby3j9Eo', 'Geht es "nur" um das Klima?', 'Die Basis der Klimabewegung ist die Naturwissenschaft, genauer die Physik. Aber die Verhaltensmuster einiger Akteure der Klimabewegung passen nicht zu den für eine Naturwissenschaft typischen Verhaltensmustern und ethischen Normen. Wie kann man das verstehen?
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '20:40', 'https://i.ytimg.com/vi/LrmGby3j9Eo/hqdefault.jpg', 'https://www.youtube.com/watch?v=LrmGby3j9Eo', 'de', 39848, '2026-11-22'),
(63, 'UD8cJ-e2Sb8', 'Sind die Industriestaaten Schuld an der Klimaerwärmung?', 'Auf der aktuellen UN-Klimakonferenz 2026 fordern die Länder des globalen Südens von den Industriestaaten Milliardenzahlungen, weil die Industriestaaten maßgeblich an der Klimaerwärmung Schuld seien. Sie seien deshalb Schuld, weil sie schon so früh mit den Emissionen begonnen haben. Eine Teilschuld wird also unseren Urgroßeltern, Großeltern und Eltern zugewiesen. Aber stimmt das wirklich? Ist dieses damals emittierte CO2 immer noch in der Atmosphäre? 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '40:24', 'https://i.ytimg.com/vi/UD8cJ-e2Sb8/hqdefault.jpg', 'https://www.youtube.com/watch?v=UD8cJ-e2Sb8', 'de', 124225, '2026-11-20'),
(63, 'P8q1gcC22gU', 'Der uralte Baum im Gletscher', 'Ein Baumstumpf wurde gefunden, der nicht ins Bild passt. Er wuchs vor rund 10 000 Jahren in einer Höhe in den Alpen, in der er nach allem, was die Klimaforschung bisher dachte, nicht hätte wachsen können. Weil es viel zu kalt war. Er ist aber gewachsen. Es muss damals viel wärmer gewesen sein als bisher gedacht.
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '29:09', 'https://i.ytimg.com/vi/P8q1gcC22gU/hqdefault.jpg', 'https://www.youtube.com/watch?v=P8q1gcC22gU', 'de', 343922, '2026-11-13'),
(63, 'D_tbfH9Fsfg', 'Dürren in der Eiszeit?', 'Es wird erwartet, das mit steigender globaler Temperatur Stürme und Dürren zunehmen. Das ist auch durchaus plausibel. Umgekehrt sollte es in der letzten Eiszeit dann also feuchter und weniger windig gewesen sein? Über die letzte Eiszeit wissen wir ziemlich viel, weil es die Daten aus den Eisbohrkernen gibt. Und diese Daten sind sehr interessant.
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '22:18', 'https://i.ytimg.com/vi/D_tbfH9Fsfg/hqdefault.jpg', 'https://www.youtube.com/watch?v=D_tbfH9Fsfg', 'de', 81408, '2026-11-06'),
(63, 'MvdSBUW9SIo', 'Wie heiß kann es werden?', 'Eine globale Energiewende wird es vorerst nicht geben, denn die Fördermengen von Kohle, Gas und Erdöl kennen nur eine Richtung: nach oben. Das Gleiche gilt für die CO2 Emissionen. Der Treibhauseffekt wird sich also weiter verstärken. Kann es beliebig heiß werden? Oder gibt es eine Begrenzung?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '36:51', 'https://i.ytimg.com/vi/MvdSBUW9SIo/hqdefault.jpg', 'https://www.youtube.com/watch?v=MvdSBUW9SIo', 'de', 130163, '2026-07-14'),
(63, 'LAfFF6V8pW4', 'Windräder und Trockenheit: Gibt es einen Zusammenhang?', 'Es gibt eine zeitliche Korrelation zwischen dem enormen Ausbau der Windenergie in Deutschland und dem leichten Rückgang  (6-8%) der Niederschläge. Wir begeben uns auf die Suche nach Indizien, ob die Windräder etwas mit dem Rückgang der Niederschläge zu tun haben oder ob es eine zufällige Korrelation ist.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
Homepage: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '31:41', 'https://i.ytimg.com/vi/LAfFF6V8pW4/hqdefault.jpg', 'https://www.youtube.com/watch?v=LAfFF6V8pW4', 'de', 85241, '2026-07-10'),
(63, 'vt8j9ZDON3Y', 'Hitze, Trockenheit und Windräder', 'Eigentlich sollte es mit der Klimaerwärmung feuchter werden - sagt der Weltklimarat. Aber die Niederschläge in Deutschland haben anders als in den Nachbarländern seit der Jahrtausendwende leicht nachgelassen. Seit der Jahrtausendwende werden in Deutschland jede Menge Windräder aufgestellt. Gibt es da einen Zusammenhang?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '25:54', 'https://i.ytimg.com/vi/vt8j9ZDON3Y/hqdefault.jpg', 'https://www.youtube.com/watch?v=vt8j9ZDON3Y', 'de', 281151, '2026-07-07'),
(63, 'drRVnGC2RfU', 'Warum eine so extreme Hitzeperiode?', 'Ende Juni 2026 gab es bei uns eine extreme Hitzeperiode. Wie kam es dazu? Ist das das neue Normal oder wird es noch schlimmer? Wir werden sehen, dass es etwas mit den Wolken zu tun hat. Aber nicht nur.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '40:13', 'https://i.ytimg.com/vi/drRVnGC2RfU/hqdefault.jpg', 'https://www.youtube.com/watch?v=drRVnGC2RfU', 'de', 130949, '2026-07-03'),
(63, 'mPs8Kyny7mA', 'Hintergrundinformation zur Arbeit des Weltklimarats', 'Prof. Dr. Dr. h.c. Wolfgang Eberhardt war sowohl in den USA als auch in Europa in seiner aktiven Zeit in allerhand regierungsnahen Gremien zu den Themen Klima und Energie tätig. Im Interview berichtet er, wie und nach welchen Leitsätzen der Weltklimarat (IPCC) arbeitet. Es gibt ein Mission Statement der UN. Dieses Mission Statement sollten auch die Bürger in Deutschland kennen, denn es ist die Grundlage der IPCC Berichte und damit auch der deutschen Klimapolitik. Es betrifft jeden Einzelnen von uns.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '18:57', 'https://i.ytimg.com/vi/mPs8Kyny7mA/hqdefault.jpg', 'https://www.youtube.com/watch?v=mPs8Kyny7mA', 'de', 17351, '2026-06-19'),
(63, '1p_YBMUZ_es', 'Hitzetote und der drohende Klima-Notstand', 'Der Experimentalphysiker und ehemaliger Institutsleiter Prof. Dr. Dr. h.c. Wolfgang Eberhardt liefert im Interview Hintergrundwissen zur Frage der Hitzetoten und der Forderung von Karl Lauterbach, einen weltweiten medizinischen Klima-Notstand auszurufen. Denn das Klima stelle eine Gesundheitsgefahr für die Menschen dar und daher müsse die Klimaerwärmung über Notstandsverordnungen bekämpft werden. Im Unterschied zum Corona-Lockdown würde ein solcher Klima-Notstand vielleicht 50 Jahre andauern, meint Herr Eberhardt.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '14:28', 'https://i.ytimg.com/vi/1p_YBMUZ_es/hqdefault.jpg', 'https://www.youtube.com/watch?v=1p_YBMUZ_es', 'de', 26832, '2026-06-12'),
(63, 'rsak0bWa-fs', 'Versinken die Südseeinseln?', 'Es leuchtet unmittelbar ein. Inseln, die nur ein oder zwei Meter aus dem Meer ragen, werden bald versinken, weil der Meeresspeigel steigt. Aber wie haben die Korallenatolle den gewaltigen Meeresspiegelanstieg am Ende der letzten Eiszeit gemeistert? Und wieso liegen sie heute so dermaßen genau auf der Höhe des Meeresspiegels? 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '38:18', 'https://i.ytimg.com/vi/rsak0bWa-fs/hqdefault.jpg', 'https://www.youtube.com/watch?v=rsak0bWa-fs', 'de', 86032, '2026-06-07'),
(63, 'OldT8jEiXiA', 'Prof. W. Eberhardt widerlegt zwei Kipppunkte des Klimas', 'Die Angst vor der Klimaerwärmung wird in Deutschland durch die Annahme, es gäbe sognannte Umkipp-Punkte, verstärkt. Übersteigt die Erwärmung einen bestimmten Schwellwert, dann soll das Klima unwiederbringlich in einen Extremzustand abkippen - so die Vorhersage der Klimaforschung. Zwei der Kipppunkte haben wir näher untersucht. Das Ergebnis: Es gibt sie nicht.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '20:25', 'https://i.ytimg.com/vi/OldT8jEiXiA/hqdefault.jpg', 'https://www.youtube.com/watch?v=OldT8jEiXiA', 'de', 33249, '2026-06-05'),
(63, 'lBbwRSXHzh4', 'Ertrunkene Hitzetote?', 'Die Klimaerwärmung wird neu als Gesundheitsproblem umdefiniert und die Weltgesundheitsorganisation fordert einen weltweiten Klimanotstand. Notstand bedeutet, wir verlieren alle Rechte wie in der Pandemie. Hauptargument der WHO sind die Hitzetoten. Auch Opfer von Badeunfällen sind laut WHO Hitzetote, denn wenn es kalt ist, geht man nicht baden. Liest man aber die seriöse Fachliteratur, ergibt sich ein anderes Bild. Warum machen die WHO, Herr Lauterbach und die deutschen Medien so etwas?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '21:18', 'https://i.ytimg.com/vi/lBbwRSXHzh4/hqdefault.jpg', 'https://www.youtube.com/watch?v=lBbwRSXHzh4', 'de', 30938, '2026-05-31'),
(63, 'XK3rky7N4DY', 'Lauterbach und der Klima-Notstand', 'Unter Karl Lauterbach fordert die Weltgesundheitsorganisation (WHO) den Klima-Notstand auszurufen. Notstand bedeutet, dass wir unsere Bürgerechte verlieren und für die Dauer des Notstands in einer Art Diktatur leben. Im Gegensatz zur Corona-Pandemie wird es dieses Mal viele Jahrzehnte oder sogar Jahrhunderte andauern. Es ist der Griff der WHO und der zugehörigen Politiker zur absoluten Macht über die Menschheit.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '47:53', 'https://i.ytimg.com/vi/XK3rky7N4DY/hqdefault.jpg', 'https://www.youtube.com/watch?v=XK3rky7N4DY', 'de', 68410, '2026-05-24'),
(63, 'hmimWFhgheQ', 'Warum das Extremszenario 8.5 der Klimabewegung so wichtig war', 'Vor kurzem hat der Weltklimarat sein schlimmstes Szenario 8.5 zurückgezogen. Es wird so nicht stattfinden. Das Szenario war seit langem umstritten und Wissenschaftler außerhalb des Klimarats hatten den Rat schon vor Jahren aufgefordert es zurückzuziehen. Aber er tat es nicht. Denn das Extremszenario war die Grundlage der extremsten Forderungen der Klimabewegung.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '29:00', 'https://i.ytimg.com/vi/hmimWFhgheQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=hmimWFhgheQ', 'de', 53644, '2026-05-22'),
(63, 'Upc4k4bpXMw', 'Pressemeldung: 46 Klimaforscher rebellieren?', 'Eine Pressemeldung geistert durch das Internet: 46 Klimaforscher und Klimaforscherinnen sollen aus dem Weltklimarat ausgetreten sein. Stimmt das? Wer sind diese Menschen? Was sind ihre Gründe? Und was bedeutet das für Klima- und Energiepolitik in Deutschland und Europa?

0:00 Die seltsame Pressemeldung
02:15 Die 46 Personen
04:10 Klima: Die globale Situation
05:50 CO2-Emissionen weltweit
08:43 Prof. John Christy: Prognosen sind meist übertrieben
16:08 Prof. Judith Curry: Ihr sollte man zuhören
22:50 Prof. Richard Lindzen: Harvard und  MIT
26:48 Prof. Roger Pielke: IPCC als Cheerleader?
31:38 Übersicht
35:35 Meine Einschätzung
38:40 Ein extremes Beispiel 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '42:55', 'https://i.ytimg.com/vi/Upc4k4bpXMw/hqdefault.jpg', 'https://www.youtube.com/watch?v=Upc4k4bpXMw', 'de', 285784, '2026-05-15'),
(63, 'kjKVsf-MdGE', 'Klimaforschung gibt zu, übertrieben zu haben?', 'In der neuen Version der Zukunftsszenarien der Klimaforschung kommt das Extremszenario SSP5-8.5 nicht mehr vor. Die Autoren der entscheidenden Publikation geben zu, dass das Extremszenario nun nicht mehr plausibel erscheint. Das alte Extremszenario war die Grundlage der Horrormeldungen der Klimabewegung. Als Begründung für die Rücknahme geben sie aber nicht zu, dass das Szenario von Anfang an unrealistisch war. Sie geben andere Gründe an. Aber immerhin: Teile der Klimaforschung nehmen Abstand vom übertriebenen Klimahorror.

0:00 Einleitung
2:15 Die neue Version der Szenarien
4:01 Das alte Extremszenario: 130 Gt
8:19 Konzentration 1100 ppm und Temperatur 5  Grad
10:20 Jubelmeldungen
11:59 Das neue Extremszenario
13:10 Text der Rücknahme
13:34 Nur noch 80 Gt maximal
19:25 Nur noch 3,5 Grad
21:40 Nur noch 700 ppm
24:22 Fazit



*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '26:39', 'https://i.ytimg.com/vi/kjKVsf-MdGE/hqdefault.jpg', 'https://www.youtube.com/watch?v=kjKVsf-MdGE', 'de', 87473, '2026-05-03'),
(63, '0OHdwvFzWlk', 'Geht uns die Luft aus?', 'Bei der Verbrennung von Kohle, Erdöl und Erdgas entsteht Kohlendioxid und es wird Sauerstoff verbraucht. Geht uns also irgendwann der Sauerstoff aus, wenn wir alles verbrennen, was wir haben? Und wie hoch ist dann die CO2 Konzentration? Eine zu hohe CO2 Konzentration ist für uns toxisch. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '31:17', 'https://i.ytimg.com/vi/0OHdwvFzWlk/hqdefault.jpg', 'https://www.youtube.com/watch?v=0OHdwvFzWlk', 'de', 32343, '2026-04-10'),
(63, '4ADRMbXZ86c', 'Sollen wir noch Fliegen?', 'Fliegen schadet dem Klima. Aber Reisen hat auch Vorteile. Es verbindet die Menschen und baut Vorurteile ab. Totalitäre Systeme verbieten ihren Bürgern das Reisen, damit sie die Propaganda im eigenen Land nicht anzweifeln. Reisen in andere Länder senkt die Wahrscheinlichkeit von Kriegen. Es gilt abzuwägen, was wichtiger ist: 2,5 % der CO2 Emissionen einsparen oder etwas für die Völkerverständigung zu tun?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '13:17', 'https://i.ytimg.com/vi/4ADRMbXZ86c/hqdefault.jpg', 'https://www.youtube.com/watch?v=4ADRMbXZ86c', 'de', 9855, '2026-03-29'),
(63, 'JrC3eQEFITY', 'Inside IPCC: Zwischen Politik, Ideologie und Wahrheitssuche', 'Beim Ringen um die Szenarien, wie sich die globalen CO2 Emissionen in der Zukunft entwickeln werden, bleibt im Spannungsfeld zwischen Politik, Ideologie und Wissenschaft die Wahrheit manchmal auf der Strecke. Ein Insider berichtet, wie das schlimmste Szenario, das "Business as usual", entstanden ist. Wissenschaftler haben gefordert, dass es der IPCC zurücknimmt, aber es ist für Presse, Politik und NGOs zu attraktiv, als dass man zugeben würde, dass es reine Erfindung  ist. Für die Länder, die immer noch dieser Katastrophenrhetorik anhängen, sind die Folgen schlimm.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '45:19', 'https://i.ytimg.com/vi/JrC3eQEFITY/hqdefault.jpg', 'https://www.youtube.com/watch?v=JrC3eQEFITY', 'de', 64456, '2026-01-09'),
(63, 'JxzsMsrC1a4', 'Die Klimaforschung hat die Wellen vergessen', 'Lange haben sich Klimaforschung und Klimabewegung dagegen gestemmt, dass uns die großen natürlichen Senken helfen. Die Klimamodelle sagen eine niedrige und sich rasch erschöpfende CO2-Aufnahme durch die Ozeane voraus. Nun stellt sich heraus, dass die Klimaforschung die Tatsache, dass es Wellen gibt, ignoriert hat. Aber Wellen und Gasblasen steigern die CO2-Aufnahme! Wie kann es zu so einem Fehler kommen? Jedes Kind weiß, dass ein Ozean Wellen hat.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '21:19', 'https://i.ytimg.com/vi/JxzsMsrC1a4/hqdefault.jpg', 'https://www.youtube.com/watch?v=JxzsMsrC1a4', 'de', 124116, '2026-01-02'),
(63, '178TdPY_wXU', 'Die Geschichte vom Sterben des Eises', 'Es wird wärmer und die Gletscher in den Alpen verschwinden langsam. Die Klimabewegung entwirft Angstszenarien und behauptet, in den letzten Jahrtausenden habe es solche Klimaveränderungen nicht gegeben. Aber warum finden Forscher im abtauenden Eis in großer Höhe Baumstämme? Wuchsen dort oben Wälder? Dann muss es wärmer gewesen sein. Wann war das? 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '39:53', 'https://i.ytimg.com/vi/178TdPY_wXU/hqdefault.jpg', 'https://www.youtube.com/watch?v=178TdPY_wXU', 'de', 141219, '2025-12-19'),
(63, 'VZGgr3PzGtM', 'Warum ich zum Klimaleugner gemacht werde', 'Meine Lehrvideos zum Klima und die kritischen Analysen zur Klimabewegung haben mir den Titel "Klimaleugner" eingebracht. Es ist in deutschen Sprachgebrauch eine wüste Beschimpfung, weil es ähnlich klingt wie ein Wort zur finsteren Vergangenheit Deutschlands. Ich habe mich gefragt, warum mir das in Deutschland passiert. Es ist kein gutes Zeichen für das Land. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '34:34', 'https://i.ytimg.com/vi/VZGgr3PzGtM/hqdefault.jpg', 'https://www.youtube.com/watch?v=VZGgr3PzGtM', 'de', 98660, '2025-12-05'),
(63, 'A0pI6X5NkTw', 'Klima: Kurswechsel dringend notwendig?', 'Bill Gates war einer der Hauptakteure der Klimabewegung und beschwor den baldigen Untergang. Wir sollten sogar Vegetarier werden und nicht mehr fliegen. Natürlich nicht er selber, aber alle anderen. Und plötzlich sagt er: War nicht so gemeint. Kein Weltuntergang. Die, die ihm geglaubt haben, stehen jetzt im Regen. Allen voran die EU als letzte Bastion der radikalen Klimapolitik.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '14:50', 'https://i.ytimg.com/vi/A0pI6X5NkTw/hqdefault.jpg', 'https://www.youtube.com/watch?v=A0pI6X5NkTw', 'de', 48281, '2025-11-02'),
(63, 'KdYzo4-qZKo', 'Senkenmodell im Aufwind?', 'Nach dem Senkenmodell und dem Pariser Klimaschutzabkommen müssen wir nicht auf Absolut-Null mit unseren Emissionen reduzieren, sondern nur auf die Menge, die die Natur verarbeiten kann. Das ist unser Senkenmodell, das von der Klimabewegung abgelehnt wird. Nun gab es einen Artikel in der Neuen Züricher Zeitung, in dem steht, dass die Ozeansenke für uns wichtig sei. Weil sie uns hilft, das Klimaproblem in den Griff zu bekommen. Wird das Senkenmodell rehabilitiert?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMAPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '32:21', 'https://i.ytimg.com/vi/KdYzo4-qZKo/hqdefault.jpg', 'https://www.youtube.com/watch?v=KdYzo4-qZKo', 'de', 17807, '2025-10-26'),
(63, '1EOGNBKs9pg', 'Die Tagesschau erwähnt die Senken!', 'Über Jahre versuchten wir, die Bedeutung der natürlichen CO2-Senken der Öffentlichkeit näher zu bringen. Aber die Klimabewegung hat das bekämpft. Und nun sagt die Tagesschau, dass die Senken bis 2023 für uns wichtig waren! Die Tagesschau machte das nur, um zu zeigen, dass die Senken seit 2024 zu CO2 Schleudern geworden sind. Naja, letzteres ist eine der in Deutschland üblichen Panikmeldungen. Aber immerhin: Man gibt plötzlich zu, dass die Senken bis vorletztes Jahr wichtig waren. Das haben sie vorher nie zugegeben.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '28:18', 'https://i.ytimg.com/vi/1EOGNBKs9pg/hqdefault.jpg', 'https://www.youtube.com/watch?v=1EOGNBKs9pg', 'de', 41173, '2025-10-19'),
(63, '-TCldsu8AJ0', 'Panikmeldung: CO2 so stark angestiegen wie noch nie!', 'Durch die deutschsprachigen Medien läuft wieder eine Klima-Panikmeldung: Das CO2 ist in 2024 so stark angestiegen wie noch nie. Stimmt, aber da es im Mittel jedes Jahr ansteigt, kann man jedes Jahr diese Meldung verkünden und die Menschen in Dauerpanik halten. Aber warum? Man kann es nur vermuten.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '22:02', 'https://i.ytimg.com/vi/-TCldsu8AJ0/hqdefault.jpg', 'https://www.youtube.com/watch?v=-TCldsu8AJ0', 'de', 60167, '2025-10-17'),
(63, 'zpeY10TD2fw', 'Klima: Sind wir schuld?', 'Die Klimabewegung sieht in den Industrieländern die Hauptschuldigen an der Erwärmung. Daher müssen die Europäer am schnellsten ihre Emissionen reduzieren und drastische Einschränkungen hinnehmen. Inwiefern lässt sich diese Argumentation mit Zahlen belegen? Sind wir wirklich "schuld"?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMAPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '16:54', 'https://i.ytimg.com/vi/zpeY10TD2fw/hqdefault.jpg', 'https://www.youtube.com/watch?v=zpeY10TD2fw', 'de', 39058, '2025-09-07'),
(63, 'pcmwy2r1ERs', 'Kulturkampf um Klimaalagen', 'Klimaanlagen sind notwendig, um die sommerlichen Hitzewellen erträglicher zu machen. In südlichen Ländern sind sie allgegenwärtig. Aber in unseren Ländern will uns die Klimabewegung die Anlagen verbieten. Warum? Angesichts der sommerlichen Stromüberschüsse gibt es keinen sachlichen Grund. Was geschieht hier gerade?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '19:33', 'https://i.ytimg.com/vi/pcmwy2r1ERs/hqdefault.jpg', 'https://www.youtube.com/watch?v=pcmwy2r1ERs', 'de', 19351, '2025-08-31'),
(63, 'E7YouYiOGVE', 'Klimawende in den USA', 'Eine neue Studie des Departments of Energy in Washington bemüht sich um eine Trennung von Ideologie und Wissenschaft beim Thema Klima. Diese Richtungsänderung der Klima- und Energiepolitik der USA bedeutet, dass Europa noch weiter zurückfallen wird, wenn es sich nicht auch von der radikalen Klima-Ideologie lossagt und zurück zur Vernunft findet.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '50:36', 'https://i.ytimg.com/vi/E7YouYiOGVE/hqdefault.jpg', 'https://www.youtube.com/watch?v=E7YouYiOGVE', 'de', 48503, '2025-08-24'),
(63, 'KREipv1vyC0', 'Schönheit oder wie Windräder Regionen verarmen lassen', 'Es gibt einen engen Zusammenhang zwischen Schönheit und Wohlstand, der auch für Landschaften gilt. Über die Schönheit der Windräder gehen die Meinungen auseinander. Aber letztendlich finden die meisten Menschen eine natürliche Landschaft schön. Regionen, die ihre Landschaft einer Ideologie opfern, laufen Gefahr zu verarmen. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '36:23', 'https://i.ytimg.com/vi/KREipv1vyC0/hqdefault.jpg', 'https://www.youtube.com/watch?v=KREipv1vyC0', 'de', 46801, '2025-08-17')
ON DUPLICATE KEY UPDATE tree_id=VALUES(tree_id), titel=VALUES(titel), beschreibung=VALUES(beschreibung), kanal=VALUES(kanal), dauer=VALUES(dauer), thumbnail_url=VALUES(thumbnail_url), url=VALUES(url), sprache=VALUES(sprache), aufrufe=VALUES(aufrufe), veroeffentlicht=VALUES(veroeffentlicht);

-- Leben & Evolution (4 Videos)
INSERT INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, thumbnail_url, url, sprache, aufrufe, veroeffentlicht) VALUES
(64, 'Y8EW9mnf0_s', 'Wie kommen die Bausteine des Lebens in die Asteroiden?', 'In den Asteroiden wurden inzwischen alle wichtigen Bausteine des Lebens nachgewiesen. Aber wie kamen sie dorthin? Stammt das Leben letztlich aus dem Kosmos?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '42:03', 'https://i.ytimg.com/vi/Y8EW9mnf0_s/hqdefault.jpg', 'https://www.youtube.com/watch?v=Y8EW9mnf0_s', 'de', 16355, '2026-04-07'),
(64, 'Ht6GW90uT50', 'Dem Ursprung des Lebens im Universum auf der Spur', 'Kohlenstoff ist das Element des Lebens. Er entsteht in Fusionsprozessen im Innern von Sternen. Aber reiner Kohlenstoff ist für das Leben unbrauchbar. Heute wissen wir, dass ein großer Teil des Kohlenstoffs im Universum in der Form von organischen Verbindungen, sogenannten "PAHs", vorliegt. Man findet sie sogar in anderen Galaxien. Sind sie die Vorstufe des Lebens? Wenn ja, dann gibt es überall Leben, denn es gibt überall PAHs.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '41:08', 'https://i.ytimg.com/vi/Ht6GW90uT50/hqdefault.jpg', 'https://www.youtube.com/watch?v=Ht6GW90uT50', 'de', 29675, '2026-03-31'),
(64, 'hTRP94vomvA', 'Wie das Leben entstanden sein könnte - überall', 'Lange hat die Wissenschaft gerätselt, wie das Leben auf der Erde entstanden sein könnte. Seit rund zwei Jahren klärt sich das Bild und es ist sensationell. Wenn die neuesten Erkenntnisse richtig sind, gibt es überall im Universum Leben.

00:00 Einführung
03:12 Bausteine des Lebens (Nukleinbasen) kamen aus dem Weltall
07:49 Zucker und Phosphat kamen auch aus dem Weltall
11:30 Das Leben selbst kam nicht aus dem Weltall
10:01 Eine kontinuierliche Evolution beginnend bei einfachen Molekülen
20:00 Die RNA Welt
21:08 Die Ursuppe
23:26 Wie es losgegangen sein könnte
27:08 Das erste Lebewesen
32:40 Ein Modell der Umwelt der Urzeit

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
FACEBOOK: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '40:45', 'https://i.ytimg.com/vi/hTRP94vomvA/hqdefault.jpg', 'https://www.youtube.com/watch?v=hTRP94vomvA', 'de', 39047, '2026-03-24'),
(64, 'IdwcAuCLNP8', 'Epigenetik: Wie uns die Natur auf Krieg oder Frieden vorbereitet', 'Unser Erbgut enthält unseren grundsätzlichen Bauplan. Es ändert sich nur sehr langsam und kann auf rasche Veränderungen unser Umwelt nicht reagieren. Aber die Natur hat einen Trick, mit dem sie Lebewesen rasch auf eine neue Umgebung vorbereiten kann. Gene können an oder abgeschaltet werden. Wir haben Gen-Sätze für verschiedene Umgebungen. Wird beispielsweise Kampfbereitschaft benötigt, werden die entsprechenden Gene aktiviert und nicht mehr benötigte Eigenschaften zurückgefahren. Die Prägung ist erblich und hält für 2-3 Generationen an.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '27:57', 'https://i.ytimg.com/vi/IdwcAuCLNP8/hqdefault.jpg', 'https://www.youtube.com/watch?v=IdwcAuCLNP8', 'de', 23661, '2025-09-15')
ON DUPLICATE KEY UPDATE tree_id=VALUES(tree_id), titel=VALUES(titel), beschreibung=VALUES(beschreibung), kanal=VALUES(kanal), dauer=VALUES(dauer), thumbnail_url=VALUES(thumbnail_url), url=VALUES(url), sprache=VALUES(sprache), aufrufe=VALUES(aufrufe), veroeffentlicht=VALUES(veroeffentlicht);

-- Gesellschaft & Politik (39 Videos)
INSERT INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, thumbnail_url, url, sprache, aufrufe, veroeffentlicht) VALUES
(65, 'hImqGARgWWU', 'Bandmauer und Willkommenskultur', 'Geschätzte 15 Millionen Menschen befinden sich hinter der Brandmauer. Begründung: Unvereinbarkeit der Werte. Gleichzeitig werden Migranten und Flüchtlinge aus allen Ländern der Welt kommen geheißen - ohne nach ihren Werten zu fragen. Im Licht der Romantik eines Jean-Jacques Rousseau und Caspar David Friedrich wird dieses Verhalten verständlich. 

------------
Videosammlung: www.physikforum.com
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '06:38', 'https://i.ytimg.com/vi/hImqGARgWWU/hqdefault.jpg', 'https://www.youtube.com/watch?v=hImqGARgWWU', 'de', 26280, '2026-12-06'),
(65, 'ZGnjYfxSjL0', 'German Angst: Atom, Klima, KI', 'Interview mit Prof. Dr. Eduard Heindl. Es geht um die deutsche Angst vor der künstlichen Intelligenz, vor dem Klima, vor Nano und vor so vielen anderen Dingen. Die Angst ist ein Grund für den Niedergang. Aber warum haben die Deutschen so viel Angst?

0:00 Ganteför: Angst als Ursache des Niedergangs?
6:08 Wer ist Prof. Heindl ?
9:52 Neuronale Netze und KI
11:23 Kann die KI intelligent werden ?
14:05 Angst vor der KI ?
21:08 Welche Intention verfolgt Herr Heindl mit seinem Youtube Kanal?
28:04 ANGST: Welche Bedeutung in Deutschland ?
30:04 Verlustängste der Deutschen
34:28 Licht der Vernunft weicht der Angst
38:10 Wenn der Bildung fehlt: Angst
43:00 Bürokratie als Auswuchs der Angst
44:30 Angst als Business Modell
45:15 Angst als Machtwerkzeug
46:05 Angst als Erziehungsinstrument

Bibliothek aller Videos: www.physikforum.com

------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '50:26', 'https://i.ytimg.com/vi/ZGnjYfxSjL0/hqdefault.jpg', 'https://www.youtube.com/watch?v=ZGnjYfxSjL0', 'de', 38450, '2026-11-27'),
(65, 'XToO0vxKzzY', 'Kollision mit der Realität', 'Die Klimakonferenz ist gescheitert. Eigentlich ist die Klimabewegung sogar grundsätzlich gescheitert. Ich habe im letzten Sommer ein Buch zum Scheitern der Klimabewegung geschrieben, weil ich es habe kommen sehen. Es gibt darin eine Analyse der Gründe für das Scheitern. Und ich zeige einen Weg auf, was wir als Menschheit jetzt noch machen können.
------------
Homepage: www.physikforum.com
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '19:47', 'https://i.ytimg.com/vi/XToO0vxKzzY/hqdefault.jpg', 'https://www.youtube.com/watch?v=XToO0vxKzzY', 'de', 51456, '2026-11-23'),
(65, '8NasZkFX1Fw', 'Was unsere Gesellschaft aus der Physik lernen kann', 'Evolution ist ein Naturgesetz in der belebten und der unbelebten Natur, dem sich auch die menschlichen Gesellschaften nicht entziehen können. Evolution basiert auf Mutation und Selektion. Übersetzt in unsere Gesellschaft bedeutet es ein Wechselspiel von Innovation und Wettbewerb. Eine Gesellschaft, der sich dem Wettbewerb verschließt, wird über kurz oder lang verschwinden. Das Video ist eine Neuaufnahme eines Vortrags vor Unternehmern anlässlich der Verleihung eines Innovationspreises an den Referenten.

Video wurde gekürzt, um versehentliche Verstöße gegen die Community-Richtlinien zu vermeiden. 

0:00 Einleitung
1:34 Teil 1: Physik
5:39 Grundprinzip Evolution
11:26 Evolution des Universums
14:10 Dreiklang Evolution - Entropie - Energie
14:42 Innovation und Selektion
17:15 Teil2: Unternehmen
17:56 Stillstand bedeutet Niedergang
21:12 Nur Energie ermöglicht Evolution
23:48 Beispiel China
26:03 Der alte Vorteil des Westens
30:40 Schlussfolgerungen für uns
35:55 Wie Krisen bewältigen
43:08 Was Bürger im Staat eigentlich brauchen
45:31 The Future is wide open

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '47:06', 'https://i.ytimg.com/vi/8NasZkFX1Fw/hqdefault.jpg', 'https://www.youtube.com/watch?v=8NasZkFX1Fw', 'de', 41613, '2026-11-10'),
(65, 'dZxYf1q1TWo', 'Der Niedergang und die Plünderung Roms', 'Drei Faktoren waren maßgeblich für das Ende des Römischen Reiches verantwortlich: Die Völkerwanderung, die überbordende Ausgabenlast des Staates und die Überbürokratisierung. Das Ende kam 476 n.Chr. durch die Übernahme Italiens durch die zugewanderten Germanen.

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '42:24', 'https://i.ytimg.com/vi/dZxYf1q1TWo/hqdefault.jpg', 'https://www.youtube.com/watch?v=dZxYf1q1TWo', 'de', 175864, '2026-10-23'),
(65, 'T4iog-Be9yw', 'Was ist der Westen? Rubios Rede in Athen', 'Am 7. Oktober 2026 hielt der Außenminister der USA, Marco Rubio, eine Rede in Athen. Er definierte, was der Westen ist und was den Westen ausmacht. Der Westen und insbesondere Europa stehen an einem Scheideweg: Man könne sich für einen weiteren Abstieg entscheiden oder für eine Rückbesinnung auf die alten Werte der Demokratien des antiken Griechenlands. Im Video wird der Inhalt der Rede in möglichst verständlichen Worten wiedergegeben. Das Video wurde produziert, weil auch nach Meinung des Referenten Europa an einer historischen Weggabelung steht.

------------
HOMEPAGE: hwww.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '30:11', 'https://i.ytimg.com/vi/T4iog-Be9yw/hqdefault.jpg', 'https://www.youtube.com/watch?v=T4iog-Be9yw', 'de', 112808, '2026-10-16'),
(65, 'PTYJhn1HE34', 'Warum ist China so viel erfolgreicher als Deutschland?', 'Deutschland verliert an Wettbewerbsfähigkeit und erleidet eine Deindustrialisierung. In China geschieht das Gegenteil. Im Video werden mögliche Ursachen diskutiert. Wird es gelingen den Abwärtstrend in Deutschland zu stoppen und umzukehren? Aber dazu muss man verstehen, was die Ursachen sind.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '36:08', 'https://i.ytimg.com/vi/PTYJhn1HE34/hqdefault.jpg', 'https://www.youtube.com/watch?v=PTYJhn1HE34', 'de', 46977, '2026-07-17'),
(65, 'h9tzVTivSL8', 'Vier Fragen eines Freundes aus Asien an Deutschland', 'Eine Podiumsdiskussion zur Deutschen Energiewende erinnerte mich an Fragen, die mir ein Freund aus Malaysia bei meinem Besuch dort im Februar 2026 gestellt hatte. Vier der verblüffenden einfachen Fragen sind mir im Gedächtnis geblieben. Ich weiß auf keine eine Antwort.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
FACEBOOK: https://www.facebook.com/Gerd.Gantefoer
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '11:15', 'https://i.ytimg.com/vi/h9tzVTivSL8/hqdefault.jpg', 'https://www.youtube.com/watch?v=h9tzVTivSL8', 'de', 26816, '2026-06-21'),
(65, 'GUhkXF6QydU', 'Wikipedia: Lexikon oder Mobbingplattform?', 'Vor einigen Jahren habe ich entsetzt festgestellt, dass es eine Wikipediaseite über mich gibt. Zu Anfang standen ganz schlimme Dinge darin. Nach Protesten von mir wurde es ein wenig besser, aber diese Seite schadet mir bis heute ungeheuer. Die Seite wird von meinen Gegnern betrieben und die meisten Versuche, etwas Positives hineinzuschreiben, scheitern. Tatsächlich verbietet Wikipedia ausdrücklich den betroffenen lebenden Personen, sich zu verteidigen. Ein Angeklagter darf sich auf Wikipedia nicht verteidigen! Er darf kein Gegenstatement zu seiner Person machen und er darf keine Richtigstellung der Behauptungen über seine Person machen. Das Verbot einer Verteidigung ist ein typisches Merkmal eines Unrechtsregimes.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '21:51', 'https://i.ytimg.com/vi/GUhkXF6QydU/hqdefault.jpg', 'https://www.youtube.com/watch?v=GUhkXF6QydU', 'de', 29671, '2026-05-29'),
(65, 'iptPGD3DKXc', 'Der Multikulti-Irrtum', 'Eine Multikulti-Gesellschaft kann erfolgreich sein, aber sie kann auch verarmen. Das zeigt ein Vergleich von sechs Ländern: Zwei Länder mit homogener Einwohnerschaft, zwei Länder mit extrem hohem Ausländeranteil, aber kontrollierter Einwanderung, und zwei Ländern mit offenen Grenzen. Es zeigt sich, dass die Frage nicht Multikulti oder Nicht-Multikulti ist, sondern dass drei andere Faktoren über den Erfolg oder Misserfolg eines Landes entscheiden. Durch die KI wird sich die Problematik verschärfen. Ländern, die das nicht verstehen, droht die Massenarbeitslosigkeit.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '37:58', 'https://i.ytimg.com/vi/iptPGD3DKXc/hqdefault.jpg', 'https://www.youtube.com/watch?v=iptPGD3DKXc', 'de', 63761, '2026-05-08'),
(65, 'Am_UmFwmYuw', 'Wie können wir den Niedergang aufhalten?', 'Europa und allen voran Deutschland befinden sich in einer Abwärtsspirale. Experten diskutieren vorwärts und rückwärts, was man theoretisch gegen einen weiteren Abstieg machen könnte. Aber es gibt Länder, die in der Praxis gezeigt haben, wie es geht. Singapur ist ein solches Land. Es ist ein kleiner und überschaubarer Stadtstaat. Was es tut, ist auch für uns relevant, denn der große Nachbar China geht einen ähnlichen Weg. Aber bleiben wir bei Singapur: Können wir von Singapur etwas lernen?

0:00 Einleitung
1:42 Das Naturgesetz der Evolution
3:53 Zootiere und Topfpflanzen
5:49 Topfpflanzenmentalität in Deutschland
9:55 Lebensgrundlagen eines Staates
11:08 Kann Deutschland ohne Export überleben?
13:33 Es gibt einen Weg!
14:30 Impressionen aus Singapur
24:52 Die zentrale Frage: Wollen wir das?
29:55 Der Weg Singapurs im Detail
35:23 Das politische System Singapurs
40:53 Wie den Niedergang in Deutschland aufhalten?
44:12 NGOs, Parteien und Medien
46:40 Was würde das für jeden einzelnen von uns bedeuten?
48:38 Wenn man es nicht macht: Inflation, Verarmung, Zerfall


*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '51:32', 'https://i.ytimg.com/vi/Am_UmFwmYuw/hqdefault.jpg', 'https://www.youtube.com/watch?v=Am_UmFwmYuw', 'de', 33793, '2026-05-01'),
(65, 'XW0M7UbDQIo', 'Singapur, Schweiz, Deutschland: Wo stehen wir?', 'Singapur ist heute eines der erfolgreichsten Länder der Welt. Was macht Singapur richtig? Wie vergleichen sich die Schweiz, Deutschland und Österreich mit diesem südostasiatischen Stadtstaat?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '35:48', 'https://i.ytimg.com/vi/XW0M7UbDQIo/hqdefault.jpg', 'https://www.youtube.com/watch?v=XW0M7UbDQIo', 'de', 11612, '2026-04-24'),
(65, 'Vf_lVbVQsvA', 'Nationen ohne sozialen Zusammenhalt werden untergehen', 'Der soziale Zusammenhalt in den westlichen Gesellschaften schwindet. Teile der eigenen Bürgerschaft werden stärker angefeindet als die wirklichen Gegner der westlichen Kultur. Nationen ohne sozialen Zusammenhalt haben langfristig keine Chance. Die Frage ist, wie der gesellschaftliche Zerfall aufgehalten werden kann. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
Homepage: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '29:49', 'https://i.ytimg.com/vi/Vf_lVbVQsvA/hqdefault.jpg', 'https://www.youtube.com/watch?v=Vf_lVbVQsvA', 'de', 12018, '2026-04-17'),
(65, 'r-FjGK2P_NY', 'Griff zu den Sternen oder Abend des Abendlandes?', 'Der Mensch unterscheidet sich von Tier dadurch, dass er Visionen hat. Grundlage moderner Visionen ist die Naturwissenschaft und sie entstand im christlichen Abendland. Aber hat Europa noch Visionen, die über das bloße Existieren hinausgehen? Oder geschieht die Zukunft in Asien?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '34:04', 'https://i.ytimg.com/vi/r-FjGK2P_NY/hqdefault.jpg', 'https://www.youtube.com/watch?v=r-FjGK2P_NY', 'de', 14609, '2026-04-03'),
(65, '4giqQ-YiUAg', 'China: Die neue Supermacht ?', 'Das wirkliche China unterscheidet sich stark von dem, was die deutschsprachigen Medien über das Land berichten. Auf meiner letzten Asienreise lernte ich nochmals sehr viel über das Land und seine Bewohner. Ich kann den Bürgern in Deutschland, der Schweiz und Österreich nur raten, selber in Länder wie China, die USA oder Osteuropa zu fahren und mit den Menschen dort zu reden.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '36:40', 'https://i.ytimg.com/vi/4giqQ-YiUAg/hqdefault.jpg', 'https://www.youtube.com/watch?v=4giqQ-YiUAg', 'de', 67183, '2026-03-27'),
(65, 'Vff9NOl2RWU', 'Wie ein Manager aus Südostasien Deutschland sieht', 'Manchmal ist es hilfreich, eine Aussicht auf die eigenen Probleme zu erhalten. Auf meiner Reise durch Südostasien traf ich einen Physiker und unterhielt mich mit ihn unter anderem über Deutschland. Er hatte einen bestechend klaren Blick auf die Lage des Landes und gab eine Zukunftsprognose ab. Er scheint recht zu behalten.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www. gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '23:42', 'https://i.ytimg.com/vi/Vff9NOl2RWU/hqdefault.jpg', 'https://www.youtube.com/watch?v=Vff9NOl2RWU', 'de', 68223, '2026-03-21'),
(65, 'bb3iy_x7cWA', 'Auswandern?', 'Eine zunehmende Zahl von Bürgern im deutschsprachigen Raum denken über Auswandern nach. Die Gründe sind vielfältig: Man fühlt sich nicht mehr zu Hause, die Abgabenlast ist zu hoch oder das Leben ist zu teuer geworden. Länder wie Malaysia werben um Zuwanderer aus Europa. Auch Pensionäre. Wie wäre das Leben dort für jemanden aus Deutschland, der Schweiz oder Österreich?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '27:28', 'https://i.ytimg.com/vi/bb3iy_x7cWA/hqdefault.jpg', 'https://www.youtube.com/watch?v=bb3iy_x7cWA', 'de', 20483, '2026-03-15'),
(65, 'UNJHcobOo-w', 'Europa: Eine Bestandsaufnahme', 'Europa und speziell der deutschsprachige Raum scheinen einem Zyklus zu folgen, der in den Niedergang und letztlich sogar wieder zum Krieg führen könnte. Einige Anzeichen deuten darauf hin, zum Beispiel der Glaube an das baldige Vergehen der Menschheit durch die Klimaerwärmung. Lässt sich der Niedergang Europas aufhalten und wollen es die Bürger überhaupt?  

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '57:21', 'https://i.ytimg.com/vi/UNJHcobOo-w/hqdefault.jpg', 'https://www.youtube.com/watch?v=UNJHcobOo-w', 'de', 84911, '2026-02-27'),
(65, 'GtQuZfRgB9c', 'Welchen Weg wird Europa gehen?', 'Europa muss sich nun entscheiden, mit wem es gemeinsam in die Zukunft gehen will. Soll es sich in Richtung Islam orientieren, der mächtigsten Bevölkerungsgruppe der Erde? Oder wäre die neue Weltmacht China ein geeigneter Kooperationspartner, um die Probleme der Zukunft zu meistern? Oder kann es alleine in der neuen Weltordnung bestehen? Der Außenminister der USA, Marco Rubio, hat in einer Rede auf der Münchner Sicherheitskonferenz Europa noch einmal eine Verlängerung der alten Partnerschaft angeboten, um gemeinsam die Werte des Westens zu definieren und zu verteidigen. Aber will Europa überhaupt noch "westlich" sein? Und wenn nicht, was will es dann sein?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '41:53', 'https://i.ytimg.com/vi/GtQuZfRgB9c/hqdefault.jpg', 'https://www.youtube.com/watch?v=GtQuZfRgB9c', 'de', 25431, '2026-02-20'),
(65, 'eKMpiVafWuY', 'Gelten Naturgesetze auch für menschliche Gemeinschaften?', 'Im Gegensatz zu China und den USA verstoßen die EU und besonders heftig Deutschland gegen zwei uralte Naturgesetze. Es ist das Gesetz der Herde und das verallgemeinerte Evolutionsgesetz. Gegen das Gesetz der Herde kann man vielleicht eine Weile straflos verstoßen, aber nicht gegen das verallgemeinerte Evolutionsgesetz. Trotzdem kann man es versuchen. Vielleicht macht die Natur eine Ausnahme.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMAPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '24:53', 'https://i.ytimg.com/vi/eKMpiVafWuY/hqdefault.jpg', 'https://www.youtube.com/watch?v=eKMpiVafWuY', 'de', 19061, '2026-02-13'),
(65, '-TdIsagCPZE', 'Pol Pot, Mao, Stalin - alle gegen Bildung', 'In Deutschland zerfällt das Bildungssystem. Hat das etwas mit dem eher linken politischen Mainstream zu tun? Tatsache ist jedenfalls, dass die Ur-Kommunisten alle massiv gegen Bildung waren.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '17:13', 'https://i.ytimg.com/vi/-TdIsagCPZE/hqdefault.jpg', 'https://www.youtube.com/watch?v=-TdIsagCPZE', 'de', 38044, '2026-02-06'),
(65, 'Zyg0TBsuSBY', 'Donald Trump am WEF: Was er wirklich sagte', 'Donald Trump hat am WEF in Davos eine sehr wichtige Rede gehalten. Es geht darum, wie sich der Westen weiterentwickeln wird und welche Rolle Europa dabei spielen wird. Die Frage ist: Europa - Quo Vadis? Geht es weiter in Richtung Islam? Wird es langsam von China übernommen? Wird es von Russland besiegt? Findet es zurück zur Freundschaft mit den USA? Oder will es alleine versuchen in der neuen Weltordnung zu bestehen?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '33:03', 'https://i.ytimg.com/vi/Zyg0TBsuSBY/hqdefault.jpg', 'https://www.youtube.com/watch?v=Zyg0TBsuSBY', 'de', 52661, '2026-01-30'),
(65, 'ZfBnL2jiw0g', 'Was tun, wenn Prognosen nicht eintreten?', 'Vor über 20 Jahren sagte ein fernsehprominenter Klimaforscher voraus, dass es bei uns bald keinen Schnee mehr geben würde, weil es wärmer wird. Das leuchtete ein. Heute sagen manche Klimaforscher und Klimaforscherinnen das Gegenteil voraus: Gerade weil es wärmer wird, gibt es mehr Schnee. Jedenfalls ab und zu. Was ist denn nun richtig?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '14:43', 'https://i.ytimg.com/vi/ZfBnL2jiw0g/hqdefault.jpg', 'https://www.youtube.com/watch?v=ZfBnL2jiw0g', 'de', 41161, '2026-01-23'),
(65, 'Ex3hxA4l6kQ', 'Der Trick der Sklavenhalter', 'Als die Sklaverei in den USA abgeschafft wurde, haben sich die Sklavenhalter etwas Neues einfallen lassen: Sie schraubten die Kosten für Wohnen und Lebensmittel so hoch, so dass die Menschen durch die Verschuldung gleich wieder in die Abhängigkeit gerieten. Das haben wir heute wieder: Die Kosten für Dinge, auf die wir nicht verzichten können, werden durch politische Entscheidungen massiv hochgetrieben. Es gefährdet die Demokratie.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '24:39', 'https://i.ytimg.com/vi/Ex3hxA4l6kQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=Ex3hxA4l6kQ', 'de', 119317, '2026-01-16'),
(65, 'AKthTEAfGGk', 'Die Fragmentation der Moral', 'Im deutschen Sprachraum sind die Debatten über das, was richtig ist und was falsch ist, voller Widersprüche. Wie kommen die Akteure mit diesen Widersprüchen zurecht? Mir kommt es vor wie ein Rückfall in eine Zeit vor der Aufklärung. Die Menschen werden in die In-Group (wir) und die Out-Group (die anderen) geteilt. Auf die Out-Group werden die hohen Moralansprüche nicht angewendet. Eine solche Teilung ist falsch, denn sie öffnet der Willkür Tür und Tor. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '14:31', 'https://i.ytimg.com/vi/AKthTEAfGGk/hqdefault.jpg', 'https://www.youtube.com/watch?v=AKthTEAfGGk', 'de', 16374, '2025-12-26'),
(65, 'faojpNlZjPo', 'Wie den Niedergang aufhalten?', 'Deutschland befindet sich im Niedergang. Der gesellschaftliche Zusammenhalt bröckelt, die demokratischen Prinzipien nimmt kaum noch jemand ernst, die De-Industrialisierung ist in vollem Gange und die Freiheit der Bürger wird durch eine explodierende Bürokratie demontiert. Die USA halten Deutschland für einen Sanierungsfall. Für die Bürger bedeutet es Verarmung. Die großen Gemeinschaftseinrichtungen sind gefährdet: Bildung, Infrastruktur, Altersversorgung, Gesundheitsversorgung, Sozialhilfe. Tatsächlich ist es Teil eines Zyklus, den viele Hochkulturen durchlaufen haben. Die Frage ist, ob Deutschland es bis zum bitteren Ende durchleben muss.

------------
FACEBOOK: https://www.facebook.com/Gerd.Gantefoer
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '45:21', 'https://i.ytimg.com/vi/faojpNlZjPo/hqdefault.jpg', 'https://www.youtube.com/watch?v=faojpNlZjPo', 'de', 34620, '2025-12-12'),
(65, 'vVfk9W5vBkI', 'Wie die Bürokratie den Menschen gängelt', 'In der EU und in Deutschland werden jedes Jahr Hunderte von Gesetzen, Regulierungen und Verboten erlassen. Es werden immer mehr und immer mehr und immer mehr. Die Menschen werden zwischen Verboten, Regulierungen und Gesetzen einzwängt.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '36:37', 'https://i.ytimg.com/vi/vVfk9W5vBkI/hqdefault.jpg', 'https://www.youtube.com/watch?v=vVfk9W5vBkI', 'de', 25606, '2025-11-28'),
(65, '1y8KE13y1l8', 'Machtanspruch der Eliten', 'Unsere natürliche Staatsform ist die Diktatur. Jeder von uns möchte herrschen, überwachen und sich als der bessere Mensch fühlen. Diese animalischen Urtriebe haben wir von unseren Vorfahren geerbt. Sie bedrohen ständig die moderne Demokratie. Heute sind sie wieder im Kommen. Für uns normale Bürger gilt wieder: Freedom doesn´t come for free. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '30:32', 'https://i.ytimg.com/vi/1y8KE13y1l8/hqdefault.jpg', 'https://www.youtube.com/watch?v=1y8KE13y1l8', 'de', 36703, '2025-11-21'),
(65, '6CdS-NqKDIw', 'Niedergang einer Hochkultur', 'Viele Bürger haben heute das Gefühl des Niedergangs. Das ist nicht schön, aber es ist schon oft passiert: Kulturen erlebten einen Aufstieg, eine Hochphase und dann einen Niedergang. Denn während der Hochphase vergessen die Menschen, wie es zu ihrem Wohlstand gekommen ist.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMAPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '37:28', 'https://i.ytimg.com/vi/6CdS-NqKDIw/hqdefault.jpg', 'https://www.youtube.com/watch?v=6CdS-NqKDIw', 'de', 93835, '2025-11-14'),
(65, 'x3rbd7R0aE4', 'Angst, Arroganz und Ammaßung', 'Viele Bürger haben ein Gefühl des Niedergangs. Es gibt mehrere Gründe dafür. Ein Grund ist kollektive Angst gepaart mit Arroganz der Eliten. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '34:24', 'https://i.ytimg.com/vi/x3rbd7R0aE4/hqdefault.jpg', 'https://www.youtube.com/watch?v=x3rbd7R0aE4', 'de', 41684, '2025-11-07'),
(65, 'DPxhUByUCUc', 'Stadtbilddebatte: Es geht um viel mehr', 'Die Stadtbilddebatte in Deutschland ist ein skurriles Phänomen des Zeitgeistes. Es geht um viel mehr als nur ein Unsicherheitsgefühl. Dazu ein Blick in andere Länder.
00:00 Bundeskanzler Merz
03:07 Stadtbild in den USA
06:21 Opiumkriege China
08:40 Bandenkriege in Brasilien
11:50 Gewaltland Schweden
16:14 Gewalt gegen Frauen in Österreich

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMAPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '27:02', 'https://i.ytimg.com/vi/DPxhUByUCUc/hqdefault.jpg', 'https://www.youtube.com/watch?v=DPxhUByUCUc', 'de', 36835, '2025-10-31'),
(65, 'eyjtgeP9Bmg', 'Singapur oder Venezuela: Welchen Weg wollen wir gehen?', 'Unsere Länder stehen am Scheideweg: Gehen wir den Weg Singapurs, das sich klar gegen Gewalt und Kriminalität entschieden hat. Oder gehen wir den Weg Südamerikas. Drogen, Bandenkriminalität, Mord, Erpressung und Vergewaltigung sind dort Alltag. Der Anfang von Ende ist die gesellschaftliche Akzeptanz von Gewalt gegen die Polizei. Genau das ist bei uns zu beobachten.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
Homepage: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '29:59', 'https://i.ytimg.com/vi/eyjtgeP9Bmg/hqdefault.jpg', 'https://www.youtube.com/watch?v=eyjtgeP9Bmg', 'de', 17056, '2025-10-24'),
(65, 'Xm9HLRx4Kno', 'Erleben wir einen Anstieg der Gewalt?', 'In frühen Gesellschaften war die Chance, eines gewaltsamen Todes zu sterben, sehr hoch. Aber über die letzten Jahrhunderte wurden wir immer friedlicher und heute ist die Mordrate in Europa sehr niedrig. In letzter Zeit verstärkt sich der Eindruck, dass die Gewalt wieder zunimmt. Könnte es uns so gehen wie Venezuela, ein Land, in dem die Verbrechensrate explodierte?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '43:23', 'https://i.ytimg.com/vi/Xm9HLRx4Kno/hqdefault.jpg', 'https://www.youtube.com/watch?v=Xm9HLRx4Kno', 'de', 17119, '2025-10-10'),
(65, 'PRK-Zm-GagE', 'Deutschland: Eine denkbare Zukunft', '80 Jahren nach dem zweiten Weltkrieg verfällt Deutschland wieder in
alte Verhaltensweisen. Nur diesmal wird es anders ausgehen. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '18:55', 'https://i.ytimg.com/vi/PRK-Zm-GagE/hqdefault.jpg', 'https://www.youtube.com/watch?v=PRK-Zm-GagE', 'de', 27037, '2025-10-03'),
(65, 'LJ2FvJftO9g', 'Dummheit: Ursachen, Risiken, Nebenwirkungen', 'Der kollektive Intelligenzquotient der Gesellschaft nimmt ab. In Deutschland werden erste Folgen dieser Entwicklung erkennbar. Was sind die Ursachen und was können wir dagegen tun? Will die Politik überhaupt etwas dagegen machen?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMAPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '46:13', 'https://i.ytimg.com/vi/LJ2FvJftO9g/hqdefault.jpg', 'https://www.youtube.com/watch?v=LJ2FvJftO9g', 'de', 45147, '2025-09-26'),
(65, '2BH_D2z911E', 'Hilfe: Wir werden dümmer!', 'Seitdem es Intelligenztests gibt, wird eine Zunahme der kollektiven Intelligenz der westlichen Gesellschaften beobachtet. Aber seit rund 30 Jahren hat sich der Trend umgekehrt. Wir werden kollektiv immer dümmer. Setzt sich dieser negative Trend fort, wird der Zeitpunkt kommen, ab dem die Bevölkerung weder eine moderne Industriegesellschaft noch eine Demokratie betreiben kann. Im Wettbewerb der Nationen hat ein solches Land keine Chance. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 
------------
HOMEPAGE: https://www.facebook.com/Gerd.Gantefoer
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '31:33', 'https://i.ytimg.com/vi/2BH_D2z911E/hqdefault.jpg', 'https://www.youtube.com/watch?v=2BH_D2z911E', 'de', 38047, '2025-09-19'),
(65, 'mj9GICj_pVs', 'Theo Müller, Der Spiegel und ich', 'Es gibt ein menschliches Verhaltensmuster aus der Vorzeit, von dem ich glaubte, dass wir es in den modernen Demokratien überwunden haben: Die Kontaktschuld. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '15:24', 'https://i.ytimg.com/vi/mj9GICj_pVs/hqdefault.jpg', 'https://www.youtube.com/watch?v=mj9GICj_pVs', 'de', 65977, '2025-09-05'),
(65, 'J6f0xlHdM8g', 'Laufen wir in einen Bürgerkrieg?', 'Ein Professor am Kings College in London, einer der renommiertesten Hochschulen der Welt, warnt vor möglichen Unruhen, die in Bürgerkriege ausarten könnten. Auch in Deutschland wird die Spaltung zwischen städtischen Eliten und Bevölkerung immer schlimmer. Hinzu kommen die Probleme der Migration, der Bürokratie, der Deindustrialisierung, der hohen Steuern, der explodierenden Verschuldung, der radikalen Klimapolitik, der hohen Energiepreise und der Inflation.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '45:24', 'https://i.ytimg.com/vi/J6f0xlHdM8g/hqdefault.jpg', 'https://www.youtube.com/watch?v=J6f0xlHdM8g', 'de', 154408, '2025-08-29'),
(65, 'q_aebBAWGkA', 'Im Fahrstuhl nach unten', 'Nach einer Phase des Aufstiegs und Wohlstands scheint unvermeidlich eine Phase des Niedergangs, der Dekadenz zu kommen. Sind wir in einer solchen Phase? Und wie weit nach unten geht es?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '42:35', 'https://i.ytimg.com/vi/q_aebBAWGkA/hqdefault.jpg', 'https://www.youtube.com/watch?v=q_aebBAWGkA', 'de', 29664, '2025-08-22')
ON DUPLICATE KEY UPDATE tree_id=VALUES(tree_id), titel=VALUES(titel), beschreibung=VALUES(beschreibung), kanal=VALUES(kanal), dauer=VALUES(dauer), thumbnail_url=VALUES(thumbnail_url), url=VALUES(url), sprache=VALUES(sprache), aufrufe=VALUES(aufrufe), veroeffentlicht=VALUES(veroeffentlicht);

-- KI, Bewusstsein & Zukunft (7 Videos)
INSERT INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, thumbnail_url, url, sprache, aufrufe, veroeffentlicht) VALUES
(66, 'PmEMamLzaaE', 'Interview zur "Die Intelligenz des Universums"', 'Vor einiger Zeit wurde ich zu meinem neuen Buch "Die Intelligenz des Universums" interviewt. Und zwar von einer sehr interessanten Persönlichkeit. Es waren fundamentale und persönliche Fragen und das Gespräch hat mich sehr beeindruckt. Deshalb habe ich das Interview in meinem Studio als Video nachgedreht.

0:00 Einleitung
2:40 Was verstehe ich unter dem Begriff "Schöpfung"?
5:44 Was ist die Maßschneiderung?
7:16 Materialismus und materialistische Weltsicht
9:34 Was ist die Wirklichkeit und was sind Modelle?
14:28 Was "glaube" ich?
16:03 Was ist Religion?
18:41 Gibt es Geist und Seele?
20:28 Wie sehe ich den Atheismus?
21:13 Agnostizismus
25:04 Wie sind Sie Physiker geworden?
27:55 Viele "Warum"-Fragen sind unbeantwortet?
30:33 Information ist das Fundament des Universums?
33:34 Außerirdisches Leben?
36:17 Warum dieses Buch?
37:36 Was soll das Buch beim Leser bewirken?
38:37 Um was wird es im dritten Buch der Trilogie gehen?
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '41:24', 'https://i.ytimg.com/vi/PmEMamLzaaE/hqdefault.jpg', 'https://www.youtube.com/watch?v=PmEMamLzaaE', 'de', 44624, '2026-11-24'),
(66, 'Z2H6dKVLlpk', 'Sind KIs die besseren Politiker?', 'Wir kommunizieren über die Sprache. Wir sprechen mit jemanden und vermuten, dass sich hinter den Worten ein echtes Bewusstsein verbirgt. Aber vielleicht ist da kaum etwas, nur gut klingende Worthülsen wie bei so manchem Politiker. Politiker sagen etwas, meinen das aber gar nicht. Und wie ist es mit der KI? Besteht sie nur aus leeren Worthülsen oder ist da auch echtes Denken und Verstehen? Können wir einer KI eher glauben als einem Politiker?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '27:02', 'https://i.ytimg.com/vi/Z2H6dKVLlpk/hqdefault.jpg', 'https://www.youtube.com/watch?v=Z2H6dKVLlpk', 'de', 26808, '2026-07-22'),
(66, 'puiaEV7a5OQ', 'Mensch versus KI: Echtes versus simuliertes "Ich"-Bewusstsein', 'Die Künstliche Intelligenz wird unsere Gesellschaft revolutionieren. Dr. Dietmar Hansch beantwortet dazu drängende Fragen: Wird uns die KI bald überlegen sein? Hat sie wirklich ein Bewusstsein? Richard Dawkins hat in seinem NZZ Artikel "Was ist das bitte, wenn nicht Bewusstsein?" von 4.6.26 behauptet, sie habe ein Bewusstsein. Ist er einer Täuschung unterlegen?

00:00 Vorstellung Dr. Hansch
02:11 NZZ-Artikel von Richard Dawkins zum Bewusstsein einer KI
05:10 Bewusstsein durch anwachsende Komplexität
06:20 Das Gehirn ist ungeheuer komplex
08:25 Unser Denken ist grundsätzlich anders als das einer KI
10:20 Vergleich einer Zelle mit einem Transistor
12:33 Lässt sich das "Ich" auf einen Computer kopieren?
13:10 Abstrahierende Begriffsbildung: Das Fundament der Pyramide
16:20 Das Pyramiden-Modell von Dr. Hansch
20:13 Vortäuschung falscher "Ichs" im Pyramidenmodell
21:33 Ich-Konzept und Ich-Bewusstsein: Der Spiegeltest
27:35 Gibt es ein "Ich" ohne Andere?
29:45 Grobkörnigkeit der Maschine und die Feinkörnigkeit des Menschen
31:10 Wie man ein  "Ich" vortäuscht
35:35 Die KI hat keine Pyramiden, sondern nur die Spitzen der Pyramiden
37:08 Richard Dawkins ist auf eine Simulation hereingefallen

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '40:21', 'https://i.ytimg.com/vi/puiaEV7a5OQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=puiaEV7a5OQ', 'de', 25749, '2026-06-26'),
(66, 'E7ZS23xtD_8', 'Hat das Universum ein Bewusstsein?', 'Es ist kein Zufall, dass viele Eigenschaften des Universums so sind, das Leben möglich ermöglicht wird. Zu viele Naturkonstanten müssen dazu in einem engen Wertebereich liegen. Was ist der Grund für diese Feinjustierung? Hat es etwas mit dem allumfassenden Informationsfeld zu tun, auf dessen Existenz Experimente der Quantenphysik hindeuten? Manche Physiker meinen sogar, dass Information die Grundlage allen Seins ist. Information? Also Geist?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '33:39', 'https://i.ytimg.com/vi/E7ZS23xtD_8/hqdefault.jpg', 'https://www.youtube.com/watch?v=E7ZS23xtD_8', 'de', 56070, '2026-05-17'),
(66, 'aDadd2Bq36U', 'Wie entsteht die Zukunft?', 'Die Zeit hangelt sich von Moment zu Moment. Wie der nächste Moment aussieht, bestimmen die Naturgesetze. Die wichtigsten Naturgesetze sind die großen Erhaltungssätze, allen voran die Energieerhaltung. Die Mathematikerin Emmy Noether hat vor rund 100 Jahren erklärt, warum es diese Erhaltungssätze gibt. Ursache sind die Ur-Symmetrien unserer Welt.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '29:09', 'https://i.ytimg.com/vi/aDadd2Bq36U/hqdefault.jpg', 'https://www.youtube.com/watch?v=aDadd2Bq36U', 'de', 13475, '2026-02-24'),
(66, 'Vg53ToTyytQ', 'Wie unsere Wirklichkeit entsteht', 'Es gibt zwei Sätze von Naturgesetzen: Die gewohnten, die innerhalb unseres Universums gelten. Und es gibt die fremdartigen Naturgesetze der Quantenphysik, die dann in Erscheinung treten, wenn ein System (Atom, Nanopartikel, Quantenbit, Katze) vollständig vom Universum isoliert ist. Es darf keine Ankopplung an das universelle Informationsfeld geben. Gelingt die perfekte Isolation, kann Schrödingers Katze gleichzeitig tot UND lebendig sein. Im Video wird eine mögliche Erklärung dafür skizziert: Vielleicht gibt es "Zeit" nur innerhalb unseres Universums?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '43:24', 'https://i.ytimg.com/vi/Vg53ToTyytQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=Vg53ToTyytQ', 'de', 42953, '2026-02-17'),
(66, '1givNW5WsgQ', 'Wie verändert die KI die Welt?', 'Das Gehirn funktioniert elektrisch, aber es sind Ionenströme. Ionen haben eine über 10000 Mal größere Masse als Elektronen, mit denen eine KI arbeitet. Im Augenblick können wir noch mithalten, weil unser Gehirn hochparallel arbeitet und die KI seriell. Aber nicht mehr lange. Länder, die die KI weiterentwickeln, werden die Führung übernehmen. Europa kann nur zuschauen, schon allein deshalb, weil es die Energie nicht hat, um eine leistungsstarke KI zu betreiben.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '40:23', 'https://i.ytimg.com/vi/1givNW5WsgQ/hqdefault.jpg', 'https://www.youtube.com/watch?v=1givNW5WsgQ', 'de', 110447, '2026-01-27')
ON DUPLICATE KEY UPDATE tree_id=VALUES(tree_id), titel=VALUES(titel), beschreibung=VALUES(beschreibung), kanal=VALUES(kanal), dauer=VALUES(dauer), thumbnail_url=VALUES(thumbnail_url), url=VALUES(url), sprache=VALUES(sprache), aufrufe=VALUES(aufrufe), veroeffentlicht=VALUES(veroeffentlicht);

-- Glaube & Philosophie (5 Videos)
INSERT INTO youtube_videos (tree_id, video_id, titel, beschreibung, kanal, dauer, thumbnail_url, url, sprache, aufrufe, veroeffentlicht) VALUES
(67, 'YHNcLIVJJYY', 'Der Atheismus hat ein Problem', 'Man nennt ein Problem, das allen bewusst ist, über das aber niemand reden will, der "Elefant im Raum". In der Physik ist die Feinjustierung des Universums für das Leben ein solcher Elefant. Im Weltbild der Maschinisten, die das Universum für eine fortgeschrittene Dampfmaschine halten, kann diese Maßschneiderung nicht erklärt werden. Der Atheismus genügt nicht. 

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '31:31', 'https://i.ytimg.com/vi/YHNcLIVJJYY/hqdefault.jpg', 'https://www.youtube.com/watch?v=YHNcLIVJJYY', 'de', 20094, '2026-05-10'),
(67, 'Pk7lqi9DplE', 'Einstein: Ein religiöser Ungläubiger', 'Bis heute sind die genialen Theorien von Albert Einstein über die Struktur unserer Welt aktuell und faszinierend. Auf die Frage hin, ob er an Gott glaube, antwortete er, er sei ein religiöser Ungläubiger. Er war gegen die dogmatischen Religionen und gegen den dogmatischen Atheismus. Hilft uns das in der heutigen ideologischen Leere vielleicht weiter? Ist unser Universum wirklich so geistlos, wie viele meinen?

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
Homepage: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '20:59', 'https://i.ytimg.com/vi/Pk7lqi9DplE/hqdefault.jpg', 'https://www.youtube.com/watch?v=Pk7lqi9DplE', 'de', 15672, '2026-04-19'),
(67, 'BdzGWRHa0QY', 'Synthese von Glaube und Physik', 'Wenn beide Seiten, die Physik und die Religion, von ihren Dogmen abrücken, ist eine Synthese möglich. Die klassische Physik hat nach Gott gesucht und keinen gefunden. Nun behaupten sie, deshalb gäbe es keinen Gott. Aber die moderne Physik hat etwas Immaterielles gefunden, das unsere Wirklichkeit erzeugt. Es ist allumfassend, ewig und es geht über unseren Verstand. Jedenfalls ist unser Universum keine geistlose Dampfmaschine und wir sind auch keine Computer.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '13:34', 'https://i.ytimg.com/vi/BdzGWRHa0QY/hqdefault.jpg', 'https://www.youtube.com/watch?v=BdzGWRHa0QY', 'de', 10751, '2026-04-13'),
(67, 'yaGL4jGh490', 'Warum ich kein Atheist mehr bin', 'Es gibt einen dritten Weg zwischen Atheismus und christlichem Glauben. In den 25 Jahren als Physikprofessor und Atheist mehrten sich meine Zweifel an der Vorstellung eines Maschinenuniversums. Wir wissen heute, dass "Information" eine fundamentale Rolle in unserem Universum spielt. Vielleicht ist Information sogar die Basis allen Seins. Das folgt aus Experimenten der Quantenphysik. Es gibt eine Intelligenz des Universums.

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 

------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '22:42', 'https://i.ytimg.com/vi/yaGL4jGh490/hqdefault.jpg', 'https://www.youtube.com/watch?v=yaGL4jGh490', 'de', 63352, '2026-04-05'),
(67, 'K-Q3__30Nug', 'Es gibt keinen Gott ! Wirklich?', 'Der Atheismus setzt sich immer mehr durch. Das Universum sei eine Art Dampfmaschine, die seit dem Urknall geistlos dem Kältetod entgegenrattert. Richard Dawkins hat in seinem Buch "Der Gotteswahn" die Physik als Beweis gegen die Existenz alles Göttlichen instrumentalisiert. Aber er blieb nur an der Oberfläche der Physik. Die Physik geht tiefer. Und in der Tiefe eröffnet sich ein dritter Weg jenseits der simplen Alternative "Gott oder kein Gott".

*Unterstützen Sie den zeit- und kostenintensiven YouTube-Kanal von Prof. Ganteför durch Ihre Paypal-Spende an gerd@gantefoer.ch.*

Weitere Videos gibt es auf dem Kanal Ganteför: https://www.youtube.com/ganteförklima 
------------
HOMEPAGE: www.gantefoer.ch
------------
#GrenzenDesWissens ist ein Wissensformat.', 'Grenzen des Wissens', '40:21', 'https://i.ytimg.com/vi/K-Q3__30Nug/hqdefault.jpg', 'https://www.youtube.com/watch?v=K-Q3__30Nug', 'de', 65727, '2026-03-13')
ON DUPLICATE KEY UPDATE tree_id=VALUES(tree_id), titel=VALUES(titel), beschreibung=VALUES(beschreibung), kanal=VALUES(kanal), dauer=VALUES(dauer), thumbnail_url=VALUES(thumbnail_url), url=VALUES(url), sprache=VALUES(sprache), aufrufe=VALUES(aufrufe), veroeffentlicht=VALUES(veroeffentlicht);

-- Wissensbereiche für ihre bestehende Sprache freischalten.
INSERT IGNORE INTO joshua_tree_sprachen (tree_id, sprache)
SELECT id, sprache FROM joshua_tree;
