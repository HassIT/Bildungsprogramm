-- =============================================================================
-- YouTube-URLs wiederherstellen
-- =============================================================================
-- Die frühere 06-media/seed.sql hat auch echte YouTube-Einträge (mit
-- YouTube-Thumbnail und 11-stelliger Video-ID) auf lokale Lernclip-URLs
-- umgeschrieben, obwohl keine Dateien erzeugt wurden. Diese Einträge werden
-- auf ihre YouTube-URL zurückgesetzt; Seed-Einträge ohne YouTube-Thumbnail
-- bleiben auf den lokalen Lernclips.
-- =============================================================================

UPDATE youtube_videos
SET url = CONCAT('https://www.youtube.com/watch?v=', video_id)
WHERE url LIKE '/api/media/videos/%'
  AND video_id REGEXP '^[A-Za-z0-9_-]{11}$'
  AND (thumbnail_url LIKE '%ytimg.com%' OR thumbnail_url LIKE '%youtube.com%');
