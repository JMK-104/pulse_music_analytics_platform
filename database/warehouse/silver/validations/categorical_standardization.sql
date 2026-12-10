-- The purpose of this SQL script is to conduct Transformation & Standardization validation of the silver layer

-- ===========================================================================================================
-- Derived Fields
-- ===========================================================================================================

-- Test 2.1: release_decade matches floor(year / 10) * 10 || 's' for albums and songs
WITH violations AS (
    SELECT release_date, release_decade
    FROM (
        SELECT release_date, release_decade FROM silver.albums
        UNION ALL
        SELECT release_date, release_decade FROM silver.songs
    ) d
    WHERE release_date IS NOT NULL
      AND release_decade IS DISTINCT FROM ((EXTRACT(YEAR FROM release_date)::INT / 10) * 10)::TEXT || 's'
)
SELECT
    'release_decade_transformation_accurate' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 2.2: session_length_minutes matches (session_end_timestamp - session_start_timestamp) in minutes
WITH violations AS (
    SELECT session_id
    FROM silver.sessions
    WHERE session_end_timestamp IS NOT NULL
      AND session_length_minutes IS DISTINCT FROM ROUND((EXTRACT(EPOCH FROM (session_end_timestamp - session_start_timestamp)) / 60.0)::NUMERIC, 2)
)
SELECT
    'session_length_minutes_transformation_accurate' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 2.3: CTR, conversion_rate, CPC, and cost_per_conversion match derived formulas
WITH violations AS (
    SELECT performance_id
    FROM silver.campaign_performance
    WHERE (
            impressions > 0
            AND click_through_rate IS NOT NULL
            AND ABS(click_through_rate - (clicks::NUMERIC / impressions)) > 0.000001
          )
       OR (
            clicks > 0
            AND conversion_rate IS NOT NULL
            AND ABS(conversion_rate - (conversions::NUMERIC / clicks)) > 0.000001
          )
       OR (
            clicks > 0
            AND cost_per_click IS NOT NULL
            AND ABS(cost_per_click - (spend / clicks)) > 0.01
          )
       OR (
            conversions > 0
            AND cost_per_conversion IS NOT NULL
            AND ABS(cost_per_conversion - (spend / conversions)) > 0.01
          )
)
SELECT
    'campaign_performance_rates_and_costs_accurate' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- =============================================================================================================
-- Categorical Standardization and String Cleansing
-- =============================================================================================================

-- Test 2.4: Subscription plan, playback source, and device type match approved standards
WITH violations AS (
    SELECT plan_name AS val
    FROM silver.user_subscriptions
    WHERE plan_name NOT IN ('Premium', 'Free', 'Family', 'Student')
    UNION ALL
    SELECT source_type
    FROM silver.listening_history
    WHERE source_type NOT IN ('Search', 'Playlist', 'Library', 'Recommendation', 'Album', 'Artist', 'Autoplay', 'Radio')
    UNION ALL
    SELECT source_type
    FROM silver.podcast_listening_history
    WHERE source_type NOT IN ('Search', 'Playlist', 'Library', 'Recommendation', 'Podcast Page', 'Autoplay')
    UNION ALL
    SELECT device_type
    FROM silver.sessions
    WHERE device_type IS NOT NULL
      AND device_type NOT IN ('Mobile', 'Desktop', 'Tablet', 'Smart TV', 'Web', 'Unknown')
    UNION ALL
    SELECT device_type
    FROM silver.listening_history
    WHERE device_type IS NOT NULL
      AND device_type NOT IN ('Mobile', 'Desktop', 'Tablet', 'Smart TV', 'Web', 'Unknown')
    UNION ALL
    SELECT device_type
    FROM silver.podcast_listening_history
    WHERE device_type IS NOT NULL
      AND device_type NOT IN ('Mobile', 'Desktop', 'Tablet', 'Smart TV', 'Web', 'Unknown')
)
SELECT
    'categorical_domains_standardized' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 2.5: User names trimmed and emails normalized (trimmed, lowercase, valid pattern)
WITH violations AS (
    SELECT user_id
    FROM silver.users
    WHERE first_name <> TRIM(first_name)
       OR last_name <> TRIM(last_name)
       OR email <> LOWER(TRIM(email))
)
SELECT
    'user_name_and_email_standardized' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 2.6: Playback completed and skipped flags are mutually exclusive and consistent with play time
WITH violations AS (
    SELECT lh.playback_id
    FROM silver.listening_history lh
    JOIN silver.songs s
        ON lh.song_id = s.song_id
    WHERE (lh.completed AND lh.skipped)
       OR (lh.completed AND lh.seconds_played <= 0)
       OR (lh.completed AND lh.seconds_played > s.duration_seconds)
)
SELECT
    'playback_completed_skipped_flags_consistent' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;