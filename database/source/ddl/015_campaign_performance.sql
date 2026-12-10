-- The purpose of this SQL script is to create the "campaign_performance" table in the Pulse Music Source database.
-- Grain: one row per campaign per day.

DROP TABLE IF EXISTS source.campaign_performance CASCADE
;
CREATE TABLE source.campaign_performance (
    performance_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    campaign_id UUID NOT NULL REFERENCES source.marketing_campaigns (campaign_id),
    performance_date DATE NOT NULL,

    spend NUMERIC(12, 2) NOT NULL,
    impressions INTEGER NOT NULL,
    clicks INTEGER NOT NULL,
    conversions INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_campaign_performance_campaign_date UNIQUE (campaign_id, performance_date),
    CONSTRAINT ck_campaign_performance_non_negative CHECK (spend >= 0 AND impressions >= 0 AND clicks >= 0 AND conversions >= 0),
    CONSTRAINT ck_campaign_performance_clicks CHECK (clicks <= impressions),
    CONSTRAINT ck_campaign_performance_conversions CHECK (conversions <= clicks)
)
;
