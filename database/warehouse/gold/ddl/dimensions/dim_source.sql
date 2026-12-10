-- The purpose of this SQL script is to create the "dim_source" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_source CASCADE;

CREATE TABLE gold.dim_source (
    source_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_name VARCHAR(50) NOT NULL UNIQUE
)
;