-- The purpose of this SQL script is to create the "fact_campaign_performance" table in the Pulse Music Analytics database gold schema.
-- Grain: one row per campaign per day.

DROP TABLE IF EXISTS gold.fact_campaign_performance CASCADE;

CREATE TABLE gold.fact_campaign_performance (
    campaign_performance_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_key INTEGER NOT NULL REFERENCES gold.dim_date (date_key),
    campaign_key INTEGER NOT NULL REFERENCES gold.dim_campaign (campaign_key),
    impressions INTEGER,
    clicks INTEGER,
    conversions INTEGER,
    spend NUMERIC(12, 2),
    CONSTRAINT uq_fact_campaign_performance_date_campaign UNIQUE (date_key, campaign_key)
)
;
