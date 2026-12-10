-- The purpose of this SQL script is to validate data inserted into the 'user_subscriptions' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.user_subscriptions) AS source_count,
    (SELECT COUNT(*) FROM bronze.user_subscriptions) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.user_subscriptions) = (SELECT COUNT(*) FROM bronze.user_subscriptions) THEN 'PASS'
        ELSE 'FAIL'
    END AS user_subscriptions_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.subscription_id IS NULL
        OR b.subscription_id IS NULL
    ) AS user_subscriptions_unmatched_records
FROM source.user_subscriptions s
FULL OUTER JOIN bronze.user_subscriptions b
    ON s.subscription_id = b.subscription_id
;

-- Record Alignment Check
WITH user_subscriptions_val AS (
SELECT
    CASE
        WHEN s.plan_name = b.plan_name THEN 0
        WHEN s.plan_name IS NULL AND b.plan_name IS NULL THEN 0
        ELSE 1
    END AS plan_name_check,
    CASE
        WHEN s.billing_cycle = b.billing_cycle THEN 0
        WHEN s.billing_cycle IS NULL AND b.billing_cycle IS NULL THEN 0
        ELSE 1
    END AS billing_cycle_check,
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
        WHEN s.user_id = b.user_id THEN 0
        WHEN s.user_id IS NULL AND b.user_id IS NULL THEN 0
        ELSE 1
    END AS user_id_check,
    CASE
        WHEN s.subscription_status = b.subscription_status THEN 0
        WHEN s.subscription_status IS NULL AND b.subscription_status IS NULL THEN 0
        ELSE 1
    END AS subscription_status_check,
    CASE
        WHEN s.auto_renew = b.auto_renew THEN 0
        WHEN s.auto_renew IS NULL AND b.auto_renew IS NULL THEN 0
        ELSE 1
    END AS auto_renew_check,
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
FROM source.user_subscriptions s
FULL OUTER JOIN bronze.user_subscriptions b
    ON s.subscription_id = b.subscription_id
),
intermediate_results AS (
SELECT
    SUM(plan_name_check) AS plan_name_result,
    SUM(billing_cycle_check) AS billing_cycle_result,
    SUM(start_date_check) AS start_date_result,
    SUM(end_date_check) AS end_date_result,
    SUM(user_id_check) AS user_id_result,
    SUM(subscription_status_check) AS subscription_status_result,
    SUM(auto_renew_check) AS auto_renew_result,
    SUM(created_at_check) AS created_at_result,
    SUM(updated_at_check) AS updated_at_result
FROM user_subscriptions_val
)
SELECT
    plan_name_result + billing_cycle_result + start_date_result + end_date_result + user_id_result + subscription_status_result + auto_renew_result + created_at_result + updated_at_result AS total_discrepancies,
    CASE
        WHEN plan_name_result + billing_cycle_result + start_date_result + end_date_result + user_id_result + subscription_status_result + auto_renew_result + created_at_result + updated_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS user_subscriptions_alignment_status
FROM intermediate_results
;