-- The purpose of this sql script is to create the "sessions" table in the Pulse Music Analytics database silver schema.

DROP TABLE silver.sessions CASCADE
;
CREATE TABLE silver.sessions (
    session_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    session_start_timestamp TIMESTAMPTZ NOT NULL,
    session_end_timestamp TIMESTAMPTZ,
    session_length_minutes NUMERIC(10, 2) GENERATED ALWAYS AS (EXTRACT(EPOCH FROM (session_end_timestamp - session_start_timestamp)) / 60) STORED,
    device_type VARCHAR(50),
    operating_system VARCHAR(100),
    country VARCHAR(100),

    user_id UUID NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.sessions',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;