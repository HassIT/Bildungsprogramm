-- =============================================================================
-- Lernclips
-- =============================================================================
-- Die Seed-Daten enthalten keine echten Video-Dateien. Für jeden Eintrag wird
-- ein kurzer Lernclip erzeugt (scripts/generate-videos.py) und über die API
-- unter /api/media/videos/<id>.mp4 ausgeliefert.
-- =============================================================================

UPDATE youtube_videos
SET url = CONCAT('/api/media/videos/', id, '.mp4')
WHERE url <> CONCAT('/api/media/videos/', id, '.mp4');
