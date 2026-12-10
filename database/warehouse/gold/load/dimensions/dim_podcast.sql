-- The purpose of this SQL script is to insert podcast data into the 'dim_podcast' table in the gold schema.

INSERT INTO gold.dim_podcast (
    podcast_id,
    podcast_name,
    category,
    publisher,
    language,
    country,
    is_active
)
WITH podcast_sources AS (
    SELECT
        podcast_id,
        podcast_title,
        publisher_name,
        category,
        language,
        country,
        is_active
    FROM silver.podcasts
),
standardized_podcasts AS (
    SELECT
        podcast_id,
        COALESCE(
            NULLIF(BTRIM(podcast_title), ''),
            'unknown'
        ) AS podcast_name,
        COALESCE(
            NULLIF(LOWER(BTRIM(category)), ''),
            'unknown'
        ) AS category,
        COALESCE(
            NULLIF(BTRIM(publisher_name), ''),
            'unknown'
        ) AS publisher,
        COALESCE(
            NULLIF(BTRIM(language), ''),
            'unknown'
        ) AS language,
        COALESCE(
            NULLIF(BTRIM(country), ''),
            'unknown'
        ) AS country,
        is_active
    FROM podcast_sources
)
SELECT
    podcast_id,
    podcast_name,
    category,
    publisher,
    language,
    country,
    is_active
FROM standardized_podcasts
ORDER BY
    podcast_id
ON CONFLICT (podcast_id)
DO UPDATE SET
    podcast_name = EXCLUDED.podcast_name,
    category = EXCLUDED.category,
    publisher = EXCLUDED.publisher,
    language = EXCLUDED.language,
    country = EXCLUDED.country,
    is_active = EXCLUDED.is_active
;