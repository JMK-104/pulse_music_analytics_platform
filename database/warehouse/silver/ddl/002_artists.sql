-- The purpose of this SQL script is to create the "artists" table in the Pulse Music Analytics database silver schema.

DROP TABLE silver.artists CASCADE
;
CREATE TABLE silver.artists (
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
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.artists',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;