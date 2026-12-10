-- The purpose of this SQL script is to create the "dim_playlist" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_playlist CASCADE;

CREATE TABLE gold.dim_playlist (
    playlist_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    playlist_id UUID NOT NULL UNIQUE,
    playlist_name VARCHAR(255) NOT NULL,
    playlist_description TEXT,
    creator_type VARCHAR(50) NOT NULL,
    public BOOLEAN NOT NULL,
    creation_date DATE
)
;