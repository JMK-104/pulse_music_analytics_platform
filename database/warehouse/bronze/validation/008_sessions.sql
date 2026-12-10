-- The purpose of this SQL script is to validate data inserted into the 'sessions' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.sessions) AS source_count,
    (SELECT COUNT(*) FROM bronze.sessions) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.sessions) = (SELECT COUNT(*) FROM bronze.sessions) THEN 'PASS'
        ELSE 'FAIL'
    END AS sessions_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.session_id IS NULL
        OR b.session_id IS NULL
    ) AS sessions_unmatched_records
FROM source.sessions s
FULL OUTER JOIN bronze.sessions b
    ON s.session_id = b.session_id
;

-- Record Alignment Check
WITH sessions_val AS (
SELECT
    CASE
        WHEN s.session_start_timestamp = b.session_start_timestamp THEN 0
        WHEN s.session_start_timestamp IS NULL AND b.session_start_timestamp IS NULL THEN 0
        ELSE 1
    END AS session_start_timestamp_check,
    CASE
        WHEN s.session_end_timestamp = b.session_end_timestamp THEN 0
        WHEN s.session_end_timestamp IS NULL AND b.session_end_timestamp IS NULL THEN 0
        ELSE 1
    END AS session_end_timestamp_check,
    CASE
        WHEN s.device_type = b.device_type THEN 0
        WHEN s.device_type IS NULL AND b.device_type IS NULL THEN 0
        ELSE 1
    END AS device_type_check,
    CASE  
        WHEN s.operating_system = b.operating_system THEN 0
        WHEN s.operating_system IS NULL AND b.operating_system IS NULL THEN 0
        ELSE 1
    END AS operating_system_check,
    CASE
        WHEN s.country = b.country THEN 0
        WHEN s.country IS NULL AND b.country IS NULL THEN 0
        ELSE 1
    END AS country_check,
    CASE
        WHEN s.user_id = b.user_id THEN 0
        WHEN s.user_id IS NULL AND b.user_id IS NULL THEN 0
        ELSE 1
    END AS user_id_check,
    CASE
        WHEN s.created_at = b.created_at THEN 0
        WHEN s.created_at IS NULL AND b.created_at IS NULL THEN 0
        ELSE 1
    END AS created_at_check
FROM source.sessions s
FULL OUTER JOIN bronze.sessions b
    ON s.session_id = b.session_id
),
intermediate_results AS (
SELECT
    SUM(session_start_timestamp_check) AS session_start_timestamp_result,
    SUM(session_end_timestamp_check) AS session_end_timestamp_result,
    SUM(device_type_check) AS device_type_result,
    SUM(operating_system_check) AS operating_system_result,
    SUM(country_check) AS country_result,
    SUM(user_id_check) AS user_id_result,
    SUM(created_at_check) AS created_at_result
FROM sessions_val
)
SELECT
    session_start_timestamp_result + session_end_timestamp_result + device_type_result + operating_system_result + country_result + user_id_result + created_at_result AS total_discrepancies,
    CASE
        WHEN session_start_timestamp_result + session_end_timestamp_result + device_type_result + operating_system_result + country_result + user_id_result + created_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS sessions_alignment_status
FROM intermediate_results
;