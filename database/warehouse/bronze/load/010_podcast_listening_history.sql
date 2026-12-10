-- The purpose of this SQL script is to load data from the podcast_listening_history source table into the 'podcast_listening_history' table in the bronze schema.

INSERT INTO bronze.podcast_listening_history (
    podcast_playback_id,
    playback_timestamp,
    seconds_played,
    device_type,
    source_type,
    user_id,
    episode_id,
    completed,
    created_at
)
SELECT
    podcast_playback_id,
    playback_timestamp,
    seconds_played,
    device_type,
    source_type,
    user_id,
    episode_id,
    completed,
    created_at
FROM source.podcast_listening_history
;