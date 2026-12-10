-- The purpose of this SQL script is to create the "artists" table in the Pulse Music Analytics database bronze schema.

DROP TABLE bronze.artists CASCADE
;
CREATE TABLE bronze.artists (
    artist_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    artist_name VARCHAR(255) NOT NULL,
    country VARCHAR(100),
    primary_genre VARCHAR(100),
    
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    active_start_date DATE,
    active_end_date DATE,
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'pulse_music_source_system',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;