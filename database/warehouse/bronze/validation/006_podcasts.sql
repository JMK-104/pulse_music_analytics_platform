-- The purpose of this SQL script is to validate data inserted into the 'podcasts' bronze table

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.podcasts) AS source_count,
    (SELECT COUNT(*) FROM bronze.podcasts) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.podcasts) = (SELECT COUNT(*) FROM bronze.podcasts) THEN 'PASS'
        ELSE 'FAIL'
    END AS podcasts_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.podcast_id IS NULL
        OR b.podcast_id IS NULL
    ) AS podcasts_unmatched_records
FROM source.podcasts s
FULL OUTER JOIN bronze.podcasts b
    ON s.podcast_id = b.podcast_id
;

-- Record Alignment Check
WITH podcasts_val AS (
SELECT
    CASE
        WHEN s.podcast_title = b.podcast_title THEN 0
        WHEN s.podcast_title IS NULL AND b.podcast_title IS NULL THEN 0
        ELSE 1
    END AS podcast_title_check,
    CASE
        WHEN s.publisher_name = b.publisher_name THEN 0
        WHEN s.publisher_name IS NULL AND b.publisher_name IS NULL THEN 0
        ELSE 1 
    END AS publisher_name_check,
    CASE
        WHEN s.category = b.category THEN 0
        WHEN s.category IS NULL AND b.category IS NULL THEN 0
        ELSE 1
    END AS category_check,
    CASE
        WHEN s.language = b.language THEN 0
        WHEN s.language IS NULL AND b.language IS NULL THEN 0
        ELSE 1
    END AS language_check,
    CASE
        WHEN s.country = b.country THEN 0
        WHEN s.country IS NULL AND b.country IS NULL THEN 0
        ELSE 1
    END AS country_check,
    CASE
        WHEN s.is_active = b.is_active THEN 0
        WHEN s.is_active IS NULL AND b.is_active IS NULL THEN 0
        ELSE 1
    END AS is_active_check,
    CASE
        WHEN s.created_at = b.created_at THEN 0
        WHEN s.created_at IS NULL AND b.created_at IS NULL THEN 0
        ELSE 1
    END AS created_at_check,
    CASE
        WHEN s.updated_at = b.updated_at THEN 0
        WHEN s.updated_at IS NULL AND b.updated_at IS NULL THEN 0
        ELSE 1
    END AS updated_at_check
FROM source.podcasts s
FULL OUTER JOIN bronze.podcasts b
    ON s.podcast_id = b.podcast_id
),
intermediate_results AS(
SELECT
    SUM(podcast_title_check) AS podcast_title_result,
    SUM(publisher_name_check) AS publisher_name_result,
    SUM(category_check) AS category_result,
    SUM(language_check) AS language_result,
    SUM(country_check) AS country_result,
    SUM(is_active_check) AS is_active_result,
    SUM(created_at_check) AS created_at_result,
    SUM(updated_at_check) AS updated_at_result
FROM podcasts_val
)
SELECT
    podcast_title_result + publisher_name_result + category_result + language_result + country_result + is_active_result + created_at_result + updated_at_result AS total_discrepancies,
    CASE
        WHEN podcast_title_result + publisher_name_result + category_result + language_result + country_result + is_active_result + created_at_result + updated_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS podcasts_alignment_status
FROM intermediate_results
;