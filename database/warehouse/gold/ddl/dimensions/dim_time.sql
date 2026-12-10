-- The purpose of this SQL script is to create the "dim_time" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.dim_time CASCADE;

CREATE TABLE gold.dim_time (
    time_key INTEGER PRIMARY KEY,
    hour SMALLINT NOT NULL,
    minute SMALLINT NOT NULL,
    part_of_day VARCHAR(15) NOT NULL,

    CONSTRAINT uq_dim_time_hour_minute
        UNIQUE (hour, minute),

    CONSTRAINT chk_dim_time_hour
        CHECK (hour BETWEEN 0 AND 23),

    CONSTRAINT chk_dim_time_minute
        CHECK (minute BETWEEN 0 AND 59)
);