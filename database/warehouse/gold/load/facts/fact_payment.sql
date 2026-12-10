-- The purpose of this SQL script is to load payment data into the gold.fact_payment table

WITH payment_context AS (
    SELECT
        p.payment_id,
        p.payment_timestamp,
        (p.payment_timestamp AT TIME ZONE 'UTC')::DATE AS payment_date,
        p.user_id,
        p.subscription_id,

        p.amount AS original_amount,
        UPPER(BTRIM(p.currency)) AS original_currency,
        NULLIF(BTRIM(p.payment_method), '') AS payment_method,

        LOWER(BTRIM(p.payment_status)) AS payment_status,

        CASE
            WHEN UPPER(BTRIM(p.currency)) = 'USD' THEN 1.0
            ELSE fx.exchange_rate_to_usd
        END AS exchange_rate_to_usd,

        CASE
            WHEN UPPER(BTRIM(p.currency)) = 'USD'
                THEN (p.payment_timestamp AT TIME ZONE 'UTC')::DATE
            ELSE fx.rate_date
        END AS exchange_rate_date

    FROM silver.payments p
    LEFT JOIN LATERAL (
        SELECT
            er.rate_date,
            er.exchange_rate_to_usd
        FROM silver.exchange_rates er
        WHERE er.currency = UPPER(BTRIM(p.currency))
          AND er.rate_date <=
              (p.payment_timestamp AT TIME ZONE 'UTC')::DATE
        ORDER BY er.rate_date DESC
        LIMIT 1
    ) fx ON TRUE

    WHERE UPPER(BTRIM(p.currency)) = 'USD'
       OR fx.exchange_rate_to_usd IS NOT NULL
),
resolved_payments AS (
    SELECT
        p.payment_id,
        d.date_key,
        u.user_key,
        pl.plan_key,
        pm.payment_method_key,

        p.original_amount,
        p.original_currency,

        ROUND(
            p.original_amount * p.exchange_rate_to_usd,
            2
        ) AS usd_amount,

        p.exchange_rate_to_usd,
        p.exchange_rate_date,

        CASE
            WHEN p.payment_status = 'completed'
                THEN TRUE
            ELSE FALSE
        END AS successful_flag,

        CASE
            WHEN p.payment_status = 'refunded'
                THEN TRUE
            ELSE FALSE
        END AS refunded_flag

    FROM payment_context p

    INNER JOIN gold.dim_date d
        ON d.full_date = p.payment_date

    INNER JOIN gold.dim_user u
        ON u.user_id = p.user_id
       AND p.payment_timestamp >= u.effective_start_timestamp
       AND (
            u.effective_end_timestamp IS NULL
            OR p.payment_timestamp < u.effective_end_timestamp
       )

    INNER JOIN silver.user_subscriptions s
        ON s.subscription_id = p.subscription_id

    INNER JOIN gold.dim_plan pl
        ON pl.plan_name = s.plan_name

    LEFT JOIN gold.dim_payment_method pm
        ON pm.payment_method = p.payment_method
)
INSERT INTO gold.fact_payment (
    payment_id,
    date_key,
    user_key,
    plan_key,
    payment_method_key,
    original_amount,
    original_currency,
    usd_amount,
    exchange_rate_to_usd,
    exchange_rate_date,
    successful_flag,
    refunded_flag
)
SELECT
    payment_id,
    date_key,
    user_key,
    plan_key,
    payment_method_key,
    original_amount,
    original_currency,
    usd_amount,
    exchange_rate_to_usd,
    exchange_rate_date,
    successful_flag,
    refunded_flag

FROM resolved_payments
ON CONFLICT (payment_id)
DO UPDATE SET
    date_key = EXCLUDED.date_key,
    user_key = EXCLUDED.user_key,
    plan_key = EXCLUDED.plan_key,
    payment_method_key = EXCLUDED.payment_method_key,
    original_amount = EXCLUDED.original_amount,
    original_currency = EXCLUDED.original_currency,
    usd_amount = EXCLUDED.usd_amount,
    exchange_rate_to_usd = EXCLUDED.exchange_rate_to_usd,
    exchange_rate_date = EXCLUDED.exchange_rate_date,
    successful_flag = EXCLUDED.successful_flag,
    refunded_flag = EXCLUDED.refunded_flag
;