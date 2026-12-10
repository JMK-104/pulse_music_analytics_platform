-- The purpose of this SQL script is to insert podcast playback data into the 'fact_podcast_play' table in the gold schema.
-- Requires gold.dim_date, gold.dim_time, gold.dim_user, gold.dim_episode, gold.dim_device and gold.dim_plan to be loaded first.
--
-- Derivations:
--   * date_key / time_key come from playback_timestamp (UTC), matched on full_date and on hour + minute.
--   * device_key is matched on device_type. silver has no operating system, so the lowest device_key
--     for that device_type is used. Plays with no device_type get a NULL device_key.
--   * plan_key is the plan the user held on the play date (latest subscription starting on or before that date,
--     and not yet ended). Plays with no matching subscription get a NULL plan_key.
--   * skipped_flag: a play that was not completed and covered less than 10% of the episode's duration.

INSERT INTO gold.fact_podcast_play (
    date_key,
    time_key,
    user_key,
    episode_key,
    device_key,
    plan_key,
    seconds_played,
    completed_flag,
    skipped_flag
)
WITH device_lookup AS (
    SELECT
        LOWER(BTRIM(device_type)) AS device_type,
        MIN(device_key) AS device_key
    FROM gold.dim_device
    GROUP BY LOWER(BTRIM(device_type))
),
plays AS (
    SELECT
        plh.podcast_playback_id,
        plh.user_id,
        plh.episode_id,
        (plh.playback_timestamp AT TIME ZONE 'UTC')::DATE AS play_date,
        EXTRACT(HOUR FROM plh.playback_timestamp AT TIME ZONE 'UTC')::INTEGER AS play_hour,
        EXTRACT(MINUTE FROM plh.playback_timestamp AT TIME ZONE 'UTC')::INTEGER AS play_minute,
        LOWER(BTRIM(plh.device_type)) AS device_type,
        plh.seconds_played,
        plh.completed,
        pe.duration_seconds
    FROM silver.podcast_listening_history AS plh
    INNER JOIN silver.podcast_episodes AS pe
        ON pe.episode_id = plh.episode_id
)
SELECT
    dd.date_key,
    dt.time_key,
    du.user_key,
    de.episode_key,
    dl.device_key,
    dp.plan_key,
    p.seconds_played,
    p.completed AS completed_flag,
    (
        NOT p.completed
        AND p.seconds_played < 0.10 * p.duration_seconds
    ) AS skipped_flag
FROM plays AS p
INNER JOIN gold.dim_date AS dd
    ON dd.full_date = p.play_date
INNER JOIN gold.dim_time AS dt
    ON dt.hour = p.play_hour
    AND dt.minute = p.play_minute
INNER JOIN gold.dim_user AS du
    ON du.user_id = p.user_id
INNER JOIN gold.dim_episode AS de
    ON de.episode_id = p.episode_id
LEFT JOIN device_lookup AS dl
    ON dl.device_type = p.device_type
LEFT JOIN LATERAL (
    SELECT LOWER(BTRIM(us.plan_name)) AS plan_name
    FROM silver.user_subscriptions AS us
    WHERE us.user_id = p.user_id
      AND us.start_date <= p.play_date
      AND (us.end_date IS NULL OR us.end_date >= p.play_date)
    ORDER BY us.start_date DESC
    LIMIT 1
) AS sub ON TRUE
LEFT JOIN gold.dim_plan AS dp
    ON LOWER(BTRIM(dp.plan_name)) = sub.plan_name
ORDER BY
    dd.date_key,
    dt.time_key,
    du.user_key
;
