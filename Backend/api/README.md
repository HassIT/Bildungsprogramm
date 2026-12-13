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
| GET | `/api/events` | Events (Filter: `upcoming`, `courseId`, `status`, `from`, `to`, `q`) |
| GET | `/api/events/:id` | Event inkl. Anmelde-Status und Feedback |
| GET | `/api/persons` | Personen (Filter: `role`, `q`) |
| GET | `/api/persons/:id` | Person inkl. Eltern/Kind-Beziehungen und Anmeldungen |
| GET | `/api/registrations` | Anmeldungen (Filter: `eventId`, `personId`, `status`) |
| POST | `/api/registrations` | Anmeldung anlegen (`personId`, `eventId`, `notes?`) |
| PATCH | `/api/registrations/:id` | Status ändern (`status`, `notes?`) |
| DELETE | `/api/registrations/:id` | Anmeldung löschen |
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
