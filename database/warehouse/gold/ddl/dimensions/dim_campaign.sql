-- The purpose of this SQL script is to create the "dim_campaign" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_campaign CASCADE;

CREATE TABLE gold.dim_campaign (
    campaign_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    campaign_id UUID NOT NULL UNIQUE,
    campaign_name VARCHAR(255) NOT NULL,
    channel VARCHAR(100) NOT NULL,
    objective VARCHAR(100)
)
;