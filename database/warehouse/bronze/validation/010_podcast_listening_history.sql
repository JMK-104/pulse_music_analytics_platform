-- The purpose of this SQL script is to validate data inserted in the 'podcast_listening_history' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.podcast_listening_history) AS source_count,
    (SELECT COUNT(*) FROM bronze.podcast_listening_history) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.podcast_listening_history) = (SELECT COUNT(*) FROM bronze.podcast_listening_history) THEN 'PASS'
        ELSE 'FAIL'
    END AS podcast_listening_history_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.podcast_playback_id IS NULL
        OR b.podcast_playback_id IS NULL
    ) AS podcast_listening_history_unmatched_records
FROM source.podcast_listening_history s
FULL OUTER JOIN bronze.podcast_listening_history b
    ON s.podcast_playback_id = b.podcast_playback_id
;

-- Record Alignment Check
WITH podcast_listening_history_val AS (
SELECT
    CASE
        WHEN s.playback_timestamp = b.playback_timestamp THEN 0
        WHEN s.playback_timestamp IS NULL AND b.playback_timestamp IS NULL THEN 0
        ELSE 1
    END AS playback_timestamp_check,
    CASE
        WHEN s.seconds_played = b.seconds_played THEN 0
        WHEN s.seconds_played IS NULL AND b.seconds_played IS NULL THEN 0
        ELSE 1
    END AS seconds_played_check,
    CASE
        WHEN s.device_type = b.device_type THEN 0
        WHEN s.device_type IS NULL AND b.device_type IS NULL THEN 0
        ELSE 1
    END AS device_type_check,
    CASE
        WHEN s.source_type = b.source_type THEN 0
        WHEN s.source_type IS NULL AND b.source_type IS NULL THEN 0
        ELSE 1
    END AS source_type_check,
    CASE
        WHEN s.user_id = b.user_id THEN 0
        WHEN s.user_id IS NULL AND b.user_id IS NULL THEN 0
        ELSE 1
    END AS user_id_check,
    CASE
        WHEN s.episode_id = b.episode_id THEN 0
        WHEN s.episode_id IS NULL AND b.episode_id IS NULL THEN 0
        ELSE 1
    END AS episode_id_check,
    CASE
        WHEN s.completed = b.completed THEN 0
        WHEN s.completed IS NULL AND b.completed IS NULL THEN 0
        ELSE 1
    END AS completed_check,
    CASE
        WHEN s.created_at = b.created_at THEN 0
        WHEN s.created_at IS NULL AND b.created_at IS NULL THEN 0
        ELSE 1
    END AS created_at_check
FROM source.podcast_listening_history s
FULL OUTER JOIN bronze.podcast_listening_history b
    ON s.podcast_playback_id = b.podcast_playback_id
),
intermediate_results AS (
SELECT
    SUM(playback_timestamp_check) AS playback_timestamp_result,
    SUM(seconds_played_check) AS seconds_played_result,
    SUM(device_type_check) AS device_type_result,
    SUM(source_type_check) AS source_type_result,
    SUM(user_id_check) AS user_id_result,
    SUM(episode_id_check) AS episode_id_result,
    SUM(completed_check) AS completed_result,
    SUM(created_at_check) AS created_at_result
FROM podcast_listening_history_val
)
SELECT
    playback_timestamp_result + seconds_played_result + device_type_result + source_type_result + user_id_result + episode_id_result + completed_result + created_at_result AS total_discrepancies,
    CASE
        WHEN playback_timestamp_result + seconds_played_result + device_type_result + source_type_result + user_id_result + episode_id_result + completed_result + created_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS podcast_listening_history_alignment_status
FROM intermediate_results
;