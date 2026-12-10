-- The purpose of this SQL script is to create the "dim_album" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_album CASCADE;

CREATE TABLE gold.dim_album (
    album_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    album_id UUID NOT NULL UNIQUE,
    album_name VARCHAR(255) NOT NULL,
    album_type VARCHAR(50),
    release_date DATE,
    release_decade VARCHAR(10),
    label_name VARCHAR(255),
    artist_key INTEGER NOT NULL,

    CONSTRAINT fk_dim_album_artist
        FOREIGN KEY (artist_key)
        REFERENCES gold.dim_artist (artist_key)
)
;