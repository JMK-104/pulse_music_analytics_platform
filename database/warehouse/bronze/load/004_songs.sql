-- The purpose of this SQL script is to isnert song data from the 'songs' souce table into the 'songs' table in the bronze schema.

INSERT INTO bronze.songs (
    song_id,
    song_title,
    genre,
    duration_seconds,
    release_date,
    explicit,
    artist_id,
    album_id,
    is_active,
    created_at,
    updated_at
)
SELECT
    song_id,
    song_title,
    genre,
    duration_seconds,
    release_date,
    explicit,
    artist_id,
    album_id,
    is_active,
    created_at,
    updated_at
FROM source.songs
;