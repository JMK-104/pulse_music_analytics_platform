-- The purpose of this SQL script is to load the generated sessions data
-- from the source CSV file into the source.sessions table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/008_sessions.sql

\copy source.sessions (session_id, session_start_timestamp, session_end_timestamp, device_type, operating_system, country, user_id, created_at) FROM 'data/source/raw/sessions.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');