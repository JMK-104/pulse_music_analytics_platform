-- The purpose of this SQL script is to insert subscription data from the 'user_subscriptions' source table into the 'user_subscriptions' table in the bronze schema.

INSERT INTO bronze.user_subscriptions (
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
    plan_name,
    billing_cycle,
    start_date,
    end_date,
    user_id,
    subscription_status,
    auto_renew,
    created_at,
    updated_at
FROM source.user_subscriptions
;