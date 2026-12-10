-- The purpose of this SQL script is to load the generated artists data
-- from the source CSV file into the source.artists table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/002_artists.sql

\copy source.artists (artist_id, artist_name, country, primary_genre, is_active, active_start_date, active_end_date, created_at, updated_at) FROM 'data/source/raw/artists.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');