-- The purpose of this sql script is to create the "marketing_campaings" table in the Pulse Music Analytics database silver schema.

DROP TABLE silver.marketing_campaigns CASCADE
;
CREATE TABLE silver.marketing_campaigns (
    campaign_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    campaign_name VARCHAR(255) NOT NULL,
    channel VARCHAR(100) NOT NULL,
    campaign_objective VARCHAR(100),
    start_date DATE NOT NULL,
    end_date DATE,
    budget NUMERIC(12, 2) NOT NULL,
    spend NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    impressions INTEGER,
    clicks INTEGER,
    conversions INTEGER,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.marketing_campaigns',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;