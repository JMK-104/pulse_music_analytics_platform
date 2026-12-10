-- The purpose of this SQL script is to conduct Referential Integrity validation on the silver layer

-- Test 3.1: No orphan foreign-key references across silver tables
WITH violations AS (
    SELECT a.album_id::TEXT AS record_id
    FROM silver.albums a
    LEFT JOIN silver.artists ar ON a.artist_id = ar.artist_id
    WHERE ar.artist_id IS NULL
    UNION ALL
    SELECT s.song_id::TEXT
    FROM silver.songs s
    LEFT JOIN silver.artists ar ON s.artist_id = ar.artist_id
    WHERE ar.artist_id IS NULL
    UNION ALL
    SELECT s.song_id::TEXT
    FROM silver.songs s
    LEFT JOIN silver.albums al ON s.album_id = al.album_id
    WHERE s.album_id IS NOT NULL AND al.album_id IS NULL
    UNION ALL
    SELECT p.playlist_id::TEXT
    FROM silver.playlists p
    LEFT JOIN silver.users u ON p.user_id = u.user_id
    WHERE p.user_id IS NOT NULL AND u.user_id IS NULL
    UNION ALL
    SELECT pe.episode_id::TEXT
    FROM silver.podcast_episodes pe
    LEFT JOIN silver.podcasts po ON pe.podcast_id = po.podcast_id
    WHERE po.podcast_id IS NULL
    UNION ALL
    SELECT se.session_id::TEXT
    FROM silver.sessions se
    LEFT JOIN silver.users u ON se.user_id = u.user_id
    WHERE u.user_id IS NULL
    UNION ALL
    SELECT lh.playback_id::TEXT
    FROM silver.listening_history lh
    LEFT JOIN silver.users u ON lh.user_id = u.user_id
    WHERE u.user_id IS NULL
    UNION ALL
    SELECT lh.playback_id::TEXT
    FROM silver.listening_history lh
    LEFT JOIN silver.songs s ON lh.song_id = s.song_id
    WHERE s.song_id IS NULL
    UNION ALL
    SELECT lh.playback_id::TEXT
    FROM silver.listening_history lh
    LEFT JOIN silver.playlists p ON lh.playlist_id = p.playlist_id
    WHERE lh.playlist_id IS NOT NULL AND p.playlist_id IS NULL
    UNION ALL
    SELECT plh.podcast_playback_id::TEXT
    FROM silver.podcast_listening_history plh
    LEFT JOIN silver.users u ON plh.user_id = u.user_id
    WHERE u.user_id IS NULL
    UNION ALL
    SELECT plh.podcast_playback_id::TEXT
    FROM silver.podcast_listening_history plh
    LEFT JOIN silver.podcast_episodes pe ON plh.episode_id = pe.episode_id
    WHERE pe.episode_id IS NULL
    UNION ALL
    SELECT us.subscription_id::TEXT
    FROM silver.user_subscriptions us
    LEFT JOIN silver.users u ON us.user_id = u.user_id
    WHERE u.user_id IS NULL
    UNION ALL
    SELECT pay.payment_id::TEXT
    FROM silver.payments pay
    LEFT JOIN silver.users u ON pay.user_id = u.user_id
    WHERE u.user_id IS NULL
    UNION ALL
    SELECT pay.payment_id::TEXT
    FROM silver.payments pay
    LEFT JOIN silver.user_subscriptions us ON pay.subscription_id = us.subscription_id
    WHERE us.subscription_id IS NULL
)
SELECT
    'silver_referential_integrity_no_orphans' AS test_name,
    COUNT(*) AS violation_count,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM violations
;