-- The purpose of this SQL script is to create the silver.exchange_rates table in the silver schema.

DROP TABLE silver.exchange_rates CASCADE;

CREATE TABLE silver.exchange_rates (
    exchange_rate_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    rate_date DATE NOT NULL,
    currency VARCHAR(3) NOT NULL,
    exchange_rate_to_usd NUMERIC(18, 10) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.exchange_rates',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT uq_exchange_rates_currency_date
        UNIQUE (currency, rate_date),

    CONSTRAINT chk_exchange_rate_positive
        CHECK (exchange_rate_to_usd > 0)
)
;