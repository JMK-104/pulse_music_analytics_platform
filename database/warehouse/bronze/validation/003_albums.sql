-- The purpose of this SQL script is to validate data inserted into the 'albums' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.albums) AS source_count,
    (SELECT COUNT(*) FROM bronze.albums) AS bronze_count,
    CASE
        WHEN (SELECT COUNT(*) FROM source.albums) = (SELECT COUNT(*) FROM bronze.albums) THEN 'PASS'
        ELSE 'FAIL'
    END AS albums_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.album_id IS NULL
        OR b.album_id IS NULL
    ) AS albums_unmatched_records
FROM source.albums s
FULL OUTER JOIN bronze.albums b
    ON s.album_id = b.album_id
;

-- Record Alignment Check
WITH albums_val AS (
SELECT
    CASE
        WHEN s.album_title = b.album_title THEN 0
        WHEN s.album_title IS NULL AND b.album_title IS NULL THEN 0
        ELSE 1
    END AS album_title_check,
    CASE 
        WHEN s.release_date = b.release_date THEN 0
        WHEN s.release_date IS NULL AND b.release_date IS NULL THEN 0
        ELSE 1
    END AS release_date_check,
    CASE
        WHEN s.album_type = b.album_type THEN 0
        WHEN s.album_type IS NULL AND b.album_type IS NULL THEN 0
        ELSE 1
    END AS album_type_check,
    CASE
        WHEN s.label_name = b.label_name THEN 0
        WHEN s.label_name IS NULL AND b.label_name IS NULL THEN 0
        ELSE 1
    END AS label_name_check,
    CASE
        WHEN s.artist_id = b.artist_id THEN 0
        WHEN s.artist_id IS NULL AND b.artist_id IS NULL THEN 0
        ELSE 1
    END AS artist_id_check,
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
FROM source.albums s
FULL OUTER JOIN bronze.albums b
    ON s.album_id = b.album_id
),
intermediate_results AS (
SELECT
    SUM(album_title_check) AS album_title_mismatches,
    SUM(release_date_check) AS release_date_mismatches,
    SUM(album_type_check) AS album_type_mismatches,
    SUM(label_name_check) AS label_name_mismatches,
    SUM(artist_id_check) AS artist_id_mismatches,
    SUM(created_at_check) AS created_at_mismatches,
    SUM(updated_at_check) AS updated_at_mismatches
FROM albums_val
)
SELECT
    album_title_mismatches + release_date_mismatches + album_type_mismatches + label_name_mismatches + artist_id_mismatches + created_at_mismatches + updated_at_mismatches AS total_discrepancies,
    CASE
        WHEN album_title_mismatches + release_date_mismatches + album_type_mismatches + label_name_mismatches + artist_id_mismatches + created_at_mismatches + updated_at_mismatches = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS albums_validation_status
FROM intermediate_results
;