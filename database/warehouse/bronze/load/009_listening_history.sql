-- The purpose of this SQL script is to load data from the listening_history source table into the 'listening_history' table in the bronze schema.

INSERT INTO bronze.listening_history (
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
    device_type,
    source_type,
    user_id,
    song_id,
    playlist_id,
    completed,
    skipped,
    created_at
FROM source.listening_history
;