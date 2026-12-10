-- The purpose of this SQL script is to insert source data into the 'dim_source' table in the gold schema.

INSERT INTO gold.dim_source (
    source_name
)
WITH source_sources AS (
    SELECT
        source_type
    FROM silver.listening_history
),
standardized_sources AS (
    SELECT
        COALESCE(
            NULLIF(LOWER(BTRIM(source_type)), ''),
            'unknown'
        ) AS source_name
    FROM source_sources
)
SELECT DISTINCT
    source_name
FROM standardized_sources
ORDER BY
    source_name
ON CONFLICT (source_name)
DO NOTHING
;
