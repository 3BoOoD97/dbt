WITH raw_regions AS(
    SELECT * FROM {{ source('raw_airstats', 'raw_regions') }}
)

SELECT
    id AS region_id,
    UPPER(TRIM(CAST(code AS STRING))) AS region_code,
    NULLIF(UPPER(TRIM(local_code)), '') AS local_code,
    NULLIF(TRIM(name), '') AS region_name,
    NULLIF(UPPER(TRIM(continent)), '') AS continent,
    UPPER(TRIM(CAST(iso_country AS STRING))) AS iso_country,
    NULLIF(TRIM(wikipedia_link), '') AS wikipedia_link,
    NULLIF(TRIM(keywords), '') AS keywords,
    {{ load_date() }} AS load_date,
    '{{ var("record_source_ourairports") }}' AS record_source
FROM raw_regions