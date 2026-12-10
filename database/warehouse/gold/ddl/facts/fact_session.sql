-- The purpose of this SQL script is to create the "fact_session" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.fact_session CASCADE;


CREATE TABLE gold.fact_session (
    session_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id UUID NOT NULL UNIQUE,

    date_key INTEGER NOT NULL,
    user_key INTEGER NOT NULL,
    device_key INTEGER NOT NULL,

    session_start_timestamp TIMESTAMPTZ NOT NULL,
    session_duration_in_seconds INTEGER,
    songs_played INTEGER,
    podcasts_played INTEGER,

    CONSTRAINT fk_fact_session_date
        FOREIGN KEY (date_key)
        REFERENCES gold.dim_date (date_key),

    CONSTRAINT fk_fact_session_user
        FOREIGN KEY (user_key)
        REFERENCES gold.dim_user (user_key),

    CONSTRAINT fk_fact_session_device
        FOREIGN KEY (device_key)
        REFERENCES gold.dim_device (device_key),

    CONSTRAINT chk_fact_session_duration
        CHECK (
            session_duration_in_seconds IS NULL
            OR session_duration_in_seconds >= 0
        ),

    CONSTRAINT chk_fact_session_songs
        CHECK (
            songs_played IS NULL
            OR songs_played >= 0
        ),

    CONSTRAINT chk_fact_session_podcasts
        CHECK (
            podcasts_played IS NULL
            OR podcasts_played >= 0
        )
)
;
