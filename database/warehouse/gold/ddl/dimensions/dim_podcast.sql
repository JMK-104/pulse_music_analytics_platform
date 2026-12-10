-- The purpose of this SQL script is to create the "dim_podcast" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_podcast CASCADE;

CREATE TABLE gold.dim_podcast (
    podcast_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    podcast_id UUID NOT NULL UNIQUE,
    podcast_name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    publisher VARCHAR(255) NOT NULL,
    language VARCHAR(50),
    country VARCHAR(100),
    is_active BOOLEAN NOT NULL
)
;