-- The purpose of this SQL scipt is to insert playlist data from the 'playlists' source table into the 'playlists' table in the bronze schema.

INSERT INTO bronze.playlists (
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
    playlist_name,
    playlist_description,
    playlist_type,
    user_id,
    is_public,
    created_at,
    updated_at
FROM source.playlists
;