-- The purpose of this SQL script is to load cleand data from the artists bronze table into the 'artists' table in the silver schema.

INSERT INTO silver.artists(
    artist_id,
    artist_name,
    country,
    primary_genre,
    is_active,
    active_start_date,
    active_end_date,
    created_at,
    updated_at
)
SELECT
    artist_id,
    TRIM(artist_name) as artist_name,
    TRIM(country) as country,
    TRIM(primary_genre) as primary_genre,
    is_active,
    active_start_date,
    active_end_date,
    created_at,
    updated_at
FROM bronze.artists
;