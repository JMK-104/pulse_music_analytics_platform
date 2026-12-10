-- The purpose of this SQL script is to insert album data into the 'dim_album' table in the gold schema.

INSERT INTO gold.dim_album (
    album_id,
    album_name,
    album_type,
    release_date,
    release_decade,
    label_name,
    artist_key
)
WITH album_sources AS (
    SELECT
        a.album_id,
        a.album_title,
        a.release_date,
        a.release_decade,
        a.album_type,
        a.label_name,
        a.artist_id,
        d.artist_key
    FROM silver.albums a
    INNER JOIN gold.dim_artist d
        ON a.artist_id = d.artist_id
),
standardized_albums AS (
    SELECT
        album_id,
        COALESCE(
            NULLIF(BTRIM(album_title), ''),
            'unknown'
        ) AS album_name,
        NULLIF(BTRIM(album_type), '') AS album_type,
        release_date,
        NULLIF(BTRIM(release_decade), '') AS release_decade,
        NULLIF(BTRIM(label_name), '') AS label_name,
        artist_key
    FROM album_sources
)
SELECT
    album_id,
    album_name,
    album_type,
    release_date,
    release_decade,
    label_name,
    artist_key
FROM standardized_albums
ORDER BY
    album_id
ON CONFLICT (album_id)
DO UPDATE SET
    album_name = EXCLUDED.album_name,
    album_type = EXCLUDED.album_type,
    release_date = EXCLUDED.release_date,
    release_decade = EXCLUDED.release_decade,
    label_name = EXCLUDED.label_name,
    artist_key = EXCLUDED.artist_key
;
