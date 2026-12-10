-- The purpose of this SQL script is to load cleand data from the podcast_listening_history bronze table into the 'podcast_listening_history' table in the silver schema.

INSERT INTO silver.podcast_listening_history(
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
    CASE
        WHEN device_type IS NULL THEN 'Unknown'
        ELSE device_type
    END AS device_type,
    TRIM(source_type) AS source_type,
    user_id,
    episode_id,
    completed,
    created_at
FROM bronze.podcast_listening_history
;