-- The purpose of this SQL script is to insert markting campaign data from the 'marketing_campaigns' source table into the 'marketing_campaigns' table in the bronze schema.

INSERT INTO bronze.marketing_campaigns (
    campaign_id,
    campaign_name,
    channel,
    campaign_objective,
    start_date,
    end_date,
    budget,
    spend,
    impressions,
    clicks,
    conversions,
    created_at,
    updated_at
)
SELECT
    campaign_id,
    campaign_name,
    channel,
    campaign_objective,
    start_date,
    end_date,
    budget,
    spend,
    impressions,
    clicks,
    conversions,
    created_at,
    updated_at
FROM source.marketing_campaigns
;