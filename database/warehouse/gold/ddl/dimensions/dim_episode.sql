-- The purpose of this SQL script is to create the "dim_episode" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_episode CASCADE;

CREATE TABLE gold.dim_episode (
    episode_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    episode_id UUID NOT NULL UNIQUE,
    podcast_key INTEGER NOT NULL,
    episode_title VARCHAR(255) NOT NULL,
    duration_seconds INTEGER NOT NULL,
    episode_number INTEGER,
    release_date DATE NOT NULL,
    is_explicit BOOLEAN NOT NULL,
    is_active BOOLEAN NOT NULL,

    CONSTRAINT fk_dim_episode_podcast
        FOREIGN KEY (podcast_key)
        REFERENCES gold.dim_podcast (podcast_key)
)
;