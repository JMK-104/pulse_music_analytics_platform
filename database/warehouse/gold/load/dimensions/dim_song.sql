-- The purpose of this SQL script is to insert song data into the 'dim_song' table in the gold schema.

INSERT INTO gold.dim_song (
    song_id,
    artist_key,
    album_key,
    title,
    genre,
    duration_seconds,
    playback_completion_rate,
    release_date,
    release_decade,
    explicit,
    is_active
)
WITH song_sources AS (
    SELECT
        s.song_id,
        s.song_title,
        s.genre,
        s.duration_seconds,
        s.playback_completion_rate,
        s.release_date,
        s.release_decade,
        s.explicit,
        s.is_active,
        ar.artist_key,
        al.album_key
    FROM silver.songs s
    INNER JOIN gold.dim_artist ar
        ON s.artist_id = ar.artist_id
    LEFT JOIN gold.dim_album al
        ON s.album_id = al.album_id
    WHERE
        s.album_id IS NULL
        OR al.album_key IS NOT NULL
),
standardized_songs AS (
    SELECT
        song_id,
        artist_key,
        album_key,
        COALESCE(
            NULLIF(BTRIM(song_title), ''),
            'unknown'
        ) AS title,
        COALESCE(
            NULLIF(LOWER(BTRIM(genre)), ''),
            'unknown'
        ) AS genre,
        duration_seconds,
        playback_completion_rate,
        release_date,
        NULLIF(BTRIM(release_decade), '') AS release_decade,
        explicit,
        is_active
    FROM song_sources
)
SELECT
    song_id,
    artist_key,
    album_key,
    title,
    genre,
    duration_seconds,
    playback_completion_rate,
    release_date,
    release_decade,
    explicit,
    is_active
FROM standardized_songs
ORDER BY
    song_id
ON CONFLICT (song_id)
DO UPDATE SET
    artist_key = EXCLUDED.artist_key,
    album_key = EXCLUDED.album_key,
    title = EXCLUDED.title,
    genre = EXCLUDED.genre,
    duration_seconds = EXCLUDED.duration_seconds,
    playback_completion_rate = EXCLUDED.playback_completion_rate,
    release_date = EXCLUDED.release_date,
    release_decade = EXCLUDED.release_decade,
    explicit = EXCLUDED.explicit,
    is_active = EXCLUDED.is_active
;
