-- The purpose of this SQL script is to create the gold.fact_payment table in the gold schema.

DROP TABLE gold.fact_payment CASCADE;

CREATE TABLE gold.fact_payment (
    payment_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_id UUID NOT NULL UNIQUE,

    date_key INTEGER NOT NULL,
    user_key INTEGER NOT NULL,
    plan_key INTEGER NOT NULL,
    payment_method_key INTEGER,

    original_amount NUMERIC(10, 2) NOT NULL,
    original_currency VARCHAR(3) NOT NULL,
    usd_amount NUMERIC(12, 2) NOT NULL,

    exchange_rate_to_usd NUMERIC(18, 10) NOT NULL,
    exchange_rate_date DATE NOT NULL,

    successful_flag BOOLEAN NOT NULL,
    refunded_flag BOOLEAN NOT NULL,

    CONSTRAINT chk_fact_payment_original_amount
        CHECK (original_amount >= 0),

    CONSTRAINT chk_fact_payment_usd_amount
        CHECK (usd_amount >= 0),

    CONSTRAINT chk_fact_payment_exchange_rate
        CHECK (exchange_rate_to_usd > 0)
)
;