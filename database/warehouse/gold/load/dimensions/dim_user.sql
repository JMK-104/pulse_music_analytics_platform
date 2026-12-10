-- The purpose of this SQL script is to insert user data into the 'dim_user' table in the gold schema.

WITH user_sources AS (
    SELECT
        user_id,
        registration_date AS signup_date,
        date_of_birth,
        NULLIF(BTRIM(age_group), '') AS age_group,
        NULLIF(BTRIM(gender), '') AS gender,
        NULLIF(BTRIM(country), '') AS country,
        NULLIF(BTRIM(city), '') AS city,
        registration_date::TIMESTAMP AT TIME ZONE 'UTC' AS load_timestamp
    FROM silver.users
),
expired_users AS (
    UPDATE gold.dim_user AS g
    SET
        effective_end_timestamp = s.load_timestamp,
        is_current = FALSE
    FROM user_sources s
    WHERE
        g.user_id = s.user_id
        AND g.is_current = TRUE
        AND (
            g.age_group IS DISTINCT FROM s.age_group
            OR g.gender IS DISTINCT FROM s.gender
            OR g.country IS DISTINCT FROM s.country
            OR g.city IS DISTINCT FROM s.city
        )
    RETURNING
        g.user_id
),
new_user_versions AS (
    SELECT
        s.user_id,
        s.signup_date,
        s.date_of_birth,
        s.age_group,
        s.gender,
        s.country,
        s.city,
        s.load_timestamp
    FROM user_sources s
    LEFT JOIN gold.dim_user g
        ON s.user_id = g.user_id
        AND g.is_current = TRUE
    WHERE
        g.user_key IS NULL
        OR EXISTS (
            SELECT 1
            FROM expired_users e
            WHERE e.user_id = s.user_id
        )
)
INSERT INTO gold.dim_user (
    user_id,
    signup_date,
    date_of_birth,
    age_group,
    gender,
    country,
    city,
    effective_start_timestamp,
    effective_end_timestamp,
    is_current
)
SELECT
    user_id,
    signup_date,
    date_of_birth,
    age_group,
    gender,
    country,
    city,
    load_timestamp,
    NULL,
    TRUE
FROM new_user_versions
ORDER BY
    user_id
;
