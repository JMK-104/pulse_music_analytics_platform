-- The purpose of this SQL script is to conduct Gold business rule and transformation validation on the gold layer

-- Test 3.1: Currency conversion calculation and payment flags consistency in fact_payment
WITH violations AS (
    SELECT payment_key
    FROM gold.fact_payment
    WHERE original_amount <= 0
       OR usd_amount <= 0
       OR exchange_rate_to_usd <= 0
       OR ABS(usd_amount - ROUND((original_amount * exchange_rate_to_usd)::NUMERIC, 2)) > 0.01
       OR (original_currency = 'USD' AND exchange_rate_to_usd <> 1)
       OR (successful_flag AND refunded_flag)
)
SELECT
    'gold_fact_payment_currency_and_flags_valid' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 3.2: Listening & podcast playback durations and flags conform to dimension durations
WITH violations AS (
    SELECT fl.listening_key::TEXT AS record_key
    FROM gold.fact_listening fl
    JOIN gold.dim_song ds ON fl.song_key = ds.song_key
    WHERE fl.seconds_played < 0
       OR (fl.completed_flag AND fl.skipped_flag)
       OR (fl.completed_flag AND fl.seconds_played <= 0)

    UNION ALL

    SELECT fpp.podcast_play_key::TEXT
    FROM gold.fact_podcast_play fpp
    JOIN gold.dim_episode de ON fpp.episode_key = de.episode_key
    WHERE fpp.seconds_played < 0
       OR (fpp.completed_flag AND fpp.skipped_flag)
       OR (fpp.completed_flag AND fpp.seconds_played <= 0)
)
SELECT
    'gold_playback_duration_and_flags_valid' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;


-- Test 3.3: fact_sessions non-negative duration and activity counts
WITH violations AS (
    SELECT session_key
    FROM gold.fact_session
    WHERE session_duration_in_seconds < 0
       OR songs_played < 0
       OR podcasts_played < 0
)
SELECT
    'gold_fact_sessions_metrics_non_negative' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 3.4: fact_campaign_performance non-negative metrics and funnel order
WITH violations AS (
    SELECT campaign_performance_key
    FROM gold.fact_campaign_performance
    WHERE spend < 0
       OR impressions < 0
       OR clicks < 0
       OR conversions < 0
       OR clicks > impressions
       OR conversions > clicks
)
SELECT
    'gold_fact_campaign_performance_funnel_valid' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;