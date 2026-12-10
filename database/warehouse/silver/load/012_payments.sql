-- The purpose of this SQL script is to load cleand data from the payments bronze table into the 'payments' table in the silver schema.

INSERT INTO silver.payments(
    payment_id,
    payment_timestamp,
    amount,
    currency,
    payment_method,
    subscription_id,
    user_id,
    payment_status,
    created_at
)
SELECT
    payment_id,
    payment_timestamp,
    amount,
    currency,
    CASE
        WHEN payment_method IS NULL THEN 'Unknown'
        WHEN payment_method = 'Mobile Money' THEN 'Digital Wallet'
        ELSE payment_method
    END AS payment_method,
    subscription_id,
    user_id,
    TRIM(payment_status) AS payment_status,
    created_at
FROM bronze.payments
;