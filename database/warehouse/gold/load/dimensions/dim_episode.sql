-- The purpose of this SQL script is to insert episode data into the 'dim_episode' table in the gold schema.

INSERT INTO gold.dim_episode (
    episode_id,
    podcast_key,
    episode_title,
    duration_seconds,
    episode_number,
    release_date,
    is_explicit,
    is_active
)
WITH episode_sources AS (
    SELECT
        e.episode_id,
        e.episode_title,
        e.release_date,
        e.duration_seconds,
        e.episode_number,
        e.is_explicit,
        e.is_active,
        p.podcast_key
    FROM silver.podcast_episodes e
    INNER JOIN gold.dim_podcast p
        ON e.podcast_id = p.podcast_id
),
standardized_episodes AS (
    SELECT
        episode_id,
        podcast_key,
        COALESCE(
            NULLIF(BTRIM(episode_title), ''),
            'unknown'
        ) AS episode_title,
        duration_seconds,
        episode_number,
        release_date,
        is_explicit,
        is_active
    FROM episode_sources
)
SELECT
    episode_id,
    podcast_key,
    episode_title,
    duration_seconds,
    episode_number,
    release_date,
    is_explicit,
    is_active
FROM standardized_episodes
ORDER BY
    episode_id
ON CONFLICT (episode_id)
DO UPDATE SET
    podcast_key = EXCLUDED.podcast_key,
    episode_title = EXCLUDED.episode_title,
    duration_seconds = EXCLUDED.duration_seconds,
    episode_number = EXCLUDED.episode_number,
    release_date = EXCLUDED.release_date,
    is_explicit = EXCLUDED.is_explicit,
    is_active = EXCLUDED.is_active
;
