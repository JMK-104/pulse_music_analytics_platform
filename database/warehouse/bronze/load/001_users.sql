-- The purpose of this SQL script is to load data from the users source table into the 'users' table in the bronze schema.

INSERT INTO bronze.users (
    user_id,
    first_name,
    last_name,
    email,
    date_of_birth,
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
    first_name,
    last_name,
    email,
    date_of_birth,
    gender,
    country,
    city,
    registration_date,
    is_active,
    created_at,
    updated_at
FROM source.users
;