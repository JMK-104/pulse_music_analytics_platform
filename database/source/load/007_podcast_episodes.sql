-- The purpose of this SQL script is to load the generated podcast episodes data
-- from the source CSV file into the source.podcast_episodes table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/007_podcast_episodes.sql

\copy source.podcast_episodes (episode_id, episode_title, release_date, duration_seconds, episode_number, is_explicit, podcast_id, is_active, created_at, updated_at) FROM 'data/source/raw/podcast_episodes.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');