-- The purpose of this SQL script is to insert listening data into the 'fact_listening' table in the gold schema.


INSERT INTO gold.fact_listening (
    playback_id,
    date_key,
    time_key,
    user_key,
    song_key,
    device_key,
    playlist_key,
    plan_key,
    source_key,
    playback_timestamp,
    seconds_played,
    completed_flag,
    skipped_flag
)
WITH listening_sources AS (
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
        skipped
    FROM silver.listening_history
),
standardized_listening AS (
    SELECT
        playback_id,
        playback_timestamp,
        seconds_played,

        COALESCE(
            NULLIF(LOWER(BTRIM(device_type)), ''),
            'unknown'
        ) AS device_type,

        COALESCE(
            NULLIF(LOWER(BTRIM(source_type)), ''),
            'unknown'
        ) AS source_type,

        user_id,
        song_id,
        playlist_id,
        completed,
        skipped,

        playback_timestamp AT TIME ZONE 'UTC'
            AS playback_timestamp_utc

    FROM listening_sources
),
resolved_listening AS (
    SELECT
        s.playback_id,
        s.playback_timestamp,
        s.seconds_played,
        s.completed,
        s.skipped,

        TO_CHAR(
            s.playback_timestamp_utc,
            'YYYYMMDD'
        )::INTEGER AS date_key,

        TO_CHAR(
            s.playback_timestamp_utc,
            'HH24MI'
        )::INTEGER AS time_key,

        u.user_key,
        so.song_key,
        d.device_key,
        pl.playlist_key,
        pn.plan_key,
        src.source_key

    FROM standardized_listening s
    INNER JOIN LATERAL (
        SELECT
            du.user_key
        FROM gold.dim_user du
        WHERE du.user_id = s.user_id
        ORDER BY
            CASE
                WHEN s.playback_timestamp >= du.effective_start_timestamp
                    AND (
                        du.effective_end_timestamp IS NULL
                        OR s.playback_timestamp < du.effective_end_timestamp
                    )
                THEN 0

                WHEN du.effective_start_timestamp <= s.playback_timestamp
                THEN 1

                ELSE 2
            END,

            CASE
                WHEN du.effective_start_timestamp <= s.playback_timestamp
                THEN du.effective_start_timestamp
            END DESC,

            CASE
                WHEN du.effective_start_timestamp > s.playback_timestamp
                THEN du.effective_start_timestamp
            END ASC

        LIMIT 1
    ) u ON TRUE
    INNER JOIN gold.dim_song so
        ON s.song_id = so.song_id
    INNER JOIN gold.dim_device d
        ON s.device_type = d.device_type
        AND d.operating_system = 'unknown'
    LEFT JOIN gold.dim_playlist pl
        ON s.playlist_id = pl.playlist_id
    INNER JOIN gold.dim_source src
        ON s.source_type = src.source_name
    LEFT JOIN LATERAL (
        SELECT
            us.plan_name
        FROM silver.user_subscriptions us
        WHERE
            us.user_id = s.user_id
            AND s.playback_timestamp_utc::DATE
                BETWEEN us.start_date
                AND COALESCE(us.end_date, 'infinity'::DATE)
        ORDER BY
            us.start_date DESC
        LIMIT 1
    ) subscription ON TRUE
    INNER JOIN gold.dim_plan pn
        ON LOWER(BTRIM(pn.plan_name)) =
           LOWER(BTRIM(COALESCE(subscription.plan_name, 'Free')))
)
SELECT
    playback_id,
    date_key,
    time_key,
    user_key,
    song_key,
    device_key,
    playlist_key,
    plan_key,
    source_key,
    playback_timestamp,
    seconds_played,
    completed,
    skipped
FROM resolved_listening
ORDER BY
    playback_timestamp,
    playback_id
ON CONFLICT (playback_id)
DO NOTHING
;