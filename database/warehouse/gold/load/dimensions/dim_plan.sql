-- The purpose of this SQL script is to insert subscription plan data into the 'dim_plan' table in the gold schema.

INSERT INTO gold.dim_plan (
    plan_id,
    plan_name,
    monthly_price,
    ad_free,
    offline_download,
    max_accounts
)
WITH plan_sources AS (
    SELECT
        1 AS plan_id,
        'Free' AS plan_name,
        0.00 AS monthly_price,
        FALSE AS ad_free,
        FALSE AS offline_download,
        1 AS max_accounts
    UNION ALL
    SELECT
        2, 'Premium', 9.99, TRUE, TRUE, 1
    UNION ALL
    SELECT
        3, 'Student', 4.99, TRUE, TRUE, 1
    UNION ALL
    SELECT
        4, 'Family', 14.99, TRUE, TRUE, 6
),
standardized_plans AS (
    SELECT
        plan_id,
        plan_name,
        monthly_price,
        ad_free,
        offline_download,
        max_accounts
    FROM plan_sources
)
SELECT
    plan_id,
    plan_name,
    monthly_price,
    ad_free,
    offline_download,
    max_accounts
FROM standardized_plans
ORDER BY plan_id
ON CONFLICT (plan_id)
DO UPDATE SET
    plan_name = EXCLUDED.plan_name,
    monthly_price = EXCLUDED.monthly_price,
    ad_free = EXCLUDED.ad_free,
    offline_download = EXCLUDED.offline_download,
    max_accounts = EXCLUDED.max_accounts
;
