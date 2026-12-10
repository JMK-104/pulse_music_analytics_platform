-- The purpose of this SQL script is to load cleand data from the user_subscriptions bronze table into the 'user_subscriptions' table in the silver schema.

INSERT INTO silver.user_subscriptions(
    subscription_id,
    plan_name,
    billing_cycle,
    start_date,
    end_date,
    user_id,
    subscription_status,
    auto_renew,
    created_at,
    updated_at
)
SELECT
    subscription_id,
    TRIM(plan_name) AS plan_name,
    TRIM(billing_cycle) AS billing_cycle,
    start_date,
    end_date,
    user_id,
    TRIM(subscription_status) AS subscription_status,
    auto_renew,
    created_at,
    updated_at
FROM bronze.user_subscriptions
;