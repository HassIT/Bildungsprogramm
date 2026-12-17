# Bildungsprogramm – Backend

MariaDB + REST-API (Node.js/Express) + Nginx-Gateway, orchestriert mit Docker
Compose. Die Flutter-App spricht ausschließlich über die API mit der Datenbank.

---

## Schnellstart

```bash
cd Backend
cp .env.example .env          # optional, Defaults funktionieren out of the box
chmod +x start-backend.sh
./start-backend.sh
```

Das Skript startet alle Container, wartet auf MariaDB, wendet die Migrationen an,
wartet auf die API und zeigt die Verbindungsdaten an.

### Manuell

```bash
docker compose up -d --build
./scripts/migrate.sh
curl http://localhost:8000/api/health
```

---

## Dienste

| Dienst | Host-Port | Beschreibung |
|--------|-----------|--------------|
| MariaDB | `3306` | Hauptdatenbank (`bildungsprogramm`) |
| API direkt | `4000` | Express-API ohne Proxy |
| API-Gateway | `8000` | Nginx → `/api/...` |
| Worker | – | Erklär-Video-Renderer (`node src/worker.js`) |
| YouTube-Worker | – | Asynchrone Kanal-Importe + Einordnung (`node src/youtube_worker.js`) |
| phpMyAdmin | `8081` | Web-DB-Verwaltung |
| Adminer | `9090` | Lightweight DB-Manager |

### Verbindungsdaten (Defaults)

| Feld | Wert |
|------|------|
| Datenbank | `bildungsprogramm` |
| Benutzer | `bp_user` / `bp_secret_2026` |
| Root | `root` / `bildungsprogramm_root` |

Alle Werte lassen sich über `.env` überschreiben (siehe `.env.example`).

### Kartenkacheln (Tile-Proxy)

Der Nginx-Gateway liefert OpenStreetMap-Kacheln unter
`/tiles/{z}/{x}/{y}.png` aus und cached sie lokal
(`/var/cache/nginx/tiles`, bis 2 GB, 30 Tage).

Die App nutzt diesen Proxy statt `tile.openstreetmap.org` direkt, weil
Browser und webOS-Web-Apps (`file://`-Origin) keinen eigenen User-Agent
setzen können. OSM blockiert solche Anfragen mit HTTP 403. Der Proxy setzt
einen aussagekräftigen User-Agent und reduziert die Last durch Caching.

> **Wichtig:** OSM blockt Platzhalter-Domains wie `example.org` – und liefert
> dabei sogar HTTP 200 mit einem 403-Fehlerbild, das dann im Cache landet.
> Der Kontakt im User-Agent (`nginx/default.conf`) muss daher eine echte,
> projektbezogene Adresse sein.

---

## Verzeichnisstruktur

```
Backend/
├── docker-compose.yml        # MariaDB, API, phpMyAdmin, Adminer, Nginx
├── .env.example              # Umgebungsvariablen-Vorlage
├── start-backend.sh          # Komplett-Setup (starten + migrieren)
├── api/                      # REST-API (Node.js / Express)
│   ├── src/
│   │   ├── index.js          # Einstiegspunkt, Route-Mounting, Fehler-Handler
│   │   ├── config.js         # Umgebungsvariablen
│   │   ├── db.js             # mysql2-Pool
│   │   ├── http.js           # Validierung, Pagination, Response-Helfer
│   │   ├── worker.js         # Erklär-Video-Renderer (HyperFrames, ffmpeg, Piper)
│   │   ├── youtube_worker.js # Import-Worker für YouTube-Kanäle
│   │   ├── youtube.js        # Innertube: Kanal/Videos ohne API-Key
│   │   ├── youtube_import.js # Importlauf, Regel-Zuordnung, neue Knoten
│   │   ├── ai.js             # optionale OpenAI-kompatible Anbindung
│   │   └── routes/           # courses, events, persons, registrations,
│   │                         # feedback, tree, videos, notes, meta,
│   │                         # erklaervideo, youtube_channels
│   ├── Dockerfile
│   └── README.md             # Endpunkt-Referenz
├── init/01-init.sql          # Zeichensatz-Absicherung beim ersten DB-Start
├── migrations/
│   ├── 01-schema/schema.sql          # Kern-Tabellen (native UUIDs)
│   ├── 02-seed/seed.sql              # Kurse, Personen, Events, Feedback
│   ├── 03-joshua-tree/schema.sql     # Wissensbaum, MIME, Notizen, Videos
│   ├── 03-joshua-tree/seed.sql       # Wissensknoten + Notizen
│   ├── 04-youtube/seed.sql           # 201 YouTube-Videos
│   ├── 12-youtube-channels/schema.sql # Kanäle + importierte Videos
│   └── 13-youtube-analyse/schema.sql # Analyse-Status, Konfidenz, Vorschlag
├── nginx/default.conf        # Proxy `/api/` → api:4000, CORS
├── scripts/
│   ├── migrate.sh            # Migrationen in korrekter Reihenfolge
│   └── init-database.sh      # Wrapper auf migrate.sh
└── README.md
```

---

## API

Vollständige Referenz mit allen Filtern: [api/README.md](api/README.md).

```bash
curl http://localhost:8000/api/health
curl http://localhost:8000/api/stats
curl "http://localhost:8000/api/events?upcoming=true&limit=5"
curl http://localhost:8000/api/tree/11
```

Listen liefern `{ "data": [...], "meta": { "total", "limit", "offset" } }`,
Fehler `{ "error": { "code", "message" } }`.

### Lokale API-Entwicklung (ohne Docker für die API)

```bash
cd api
npm install
DB_HOST=127.0.0.1 npm run dev
```

---

## Datenbank-Schema

| Tabelle | Beschreibung |
|---------|--------------|
| `courses` | Bildungs-Kurse und -Angebote |
| `events` | Veranstaltungen / Termine |
| `persons` | Personen (Eltern, Kinder, Lehrer, Organisatoren) |
| `family_relationships` | Eltern-Kind-Beziehungen |
| `registrations` | Anmeldungen zu Events |
| `learning_materials` | Bildungsmaterialien |
| `feedbacks` | Bewertungen und Feedback |
| `activity_log` | Aktivitäts-Protokoll |
| `system_config` | System-Einstellungen |
| `joshua_tree` | Rekursiver Wissensbaum |
| `mime_references` | Medien-Typen |
| `community_notes` | Community-Anmerkungen |
| `youtube_videos` | Lehrvideos pro Wissensknoten |
| `youtube_channels` | Importierte YouTube-Kanäle inkl. Status/Fortschritt |
| `youtube_channel_videos` | Neueste Videos eines Kanals inkl. Analyse/Zuordnung |
| `scheduler` | Asynchrone Aufträge (Erklär-Videos) inkl. Status/Fortschritt |
| `erklaervideo` | Fertige Erklär-Videos inkl. Metadaten und Thumbnail |

Alle Primärschlüssel der Kern-Tabellen sind native MariaDB-`UUID`s
(`DEFAULT uuid_v4()`); der Wissensbaum nutzt ganzzahlige IDs.

---

## Migrationen

```bash
./scripts/migrate.sh            # im Docker-Container
./scripts/migrate.sh --local    # mit lokalem mariadb-Client
```

Reihenfolge (wird vom Skript eingehalten):

1. `00-joshua-tree-rename/schema.sql`
2. `01-schema/schema.sql`
3. `03-joshua-tree/schema.sql`
4. `02-seed/seed.sql`
5. `03-joshua-tree/seed.sql`
6. `04-youtube/seed.sql`
7. `05-content`, `06-media`, `07-geo`, `08-auth`, `10-grenzen-des-wissens`, `11-erklaervideo`, `12-youtube-channels`, `13-youtube-analyse`

Die Skripte sind idempotent und können gefahrlos erneut ausgeführt werden.

---

## YouTube-Import

Ein Kanal wird über die App oder per API angestoßen:

```bash
curl -X POST http://localhost:8000/api/youtube-channels \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"urlOrId":"https://www.youtube.com/@UrknallWeltallLeben"}'
```

Der Endpunkt antwortet sofort und legt einen Auftrag in `scheduler` (`typ =
'youtube-import'`) an. Der Container `bdp_youtube_worker` lädt die neuesten
**100** Videos (über `YOUTUBE_IMPORT_LIMIT` änderbar) inklusive Beschreibung,
Dauer und Datum, ordnet sie den vorhandenen Wissensknoten zu und legt bei Bedarf
neue Unterthemen an. Zugeordnete Videos erscheinen zusätzlich im Wissensbaum
(`youtube_videos`).

Importierte Kanal-Inhalte landen im regulären Wissensbaum, z. B. unter
`Wissenschaft → Physik → Astronomie`. Der Zweig `Grenzen des Wissens` bleibt
seinen kuratierten Inhalten vorbehalten und wird über
`YOUTUBE_EXCLUDE_TREE_ID` (Default `60`) von der Zuordnung ausgenommen. Fehlende
Fächer wie Klima oder Biologie werden als neue Unterthemen unter `Wissenschaft`
angelegt.

Unsichere Zuordnungen erhalten den Status `review` mit Vorschlag und Konfidenz
und können in der App geprüft werden. Der Fortschritt ist über
`GET /api/youtube-channels/:id/status` abrufbar; die App pollt diesen Endpunkt.

### KI-Anbindung (optional)

Die Einordnung nutzt standardmäßig Regeln (Titel stärker gewichtet als die
Beschreibung) und funktioniert ohne externe Dienste. Eine OpenAI-kompatible
Instanz lässt sich über `AI_BASE_URL`/`AI_MODEL` anbinden und mit
`AI_ENABLED=1` aktivieren. Schlägt die KI fehl oder ist sie deaktiviert, greift
automatisch die Regel-Zuordnung.

---

## Häufige Befehle

```bash
docker compose ps
docker compose logs -f api
docker compose logs -f db
docker compose down                 # stoppen
docker compose down -v              # inkl. Daten-Volume löschen
docker exec -it bdp_mariadb bash
docker exec -it bdp_mariadb mariadb -u root -pbildungsprogramm_root bildungsprogramm -e "SHOW TABLES;"
```

---

## Troubleshooting

| Problem | Lösung |
|---------|--------|
| Port belegt | Ports in `.env` ändern |
| `permission denied` auf `docker.sock` | Benutzer in Gruppe `docker` aufnehmen und neu anmelden |
| API nicht erreichbar | `docker compose logs api`, Health-Check prüfen |
| DB nicht bereit | `docker compose logs db` prüfen |
| Schema-Fehler nach Änderungen | `docker compose down -v && docker compose up -d` |

---

*© 2026 Bildungsprogramm | Backend*
