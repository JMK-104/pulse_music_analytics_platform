-- ==========================================================
-- Pulse Music Analytics
-- Source Database Deployment Validation
--
-- 002 - Primary Keys
--
-- Purpose:
--     Validate that all source-table primary-key columns
--     contain no NULL values and no duplicate values.
--
-- Notes:
--     PostgreSQL primary-key constraints already enforce
--     uniqueness and non-nullability. This validation provides
--     an explicit post-deployment integrity check.
-- ==========================================================

\echo ''
\echo '=========================================='
\echo 'VALIDATION: PRIMARY KEYS'
\echo '=========================================='
\echo ''


-- ==========================================================
-- 1. Users
-- ==========================================================

SELECT
    'users' AS table_name,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT user_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE user_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT user_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;


-- ==========================================================
-- 2. Artists
-- ==========================================================

SELECT
    'artists' AS table_name,
    COUNT(*) FILTER (WHERE artist_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT artist_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE artist_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT artist_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.artists
;


-- ==========================================================
-- 3. Albums
-- ==========================================================

SELECT
    'albums' AS table_name,
    COUNT(*) FILTER (WHERE album_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT album_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE album_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT album_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.albums
;


-- ==========================================================
-- 4. Songs
-- ==========================================================

SELECT
    'songs' AS table_name,
    COUNT(*) FILTER (WHERE song_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT song_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE song_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT song_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.songs
;


-- ==========================================================
-- 5. Playlists
-- ==========================================================

SELECT
    'playlists' AS table_name,
    COUNT(*) FILTER (WHERE playlist_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT playlist_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE playlist_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT playlist_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.playlists
;


-- ==========================================================
-- 6. Podcasts
-- ==========================================================

SELECT
    'podcasts' AS table_name,
    COUNT(*) FILTER (WHERE podcast_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT podcast_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE podcast_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT podcast_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcasts
;


-- ==========================================================
-- 7. Podcast Episodes
-- ==========================================================

SELECT
    'podcast_episodes' AS table_name,
    COUNT(*) FILTER (WHERE episode_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT episode_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE episode_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT episode_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_episodes
;


-- ==========================================================
-- 8. Sessions
-- ==========================================================

SELECT
    'sessions' AS table_name,
    COUNT(*) FILTER (WHERE session_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT session_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE session_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT session_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.sessions
;


-- ==========================================================
-- 9. Listening History
-- ==========================================================

SELECT
    'listening_history' AS table_name,
    COUNT(*) FILTER (WHERE playback_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT playback_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE playback_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT playback_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history
;


-- ==========================================================
-- 10. Podcast Listening History
-- ==========================================================

SELECT
    'podcast_listening_history' AS table_name,
    COUNT(*) FILTER (WHERE podcast_playback_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT podcast_playback_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE podcast_playback_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT podcast_playback_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history
;


-- ==========================================================
-- 11. User Subscriptions
-- ==========================================================

SELECT
    'user_subscriptions' AS table_name,
    COUNT(*) FILTER (WHERE subscription_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT subscription_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE subscription_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT subscription_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
;


-- ==========================================================
-- 12. Payments
-- ==========================================================

SELECT
    'payments' AS table_name,
    COUNT(*) FILTER (WHERE payment_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT payment_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE payment_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT payment_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments
;


-- ==========================================================
-- 13. Marketing Campaigns
-- ==========================================================

SELECT
    'marketing_campaigns' AS table_name,
    COUNT(*) FILTER (WHERE campaign_id IS NULL) AS null_keys,
    COUNT(*) - COUNT(DISTINCT campaign_id) AS duplicate_keys,
    CASE
        WHEN COUNT(*) FILTER (WHERE campaign_id IS NULL) = 0
         AND COUNT(*) = COUNT(DISTINCT campaign_id)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.marketing_campaigns
;


-- ==========================================================
-- Complete
-- ==========================================================

\echo ''
\echo 'PRIMARY KEY VALIDATION COMPLETE.'
\echo ''