-- The purpose of this SQL script is to create the "campaign_performance" table in the Pulse Music Analytics database bronze schema.
-- Grain: one row per campaign per day (not enforced in bronze, so that duplicates can be profiled and handled in silver).

DROP TABLE IF EXISTS bronze.campaign_performance CASCADE
;
CREATE TABLE bronze.campaign_performance (
    performance_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    campaign_id UUID NOT NULL,
    performance_date DATE NOT NULL,

    spend NUMERIC(12, 2),
    impressions INTEGER,
    clicks INTEGER,
    conversions INTEGER,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'pulse_music_source_system',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;
