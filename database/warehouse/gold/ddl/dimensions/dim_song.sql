-- The purpose of this SQL script is to create the "dim_song" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_song CASCADE;

CREATE TABLE gold.dim_song (
    song_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    song_id UUID NOT NULL UNIQUE,
    artist_key INTEGER NOT NULL,
    album_key INTEGER,
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(100),
    duration_seconds INTEGER NOT NULL,
    playback_completion_rate FLOAT,
    release_date DATE,
    release_decade VARCHAR(10),
    explicit BOOLEAN NOT NULL,
    is_active BOOLEAN NOT NULL,

    CONSTRAINT fk_dim_song_artist
        FOREIGN KEY (artist_key)
        REFERENCES gold.dim_artist (artist_key),

    CONSTRAINT fk_dim_song_album
        FOREIGN KEY (album_key)
        REFERENCES gold.dim_album (album_key)
)
;