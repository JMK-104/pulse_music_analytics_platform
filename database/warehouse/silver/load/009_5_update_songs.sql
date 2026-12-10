-- Update playback_completion_rate in songs table

WITH song_completion AS (
    SELECT
        l.song_id,
        AVG((l.seconds_played * 1.0) / NULLIF(s.duration_seconds * 1.0, 0)) AS avg_completion_rate
    FROM silver.listening_history l
    JOIN silver.songs s
        ON l.song_id = s.song_id
    GROUP BY l.song_id
)
UPDATE silver.songs s
SET
    playback_completion_rate = sc.avg_completion_rate,
    updated_at = CURRENT_TIMESTAMP
FROM song_completion sc
WHERE s.song_id = sc.song_id
  AND s.playback_completion_rate IS DISTINCT FROM sc.avg_completion_rate
;