-- The purpose of this SQL script is to insert artist data from the source table into the 'artists' table in the bronze schema.

INSERT INTO bronze.artists (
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
    artist_name,
    country,
    primary_genre,
    is_active,
    active_start_date,
    active_end_date,
    created_at,
    updated_at
FROM source.artists
;