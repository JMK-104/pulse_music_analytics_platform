-- ==========================================================
-- Pulse Music Analytics
-- Source Database Deployment Validation
--
-- 003 - Foreign Keys
--
-- Purpose:
--     Validate that all non-null foreign-key values in the
--     source tables reference existing parent records.
--
-- Notes:
--     PostgreSQL foreign-key constraints already enforce
--     referential integrity. This script provides an explicit
--     post-deployment validation of those relationships.
-- ==========================================================

\echo ''
\echo '=========================================='
\echo 'VALIDATION: FOREIGN KEYS'
\echo '=========================================='
\echo ''


-- ==========================================================
-- 1. Albums -> Artists
-- ==========================================================

SELECT
    'albums.artist_id -> artists.artist_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.albums a
LEFT JOIN source.artists ar
    ON a.artist_id = ar.artist_id
WHERE a.artist_id IS NOT NULL
  AND ar.artist_id IS NULL
;


-- ==========================================================
-- 2. Songs -> Albums
-- ==========================================================

SELECT
    'songs.album_id -> albums.album_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.songs s
LEFT JOIN source.albums a
    ON s.album_id = a.album_id
WHERE s.album_id IS NOT NULL
  AND a.album_id IS NULL
;


-- ==========================================================
-- 3. Playlists -> Users
-- ==========================================================

SELECT
    'playlists.user_id -> users.user_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.playlists p
LEFT JOIN source.users u
    ON p.user_id = u.user_id
WHERE p.user_id IS NOT NULL
  AND u.user_id IS NULL
;


-- ==========================================================
-- 4. Podcast Episodes -> Podcasts
-- ==========================================================

SELECT
    'podcast_episodes.podcast_id -> podcasts.podcast_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_episodes pe
LEFT JOIN source.podcasts p
    ON pe.podcast_id = p.podcast_id
WHERE pe.podcast_id IS NOT NULL
  AND p.podcast_id IS NULL
;


-- ==========================================================
-- 5. Sessions -> Users
-- ==========================================================

SELECT
    'sessions.user_id -> users.user_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.sessions s
LEFT JOIN source.users u
    ON s.user_id = u.user_id
WHERE s.user_id IS NOT NULL
  AND u.user_id IS NULL
;


-- ==========================================================
-- 6. Listening History -> Users
-- ==========================================================

SELECT
    'listening_history.user_id -> users.user_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history lh
LEFT JOIN source.users u
    ON lh.user_id = u.user_id
WHERE lh.user_id IS NOT NULL
  AND u.user_id IS NULL
;


-- ==========================================================
-- 7. Listening History -> Songs
-- ==========================================================

SELECT
    'listening_history.song_id -> songs.song_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history lh
LEFT JOIN source.songs s
    ON lh.song_id = s.song_id
WHERE lh.song_id IS NOT NULL
  AND s.song_id IS NULL
;


-- ==========================================================
-- 8. Listening History -> Playlists
-- ==========================================================

SELECT
    'listening_history.playlist_id -> playlists.playlist_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history lh
LEFT JOIN source.playlists p
    ON lh.playlist_id = p.playlist_id
WHERE lh.playlist_id IS NOT NULL
  AND p.playlist_id IS NULL
;




-- ==========================================================
-- 9. Podcast Listening History -> Users
-- ==========================================================

SELECT
    'podcast_listening_history.user_id -> users.user_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history plh
LEFT JOIN source.users u
    ON plh.user_id = u.user_id
WHERE plh.user_id IS NOT NULL
  AND u.user_id IS NULL
;


-- ==========================================================
-- 10. Podcast Listening History -> Podcast Episodes
-- ==========================================================

SELECT
    'podcast_listening_history.episode_id -> podcast_episodes.episode_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history plh
LEFT JOIN source.podcast_episodes pe
    ON plh.episode_id = pe.episode_id
WHERE plh.episode_id IS NOT NULL
  AND pe.episode_id IS NULL
;



-- ==========================================================
-- 11. User Subscriptions -> Users
-- ==========================================================

SELECT
    'user_subscriptions.user_id -> users.user_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions us
LEFT JOIN source.users u
    ON us.user_id = u.user_id
WHERE us.user_id IS NOT NULL
  AND u.user_id IS NULL
;


-- ==========================================================
-- 12. Payments -> Users
-- ==========================================================

SELECT
    'payments.user_id -> users.user_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments p
LEFT JOIN source.users u
    ON p.user_id = u.user_id
WHERE p.user_id IS NOT NULL
  AND u.user_id IS NULL
;


-- ==========================================================
-- 13. Payments -> User Subscriptions
-- ==========================================================

SELECT
    'payments.subscription_id -> user_subscriptions.subscription_id' AS foreign_key,
    COUNT(*) AS orphaned_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments p
LEFT JOIN source.user_subscriptions us
    ON p.subscription_id = us.subscription_id
WHERE p.subscription_id IS NOT NULL
  AND us.subscription_id IS NULL
;


-- ==========================================================
-- Complete
-- ==========================================================

\echo ''
\echo 'FOREIGN KEY VALIDATION COMPLETE.'
\echo ''