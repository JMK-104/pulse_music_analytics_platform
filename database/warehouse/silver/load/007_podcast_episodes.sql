-- The purpose of this SQL script is to load cleand data from the podcast_episodes bronze table into the 'podcast_episodes' table in the silver schema.

INSERT INTO silver.podcast_episodes(
    episode_id,
    episode_title,
    release_date,
    duration_seconds,
    episode_number,
    is_explicit,
    podcast_id,
    is_active,
    created_at,
    updated_at
)
SELECT
    episode_id,
    TRIM(episode_title) AS episode_title,
    release_date,
    duration_seconds,
    episode_number,
    is_explicit,
    podcast_id,
    is_active,
    created_at,
    updated_at
FROM bronze.podcast_episodes
;