-- The purpose of this SQL script is to load cleand data from the playlists bronze table into the 'playlists' table in the silver schema.

INSERT INTO silver.playlists(
    playlist_id,
    playlist_name,
    playlist_description,
    playlist_type,
    user_id,
    is_public,
    created_at,
    updated_at
)
SELECT
    playlist_id,
    TRIM(playlist_name) as playlist_name,
    TRIM(playlist_description) as playlist_description,
    TRIM(playlist_type) as playlist_type,
    user_id,
    is_public,
    created_at,
    updated_at
FROM bronze.playlists
;