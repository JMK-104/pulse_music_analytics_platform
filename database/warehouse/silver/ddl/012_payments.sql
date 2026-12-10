-- The purpose of this sql script is to create a "payments" table in the Pulse Music Analytics database silver schema.

DROP TABLE silver.payments CASCADE
;
CREATE TABLE silver.payments (
    payment_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    payment_timestamp TIMESTAMPTZ NOT NULL,
    amount NUMERIC(10, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    payment_method VARCHAR(50),

    subscription_id UUID NOT NULL,
    user_id UUID NOT NULL,

    payment_status VARCHAR(50) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.payments',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;