-- The purpose of this SQL script is to load the generated songs data
-- from the source CSV file into the source.songs table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/004_songs.sql

\copy source.songs (song_id, song_title, genre, duration_seconds, release_date, explicit, artist_id, album_id, is_active, created_at, updated_at) FROM 'data/source/raw/songs.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');