-- The purpose of this SQL script is to create the "albums" table in the Pulse Music Analytics database bronze schema.

DROP TABLE bronze.albums CASCADE
;
CREATE TABLE bronze.albums (
    album_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    album_title VARCHAR(255) NOT NULL,
    release_date DATE,
    album_type VARCHAR(50),
    label_name VARCHAR(255),

    artist_id UUID NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'pulse_music_source_system',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;