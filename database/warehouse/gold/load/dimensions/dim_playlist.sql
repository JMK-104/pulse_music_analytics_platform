-- The purpose of this SQL script is to insert playlist data into the 'dim_playlist' table in the gold schema.

INSERT INTO gold.dim_playlist (
    playlist_id,
    playlist_name,
    playlist_description,
    creator_type,
    public,
    creation_date
)
WITH playlist_sources AS (
    SELECT
        playlist_id,
        playlist_name,
        playlist_description,
        playlist_type,
        is_public,
        created_at
    FROM silver.playlists
),
standardized_playlists AS (
    SELECT
        playlist_id,
        COALESCE(
            NULLIF(BTRIM(playlist_name), ''),
            'unknown'
        ) AS playlist_name,
        NULLIF(BTRIM(playlist_description), '') AS playlist_description,
        COALESCE(
            NULLIF(LOWER(BTRIM(playlist_type)), ''),
            'unknown'
        ) AS creator_type,
        is_public AS public,
        (created_at AT TIME ZONE 'UTC')::DATE AS creation_date
    FROM playlist_sources
)
SELECT
    playlist_id,
    playlist_name,
    playlist_description,
    creator_type,
    public,
    creation_date
FROM standardized_playlists
ORDER BY
    playlist_id
ON CONFLICT (playlist_id)
DO UPDATE SET
    playlist_name = EXCLUDED.playlist_name,
    playlist_description = EXCLUDED.playlist_description,
    creator_type = EXCLUDED.creator_type,
    public = EXCLUDED.public,
    creation_date = EXCLUDED.creation_date
;