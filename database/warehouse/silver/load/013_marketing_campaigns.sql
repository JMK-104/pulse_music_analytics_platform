-- The purpose of this SQL script is to load cleand data from the marketing_campaigns bronze table into the 'marketing_campaigns' table in the silver schema.

INSERT INTO silver.marketing_campaigns(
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
    TRIM(campaign_name) AS campaign_name,
    TRIM(channel) AS channel,
    CASE
        WHEN campaign_objective IS NULL THEN 'Unknown'
        ELSE TRIM(campaign_objective)
    END AS campaign_objective,
    start_date,
    end_date,
    budget,
    spend,
    impressions,
    clicks,
    conversions,
    created_at,
    updated_at
FROM bronze.marketing_campaigns
;