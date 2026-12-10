-- ==========================================================
-- Pulse Music Analytics
-- Source Database Deployment Validation
--
-- 001 - Row Counts
--
-- Purpose:
--     Validate that each source table contains the expected
--     number of rows after database deployment.
--
-- Notes:
--     Expected counts are based on the medium source-data
--     generation configuration.
--
--     Payments are excluded from fixed-count validation because
--     payment records are derived from subscription billing
--     histories.
-- ==========================================================

\echo ''
\echo '=========================================='
\echo 'VALIDATION: SOURCE TABLE ROW COUNTS'
\echo '=========================================='
\echo ''

-- ==========================================================
-- 1. Users
-- ==========================================================

SELECT
    'users' AS table_name,
    COUNT(*) AS actual_rows,
    1000 AS expected_rows,
    CASE
        WHEN COUNT(*) = 1000 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;


-- ==========================================================
-- 2. Artists
-- ==========================================================

SELECT
    'artists' AS table_name,
    COUNT(*) AS actual_rows,
    250 AS expected_rows,
    CASE
        WHEN COUNT(*) = 250 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.artists
;


-- ==========================================================
-- 3. Albums
-- ==========================================================

SELECT
    'albums' AS table_name,
    COUNT(*) AS actual_rows,
    750 AS expected_rows,
    CASE
        WHEN COUNT(*) = 750 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.albums
;


-- ==========================================================
-- 4. Songs
-- ==========================================================

SELECT
    'songs' AS table_name,
    COUNT(*) AS actual_rows,
    5000 AS expected_rows,
    CASE
        WHEN COUNT(*) = 5000 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.songs
;


-- ==========================================================
-- 5. Playlists
-- ==========================================================

SELECT
    'playlists' AS table_name,
    COUNT(*) AS actual_rows,
    1500 AS expected_rows,
    CASE
        WHEN COUNT(*) = 1500 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.playlists
;


-- ==========================================================
-- 6. Podcasts
-- ==========================================================

SELECT
    'podcasts' AS table_name,
    COUNT(*) AS actual_rows,
    100 AS expected_rows,
    CASE
        WHEN COUNT(*) = 100 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcasts
;


-- ==========================================================
-- 7. Podcast Episodes
-- ==========================================================

SELECT
    'podcast_episodes' AS table_name,
    COUNT(*) AS actual_rows,
    1000 AS expected_rows,
    CASE
        WHEN COUNT(*) = 1000 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_episodes
;


-- ==========================================================
-- 8. Sessions
-- ==========================================================

SELECT
    'sessions' AS table_name,
    COUNT(*) AS actual_rows,
    10000 AS expected_rows,
    CASE
        WHEN COUNT(*) = 10000 THEN 'PASS'
        
        ELSE 'FAIL'
    END AS validation_status
FROM source.sessions
;


-- ==========================================================
-- 9. Listening History
-- ==========================================================

SELECT
    'listening_history' AS table_name,
    COUNT(*) AS actual_rows,
    100000 AS expected_rows,
    CASE
        WHEN COUNT(*) = 100000 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history
;


-- ==========================================================
-- 10. Podcast Listening History
-- ==========================================================

SELECT
    'podcast_listening_history' AS table_name,
    COUNT(*) AS actual_rows,
    15000 AS expected_rows,
    CASE
        WHEN COUNT(*) = 15000 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history
;


-- ==========================================================
-- 11. User Subscriptions
-- ==========================================================

SELECT
    'user_subscriptions' AS table_name,
    COUNT(*) AS actual_rows,
    2000 AS expected_rows,
    CASE
        WHEN COUNT(*) = 2000 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
;


-- ==========================================================
-- 12. Marketing Campaigns
-- ==========================================================

SELECT
    'marketing_campaigns' AS table_name,
    COUNT(*) AS actual_rows,
    100 AS expected_rows,
    CASE
        WHEN COUNT(*) = 100 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.marketing_campaigns
;


-- ==========================================================
-- Complete
-- ==========================================================

\echo ''
\echo 'ROW COUNT VALIDATION COMPLETE.'
\echo ''