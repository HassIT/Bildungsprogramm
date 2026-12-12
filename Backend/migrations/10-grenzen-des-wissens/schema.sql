-- =============================================================================
-- Grenzen des Wissens: YouTube-Metadaten
-- =============================================================================
-- Ergänzt Aufrufe und Veröffentlichungsdatum, damit Videos wie auf YouTube
-- dargestellt werden können (Aufrufe, Datum, Dauer, Thumbnail).
-- =============================================================================

ALTER TABLE youtube_videos
    ADD COLUMN IF NOT EXISTS aufrufe BIGINT NULL AFTER dauer;

ALTER TABLE youtube_videos
    ADD COLUMN IF NOT EXISTS veroeffentlicht DATE NULL AFTER aufrufe;
