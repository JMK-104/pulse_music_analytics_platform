-- The purpose of this sql script is to create the "listening_history" table in the Pulse Music Analytics database bronze schema.

DROP TABLE bronze.listening_history CASCADE
;
CREATE TABLE bronze.listening_history(
    playback_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    playback_timestamp TIMESTAMPTZ NOT NULL,
    seconds_played INTEGER NOT NULL,
    device_type VARCHAR(50),
    source_type VARCHAR(50) NOT NULL,

    user_id UUID NOT NULL,
    song_id UUID NOT NULL,
    playlist_id UUID,

    completed BOOLEAN NOT NULL DEFAULT FALSE,
    skipped BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'pulse_music_source_system',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;