-- The purpose of this SQL script is to load the generated playlists data
-- from the source CSV file into the source.playlists table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/005_playlists.sql

\copy source.playlists (playlist_id, playlist_name, playlist_description, playlist_type, user_id, is_public, created_at, updated_at) FROM 'data/source/raw/playlists.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');