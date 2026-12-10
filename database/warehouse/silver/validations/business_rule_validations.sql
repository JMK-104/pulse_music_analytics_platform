-- The purpose of this SQL script is to conduct Business Rule validation of the silver layer

-- =========================================================================================
-- Content and Playback Durations
-- =========================================================================================

-- Test 1.1: Song playback duration within [0, song.duration_seconds]
WITH violations AS (
    SELECT lh.playback_id
    FROM silver.listening_history lh
    JOIN silver.songs s
        ON lh.song_id = s.song_id
    WHERE lh.seconds_played < 0
       OR lh.seconds_played > s.duration_seconds
)
SELECT
    'song_playback_duration_bounds' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.2: Podcast playback duration within [0, episode.duration_seconds]
WITH violations AS (
    SELECT plh.podcast_playback_id
    FROM silver.podcast_listening_history plh
    JOIN silver.podcast_episodes pe
        ON plh.episode_id = pe.episode_id
    WHERE plh.seconds_played < 0
       OR plh.seconds_played > pe.duration_seconds
)
SELECT
    'podcast_playback_duration_bounds' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.3: Session end timestamp not before start timestamp & non-negative length
WITH violations AS (
    SELECT session_id
    FROM silver.sessions
    WHERE session_end_timestamp IS NOT NULL
      AND (
          session_end_timestamp < session_start_timestamp
          OR session_length_minutes < 0
      )
)
SELECT
    'session_duration_non_negative' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- =========================================================================================
-- Dates and Temporal Bounds
-- =========================================================================================

-- Test 1.4: Release dates for albums, songs, and podcast episodes not in the future
WITH violations AS (
    SELECT album_id::TEXT AS id FROM silver.albums WHERE release_date > CURRENT_DATE
    UNION ALL
    SELECT song_id::TEXT FROM silver.songs WHERE release_date > CURRENT_DATE
    UNION ALL
    SELECT episode_id::TEXT FROM silver.podcast_episodes WHERE release_date > CURRENT_DATE
)
SELECT
    'release_dates_not_in_future' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations;

-- Test 1.5: Artist active_end_date not before active_start_date
WITH violations AS (
    SELECT artist_id
    FROM silver.artists
    WHERE active_start_date IS NOT NULL
      AND active_end_date IS NOT NULL
      AND active_end_date < active_start_date
)
SELECT
    'artist_active_date_range_valid' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.6: Subscription end_date not before start_date
WITH violations AS (
    SELECT subscription_id
    FROM silver.user_subscriptions
    WHERE end_date IS NOT NULL
      AND end_date < start_date
)
SELECT
    'subscription_date_range_valid' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- ========================================================================================
-- Payment & Campaign Metrics
-- ========================================================================================

-- Test 1.7: Payment amount strictly positive and 3-letter currency code
WITH violations AS (
    SELECT payment_id
    FROM silver.payments
    WHERE amount <= 0
       OR currency !~ '^[A-Z]{3}$'
)
SELECT
    'payment_amount_and_currency_valid' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.8: Campaign performance non-negative metrics and conversions <= clicks <= impressions
WITH violations AS (
    SELECT performance_id
    FROM silver.campaign_performance
    WHERE COALESCE(spend, 0) < 0
       OR COALESCE(impressions, 0) < 0
       OR COALESCE(clicks, 0) < 0
       OR COALESCE(conversions, 0) < 0
       OR (clicks IS NOT NULL AND impressions IS NOT NULL AND clicks > impressions)
       OR (conversions IS NOT NULL AND clicks IS NOT NULL AND conversions > clicks)
)
SELECT
    'campaign_performance_funnel_valid' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.9: Marketing campaign budget, spend, and funnel bounds
WITH violations AS (
    SELECT campaign_id
    FROM silver.marketing_campaigns
    WHERE budget < 0
       OR spend < 0
       OR COALESCE(impressions, 0) < 0
       OR COALESCE(clicks, 0) < 0
       OR COALESCE(conversions, 0) < 0
       OR (clicks IS NOT NULL AND impressions IS NOT NULL AND clicks > impressions)
       OR (conversions IS NOT NULL AND clicks IS NOT NULL AND conversions > clicks)
)
SELECT
    'marketing_campaign_metrics_valid' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;