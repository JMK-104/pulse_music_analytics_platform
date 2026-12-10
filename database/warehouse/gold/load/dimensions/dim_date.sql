-- The purpose of this SQL script is to date data into the 'dim_date' table in the gold schema.

INSERT INTO gold.dim_date (
    date_key,
    full_date,
    day,
    month,
    month_name,
    quarter,
    date_year,
    week_of_year,
    day_of_week,
    is_weekend,
    is_holiday
)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INTEGER,
    d::DATE,
    EXTRACT(DAY FROM d)::SMALLINT,
    EXTRACT(MONTH FROM d)::SMALLINT,
    TO_CHAR(d, 'FMMonth'),
    EXTRACT(QUARTER FROM d)::SMALLINT,
    EXTRACT(YEAR FROM d)::SMALLINT,
    EXTRACT(WEEK FROM d)::SMALLINT,
    EXTRACT(ISODOW FROM d)::SMALLINT,
    EXTRACT(ISODOW FROM d) IN (6, 7),
    FALSE
FROM GENERATE_SERIES(
    DATE '2015-01-01',
    DATE '2025-12-31',
    INTERVAL '1 day'
) AS dates(d)
;