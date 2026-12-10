--  The purpose of this sql script is to create the "playlists" table in the Pulse Music Analytics database silver schema.

DROP TABLE silver.playlists CASCADE
;
CREATE TABLE silver.playlists (
    playlist_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    playlist_name VARCHAR(255) NOT NULL,
    playlist_description TEXT,
    playlist_type VARCHAR(50) NOT NULL,

    user_id UUID,

    is_public BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.playlists',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;