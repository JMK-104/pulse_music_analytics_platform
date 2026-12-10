-- The purpose of this SQL script is to load cleand data from the albums bronze table into the 'albums' table in the silver schema.

INSERT INTO silver.albums(
    album_id,
    album_title,
    release_date,
    release_decade,
    album_type,
    label_name,
    artist_id,
    created_at,
    updated_at
)
SELECT
    album_id,
    TRIM(album_title) AS album_title,
    release_date,
    CASE
        WHEN date_part('year', release_date) BETWEEN 1960 AND 1969
            THEN '1960s'
        WHEN date_part('year', release_date) BETWEEN 1970 AND 1979
            THEN '1970s'
        WHEN date_part('year', release_date) BETWEEN 1980 AND 1989
            THEN '1980s'
        WHEN date_part('year', release_date) BETWEEN 1990 AND 1999
            THEN '1990s'
        WHEN date_part('year', release_date) BETWEEN 2000 AND 2009
            THEN '2000s'
        WHEN date_part('year', release_date) BETWEEN 2010 AND 2019
            THEN '2010s'
        WHEN date_part('year', release_date) >= 2020
            THEN '2020s'
    END AS release_decade,
    TRIM(album_type) AS album_type,
    TRIM(label_name) AS label_name,
    artist_id,
    created_at,
    updated_at
FROM bronze.albums
;