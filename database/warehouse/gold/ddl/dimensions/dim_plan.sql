-- The purpose of this SQL script is to create the "dim_plan" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_plan CASCADE;

CREATE TABLE gold.dim_plan (
    plan_key INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    plan_id INTEGER NOT NULL UNIQUE,
    plan_name VARCHAR(30) NOT NULL UNIQUE,

    monthly_price NUMERIC(10, 2) NOT NULL,
    ad_free BOOLEAN NOT NULL,
    offline_download BOOLEAN NOT NULL,
    max_accounts SMALLINT NOT NULL,

    CONSTRAINT chk_dim_plan_price
        CHECK (monthly_price >= 0),

    CONSTRAINT chk_dim_plan_accounts
        CHECK (max_accounts >= 1)
)
;