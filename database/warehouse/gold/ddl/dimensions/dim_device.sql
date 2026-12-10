-- The purpose of this SQL script is to create the "dim_device" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_device CASCADE;

CREATE TABLE gold.dim_device (
    device_key INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    device_type VARCHAR(50) NOT NULL,
    operating_system VARCHAR(100) NOT NULL,

    CONSTRAINT uq_dim_device
        UNIQUE (device_type, operating_system)
)
;