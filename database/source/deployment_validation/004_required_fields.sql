-- ==========================================================
-- Pulse Music Analytics
-- Source Database Deployment Validation
--
-- 004 - Required Fields
--
-- Purpose:
--     Validate that columns defined as required in the
--     source database contain no NULL values.
--
-- Notes:
--     Nullable columns are intentionally excluded. The source
--     data contains expected missing values in several fields.
-- ==========================================================

\echo ''
\echo '=========================================='
\echo 'VALIDATION: REQUIRED FIELDS'
\echo '=========================================='
\echo ''


-- ==========================================================
-- 1. Users
-- ==========================================================

SELECT
    'users.first_name' AS field_name,
    COUNT(*) FILTER (WHERE first_name IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE first_name IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;

SELECT
    'users.last_name' AS field_name,
    COUNT(*) FILTER (WHERE last_name IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE last_name IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;

SELECT
    'users.email' AS field_name,
    COUNT(*) FILTER (WHERE email IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE email IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;

SELECT
    'users.registration_date' AS field_name,
    COUNT(*) FILTER (WHERE registration_date IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE registration_date IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;

SELECT
    'users.is_active' AS field_name,
    COUNT(*) FILTER (WHERE is_active IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE is_active IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;

SELECT
    'users.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;

SELECT
    'users.updated_at' AS field_name,
    COUNT(*) FILTER (WHERE updated_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE updated_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
;


-- ==========================================================
-- 2. Artists
-- ==========================================================

SELECT
    'artists.name' AS field_name,
    COUNT(*) FILTER (WHERE artist_name IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE artist_name IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.artists
;

SELECT
    'artists.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.artists
;

SELECT
    'artists.updated_at' AS field_name,
    COUNT(*) FILTER (WHERE updated_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE updated_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.artists
;


-- ==========================================================
-- 3. Albums
-- ==========================================================

SELECT
    'albums.title' AS field_name,
    COUNT(*) FILTER (WHERE album_title IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE album_title IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.albums
;

SELECT
    'albums.artist_id' AS field_name,
    COUNT(*) FILTER (WHERE artist_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE artist_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.albums
;

SELECT
    'albums.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.albums
;

SELECT
    'albums.updated_at' AS field_name,
    COUNT(*) FILTER (WHERE updated_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE updated_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.albums
;


-- ==========================================================
-- 4. Songs
-- ==========================================================

SELECT
    'songs.title' AS field_name,
    COUNT(*) FILTER (WHERE song_title IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE song_title IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.songs
;

SELECT
    'songs.album_id' AS field_name,
    COUNT(*) FILTER (WHERE album_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE album_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.songs
;

SELECT
    'songs.duration_ms' AS field_name,
    COUNT(*) FILTER (WHERE duration_seconds IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE duration_seconds IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.songs
;

SELECT
    'songs.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.songs
;

SELECT
    'songs.updated_at' AS field_name,
    COUNT(*) FILTER (WHERE updated_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE updated_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.songs
;


-- ==========================================================
-- 5. Playlists
-- ==========================================================

SELECT
    'playlists.name' AS field_name,
    COUNT(*) FILTER (WHERE playlist_name IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE playlist_name IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.playlists
;

SELECT
    'playlists.user_id' AS field_name,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE user_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.playlists
;

SELECT
    'playlists.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.playlists
;


-- ==========================================================
-- 6. Podcasts
-- ==========================================================

SELECT
    'podcasts.title' AS field_name,
    COUNT(*) FILTER (WHERE podcast_title IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE podcast_title IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcasts
;

SELECT
    'podcasts.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcasts
;

SELECT
    'podcasts.updated_at' AS field_name,
    COUNT(*) FILTER (WHERE updated_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE updated_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcasts
;


-- ==========================================================
-- 7. Podcast Episodes
-- ==========================================================

SELECT
    'podcast_episodes.podcast_id' AS field_name,
    COUNT(*) FILTER (WHERE podcast_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE podcast_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_episodes
;

SELECT
    'podcast_episodes.title' AS field_name,
    COUNT(*) FILTER (WHERE episode_title IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE episode_title IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_episodes
;

SELECT
    'podcast_episodes.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_episodes
;

SELECT
    'podcast_episodes.updated_at' AS field_name,
    COUNT(*) FILTER (WHERE updated_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE updated_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_episodes
;


-- ==========================================================
-- 8. Sessions
-- ==========================================================

SELECT
    'sessions.user_id' AS field_name,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE user_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.sessions
;

SELECT
    'sessions.start_time' AS field_name,
    COUNT(*) FILTER (WHERE session_start_timestamp IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE session_start_timestamp IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.sessions
;

SELECT
    'sessions.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.sessions
;


-- ==========================================================
-- 9. Listening History
-- ==========================================================

SELECT
    'listening_history.user_id' AS field_name,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE user_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history
;

SELECT
    'listening_history.song_id' AS field_name,
    COUNT(*) FILTER (WHERE song_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE song_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history
;

SELECT
    'listening_history.played_at' AS field_name,
    COUNT(*) FILTER (WHERE playback_timestamp IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE playback_timestamp IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history
;

SELECT
    'listening_history.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history
;


-- ==========================================================
-- 10. Podcast Listening History
-- ==========================================================

SELECT
    'podcast_listening_history.user_id' AS field_name,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE user_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history
;

SELECT
    'podcast_listening_history.episode_id' AS field_name,
    COUNT(*) FILTER (WHERE episode_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE episode_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history
;

SELECT
    'podcast_listening_history.played_at' AS field_name,
    COUNT(*) FILTER (WHERE playback_timestamp IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE playback_timestamp IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history
;

SELECT
    'podcast_listening_history.created_at' AS field_name,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE created_at IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history
;


-- ==========================================================
-- 11. User Subscriptions
-- ==========================================================

SELECT
    'user_subscriptions.plan_name' AS field_name,
    COUNT(*) FILTER (WHERE plan_name IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE plan_name IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
;

SELECT
    'user_subscriptions.billing_cycle' AS field_name,
    COUNT(*) FILTER (WHERE billing_cycle IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE billing_cycle IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
;

SELECT
    'user_subscriptions.start_date' AS field_name,
    COUNT(*) FILTER (WHERE start_date IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE start_date IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
;

SELECT
    'user_subscriptions.user_id' AS field_name,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE user_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
;

SELECT
    'user_subscriptions.subscription_status' AS field_name,
    COUNT(*) FILTER (WHERE subscription_status IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE subscription_status IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
;

SELECT
    'user_subscriptions.auto_renew' AS field_name,
    COUNT(*) FILTER (WHERE auto_renew IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE auto_renew IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
;


-- ==========================================================
-- 12. Payments
-- ==========================================================

SELECT
    'payments.user_id' AS field_name,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE user_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments
;

SELECT
    'payments.subscription_id' AS field_name,
    COUNT(*) FILTER (WHERE subscription_id IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE subscription_id IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments
;

SELECT
    'payments.payment_date' AS field_name,
    COUNT(*) FILTER (WHERE payment_timestamp IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE payment_timestamp IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments
;

SELECT
    'payments.amount' AS field_name,
    COUNT(*) FILTER (WHERE amount IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE amount IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments
;


-- ==========================================================
-- 13. Marketing Campaigns
-- ==========================================================

SELECT
    'marketing_campaigns.campaign_name' AS field_name,
    COUNT(*) FILTER (WHERE campaign_name IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE campaign_name IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.marketing_campaigns
;

SELECT
    'marketing_campaigns.start_date' AS field_name,
    COUNT(*) FILTER (WHERE start_date IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE start_date IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.marketing_campaigns
;

SELECT
    'marketing_campaigns.end_date' AS field_name,
    COUNT(*) FILTER (WHERE end_date IS NULL) AS null_values,
    CASE
        WHEN COUNT(*) FILTER (WHERE end_date IS NULL) = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.marketing_campaigns
;


-- ==========================================================
-- Complete
-- ==========================================================

\echo ''
\echo 'REQUIRED FIELD VALIDATION COMPLETE.'
\echo ''