-- The purpose of this SQL script is to create the "fact_podcast_play" table in the Pulse Music Analytics database gold schema.
-- Grain: one row per podcast episode playback.

DROP TABLE IF EXISTS gold.fact_podcast_play CASCADE;

CREATE TABLE gold.fact_podcast_play (
    podcast_play_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_key INTEGER NOT NULL REFERENCES gold.dim_date (date_key),
    time_key INTEGER NOT NULL REFERENCES gold.dim_time (time_key),
    user_key INTEGER NOT NULL REFERENCES gold.dim_user (user_key),
    episode_key INTEGER NOT NULL REFERENCES gold.dim_episode (episode_key),
    device_key INTEGER REFERENCES gold.dim_device (device_key),
    plan_key INTEGER REFERENCES gold.dim_plan (plan_key),
    seconds_played INTEGER,
    completed_flag BOOLEAN NOT NULL DEFAULT FALSE,
    skipped_flag BOOLEAN NOT NULL DEFAULT FALSE
)
;
