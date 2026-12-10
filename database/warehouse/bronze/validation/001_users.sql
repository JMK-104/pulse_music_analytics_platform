-- The purpose of this SQL script is to validate data inserted into the 'users' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.users) AS source_count,
    (SELECT COUNT(*) FROM bronze.users) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.users) = (SELECT COUNT(*) FROM bronze.users) THEN 'PASS'
        ELSE 'FAIL'
    END AS users_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.user_id IS NULL
        OR b.user_id IS NULL
    ) AS users_unmatched_records
FROM source.users s
FULL OUTER JOIN bronze.users b
    ON s.user_id = b.user_id
;

-- Record Alignment Check
WITH users_val AS (
SELECT
    CASE 
        WHEN s.user_id = b.user_id THEN 0
        WHEN s.user_id IS NULL AND b.user_id IS NULL THEN 0
        ELSE 1 
    END AS users_check,
    CASE 
        WHEN s.first_name = b.first_name THEN 0
        WHEN s.first_name IS NULL AND b.first_name IS NULL THEN 0 
        ELSE 1 
    END AS first_name_check,
    CASE 
        WHEN s.last_name = b.last_name THEN 0 
        WHEN s.last_name IS NULL AND b.last_name IS NULL THEN 0
        ELSE 1 
    END AS last_name_check,
    CASE 
        WHEN s.email = b.email THEN 0
        WHEN s.email IS NULL AND b.email IS NULL THEN 0 
        ELSE 1 
    END AS email_check,
    CASE 
        WHEN s.date_of_birth = b.date_of_birth THEN 0 
        WHEN s.date_of_birth IS NULL AND b.date_of_birth IS NULL THEN 0
        ELSE 1 
    END AS date_of_birth_check,
    CASE 
        WHEN s.gender = b.gender THEN 0 
        WHEN s.gender IS NULL AND b.gender IS NULL THEN 0
        ELSE 1 
    END AS gender_check,
    CASE 
        WHEN s.country = b.country THEN 0 
        WHEN s.country IS NULL AND b.country IS NULL THEN 0
        ELSE 1 
    END AS country_check,
    CASE 
        WHEN s.city = b.city THEN 0
        WHEN s.city IS NULL AND b.city IS NULL THEN 0 
        ELSE 1 
    END AS city_check,
    CASE 
        WHEN s.registration_date = b.registration_date THEN 0 
        WHEN s.registration_date IS NULL AND b.registration_date IS NULL THEN 0
        ELSE 1 
    END AS registration_date_check,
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
FROM source.users AS s
FULL OUTER JOIN bronze.users AS b
    ON s.user_id = b.user_id
),
intermediate_results AS(
SELECT
    SUM(users_check) AS users_result,
    SUM(first_name_check) AS first_name_result,
    SUM(last_name_check) AS last_name_result,
    SUM(email_check) AS email_result,
    SUM(date_of_birth_check) AS date_of_birth_result,
    SUM(gender_check) AS gender_result,
    SUM(country_check) AS country_result,
    SUM(city_check) AS city_result,
    SUM(registration_date_check) AS registration_date_result,
    SUM(is_active_check) AS is_active_result,
    SUM(created_at_check) AS created_at_result,
    SUM(updated_at_check) AS updated_at_result
FROM users_val
)
SELECT
    users_result + first_name_result + last_name_result + email_result + date_of_birth_result + gender_result + country_result + city_result + registration_date_result + is_active_result + created_at_result + updated_at_result AS total_discrepancies,
    CASE 
        WHEN users_result + first_name_result + last_name_result + email_result + date_of_birth_result + gender_result + country_result + city_result + registration_date_result + is_active_result + created_at_result + updated_at_result = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS users_alignment_status
FROM intermediate_results
;