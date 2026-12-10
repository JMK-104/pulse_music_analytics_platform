-- The purpose of this SQL script is to load payment data from the 'payments' source table into the 'payments' table in the bronze schema.

INSERT INTO bronze.payments (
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
    payment_method,
    subscription_id,
    user_id,
    payment_status,
    created_at
FROM source.payments
;