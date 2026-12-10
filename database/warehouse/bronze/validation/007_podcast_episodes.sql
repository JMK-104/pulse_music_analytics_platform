-- The purpose of this SQL script is to validate data inserted into the 'podcast_episodes' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.podcast_episodes) AS source_count,
    (SELECT COUNT(*) FROM bronze.podcast_episodes) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.podcast_episodes) = (SELECT COUNT(*) FROM bronze.podcast_episodes) THEN 'PASS'
        ELSE 'FAIL'
    END AS podcast_episodes_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.episode_id IS NULL
        OR b.episode_id IS NULL
    ) AS podcast_episodes_unmatched_records
FROM source.podcast_episodes s
FULL OUTER JOIN bronze.podcast_episodes b
    ON s.episode_id = b.episode_id
;

-- Record Alignment Check
WITH podcast_episodes_val AS (
SELECT
    CASE
        WHEN s.episode_title = b.episode_title THEN 0
        WHEN s.episode_title IS NULL AND b.episode_title IS NULL THEN 0
        ELSE 1
    END AS episode_title_check,
    CASE
        WHEN s.release_date = b.release_date THEN 0
        WHEN s.release_date IS NULL AND b.release_date IS NULL THEN 0
        ELSE 1
    END AS release_date_check,
    CASE
        WHEN s.duration_seconds = b.duration_seconds THEN 0
        WHEN s.duration_seconds IS NULL AND b.duration_seconds IS NULL THEN 0
        ELSE 1
    END AS duration_seconds_check,
    CASE
        WHEN s.episode_number = b.episode_number THEN 0
        WHEN s.episode_number IS NULL AND b.episode_number IS NULL THEN 0
        ELSE 1
    END AS episode_number_check,
    CASE
        WHEN s.is_explicit = b.is_explicit THEN 0
        WHEN s.is_explicit IS NULL AND b.is_explicit IS NULL THEN 0
        ELSE 1
    END AS is_explicit_check,
    CASE
        WHEN s.podcast_id = b.podcast_id THEN 0
        WHEN s.podcast_id IS NULL AND b.podcast_id IS NULL THEN 0
        ELSE 1
    END AS podcast_id_check,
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
FROM source.podcast_episodes s
FULL OUTER JOIN bronze.podcast_episodes b
    ON s.episode_id = b.episode_id
),
intermediate_results AS (
SELECT
    SUM(episode_title_check) AS episode_title_result,
    SUM(release_date_check) AS release_date_result,
    SUM(duration_seconds_check) AS duration_seconds_result,
    SUM(episode_number_check) AS episode_number_result,
    SUM(is_explicit_check) AS is_explicit_result,
    SUM(podcast_id_check) AS podcast_id_result,
    SUM(is_active_check) AS is_active_result,
    SUM(created_at_check) AS created_at_result,
    SUM(updated_at_check) AS updated_at_result
FROM podcast_episodes_val
)
SELECT
    episode_title_result + release_date_result + duration_seconds_result + episode_number_result + is_explicit_result + podcast_id_result + is_active_result + created_at_result + updated_at_result AS total_discrepancies,
    CASE
        WHEN episode_title_result + release_date_result + duration_seconds_result + episode_number_result + is_explicit_result + podcast_id_result + is_active_result + created_at_result + updated_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS podcast_episodes_alignment_status
FROM intermediate_results
;