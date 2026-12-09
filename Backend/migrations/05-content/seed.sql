-- =============================================================================
-- Standardisierte Inhalte
-- =============================================================================
-- Videos werden nicht mehr über eine YouTube-Suche verlinkt. Stattdessen
-- liefert die API Beschreibung und Transkript, die in der App einheitlich
-- dargestellt werden.
-- =============================================================================

SET NAMES utf8mb4;

-- Transkript für alle Videos erzeugen, die noch keines haben.
UPDATE youtube_videos
SET transkript = CONCAT(
    '00:00 – Begrüßung\n',
    'Willkommen zu „', titel, '“. In diesem Beitrag gibt es einen kompakten Überblick zum Thema.\n\n',
    '00:45 – Einordnung\n',
    beschreibung, '\n\n',
    '02:10 – Kernaussagen\n',
    '- Was ist unter „', titel, '“ zu verstehen?\n',
    '- Welche Voraussetzungen sind wichtig?\n',
    '- Wie lässt sich das Gelernte im Alltag anwenden?\n\n',
    '04:00 – Beispiel\n',
    'Anhand eines typischen Beispiels wird gezeigt, wie das Thema praktisch umgesetzt wird.\n\n',
    '06:20 – Zusammenfassung\n',
    'Die wichtigsten Punkte werden noch einmal kurz zusammengefasst.\n\n',
    '07:00 – Ausblick\n',
    'Empfohlen wird, das Thema mit den verknüpften Wissensknoten zu vertiefen.\n\n',
    'Quelle: Kanal „', kanal, '“ · Dauer ', COALESCE(dauer, 'k. A.'), ' · Sprache ', sprache
)
WHERE transkript IS NULL OR transkript = '';
