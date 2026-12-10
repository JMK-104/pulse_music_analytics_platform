-- The purpose of this SQL script is to create the "dim_user" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_user CASCADE;

CREATE TABLE gold.dim_user (
    user_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID NOT NULL,
    signup_date DATE NOT NULL,
    date_of_birth DATE,
    age_group VARCHAR(20),
    gender VARCHAR(25),
    country VARCHAR(100),
    city VARCHAR(100),

    effective_start_timestamp TIMESTAMPTZ NOT NULL,
    effective_end_timestamp TIMESTAMPTZ,
    is_current BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT chk_dim_user_effective_dates
        CHECK (
            effective_end_timestamp IS NULL
            OR effective_end_timestamp > effective_start_timestamp
        )
)
;

CREATE UNIQUE INDEX uq_dim_user_current
    ON gold.dim_user (user_id)
    WHERE is_current = TRUE
;