-- The purpose of this SQL script is to insert subscription event data into the 'fact_subscription_event' table in the gold schema.

WITH subscription_events AS (
    SELECT
        subscription_id,
        user_id,
        plan_name,
        start_date AS event_date,
        'subscription_started'::VARCHAR(50) AS event_type,
        auto_renew
    FROM silver.user_subscriptions
    UNION ALL
    SELECT
        subscription_id,
        user_id,
        plan_name,
        end_date AS event_date,
        CASE subscription_status
            WHEN 'Cancelled' THEN 'subscription_cancelled'
            WHEN 'Expired' THEN 'subscription_expired'
            WHEN 'Paused' THEN 'subscription_paused'
        END AS event_type,
        auto_renew
    FROM silver.user_subscriptions
    WHERE
        subscription_status IN ('Cancelled', 'Expired', 'Paused')
        AND end_date IS NOT NULL
),
resolved_events AS (
    SELECT
        e.subscription_id,
        d.date_key,
        u.user_key,
        p.plan_key,
        e.event_type,
        e.auto_renew
    FROM subscription_events e
    INNER JOIN gold.dim_date d
        ON d.full_date = e.event_date
    INNER JOIN gold.dim_user u
        ON u.user_id = e.user_id
        AND (e.event_date::TIMESTAMP AT TIME ZONE 'UTC')
            >= u.effective_start_timestamp
        AND (
            u.effective_end_timestamp IS NULL
            OR (e.event_date::TIMESTAMP AT TIME ZONE 'UTC')
                < u.effective_end_timestamp
        )
    INNER JOIN gold.dim_plan p
        ON p.plan_name = e.plan_name
)
INSERT INTO gold.fact_subscription_event (
    subscription_id,
    date_key,
    user_key,
    plan_key,
    event_type,
    auto_renew
)
SELECT
    subscription_id,
    date_key,
    user_key,
    plan_key,
    event_type,
    auto_renew
FROM resolved_events
ON CONFLICT (subscription_id, event_type)
DO UPDATE SET
    date_key = EXCLUDED.date_key,
    user_key = EXCLUDED.user_key,
    plan_key = EXCLUDED.plan_key,
    auto_renew = EXCLUDED.auto_renew
;