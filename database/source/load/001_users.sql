-- The purpose of this SQL script is to load the generated users data
-- from the source CSV file into the source.users table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/001_users.sql

\copy source.users (user_id, first_name, last_name, email, date_of_birth, gender, country, city, registration_date, is_active, created_at, updated_at) FROM 'data/source/raw/users.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');