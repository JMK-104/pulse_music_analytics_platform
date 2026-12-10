-- The purpose of this SQL script is to insert payment method data into the 'dim_payment_method' table in the gold schema.

INSERT INTO gold.dim_payment_method (
    payment_method
)
WITH payment_method_sources AS (
    SELECT
        payment_method
    FROM silver.payments
),
standardized_payment_methods AS (
    SELECT
        payment_method
    FROM payment_method_sources
)
SELECT DISTINCT
    payment_method
FROM standardized_payment_methods
ORDER BY
    payment_method
ON CONFLICT (payment_method)
DO NOTHING
;