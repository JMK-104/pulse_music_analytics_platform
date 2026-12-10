-- The purpose of this SQL script is to insert campaign data into the 'dim_campaign' table in the gold schema.

INSERT INTO gold.dim_campaign (
    campaign_id,
    campaign_name,
    channel,
    objective
)
WITH campaign_sources AS (
    SELECT
        campaign_id,
        campaign_name,
        channel,
        campaign_objective
    FROM silver.marketing_campaigns
),
standardized_campaigns AS (
    SELECT
        campaign_id,
        COALESCE(
            NULLIF(BTRIM(campaign_name), ''),
            'unknown'
        ) AS campaign_name,
        COALESCE(
            NULLIF(LOWER(BTRIM(channel)), ''),
            'unknown'
        ) AS channel,
        NULLIF(BTRIM(campaign_objective), '') AS objective
    FROM campaign_sources
)
SELECT DISTINCT
    campaign_id,
    campaign_name,
    channel,
    objective
FROM standardized_campaigns
ORDER BY
    campaign_id
ON CONFLICT (campaign_id)
DO UPDATE SET
    campaign_name = EXCLUDED.campaign_name,
    channel = EXCLUDED.channel,
    objective = EXCLUDED.objective
;
