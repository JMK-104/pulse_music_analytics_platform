-- The purpose of this SQL script is to create the "albums" table in the Pulse Music Analytics database silver schema.

DROP TABLE silver.albums CASCADE
;
CREATE TABLE silver.albums (
    album_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    album_title VARCHAR(255) NOT NULL,
    release_date DATE,
    release_decade VARCHAR(10),
    album_type VARCHAR(50),
    label_name VARCHAR(255),

    artist_id UUID NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.albums',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;