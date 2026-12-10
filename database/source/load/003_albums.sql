-- The purpose of this SQL script is to load the generated albums data
-- from the source CSV file into the source.albums table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/003_albums.sql

\copy source.albums (album_id, album_title, release_date, album_type, label_name, artist_id, created_at, updated_at) FROM 'data/source/raw/albums.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');