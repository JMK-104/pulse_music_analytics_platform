-- The purpose of this SQL script is to create the "campaign_performance" table in the Pulse Music Analytics database silver schema.
-- Grain: one row per campaign per day.

DROP TABLE IF EXISTS silver.campaign_performance CASCADE;

CREATE TABLE silver.campaign_performance (
    performance_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    campaign_id UUID NOT NULL REFERENCES silver.marketing_campaigns (campaign_id),
    performance_date DATE NOT NULL,

    spend NUMERIC(12, 2),
    impressions INTEGER,
    clicks INTEGER,
    conversions INTEGER,

    click_through_rate NUMERIC(9, 6),
    conversion_rate NUMERIC(9, 6),
    cost_per_click NUMERIC(12, 4),
    cost_per_conversion NUMERIC(12, 4),

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.campaign_performance',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT uq_silver_campaign_performance_campaign_date UNIQUE (campaign_id, performance_date),
    CONSTRAINT ck_silver_campaign_performance_non_negative CHECK (spend >= 0 AND impressions >= 0 AND clicks >= 0 AND conversions >= 0),
    CONSTRAINT ck_silver_campaign_performance_clicks CHECK (clicks <= impressions),
    CONSTRAINT ck_silver_campaign_performance_conversions CHECK (conversions <= clicks)
)
;
