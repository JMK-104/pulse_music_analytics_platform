-- The purpose of this SQL script is to insert podcast data from the 'poocast' source table into the 'podcasts' table in the bronze schema.

INSERT INTO bronze.podcasts (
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
    podcast_title,
    publisher_name,
    category,
    language,
    country,
    is_active,
    created_at,
    updated_at
FROM source.podcasts
;