-- The purpose of this SQL script is to insert session data into the 'fact_session' table in the gold schema.


INSERT INTO gold.fact_session (
    session_id,
    date_key,
    user_key,
    device_key,
    session_start_timestamp,
    session_duration_in_seconds,
    songs_played,
    podcasts_played
)
WITH session_sources AS (
    SELECT
        session_id,
        session_start_timestamp,
        session_end_timestamp,
        session_length_minutes,
        user_id,

        COALESCE(
            NULLIF(LOWER(BTRIM(device_type)), ''),
            'unknown'
        ) AS device_type,

        COALESCE(
            NULLIF(LOWER(BTRIM(operating_system)), ''),
            'unknown'
        ) AS operating_system,

        session_start_timestamp AT TIME ZONE 'UTC'
            AS session_start_timestamp_utc

    FROM silver.sessions
),

song_activity AS (
    SELECT
        s.session_id,
        COUNT(DISTINCT lh.playback_id)::INTEGER AS songs_played

    FROM session_sources s

    INNER JOIN silver.listening_history lh
        ON lh.user_id = s.user_id
        AND lh.playback_timestamp >= s.session_start_timestamp
        AND lh.playback_timestamp < s.session_end_timestamp

    WHERE s.session_end_timestamp IS NOT NULL

    GROUP BY
        s.session_id
),

podcast_activity AS (
    SELECT
        s.session_id,
        COUNT(DISTINCT ph.podcast_playback_id)::INTEGER
            AS podcasts_played

    FROM session_sources s

    INNER JOIN silver.podcast_listening_history ph
        ON ph.user_id = s.user_id
        AND ph.playback_timestamp >= s.session_start_timestamp
        AND ph.playback_timestamp < s.session_end_timestamp

    WHERE s.session_end_timestamp IS NOT NULL

    GROUP BY
        s.session_id
),

resolved_sessions AS (
    SELECT
        s.session_id,

        TO_CHAR(
            s.session_start_timestamp_utc,
            'YYYYMMDD'
        )::INTEGER AS date_key,

        u.user_key,
        d.device_key,

        s.session_start_timestamp,

        CASE
            WHEN s.session_end_timestamp IS NULL
                THEN NULL
            ELSE ROUND(
                s.session_length_minutes * 60
            )::INTEGER
        END AS session_duration_in_seconds,

        CASE
            WHEN s.session_end_timestamp IS NULL
                THEN NULL
            ELSE COALESCE(sa.songs_played, 0)
        END AS songs_played,

        CASE
            WHEN s.session_end_timestamp IS NULL
                THEN NULL
            ELSE COALESCE(pa.podcasts_played, 0)
        END AS podcasts_played

    FROM session_sources s

    INNER JOIN gold.dim_user u
        ON s.user_id = u.user_id
        AND s.session_start_timestamp
            >= u.effective_start_timestamp
        AND (
            u.effective_end_timestamp IS NULL
            OR s.session_start_timestamp
                < u.effective_end_timestamp
        )

    INNER JOIN gold.dim_device d
        ON s.device_type = LOWER(BTRIM(d.device_type))
        AND s.operating_system =
            COALESCE(
                NULLIF(LOWER(BTRIM(d.operating_system)), ''),
                'unknown'
            )

    INNER JOIN gold.dim_date dt
        ON dt.date_key = TO_CHAR(
            s.session_start_timestamp_utc,
            'YYYYMMDD'
        )::INTEGER

    LEFT JOIN song_activity sa
        ON s.session_id = sa.session_id

    LEFT JOIN podcast_activity pa
        ON s.session_id = pa.session_id
)
SELECT
    session_id,
    date_key,
    user_key,
    device_key,
    session_start_timestamp,
    session_duration_in_seconds,
    songs_played,
    podcasts_played

FROM resolved_sessions

ORDER BY
    session_start_timestamp,
    session_id

ON CONFLICT (session_id)
DO UPDATE SET
    date_key = EXCLUDED.date_key,
    user_key = EXCLUDED.user_key,
    device_key = EXCLUDED.device_key,
    session_start_timestamp =
        EXCLUDED.session_start_timestamp,
    session_duration_in_seconds =
        EXCLUDED.session_duration_in_seconds,
    songs_played = EXCLUDED.songs_played,
    podcasts_played = EXCLUDED.podcasts_played
;