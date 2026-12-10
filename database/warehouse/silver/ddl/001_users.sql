-- The purpose of this SQL script is to create the "users" table in the Pulse Music Analytics database silver schema.

DROP TABLE silver.users CASCADE;

CREATE TABLE silver.users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,

    date_of_birth DATE,
    age_group VARCHAR(20),
    gender VARCHAR(25),

    country VARCHAR(100),
    city VARCHAR(100),

    registration_date DATE NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    ingestion_timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_system VARCHAR(100) NOT NULL DEFAULT 'bronze.users',
    ingestion_date DATE NOT NULL DEFAULT CURRENT_DATE
)
;