-- The purpose of this SQL script is to conduct Referential Integrity and Surrogate Key Resolution validation on the gold layer

-- Test 1.1: All fact_listening foreign keys resolve to valid dimension surrogate keys
WITH violations AS (
    SELECT fl.listening_key
    FROM gold.fact_listening fl
    LEFT JOIN gold.dim_date dd ON fl.date_key = dd.date_key
    LEFT JOIN gold.dim_time dt ON fl.time_key = dt.time_key
    LEFT JOIN gold.dim_user du ON fl.user_key = du.user_key
    LEFT JOIN gold.dim_song ds ON fl.song_key = ds.song_key
    LEFT JOIN gold.dim_device dv ON fl.device_key = dv.device_key
    LEFT JOIN gold.dim_playlist dp ON fl.playlist_key = dp.playlist_key
    LEFT JOIN gold.dim_plan dpl ON fl.plan_key = dpl.plan_key
    LEFT JOIN gold.dim_source dsr ON fl.source_key = dsr.source_key
    WHERE dd.date_key IS NULL
       OR dt.time_key IS NULL
       OR du.user_key IS NULL
       OR ds.song_key IS NULL
       OR dv.device_key IS NULL
       OR (fl.playlist_key IS NOT NULL AND dp.playlist_key IS NULL)
       OR dpl.plan_key IS NULL
       OR dsr.source_key IS NULL
)
SELECT
    'gold_fact_listening_fk_resolution' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.2: All fact_podcast_play foreign keys resolve to valid dimension surrogate keys
-- Test 1.2: Podcast playback foreign keys resolve (allowing NULL plan_key)
WITH violations AS (
    SELECT fpp.podcast_play_key
    FROM gold.fact_podcast_play fpp
    LEFT JOIN gold.dim_date dd ON fpp.date_key = dd.date_key
    LEFT JOIN gold.dim_time dt ON fpp.time_key = dt.time_key
    LEFT JOIN gold.dim_user du ON fpp.user_key = du.user_key
    LEFT JOIN gold.dim_episode de ON fpp.episode_key = de.episode_key
    LEFT JOIN gold.dim_device dv ON fpp.device_key = dv.device_key
    LEFT JOIN gold.dim_plan dpl ON fpp.plan_key = dpl.plan_key
    WHERE dd.date_key IS NULL
       OR dt.time_key IS NULL
       OR du.user_key IS NULL
       OR de.episode_key IS NULL
       OR dv.device_key IS NULL
       OR (fpp.plan_key IS NOT NULL AND dpl.plan_key IS NULL)
)
SELECT
    'gold_fact_podcast_play_fk_resolution' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.3: All fact_sessions foreign keys resolve to valid dimension surrogate keys
WITH violations AS (
    SELECT fs.session_key
    FROM gold.fact_session fs
    LEFT JOIN gold.dim_date dd ON fs.date_key = dd.date_key
    LEFT JOIN gold.dim_user du ON fs.user_key = du.user_key
    LEFT JOIN gold.dim_device dv ON fs.device_key = dv.device_key
    WHERE dd.date_key IS NULL
       OR du.user_key IS NULL
       OR dv.device_key IS NULL
)
SELECT
    'gold_fact_sessions_fk_resolution' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.4: All fact_payment foreign keys resolve to valid dimension surrogate keys
WITH violations AS (
    SELECT fp.payment_key
    FROM gold.fact_payment fp
    LEFT JOIN gold.dim_date dd ON fp.date_key = dd.date_key
    LEFT JOIN gold.dim_user du ON fp.user_key = du.user_key
    LEFT JOIN gold.dim_plan dpl ON fp.plan_key = dpl.plan_key
    LEFT JOIN gold.dim_payment_method dpm ON fp.payment_method_key = dpm.payment_method_key
    WHERE dd.date_key IS NULL
       OR du.user_key IS NULL
       OR dpl.plan_key IS NULL
       OR dpm.payment_method_key IS NULL
)
SELECT
    'gold_fact_payment_fk_resolution' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.5: All fact_subscription_event and fact_campaign_performance foreign keys resolve
WITH violations AS (
    SELECT fse.subscription_event_key::TEXT AS record_key
    FROM gold.fact_subscription_event fse
    LEFT JOIN gold.dim_date dd ON fse.date_key = dd.date_key
    LEFT JOIN gold.dim_user du ON fse.user_key = du.user_key
    LEFT JOIN gold.dim_plan dpl ON fse.plan_key = dpl.plan_key
    WHERE dd.date_key IS NULL
       OR du.user_key IS NULL
       OR dpl.plan_key IS NULL

    UNION ALL

    SELECT fcp.campaign_performance_key::TEXT
    FROM gold.fact_campaign_performance fcp
    LEFT JOIN gold.dim_date dd ON fcp.date_key = dd.date_key
    LEFT JOIN gold.dim_campaign dc ON fcp.campaign_key = dc.campaign_key
    WHERE dd.date_key IS NULL
       OR dc.campaign_key IS NULL
)
SELECT
    'gold_subscription_and_campaign_fk_resolution' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;

-- Test 1.6: Dimension hierarchy foreign keys resolve (album -> artist, song -> artist/album, episode -> podcast)
WITH violations AS (
    SELECT da.album_key::TEXT AS record_key
    FROM gold.dim_album da
    LEFT JOIN gold.dim_artist dar ON da.artist_key = dar.artist_key
    WHERE dar.artist_key IS NULL

    UNION ALL

    SELECT ds.song_key::TEXT
    FROM gold.dim_song ds
    LEFT JOIN gold.dim_artist dar ON ds.artist_key = dar.artist_key
    LEFT JOIN gold.dim_album da ON ds.album_key = da.album_key
    WHERE dar.artist_key IS NULL
       OR (ds.album_key IS NOT NULL AND da.album_key IS NULL)

    UNION ALL

    SELECT de.episode_key::TEXT
    FROM gold.dim_episode de
    LEFT JOIN gold.dim_podcast dp ON de.podcast_key = dp.podcast_key
    WHERE dp.podcast_key IS NULL
)
SELECT
    'gold_dimension_hierarchy_fk_resolution' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;