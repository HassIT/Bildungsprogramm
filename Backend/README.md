# 🎓 Bildungsprogramm – Backend

MariaDB-Datenbank mit Docker Compose. Enthält alle Tabellen, Seed-Daten und Tools für die Flutter-App.

---

## Schnellstart

### Alles auf einmal (empfohlen)

```bash
cd Backend
chmod +x start-backend.sh
./start-backend.sh
```

Das Skript:
1. Erstellt die Verzeichnisstruktur
2. Startet MariaDB, phpMyAdmin, Adminer, Nginx über Docker Compose
3. Wartet bis MariaDB bereit ist
4. Wendet Schema und Seed-Daten an
5. Zeigt Verbindungsdaten an

### Manuelles Setup

```bash
cd Backend

# Docker Compose starten
docker compose up -d

# Warten bis DB bereit
# (oder: docker exec bdp_mariadb mariadb-admin ping)

# Schema anwenden
docker exec -i bdp_mariadb mariadb -u root -pbildungsprogramm_root bildungsprogramm \
  < migrations/01-schema/schema.sql

# Seed-Daten anwenden
docker exec -i bdp_mariadb mariadb -u root -pbildungsprogramm_root bildungsprogramm \
  < migrations/02-seed/seed.sql
```

---

## Verzeichnisstruktur

```
Backend/
├── docker-compose.yml        # Docker Compose Konfiguration
├── .env.example              # Umgebungsvariablen Vorlage
├── start-backend.sh          # Automatischer Setup-Script
├── init/                     # Docker-Entry-Point SQL
│   └── 01-init.sql           # DB + Benutzer erstellen
├── migrations/               # Datenbank-Migrationen
│   ├── 01-schema/            # Schema-Definitionen
│   │   └── schema.sql        # Alle Tabellen
│   └── 02-seed/              # Beispieldaten
│       └── seed.sql          # Kurs- und Personendaten
├── nginx/                    # Nginx Konfiguration
│   └── default.conf          # Reverse Proxy
├── scripts/                  # Hilfs-Skripte
│   └── init-database.sh      # Manuelles DB-Init
├── data/                     # Docker Volumes
│   ├── mysql/                # MySQL-Systemdaten
│   └── mariadb/              # MariaDB-Files
└── README.md                 # Diese Datei
```

---

## Verfügbare Dienste

| Dienst | Port | Beschreibung |
|--------|------|-------------|
| **MariaDB** | `localhost:3306` | Hauptdatenbank |
| **phpMyAdmin** | `localhost:8081` | Web-DB-Verwaltung |
| **Adminer** | `localhost:9090` | Lightweight DB-Manager |
| **Nginx** | `localhost:8000` | API Gateway / Proxy |

### phpMyAdmin öffnen

```bash
# Browser öffnen
open http://localhost:8081

# Login:
# Server: db
# Benutzer: bp_user
# Passwort: bp_secret_2026
# (oder Root: root / bildungsprogramm_root)
```

---

## Datenbank-Schema

### Tabellenübersicht

| Tabelle | Beschreibung |
|---------|-------------|
| `courses` | Bildungs-Kurse und -Angebote |
| `events` | Veranstaltungen / Termine |
| `persons` | Personen (Eltern, Kinder, Lehrer) |
| `family_relationships` | Eltern-Kind-Beziehungen |
| `registrations` | Anmeldungen zu Events |
| `learning_materials` | Bildungsmaterialien |
| `feedbacks` | Bewertungen und Feedback |
| `activity_log` | Aktivitäts-Protokoll |
| `system_config` | System-Einstellungen |
| `jushua_tree` | Rekursiver Wissens-Baum (Wissenschaft, Technik, Handwerk) |
| `mime_references` | Medien-Typen (Video, PDF, Audio, etc.) |
| `community_notes` | Community-Anmerkungen & Qualitätsprüfung |

### Entity Relationship Diagram

```
┌──────────┐     ┌──────────────────┐     ┌──────────┐
│  courses │◄───│  events           │     │  persons │
└──────────┘     │                   │     └──────────┘
                  │                   │           │
                  └───────────────────┘           │
                           │                      │
              ┌────────────┴────────────┐         │
              │  registrations          │◄────────┘
              └─────────────────────────┘
                           │
              ┌────────────┴────────────┐
              │  family_relationships    │
              └─────────────────────────┘

┌─────────────────────────┐
│  learning_materials     │──► courses
└─────────────────────────┘

┌─────────────────────────┐
│  feedbacks              │──► courses, persons
└─────────────────────────┘
```

---

## Häufige Befehle

### Docker Compose

```bash
docker compose up -d              # Starte
docker compose down                 # Stoppe
docker compose restart              # Neustart
docker compose logs -f db           # DB-Logs
docker compose logs -f pma          # phpMyAdmin-Logs
docker compose ps                   # Status
docker compose build --no-cache     # Neu bauen
```

### Datenbank

```bash
# In DB-Container
docker exec -it bdp_mariadb bash
mariadb -u bp_user -p bildungsprogramm

# Backup
docker exec bdp_mariadb mariadb-dump -u root -p bildungsprogramm > backup.sql

# Restore
cat backup.sql | docker exec -i bdp_mariadb mariadb bildungsprogramm
```

### Nützliche Commands

```bash
# Alle Tabellen anzeigen
docker exec -it bdp_mariadb mariadb bildungsprogramm -e "SHOW TABLES;"

# Kurs-Daten anzeigen
docker exec -it bdp_mariadb mariadb bildungsprogramm -e "SELECT id, name, status FROM courses;"

# Personen zählen
docker exec -it bdp_mariadb mariadb bildungsprogramm -e "SELECT role, COUNT(*) FROM persons GROUP BY role;"

# Events auflisten
docker exec -it bdp_mariadb mariadb bildungsprogramm -e "SELECT e.title, c.name, e.start_time FROM events e JOIN courses c ON e.course_id = c.id ORDER BY e.start_time;"
```

---

## Umgebungsvariablen

| Variable | Default | Beschreibung |
|----------|---------|-------------|
| `DB_ROOT_PASSWORD` | `bildungsprogramm_root` | Root-Passwort |
| `DB_NAME` | `bildungsprogramm` | Datenbankname |
| `DB_USER` | `bp_user` | Datenbankbenutzer |
| `DB_PASSWORD` | `bp_secret_2026` | Datenbankpasswort |
| `DB_PORT` | `3306` | MariaDB-Port |
| `PMA_PORT` | `8081` | phpMyAdmin-Port |
| `ADMINER_PORT` | `9090` | Adminer-Port |
| `API_PORT` | `8000` | Nginx-Port |

---

## Flutter App Verbindung

Die Flutter-App kann sich mit folgenden Verbindungsdaten verbinden:

```yaml
# lib/config/database_config.dart
class DatabaseConfig {
  static const host = 'localhost';      // oder IP des Hosts
  static const port = 3306;
  static const database = 'bildungsprogramm';
  static const user = 'bp_user';
  static const password = 'bp_secret_2026';
}
```

Für Docker-Intern (von anderen Containern):

```yaml
host: 'db'    # Service-Name in docker-compose.yml
```

---

## Troubleshooting

| Problem | Lösung |
|---------|--------|
| Port bereits belegt | `.env` bearbeiten und Ports ändern |
| Container starten nicht | `docker compose down && docker compose up -d` |
| DB nicht erreichbar | `docker exec bdp_mariadb mariadb-admin ping` prüfen |
| Berechtigungsfehler | `docker exec bdp_mariadb mariadb -u root -p -e "GRANT ALL..."` |
| Volumes Problem | `docker volume ls` prüfen |

```bash
# Alles zurücksetzen
docker compose down -v          # Stoppe + lösche Volumes
docker compose up -d            # Neu starten
```

---

*© 2026 Bildungsprogramm | Backend-Setup*
