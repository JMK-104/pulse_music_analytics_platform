-- The purpose of this SQL script is to validate data inserted into the 'playlists' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.playlists) AS source_count,
    (SELECT COUNT(*) FROM bronze.playlists) AS bronze_count,
    CASE
        WHEN (SELECT COUNT(*) FROM source.playlists) = (SELECT COUNT(*) FROM bronze.playlists) THEN 'PASS'
        ELSE 'FAIL'
    END AS playlists_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.playlist_id IS NULL
        OR b.playlist_id IS NULL
    ) AS playlists_unmatched_records
FROM source.playlists s
FULL OUTER JOIN bronze.playlists b
    ON s.playlist_id = b.playlist_id
;

-- Record Alignment Check
WITH playlists_val AS (
SELECT
    CASE  
        WHEN s.playlist_name = b.playlist_name THEN 0
        WHEN s.playlist_name IS NULL AND b.playlist_name IS NULL THEN 0
        ELSE 1
    END AS palylist_name_check,
    CASE
        WHEN s.playlist_description = b.playlist_description THEN 0
        WHEN s.playlist_description IS NULL AND b.playlist_description IS NULL THEN 0
        ELSE 1
    END AS playlist_description_check,
    CASE
        WHEN s.playlist_type = b.playlist_type THEN 0
        WHEN s.playlist_type IS NULL AND b.playlist_type IS NULL THEN 0
        ELSE 1
    END AS plylist_type_check,
    CASE
        WHEN s.user_id = b.user_id THEN 0
        WHEN s.user_id IS NULL AND b.user_id IS NULL THEN 0
        ELSE 1
    END AS user_id_check,
    CASE
        WHEN s.is_public = b.is_public THEN 0
        WHEN s.is_public IS NULL AND b.is_public IS NULL THEN 0
        ELSE 1
    END AS is_public_check,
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
FROM source.playlists s
FULL OUTER JOIN bronze.playlists b
    ON s.playlist_id = b.playlist_id
),
intermetiate_results AS(
SELECT
    SUM(palylist_name_check) AS playlist_name_result,
    SUM(playlist_description_check) AS playlist_description_result,
    SUM(plylist_type_check) AS plylist_type_result,
    SUM(user_id_check) AS user_id_result,
    SUM(is_public_check) AS is_public_result,
    SUM(created_at_check) AS created_at_result,
    SUM(updated_at_check) AS updated_at_result
FROM playlists_val
)
SELECT
    playlist_name_result + playlist_description_result + plylist_type_result + user_id_result + is_public_result + created_at_result + updated_at_result AS total_discrepancies,
    CASE
        WHEN playlist_name_result + playlist_description_result + plylist_type_result + user_id_result + is_public_result + created_at_result + updated_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS playlists_alignment_status
FROM intermetiate_results
;