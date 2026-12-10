-- The purpose of this SQL script is to load cleaned data from the campaign_performance bronze table into the 'campaign_performance' table in the silver schema.
--
-- Cleaning rules:
--   * Duplicate campaign/day rows are collapsed, keeping the most recently created row.
--   * Rows dated in the future are excluded.
--   * Rows for campaigns that do not exist in silver.marketing_campaigns are excluded.
--   * Negative metric values are treated as invalid and set to NULL.
--   * Clicks are capped at impressions, and conversions are capped at clicks.
--   * Missing metrics stay NULL (a missing count is unknown, not zero).
--   * Derived rates are NULL when the denominator is zero or missing.

INSERT INTO silver.campaign_performance (
    performance_id,
    campaign_id,
    performance_date,
    spend,
    impressions,
    clicks,
    conversions,
    click_through_rate,
    conversion_rate,
    cost_per_click,
    cost_per_conversion,
    created_at
)
WITH deduplicated AS (
    SELECT
        bcp.*,
        ROW_NUMBER() OVER (
            PARTITION BY bcp.campaign_id, bcp.performance_date
            ORDER BY bcp.created_at DESC, bcp.ingestion_timestamp DESC, bcp.performance_id
        ) AS row_number
    FROM bronze.campaign_performance AS bcp
    WHERE bcp.performance_date <= CURRENT_DATE
      AND EXISTS (
          SELECT 1
          FROM silver.marketing_campaigns AS smc
          WHERE smc.campaign_id = bcp.campaign_id
      )
),
validated AS (
    SELECT
        performance_id,
        campaign_id,
        performance_date,
        CASE WHEN spend < 0 THEN NULL ELSE spend END AS spend,
        CASE WHEN impressions < 0 THEN NULL ELSE impressions END AS impressions,
        CASE WHEN clicks < 0 THEN NULL ELSE clicks END AS clicks,
        CASE WHEN conversions < 0 THEN NULL ELSE conversions END AS conversions,
        created_at
    FROM deduplicated
    WHERE row_number = 1
),
capped AS (
    SELECT
        performance_id,
        campaign_id,
        performance_date,
        spend,
        impressions,
        LEAST(clicks, impressions) AS clicks,
        created_at,
        conversions
    FROM validated
)
SELECT
    performance_id,
    campaign_id,
    performance_date,
    spend,
    impressions,
    clicks,
    LEAST(conversions, clicks) AS conversions,
    ROUND(clicks::NUMERIC / NULLIF(impressions, 0), 6) AS click_through_rate,
    ROUND(LEAST(conversions, clicks)::NUMERIC / NULLIF(clicks, 0), 6) AS conversion_rate,
    ROUND(spend / NULLIF(clicks, 0), 4) AS cost_per_click,
    ROUND(spend / NULLIF(LEAST(conversions, clicks), 0), 4) AS cost_per_conversion,
    created_at
FROM capped
;
