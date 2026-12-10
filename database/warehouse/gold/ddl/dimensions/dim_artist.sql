-- The purpose of this SQL script is to create the "dim_artist" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_artist CASCADE;

CREATE TABLE gold.dim_artist (
    artist_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    artist_id UUID NOT NULL UNIQUE,
    artist_name VARCHAR(255) NOT NULL,
    artist_country VARCHAR(100),
    primary_genre VARCHAR(100),
    is_active BOOLEAN NOT NULL,
    active_start_date DATE,
    active_end_date DATE
)
;