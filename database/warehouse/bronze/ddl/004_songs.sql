-- The purpose of this sql script is to create the "songs" table in the Pulse Music Analytics database bronze schema.

DROP TABLE bronze.songs CASCADE
;
CREATE TABLE bronze.songs (
    song_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    song_title VARCHAR(255) NOT NULL,
    genre VARCHAR(100),
    duration_seconds INTEGER NOT NULL,
    release_date DATE,
    explicit BOOLEAN NOT NULL DEFAULT FALSE,
    
    artist_id UUID NOT NULL,
    album_id UUID,
    
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'pulse_music_source_system',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;