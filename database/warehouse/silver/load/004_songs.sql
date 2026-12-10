-- The purpose of this SQL script is to load cleand data from the songs bronze table into the 'songs' table in the silver schema.

INSERT INTO silver.songs(
    song_id,
    song_title,
    genre,
    duration_seconds,
    playback_completion_rate,
    release_date,
    release_decade,
    explicit,
    artist_id,
    album_id,
    is_active,
    created_at,
    updated_at
)
SELECT
    song_id,
    TRIM(song_title) AS song_title,
    CASE
        WHEN genre = 'hip_hop' THEN 'Hip-Hop'
        WHEN genre = 'metal' THEN 'Metal'
        WHEN genre = 'latin' THEN 'Latin'
        WHEN genre = 'afrobeats' THEN 'Afrobeats'
        WHEN genre = 'classical' THEN 'Classical'
        WHEN genre = 'reggae' THEN 'Reggae'
        WHEN genre = 'electronic' THEN 'Electronic'
        WHEN genre = 'jazz' THEN 'Jazz'
        WHEN genre = 'country' THEN 'Country'
        WHEN genre = 'pop' THEN 'Pop'
        WHEN genre = 'r_and_b' THEN 'R&B'
        WHEN genre = 'alternative' THEN 'Alternative'
        WHEN genre = 'rock' THEN 'Rock'
    END AS genre,
    duration_seconds,
    0,
    release_date,
    CASE
        WHEN date_part('year', release_date) BETWEEN 1960 AND 1969
            THEN '1960s'
        WHEN date_part('year', release_date) BETWEEN 1970 AND 1979
            THEN '1970s'
        WHEN date_part('year', release_date) BETWEEN 1980 AND 1989
            THEN '1980s'
        WHEN date_part('year', release_date) BETWEEN 1990 AND 1999
            THEN '1990s'
        WHEN date_part('year', release_date) BETWEEN 2000 AND 2009
            THEN '2000s'
        WHEN date_part('year', release_date) BETWEEN 2010 AND 2019
            THEN '2010s'
        WHEN date_part('year', release_date) >= 2020
            THEN '2020s'
    END AS release_decade,
    explicit,
    artist_id,
    album_id,
    is_active,
    created_at,
    updated_at
FROM bronze.songs
;