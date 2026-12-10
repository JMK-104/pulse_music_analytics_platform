-- The purpose of this SQL script is to load cleand data from the listening_history bronze table into the 'listening_history' table in the silver schema.

INSERT INTO silver.listening_history(
    playback_id,
    playback_timestamp,
    seconds_played,
    device_type,
    source_type,
    user_id,
    song_id,
    playlist_id,
    completed,
    skipped,
    created_at
)
SELECT
    playback_id,
    playback_timestamp,
    seconds_played,
    CASE
        WHEN device_type IS NULL THEN 'Unknown'
        ELSE device_type
    END AS device_type,
    TRIM(source_type) AS source_type,
    user_id,
    song_id,
    playlist_id,
    completed,
    skipped,
    created_at
FROM bronze.listening_history
;