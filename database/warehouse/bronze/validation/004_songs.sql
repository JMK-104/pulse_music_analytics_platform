-- The purpose of this SQL script is to validate data inserted into the 'songs' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.songs) AS source_count,
    (SELECT COUNT(*) FROM bronze.songs) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.songs) = (SELECT COUNT(*) FROM bronze.songs) THEN 'PASS'
        ELSE 'FAIL'
    END AS songs_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.song_id IS NULL
        OR b.song_id IS NULL
    ) AS songs_unmatched_records
FROM source.songs s
FULL OUTER JOIN bronze.songs b
    ON s.song_id = b.song_id
;

-- Record Alignment Check
WITH songs_val AS (
SELECT
    CASE
        WHEN s.song_title = b.song_title THEN 0
        WHEN s.song_title IS NULL AND b.song_title IS NULL THEN 0
        ELSE 1
    END AS song_title_check,
    CASE WHEN s.genre = b.genre THEN 0
        WHEN s.genre IS NULL AND b.genre IS NULL THEN 0
        ELSE 1
    END AS genre_check,
    CASE
        WHEN s.duration_seconds = b.duration_seconds THEN 0
        WHEN s.duration_seconds IS NULL AND b.duration_seconds IS NULL THEN 0
        ELSE 1
    END AS duration_seconds_check,
    CASE
        WHEN s.release_date = b.release_date THEN 0
        WHEN s.release_date IS NULL AND b.release_date IS NULL THEN 0
        ELSE 1
    END AS release_date_check,
    CASE
        WHEN s.explicit = b.explicit THEN 0
        WHEN s.explicit IS NULL AND b.explicit IS NULL THEN 0
        ELSE 1
    END AS explicit_check,
    CASE
        WHEN s.artist_id = b.artist_id THEN 0
        WHEN s.artist_id IS NULL AND b.artist_id IS NULL THEN 0
        ELSE 1
    END AS artist_id_check,
    CASE
        WHEN s.album_id = b.album_id THEN 0
        WHEN s.album_id IS NULL AND b.album_id IS NULL THEN 0
        ELSE 1
    END AS album_id_check,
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
FROM source.songs s
FULL OUTER JOIN bronze.songs b 
    ON s.song_id = b.song_id
),
intermetida_results AS(
SELECT
    SUM(song_title_check) AS song_title_result,
    SUM(genre_check) AS genre_result,
    SUM(duration_seconds_check) AS duration_seconds_result,
    SUM(release_date_check) AS release_date_result,
    SUM(explicit_check) AS explicit_result,
    SUM(artist_id_check) AS artist_id_result,
    SUM(album_id_check) AS album_id_result,
    SUM(is_active_check) AS is_active_result,
    SUM(created_at_check) AS created_at_result,
    SUM(updated_at_check) AS updated_at_result
FROM songs_val
)
SELECT
    song_title_result + genre_result + duration_seconds_result + release_date_result + explicit_result + artist_id_result + album_id_result + is_active_result + created_at_result + updated_at_result AS total_discrepancies,
    CASE
        WHEN song_title_result + genre_result + duration_seconds_result + release_date_result + explicit_result + artist_id_result + album_id_result + is_active_result + created_at_result + updated_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS songs_alignment_status
FROM intermetida_results
;