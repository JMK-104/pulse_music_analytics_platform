-- The purpose of this SQL script is to conduct Dimensional Consistency and Uniquness validation on the gold layer

-- Test 2.1: dim_user SCD Type 2 integrity (exactly one active row per user_id, no inverted/overlapping windows)
WITH user_scd_checks AS (
    -- More than one current/open record per business user_id
    SELECT user_id::TEXT AS issue_id
    FROM gold.dim_user
    WHERE effective_end_timestamp IS NULL
    GROUP BY user_id
    HAVING COUNT(*) > 1

    UNION ALL
    -- Inverted effective timestamps
    SELECT user_key::TEXT
    FROM gold.dim_user
    WHERE effective_end_timestamp IS NOT NULL
      AND effective_end_timestamp < effective_start_timestamp

    UNION ALL
    -- Overlapping SCD Type 2 intervals for the same user_id
    SELECT a.user_key::TEXT
    FROM gold.dim_user a
    JOIN gold.dim_user b
        ON a.user_id = b.user_id
       AND a.user_key <> b.user_key
       AND a.effective_start_timestamp < COALESCE(b.effective_end_timestamp, 'infinity'::TIMESTAMPTZ)
       AND COALESCE(a.effective_end_timestamp, 'infinity'::TIMESTAMPTZ) > b.effective_start_timestamp
)
SELECT
    'gold_dim_user_scd2_consistency' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM user_scd_checks
;

-- Test 2.2: No duplicate natural business keys in Type 1 dimensions
WITH violations AS (
    SELECT 'dim_artist' AS dim_name, artist_id::TEXT AS bk FROM gold.dim_artist GROUP BY artist_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'dim_album', album_id::TEXT FROM gold.dim_album GROUP BY album_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'dim_song', song_id::TEXT FROM gold.dim_song GROUP BY song_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'dim_playlist', playlist_id::TEXT FROM gold.dim_playlist GROUP BY playlist_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'dim_podcast', podcast_id::TEXT FROM gold.dim_podcast GROUP BY podcast_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'dim_episode', episode_id::TEXT FROM gold.dim_episode GROUP BY episode_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'dim_plan', plan_id::TEXT FROM gold.dim_plan GROUP BY plan_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'dim_campaign', campaign_id::TEXT FROM gold.dim_campaign GROUP BY campaign_id HAVING COUNT(*) > 1
)
SELECT
    'gold_type1_dimensions_unique_business_keys' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 2.3: No duplicate event/transaction business keys in Gold fact tables
WITH violations AS (
    SELECT 'fact_listening' AS fact_name, playback_id::TEXT AS bk FROM gold.fact_listening GROUP BY playback_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'fact_payment', payment_id::TEXT FROM gold.fact_payment GROUP BY payment_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'fact_sessions', session_id::TEXT FROM gold.fact_session GROUP BY session_id HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'fact_subscription_event', subscription_id::TEXT FROM gold.fact_subscription_event GROUP BY subscription_id, event_type, date_key HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'fact_campaign_performance', campaign_key::TEXT || '_' || date_key::TEXT FROM gold.fact_campaign_performance GROUP BY campaign_key, date_key HAVING COUNT(*) > 1
)
SELECT
    'gold_fact_tables_unique_business_keys' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;