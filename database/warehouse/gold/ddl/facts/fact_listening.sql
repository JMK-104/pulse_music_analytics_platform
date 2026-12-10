-- The purpose of this SQL script is to create the "fact_listening" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.fact_listening CASCADE;

CREATE TABLE gold.fact_listening (
    listening_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    playback_id UUID NOT NULL UNIQUE,

    date_key INTEGER NOT NULL,
    time_key INTEGER NOT NULL,
    user_key INTEGER NOT NULL,
    song_key INTEGER NOT NULL,
    device_key INTEGER NOT NULL,
    playlist_key INTEGER,
    plan_key INTEGER NOT NULL,
    source_key INTEGER NOT NULL,

    playback_timestamp TIMESTAMPTZ NOT NULL,
    seconds_played INTEGER NOT NULL,
    completed_flag BOOLEAN NOT NULL,
    skipped_flag BOOLEAN NOT NULL,

    CONSTRAINT fk_fact_listening_date
        FOREIGN KEY (date_key)
        REFERENCES gold.dim_date (date_key),

    CONSTRAINT fk_fact_listening_time
        FOREIGN KEY (time_key)
        REFERENCES gold.dim_time (time_key),

    CONSTRAINT fk_fact_listening_user
        FOREIGN KEY (user_key)
        REFERENCES gold.dim_user (user_key),

    CONSTRAINT fk_fact_listening_song
        FOREIGN KEY (song_key)
        REFERENCES gold.dim_song (song_key),

    CONSTRAINT fk_fact_listening_device
        FOREIGN KEY (device_key)
        REFERENCES gold.dim_device (device_key),

    CONSTRAINT fk_fact_listening_playlist
        FOREIGN KEY (playlist_key)
        REFERENCES gold.dim_playlist (playlist_key),

    CONSTRAINT fk_fact_listening_plan
        FOREIGN KEY (plan_key)
        REFERENCES gold.dim_plan (plan_key),

    CONSTRAINT fk_fact_listening_source
        FOREIGN KEY (source_key)
        REFERENCES gold.dim_source (source_key)
)
;