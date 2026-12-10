-- The purpose of this SQL script is to validate data inserted into the 'artists' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.artists) AS source_count,
    (SELECT COUNT(*) FROM bronze.artists) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.artists) = (SELECT COUNT(*) FROM bronze.artists) THEN 'PASS'
        ELSE 'FAIL'
    END AS artist_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.artist_id IS NULL
        OR b.artist_id IS NULL
    ) AS artists_unmatched_records
FROM source.artists s
FULL OUTER JOIN bronze.artists b
    ON s.artist_id = b.artist_id
;

-- Record Alignment Check
WITH artists_val AS (
SELECT
    CASE
        WHEN s.artist_id = b.artist_id THEN 0
        WHEN s.artist_id IS NULL AND b.artist_id IS NULL THEN 0
        ELSE 1
    END AS artist_id_check,
    CASE
        WHEN s.artist_name = b.artist_name THEN 0
        WHEN s.artist_name IS NULL AND b.artist_name IS NULL THEN 0
        ELSE 1
    END AS artist_name_check,
    CASE
        WHEN s.country = b.country THEN 0
        WHEN s.country IS NULL AND b.country IS NULL THEN 0
        ELSE 1
    END AS country_check,
    CASE
        WHEN s.primary_genre = b.primary_genre THEN 0
        WHEN s.primary_genre IS NULL AND b.primary_genre IS NULL THEN 0
        ELSE 1
    END AS primary_genre_check,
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
FROM source.artists AS s
FULL OUTER JOIN bronze.artists b
    ON s.artist_id = b.artist_id
),
intermediate_results AS (
SELECT
    SUM(artist_id_check) AS artist_id_mismatches,
    SUM(artist_name_check) AS artist_name_mismatches,
    SUM(country_check) AS country_mismatches,
    SUM(primary_genre_check) AS primary_genre_mismatches,
    SUM(is_active_check) AS is_active_mismatches,
    SUM(created_at_check) AS created_at_mismatches,
    SUM(updated_at_check) AS updated_at_mismatches
FROM artists_val
)
SELECT
    artist_id_mismatches + artist_name_mismatches + country_mismatches + primary_genre_mismatches + is_active_mismatches + created_at_mismatches + updated_at_mismatches AS total_discrepancies,
    CASE 
        WHEN artist_id_mismatches + artist_name_mismatches + country_mismatches + primary_genre_mismatches + is_active_mismatches + created_at_mismatches + updated_at_mismatches = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS artists_alignment_status
FROM intermediate_results
;