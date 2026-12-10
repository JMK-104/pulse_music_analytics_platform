-- The purpose of this SQL script is to insert campaign performance data into the 'fact_campaign_performance' table in the gold schema.
-- Requires gold.dim_date and gold.dim_campaign to be loaded first.

INSERT INTO gold.fact_campaign_performance (
    date_key,
    campaign_key,
    impressions,
    clicks,
    conversions,
    spend
)
SELECT
    dd.date_key,
    dc.campaign_key,
    scp.impressions,
    scp.clicks,
    scp.conversions,
    scp.spend
FROM silver.campaign_performance AS scp
INNER JOIN gold.dim_date AS dd
    ON dd.full_date = scp.performance_date
INNER JOIN gold.dim_campaign AS dc
    ON dc.campaign_id = scp.campaign_id
ORDER BY
    dd.date_key,
    dc.campaign_key
ON CONFLICT (date_key, campaign_key)
DO UPDATE SET
    impressions = EXCLUDED.impressions,
    clicks = EXCLUDED.clicks,
    conversions = EXCLUDED.conversions,
    spend = EXCLUDED.spend
;
