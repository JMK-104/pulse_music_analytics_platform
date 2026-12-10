-- The purpose of this SQL script is to load data from the campaign_performance source table into the 'campaign_performance' table in the bronze schema.

INSERT INTO bronze.campaign_performance (
    performance_id,
    campaign_id,
    performance_date,
    spend,
    impressions,
    clicks,
    conversions,
    created_at
)
SELECT
    performance_id,
    campaign_id,
    performance_date,
    spend,
    impressions,
    clicks,
    conversions,
    created_at
FROM source.campaign_performance
;
