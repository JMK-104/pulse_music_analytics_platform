-- The purpose of this sql script is to insert albums data from the albums source table into the 'albums' table in the bronze schema.

INSERT INTO bronze.albums (
    album_id,
    album_title,
    release_date,
    album_type,
    label_name,
    artist_id,
    created_at,
    updated_at
)
SELECT
    album_id,
    album_title,
    release_date,
    album_type,
    label_name,
    artist_id,
    created_at,
    updated_at
FROM source.albums
;