# Bildungsprogramm – API

REST-API für die Bildungsprogramm-App. Läuft als eigener Docker-Container
hinter Nginx und greift auf die MariaDB zu.

## Endpunkte

| Methode | Pfad | Beschreibung |
|---------|------|--------------|
| GET | `/api/health` | Health-Check inkl. DB-Status |
| GET | `/api/stats` | Kennzahlen für das Dashboard |
| GET | `/api/courses` | Kurse (Filter: `q`, `category`, `status`) |
| GET | `/api/courses/:id` | Kurs inkl. Events, Materialien und Feedback |
| GET | `/api/course-categories` | Kurs-Kategorien inkl. Prüfstatus und Kursanzahl |
| GET | `/api/course-categories/check` | Sofortige Prüfung, ob eine Kategorie existiert (`name`) |
| POST | `/api/course-categories` | Neue Kategorie anlegen (Admin; Status `in_pruefung`) |
| PATCH | `/api/course-categories/:id` | Prüfstatus ändern (`geprueft`, `in_pruefung`, `abgelehnt`; Admin) |
| GET | `/api/events` | Events (Filter: `upcoming`, `courseId`, `status`, `from`, `to`, `q`) |
| GET | `/api/events/:id` | Event inkl. Anmelde-Status und Feedback |
| GET | `/api/events/:id` | Termin inkl. Thumbnail und Dokumenten |
| POST | `/api/events/:id/thumbnail` | Thumbnail hochladen (multipart: `thumbnail`; Admin) |
| DELETE | `/api/events/:id/thumbnail` | Thumbnail entfernen (Admin) |
| POST | `/api/events/:id/documents` | Dokument anhängen (multipart: `document`, `title?`, `description?`; Admin) |
| PATCH | `/api/events/:id/documents/:documentId` | Titel/Inhalt eines Dokuments ändern (Admin) |
| DELETE | `/api/events/:id/documents/:documentId` | Dokument entfernen (Admin) |
| GET | `/api/events/:id/documents/:documentId/preview` | Vorschau eines Dokuments (Seitenbilder oder Text, max. 30 Seiten) |
| GET | `/api/barcode/:code` | QR-Code-PNG zu einem Barcode-Code |
| GET | `/api/deputies` | Eigener Barcode, Stellvertreter, Vertretene und stornierbare Buchungen (Bearer-Token) |
| PATCH | `/api/deputies/settings` | Stellvertreter-Regelung aktivieren/deaktivieren (`enabled`; Bearer-Token) |
| POST | `/api/deputies/scan` | Stellvertreter per Foto des Barcodes hinzufügen (multipart: `image`, optional `eventId`; Bearer-Token) |
| POST | `/api/deputies/code` | Stellvertreter per Klartext-Code hinzufügen (`code`, optional `eventId`; Bearer-Token) |
| DELETE | `/api/deputies/:id` | Stellvertreter entfernen (Bearer-Token) |
| DELETE | `/api/deputies/represented/:userId/events/:eventId` | Termin-Anmeldung eines Vertretenen stornieren (Bearer-Token) |
| DELETE | `/api/deputies/represented/:userId/courses/:courseId` | Kurs-Buchung eines Vertretenen stornieren (Bearer-Token) |
| GET | `/api/geocode` | Adresssuche inkl. Koordinaten (Query: `q`, mind. 3 Zeichen; Bearer-Token nötig) |
| GET | `/api/persons` | Personen (Filter: `role`, `q`) |
| GET | `/api/persons/:id` | Person inkl. Eltern/Kind-Beziehungen und Anmeldungen |
| GET | `/api/registrations` | Anmeldungen (Filter: `eventId`, `personId`, `status`) |
| POST | `/api/registrations` | Anmeldung anlegen (`personId`, `eventId`, `notes?`) |
| PATCH | `/api/registrations/:id` | Status ändern (`status`, `notes?`) |
| DELETE | `/api/registrations/:id` | Anmeldung löschen |
| GET | `/api/event-bookings/:eventId` | Eigene Anmeldung zum Termin (Bearer-Token) |
| POST | `/api/event-bookings/:eventId` | Termin mit einem Klick buchen (idempotent, Warteliste bei Vollauslastung) |
| DELETE | `/api/event-bookings/:eventId` | Eigene Anmeldung zurückziehen (idempotent) |

Unbekannte Kurs-Kategorien werden beim Anlegen/Ändern eines Kurses automatisch
mit Status `in_pruefung` in `course_categories` angelegt; der Rest des Kurses
wird normal gespeichert. Admins können die Kategorie anschließend als
`geprueft` markieren.

Die `event-bookings`-Endpunkte benötigen einen angemeldeten Benutzer
(`Authorization: Bearer <authToken>`). Sie nutzen die bestehende
`registrations`-Tabelle: Die Person wird anhand der E-Mail des Benutzers
gefunden oder automatisch angelegt, sodass Anmeldungen auch im Backoffice
sichtbar sind.

Termine können ein Thumbnail (JPG/PNG/WebP/GIF, max. 10 MB) und bis zu 30
Dokumente (PDF, Office, Text oder Bild, je max. 25 MB) tragen. Zu jedem Dokument
lassen sich Titel und eine Inhaltsbeschreibung speichern. Dateien liegen unter
`media/events/<eventId>/` und sind über `/api/media/...` erreichbar.

Dokumente lassen sich in der App direkt ansehen: Word/Office/RTF und PDF werden
serverseitig per LibreOffice in PDF und anschließend per Poppler in Seitenbilder
(max. 30 Seiten) umgewandelt, Textdateien direkt als Text und Bilder direkt
angezeigt. Die Vorschau wird beim ersten Aufruf erzeugt und unter
`media/events/<eventId>/previews/<documentId>/` gecacht.

Jeder Benutzer hat einen eindeutigen Barcode-Code (`BDP-XXXX-XXXX`). Das Profil
zeigt dazu einen QR-Code (`/api/barcode/<code>`). Im Profil lassen sich
Stellvertreter per Foto des fremden Barcodes (oder per Klartext-Code) hinterlegen,
optional nur für einen bestimmten Termin. Stellvertreter dürfen Buchungen des
Vertretenen stornieren, solange die Stellvertreter-Regelung im Profil des
Vertretenen aktiviert ist.

## Wissen-Challenge

Beim Aufruf von `GET /api/tree/:id` mit Bearer-Token wird der Zugriff pro Benutzer
und Wissensknoten gezählt (`user_tree_access`). Besuchte Knoten lassen sich über
`PATCH /api/tree/:id/understood` als „kapiert“ abhaken. Der Wissenstand wird aus
den Zugriffen gewichtet nach Schwierigkeit (`basis` = 1, `fortgeschritten` = 2,
`experte` = 3) berechnet; mehrfache Aufrufe (bis 3) und „kapiert“ erhöhen ihn.
`GET /api/challenge` erzeugt daraus Multiple-Choice-Fragen zu besuchten Knoten,
bevorzugt passend zum Wissenstand. Die Antworten werden serverseitig gegen ein
signiertes Quiz-Token geprüft (`POST /api/challenge/answer`).

Kurse haben die Status `geplant`, `geschlossen` und `abgesagt`. `geschlossen`
wird automatisch gesetzt, sobald die maximale Teilnehmerzahl erreicht ist
(und zurück auf `geplant`, wenn wieder Plätze frei sind). `abgesagt` kann nur
der Erfasser des Kurses (`createdBy`) oder ein Admin setzen; nur Erfasser und
Admin dürfen den Kurs ändern oder löschen. Andere Benutzer können einen Kurs
nur buchen, solange er den Status `geplant` hat.
| GET | `/api/feedback` | Feedback (Filter: `courseId`, `eventId`, `personId`) |
| POST | `/api/feedback` | Feedback anlegen (`personId`, `courseId`, `rating`, `comment?`) |
| GET | `/api/tree` | Wissensbaum (`flat`, `parentId`, `status`, `q`) |
| GET | `/api/tree/:id` | Knoten inkl. Kinder, Videos, Notizen und Pfad |
| GET | `/api/tree/:id/descendants` | Kompletter Teilbaum (rekursive CTE) |
| GET | `/api/videos` | YouTube-Videos (`treeId`, `sprache`, `q`) |
| GET | `/api/videos/:id` | Video inkl. Beschreibung und Transkript |
| GET | `/api/media/videos/:id.mp4` | Lernclip als MP4 (Range-Requests unterstützt) |
| POST | `/api/erklaervideo` | Erklär-Video-Auftrag anlegen (multipart: `prompt`, `titel`, `dauerSekunden`, optional `images[]`/`video`) |
| GET | `/api/erklaervideo` | Fertige Erklär-Videos (neueste zuerst) |
| GET | `/api/erklaervideo/:id` | Detail eines fertigen Erklär-Videos |
| GET | `/api/scheduler/:id` | Fortschritt eines asynchronen Auftrags inkl. Ergebnis |
| GET | `/api/media/erklaervideo/:datei` | Fertiges Erklär-Video / Thumbnail |
| POST | `/api/youtube-channels` | YouTube-Kanal-Import starten (`urlOrId` = URL, Handle oder Channel-ID) |
| GET | `/api/youtube-channels` | Importierte Kanäle inkl. Status und Fortschritt |
| GET | `/api/youtube-channels/:id` | Kanal inkl. der neuesten Videos und Zuordnung |
| GET | `/api/youtube-channels/:id/status` | Import-/Analyse-Fortschritt (für Polling) |
| GET | `/api/youtube-channels/:id/videos` | Videos eines Kanals (`limit`, `offset`) |
| GET | `/api/materials/:id` | Lernmaterial inkl. standardisiertem Inhalt |
| GET | `/api/notes` | Community-Notizen (`treeId`, `kategorie`, `verifiziert`) |
| GET | `/api/mime` | MIME-Referenzen |
| GET | `/api/config` | System-Einstellungen |

Alle Listen-Endpunkte unterstützen `limit` (max. 100) und `offset` und liefern
`{ "data": [...], "meta": { "total", "limit", "offset" } }`.

## Beispiel

```bash
curl http://localhost:8000/api/health
curl "http://localhost:8000/api/events?upcoming=true&limit=5"
curl http://localhost:8000/api/tree/11
```

## Lokale Entwicklung

```bash
cd Backend/api
npm install
DB_HOST=127.0.0.1 DB_USER=bp_user DB_PASSWORD=bp_secret_2026 npm run dev
```

Die API liest folgende Umgebungsvariablen:

| Variable | Default |
|----------|---------|
| `API_PORT` | `4000` |
| `DB_HOST` | `db` |
| `DB_PORT` | `3306` |
| `DB_NAME` | `bildungsprogramm` |
| `DB_USER` | `bp_user` |
| `DB_PASSWORD` | `bp_secret_2026` |
| `CORS_ORIGIN` | `*` |
| `YOUTUBE_IMPORT_LIMIT` | `100` |
| `YOUTUBE_EXCLUDE_TREE_ID` | `60` (Zweig „Grenzen des Wissens“ ausnehmen) |
| `AI_ENABLED` | `0` (KI-Zuordnung aus, regelbasierter Fallback aktiv) |
| `AI_BASE_URL` | `http://10.10.10.20:11434/v1` |
| `AI_MODEL` | `Qwen2.5-7B-Instruct-abliterated` |
| `AI_API_KEY` | leer |
| `GEOCODE_BASE_URL` | `https://nominatim.openstreetmap.org` |
| `GEOCODE_USER_AGENT` | `Bildungsprogramm/1.0 (lokale Bildungsplattform)` |
| `GEOCODE_TIMEOUT_MS` | `8000` |
| `GEOCODE_MIN_INTERVAL_MS` | `1000` (Nominatim: max. 1 Anfrage/Sekunde) |
| `AI_CONFIDENCE_THRESHOLD` | `0.7` |

## YouTube-Import

Der Import läuft asynchron: `POST /api/youtube-channels` legt einen Auftrag in
`scheduler` an, der separate Container `youtube-worker` lädt die neuesten 100
Videos über die öffentliche Innertube-Schnittstelle (ohne API-Key) und ordnet
sie den Wissensknoten zu. Zuordnungen ab `AI_CONFIDENCE_THRESHOLD` werden direkt
übernommen, unsichere landen mit Vorschlag im Status `review`. Zugeordnete
Videos werden zusätzlich in `youtube_videos` eingetragen.
