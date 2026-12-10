-- The purpose of this SQL script is to create the "dim_payment_method" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_payment_method CASCADE;

CREATE TABLE gold.dim_payment_method (
    payment_method_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_method VARCHAR(50) NOT NULL UNIQUE
)
;