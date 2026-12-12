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
│   │   └── routes/           # courses, events, persons, registrations,
│   │                         # feedback, tree, videos, notes, meta
│   ├── Dockerfile
│   └── README.md             # Endpunkt-Referenz
├── init/01-init.sql          # Zeichensatz-Absicherung beim ersten DB-Start
├── migrations/
│   ├── 01-schema/schema.sql          # Kern-Tabellen (native UUIDs)
│   ├── 02-seed/seed.sql              # Kurse, Personen, Events, Feedback
│   ├── 03-jushua-tree/schema.sql     # Wissensbaum, MIME, Notizen, Videos
│   ├── 03-jushua-tree/seed.sql       # Wissensknoten + Notizen
│   └── 04-youtube/seed.sql           # 201 YouTube-Videos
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
| `jushua_tree` | Rekursiver Wissensbaum |
| `mime_references` | Medien-Typen |
| `community_notes` | Community-Anmerkungen |
| `youtube_videos` | Lehrvideos pro Wissensknoten |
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

1. `01-schema/schema.sql`
2. `03-jushua-tree/schema.sql`
3. `02-seed/seed.sql`
4. `03-jushua-tree/seed.sql`
5. `04-youtube/seed.sql`

Die Skripte sind idempotent und können gefahrlos erneut ausgeführt werden.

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
