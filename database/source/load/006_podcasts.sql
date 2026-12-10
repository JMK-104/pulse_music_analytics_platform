-- The purpose of this SQL script is to load the generated podcasts data
-- from the source CSV file into the source.podcasts table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/006_podcasts.sql

\copy source.podcasts (podcast_id, podcast_title, publisher_name, category, language, country, is_active, created_at, updated_at) FROM 'data/source/raw/podcasts.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');