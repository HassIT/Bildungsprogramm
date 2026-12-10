-- =============================================================================
-- Geolocation für Veranstaltungen
-- =============================================================================
-- Ergänzt Adresse und Koordinaten für alle Termine. Die Werte sind
-- idempotent und werden bei jedem Lauf aktualisiert.
-- =============================================================================

SET NAMES utf8mb4;

UPDATE events SET
    address   = 'Schule am Park, Karl-Tauchnitz-Straße 12, 04107 Leipzig',
    latitude  = 51.340600,
    longitude = 12.374700
WHERE id = 'c7511081-543a-5aa4-9532-e80b67a99712';

UPDATE events SET
    address   = 'Schule am Park, Karl-Tauchnitz-Straße 12, 04107 Leipzig',
    latitude  = 51.340900,
    longitude = 12.375100
WHERE id = '5af05c58-3c09-56b3-847c-0e2b63b78c0e';

UPDATE events SET
    address   = 'Stadtpark, Karl-Tauchnitz-Straße, 04107 Leipzig',
    latitude  = 51.335200,
    longitude = 12.365200
WHERE id = '28a40a5c-6a14-5247-ba85-055413bd1b21';

UPDATE events SET
    address   = 'Schule am Park, Karl-Tauchnitz-Straße 12, 04107 Leipzig',
    latitude  = 51.340300,
    longitude = 12.374300
WHERE id = 'f5b17b85-1bd3-5489-b258-a9657d8425b6';

UPDATE events SET
    address   = 'Schule am Park, Karl-Tauchnitz-Straße 12, 04107 Leipzig',
    latitude  = 51.341100,
    longitude = 12.374500
WHERE id = '0507c7b9-4b07-5b6a-8d43-7cfaf87cbe9b';

UPDATE events SET
    address   = 'Schule am Park, Karl-Tauchnitz-Straße 12, 04107 Leipzig',
    latitude  = 51.340200,
    longitude = 12.375000
WHERE id = 'a47d027f-944d-5407-b22a-ede74e12a24c';

UPDATE events SET
    address   = 'Schule am Park, Karl-Tauchnitz-Straße 12, 04107 Leipzig',
    latitude  = 51.341200,
    longitude = 12.374800
WHERE id = '98c94528-266f-510e-a703-4d6b783295ac';

UPDATE events SET
    address   = 'Schule am Park, Karl-Tauchnitz-Straße 12, 04107 Leipzig',
    latitude  = 51.340000,
    longitude = 12.375300
WHERE id = '45f4a749-23d4-5c06-8762-f0ea4bd086a9';
