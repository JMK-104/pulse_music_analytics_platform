-- The purpose of this SQL script is to validate data inserted into the 'payments' bronze table.

-- Record Count Check
SELECT
    (SELECT COUNT(*) FROM source.payments) AS source_count,
    (SELECT COUNT(*) FROM bronze.payments) AS bronze_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM source.payments) = (SELECT COUNT(*) FROM bronze.payments) THEN 'PASS'
        ELSE 'FAIL'
    END AS payments_count_status
;

-- Unmatched Records Count
SELECT
    COUNT(*) FILTER (
        WHERE s.payment_id IS NULL
        OR b.payment_id IS NULL
    ) AS payments_unmatched_records
FROM source.payments s
FULL OUTER JOIN bronze.payments b
    ON s.payment_id = b.payment_id
;

-- Record Alignment Check
WITH payments_val AS (
SELECT
    CASE
        WHEN s.payment_timestamp = b.payment_timestamp THEN 0
        WHEN s.payment_timestamp IS NULL AND b.payment_timestamp IS NULL THEN 0
        ELSE 1
    END AS payment_timestamp_check,
    CASE
        WHEN s.amount = b.amount THEN 0
        WHEN s.amount IS NULL AND b.amount IS NULL THEN 0
        ELSE 1
    END AS amount_check,
    CASE
        WHEN s.currency = b.currency THEN 0
        WHEN s.currency IS NULL AND b.currency IS NULL THEN 0
        ELSE 1
    END AS currency_check,
    CASE
        WHEN s.payment_method = b.payment_method THEN 0
        WHEN s.payment_method IS NULL AND b.payment_method IS NULL THEN 0
        ELSE 1
    END AS payment_method_check,
    CASE
        WHEN s.subscription_id = b.subscription_id THEN 0
        WHEN s.subscription_id IS NULL AND b.subscription_id IS NULL THEN 0
        ELSE 1
    END AS subscription_id_check,
    CASE
        WHEN s.user_id = b.user_id THEN 0
        WHEN s.user_id IS NULL AND b.user_id IS NULL THEN 0
        ELSE 1
    END AS user_id_check,
    CASE
        WHEN s.payment_status = b.payment_status THEN 0
        WHEN s.payment_status IS NULL AND b.payment_status IS NULL THEN 0
        ELSE 1
    END AS payment_status_check,
    CASE
        WHEN s.created_at = b.created_at THEN 0
        WHEN s.created_at IS NULL AND b.created_at IS NULL THEN 0
        ELSE 1
    END AS created_at_check
FROM source.payments s
FULL OUTER JOIN bronze.payments b
    ON s.payment_id = b.payment_id
),
intermediate_results AS(
SELECT
    SUM(payment_timestamp_check) AS payment_timestamp_result,
    SUM(amount_check) AS amount_result,
    SUM(currency_check) AS currency_result,
    SUM(payment_method_check) AS payment_method_result,
    SUM(subscription_id_check) AS subscription_id_result,
    SUM(user_id_check) AS user_id_result,
    SUM(payment_status_check) AS payment_status_result,
    SUM(created_at_check) AS created_at_result
FROM payments_val
)
SELECT
    payment_timestamp_result + amount_result + currency_result + payment_method_result + subscription_id_result + user_id_result + payment_status_result + created_at_result AS total_discrepancies,
    CASE
        WHEN payment_timestamp_result + amount_result + currency_result + payment_method_result + subscription_id_result + user_id_result + payment_status_result + created_at_result = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS payments_alignment_status
FROM intermediate_results
;