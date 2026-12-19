-- =============================================================================
-- Lernclips
-- =============================================================================
-- Die Seed-Daten enthalten keine echten Video-Dateien. Für Einträge ohne
-- YouTube-URL wird ein kurzer Lernclip erzeugt (scripts/generate-videos.py)
-- und über die API unter /api/media/videos/<id>.mp4 ausgeliefert.
-- Echte YouTube-Videos (z. B. aus 10-grenzen-des-wissens oder Importen)
-- behalten ihre YouTube-URL.
-- =============================================================================

UPDATE youtube_videos
SET url = CONCAT('/api/media/videos/', id, '.mp4')
WHERE url NOT LIKE 'http%'
  AND url NOT LIKE '/api/media/videos/%';
