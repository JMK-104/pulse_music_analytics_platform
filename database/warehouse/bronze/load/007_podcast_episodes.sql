-- The purpose of this SQL script is to isert podcast episode data from the 'podcast_episodes' source table into the 'podcast_episodes' table in the bronze schema.

INSERT INTO bronze.podcast_episodes (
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
    episode_title,
    release_date,
    duration_seconds,
    episode_number,
    is_explicit,
    podcast_id,
    is_active,
    created_at,
    updated_at
FROM source.podcast_episodes
;