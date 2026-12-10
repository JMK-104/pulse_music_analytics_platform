-- The purpose of this SQL script is to insert artist data into the 'dim_artist' table in the gold schema.

INSERT INTO gold.dim_artist (
    artist_id,
    artist_name,
    artist_country,
    primary_genre,
    is_active,
    active_start_date,
    active_end_date
)
WITH artist_sources AS (
    SELECT
        artist_id,
        artist_name,
        country,
        primary_genre,
        is_active,
        active_start_date,
        active_end_date
    FROM silver.artists
),
standardized_artists AS (
    SELECT
        artist_id,
        COALESCE(
            NULLIF(BTRIM(artist_name), ''),
            'unknown'
        ) AS artist_name,
        COALESCE(
            NULLIF(BTRIM(country), ''),
            'unknown'
        ) AS artist_country,
        COALESCE(
            NULLIF(LOWER(BTRIM(primary_genre)), ''),
            'unknown'
        ) AS primary_genre,
        is_active,
        active_start_date,
        active_end_date
    FROM artist_sources
)
SELECT
    artist_id,
    artist_name,
    artist_country,
    primary_genre,
    is_active,
    active_start_date,
    active_end_date
FROM standardized_artists
ORDER BY
    artist_id
ON CONFLICT (artist_id)
DO UPDATE SET
    artist_name = EXCLUDED.artist_name,
    artist_country = EXCLUDED.artist_country,
    primary_genre = EXCLUDED.primary_genre,
    is_active = EXCLUDED.is_active,
    active_start_date = EXCLUDED.active_start_date,
    active_end_date = EXCLUDED.active_end_date
;
