-- The purpose of this SQL script is to insert device data into the 'dim_device' table in the gold schema.

INSERT INTO gold.dim_device (
    device_type,
    operating_system
)
WITH device_sources AS (
    -- Session devices
    SELECT
        device_type,
        operating_system
    FROM silver.sessions
    UNION ALL
    -- Music playback devices
    SELECT
        device_type,
        NULL AS operating_system
    FROM silver.listening_history
    UNION ALL
    -- Podcast playback devices
    SELECT
        device_type,
        NULL AS operating_system
    FROM silver.podcast_listening_history
),
standardized_devices AS (
    SELECT
        COALESCE(
            NULLIF(LOWER(BTRIM(device_type)), ''),
            'unknown'
        ) AS device_type,
        COALESCE(
            NULLIF(LOWER(BTRIM(operating_system)), ''),
            'unknown'
        ) AS operating_system
    FROM device_sources
)
SELECT DISTINCT
    device_type,
    operating_system

FROM standardized_devices
ORDER BY
    device_type,
    operating_system
ON CONFLICT (device_type, operating_system)
DO NOTHING
;