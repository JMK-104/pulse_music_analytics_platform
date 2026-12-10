-- The purpose of this sql script is to create the "sessions" table in the Pulse Music Analytics database bronze schema.

DROP TABLE bronze.sessions CASCADE
;
CREATE TABLE bronze.sessions (
    session_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    session_start_timestamp TIMESTAMPTZ NOT NULL,
    session_end_timestamp TIMESTAMPTZ,
    device_type VARCHAR(50),
    operating_system VARCHAR(100),
    country VARCHAR(100),

    user_id UUID NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'pulse_music_source_system',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;