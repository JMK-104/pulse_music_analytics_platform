-- The purpose of this SQL script is to insert time data into the 'dim_time' table in the gold schema.

INSERT INTO gold.dim_time (
    time_key,
    hour,
    minute,
    part_of_day
)
SELECT
    (h * 100) + m,
    h,
    m,
    CASE
        WHEN h BETWEEN 0 AND 5 THEN 'Night'
        WHEN h BETWEEN 6 AND 11 THEN 'Morning'
        WHEN h BETWEEN 12 AND 16 THEN 'Afternoon'
        WHEN h BETWEEN 17 AND 20 THEN 'Evening'
        ELSE 'Late Night'
    END
FROM GENERATE_SERIES(0, 23) AS hours(h)
CROSS JOIN GENERATE_SERIES(0, 59) AS minutes(m)
;