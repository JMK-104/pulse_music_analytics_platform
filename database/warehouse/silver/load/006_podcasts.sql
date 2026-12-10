-- The purpose of this SQL script is to load cleand data from the podcasts bronze table into the 'podcasts' table in the silver schema.

INSERT INTO silver.podcasts(
    podcast_id,
    podcast_title,
    publisher_name,
    category,
    language,
    country,
    is_active,
    created_at,
    updated_at
)
SELECT
    podcast_id,
    TRIM(podcast_title) AS podcast_title,
    TRIM(publisher_name) AS publisher_name,
    CASE
        WHEN category IS NULL THEN 'Unknown'
        ELSE TRIM(category)
    END AS category,
    CASE
        WHEN language IS NULL THEN 'Unknown'
        ELSE TRIM(language)
    END AS language,
    CASE
        WHEN country IS NULL THEN 'Unknown'
        ELSE TRIM(country)
    END AS country,
    is_active,
    created_at,
    updated_at
FROM bronze.podcasts
;
