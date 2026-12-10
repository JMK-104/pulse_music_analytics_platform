-- The purpose of this SQL script is to validate data inserted into the 'marketing_campaigns' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.marketing_campaigns) AS source_count,
    (SELECT COUNT(*) FROM bronze.marketing_campaigns) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.marketing_campaigns) = (SELECT COUNT(*) FROM bronze.marketing_campaigns) THEN 'PASS'
        ELSE 'FAIL'
    END AS marketing_campaigns_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.campaign_id IS NULL
        OR b.campaign_id IS NULL
    ) AS marketing_campaigns_unmatched_records
FROM source.marketing_campaigns s
FULL OUTER JOIN bronze.marketing_campaigns b
    ON s.campaign_id = b.campaign_id
;

-- Record Alignment Check
WITH marketing_campaigns_val AS (
SELECT
    CASE
        WHEN s.campaign_name = b.campaign_name THEN 0
        WHEN s.campaign_name IS NULL AND b.campaign_name IS NULL THEN 0
        ELSE 1
    END AS campaign_name_check,
    CASE
        WHEN s.channel = b.channel THEN 0
        WHEN s.channel IS NULL AND b.channel IS NULL THEN 0
        ELSE 1
    END AS channel_check,
    CASE
        WHEN s.campaign_objective = b.campaign_objective THEN 0
        WHEN s.campaign_objective IS NULL AND b.campaign_objective IS NULL THEN 0
        ELSE 1
    END AS campaign_objective_check,
    CASE
        WHEN s.start_date = b.start_date THEN 0
        WHEN s.start_date IS NULL AND b.start_date IS NULL THEN 0
        ELSE 1
    END AS start_date_check,
    CASE
        WHEN s.end_date = b.end_date THEN 0
        WHEN s.end_date IS NULL AND b.end_date IS NULL THEN 0
        ELSE 1
    END AS end_date_check,
    CASE
        WHEN s.budget = b.budget THEN 0
        WHEN s.budget IS NULL AND b.budget IS NULL THEN 0
        ELSE 1
    END AS budget_check,
    CASE
        WHEN s.spend = b.spend THEN 0
        WHEN s.spend IS NULL AND b.spend IS NULL THEN 0
        ELSE 1
    END AS spend_check,
    CASE
        WHEN s.impressions = b.impressions THEN 0
        WHEN s.impressions IS NULL AND b.impressions IS NULL THEN 0
        ELSE 1
    END AS impressions_check,
    CASE
        WHEN s.clicks = b.clicks THEN 0
        WHEN s.clicks IS NULL AND b.clicks IS NULL THEN 0
        ELSE 1
    END AS clicks_check,
    CASE
        WHEN s.conversions = b.conversions THEN 0
        WHEN s.conversions IS NULL AND b.conversions IS NULL THEN 0
        ELSE 1
    END AS conversions_check,
    CASE
        WHEN s.created_at = b.created_at THEN 0
        WHEN s.created_at IS NULL AND b.created_at IS NULL THEN 0
        ELSE 1
    END AS created_at_check,
    CASE
        WHEN s.updated_at = b.updated_at THEN 0
        WHEN s.updated_at IS NULL AND b.updated_at IS NULL THEN 0
        ELSE 1
    END AS updated_at_check
FROM source.marketing_campaigns s
FULL OUTER JOIN bronze.marketing_campaigns b 
    ON s.campaign_id = b.campaign_id
),
intermediate_results AS (
SELECT
    SUM(campaign_name_check) AS campaign_name_result,
    SUM(channel_check) AS channel_result,
    SUM(campaign_objective_check) AS campaign_objective_result,
    SUM(start_date_check) AS start_date_result,
    SUM(end_date_check) AS end_date_result,
    SUM(budget_check) AS budget_result,
    SUM(spend_check) AS spend_result,
    SUM(impressions_check) AS impressions_result,
    SUM(clicks_check) AS clicks_result,
    SUM(conversions_check) AS conversions_result,
    SUM(created_at_check) AS created_at_result,
    SUM(updated_at_check) AS updated_at_result
FROM marketing_campaigns_val
)
SELECT
    campaign_name_result + channel_result + campaign_objective_result + start_date_result + end_date_result + budget_result + spend_result + impressions_result + clicks_result + conversions_result + created_at_result + updated_at_result AS total_discrepancies,
    CASE
        WHEN campaign_name_result + channel_result + campaign_objective_result + start_date_result + end_date_result + budget_result + spend_result + impressions_result + clicks_result + conversions_result + created_at_result + updated_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS marketing_campaigns_alignment_status
FROM intermediate_results
;