-- The purpose of this SQL script is to load the generated listening history data
-- from the source CSV file into the source.listening_history table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/009_listening_history.sql

\copy source.listening_history (playback_id, playback_timestamp, seconds_played, device_type, source_type, user_id, song_id, playlist_id, completed, skipped, created_at) FROM 'data/source/raw/listening_history.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');