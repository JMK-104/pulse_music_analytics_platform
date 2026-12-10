-- The purpose of this SQL script is to load cleand data from the users bronze table into the 'users' table in the silver schema.

INSERT INTO silver.users(
    user_id,
    first_name,
    last_name,
    email,
    date_of_birth,
    age_group,
    gender,
    country,
    city,
    registration_date,
    is_active,
    created_at,
    updated_at
)
SELECT
    user_id,
    TRIM(first_name) as first_name,
    TRIM(last_name) as last_name,
    TRIM(email) as email,
    date_of_birth,
    CASE
        WHEN (date_part('year', current_timestamp) - date_part('year', date_of_birth)) BETWEEN 16 AND 25 THEN '16-25'
        WHEN (date_part('year', current_timestamp) - date_part('year', date_of_birth)) BETWEEN 26 AND 35 THEN '26-35'
        WHEN (date_part('year', current_timestamp) - date_part('year', date_of_birth)) BETWEEN 36 AND 45 THEN '36-45'
        WHEN (date_part('year', current_timestamp) - date_part('year', date_of_birth)) BETWEEN 46 AND 55 THEN '46-55'
        WHEN (date_part('year', current_timestamp) - date_part('year', date_of_birth)) BETWEEN 56 AND 65 THEN '56-65'
        WHEN (date_part('year', current_timestamp) - date_part('year', date_of_birth)) >= 66 THEN '66+'
        ELSE NULL
    END AS age_group,
    CASE
        WHEN gender IS NULL THEN 'Unknown'
        ELSE TRIM(gender)
    END AS gender,
    CASE
        WHEN country IS NULL THEN 'Unknown'
        ELSE TRIM(country)
    END AS country,
    CASE
        WHEN city IS NULL THEN 'Unknown'
        ELSE TRIM(city)
    END AS city,
    registration_date,
    is_active,
    created_at,
    updated_at
FROM bronze.users
;